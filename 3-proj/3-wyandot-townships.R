# Why is Wyandot County's CAUV total so far below the value of its soils?
# Run 0-data/0-cauv-parcels.R and 1-tidy/1-tidy-soil-match.R first.
#
# ODT reports CAUV by taxing district, which can be added up to townships. This
#  script compares how much each township's CAUV per acre rose in the 2025
#  reappraisal with how much ODT's new soil table says it should have. Anything
#  that's the same in both years, such as homesites, mostly cancels out. If one
#  soil was given the wrong value, townships with more of it fall short by more.
#
# It writes 3-proj/wyandot_townships.csv, with one row for each township.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("readxl")
library("sf")     # sf and terra aren't in renv.lock, so install them first
library("terra")
sf_use_s2(FALSE)

parcel_dir <- "0-data/soils/raw/parcels"
grid_dir   <- "0-data/soils/raw/grid"
soil_match <- read_rds("1-tidy/soils/soil_match.rds") |>
  distinct(mukey, .keep_all = TRUE)
cauv <- read_rds("0-data/soils/cauv_soils.rds")

# ---- townships ----------------------------------------------------------

# Township boundaries, from the Ohio Department of Natural Resources
township_file <- paste0(parcel_dir, "/wyandot_townships.geojson")
if (!file.exists(township_file)) {
  httr::GET(paste0("https://gis.ohiodnr.gov/arcgis/rest/services/OIT_Services/",
                   "odnr_landbase_v2/MapServer/2/query"),
            query = list(where = "COUNTY_COD='WYA'", outFields = "TOWNSHIP_N",
                         outSR = 4326, f = "geojson"),
            httr::write_disk(township_file)) |>
    httr::stop_for_status()
}
townships <- read_sf(township_file) |>
  st_make_valid() |>
  mutate(number = row_number())

# ---- soils --------------------------------------------------------------

# The acres of each soil in each township's CAUV parcels. The land use is 1 for
#  crops, 2 for hay and pasture, and 3 for anything else.
parcels <- read_rds(paste0(parcel_dir, "/wyandot.rds"))
parcels <- parcels[!st_is_empty(parcels), ] |>
  st_make_valid() |>
  st_collection_extract("POLYGON") |>
  vect() |>
  project("EPSG:5070")

tiles <- str_extract(list.files(grid_dir, "^use_"), "\\d+")
area  <- ext(parcels) + 300
soils <- crop(vrt(paste0(grid_dir, "/soils_", tiles, ".tif")), area)
use   <- crop(vrt(paste0(grid_dir, "/use_", tiles, ".tif")), area)

values_in <- function(year_wanted, name) {
  cauv |>
    filter(year == year_wanted) |>
    select(id, cropland, woodland) |>
    rename_with(function(x) paste0(x, "_", name), -id)
}

land <- tibble(mukey  = values(soils)[, 1], use = values(use)[, 1],
               inside = values(rasterize(parcels, soils))[, 1],
               number = values(rasterize(project(vect(townships), "EPSG:5070"),
                                         soils, field = "number"))[, 1]) |>
  filter(!is.na(inside), !is.na(number), !is.na(use)) |>
  count(number, mukey, use, name = "squares") |>
  left_join(select(soil_match, mukey, id), by = "mukey") |>
  # The county used ODT's 2022 table through 2024, and the 2025 table since
  left_join(values_in(2022, "before"), by = "id") |>
  left_join(values_in(2025, "after"), by = "id") |>
  mutate(township = townships$TOWNSHIP_N[number],
         acres = squares * 900 / 4046.8564,
         farmed = use < 3,
         rise = if_else(farmed, cropland_after - cropland_before,
                        woodland_after - woodland_before),
         rise = coalesce(rise, 0),
         flat_blount = farmed & id %in% "BLOUNTSIL0-2SSWP")

expected <- land |>
  group_by(township) |>
  summarise(expected_rise = weighted.mean(rise, acres),
            flat_blount = sum(acres[flat_blount]) / sum(acres),
            acres = sum(acres))

# ---- reported -----------------------------------------------------------

# The names of the districts start with the township. ODT shortens two of them.
districts <- read_excel("0-data/odt/raw/rpuabs/rpuabs25.xlsx", sheet = 2,
                        col_names = FALSE, col_types = "text",
                        .name_repair = "unique_quiet") |>
  filter(...1 == "88") |>
  distinct(district = as.numeric(...3), name = ...4) |>
  mutate(township = str_trim(str_extract(name, "^[A-Z ]+?(?= TWP)")),
         township = recode(township, JAC = "JACKSON", PITTS = "PITT"))

read_districts <- function(year) {
  read_excel(paste0("0-data/odt/raw/pd32/cauv", year, "_allco.xlsx"),
             col_types = "text") |>
    filter(CNTY == "88") |>
    transmute(district = as.numeric(DISTRICT), acres = as.numeric(ACRES),
              value = as.numeric(`100% CAUV VAL`)) |>
    inner_join(districts, by = "district") |>
    group_by(township) |>
    summarise(per_acre = sum(value) / sum(acres))
}

results <- read_districts(24) |>
  inner_join(read_districts(25), by = "township",
             suffix = c("_2024", "_2025")) |>
  inner_join(expected, by = "township") |>
  mutate(rise = per_acre_2025 - per_acre_2024,
         shortfall = rise - expected_rise) |>
  arrange(flat_blount)
stopifnot(nrow(results) == 13, !anyNA(results))

# ---- test ---------------------------------------------------------------

line <- lm(shortfall ~ flat_blount, results, weights = acres)
cat("Dollars an acre that flat Blount soil falls short:\n")
print(round(cbind(estimate = coef(line), confint(line))["flat_blount", ]))
cat("Share of the difference between townships explained:",
    round(summary(line)$r.squared, 2), "\n")

# How well does each possible value for flat Blount fit? ODT's 2025 value is
#  $2,710, and its 2022 value was $1,950.
fits <- map(c(2710, 2100, 1950, 1710, 1500), function(value) {
  left <- results$shortfall - (value - 2710) * results$flat_blount
  left <- left - weighted.mean(left, results$acres)
  tibble(value, error = round(sqrt(weighted.mean(left^2, results$acres))))
}) |>
  bind_rows()
cat("\nLeftover error in dollars an acre, if flat Blount got this value:\n")
print(as.data.frame(fits))

flat_acres <- sum(land$acres[land$flat_blount])
cat("\nFarmed flat Blount in CAUV:", round(flat_acres), "acres\n")

write_csv(mutate(results, across(where(is.numeric), function(x) {
  if (max(abs(x)) <= 1) round(x, 3) else round(x)
})), "3-proj/wyandot_townships.csv")
