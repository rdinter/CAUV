# CAUV by township: what ODT reports, and which soils are there
# Run 0-data/0-odt-pd32.R, 0-data/0-odt-rpuabs.R, and 0-data/0-cauv-parcels.R
#  first, because this uses the files they download.
#
# ODT reports CAUV acres and value for every taxing district. A district is a
#  piece of a township with its own mix of schools and other taxes, so districts
#  can be added up to townships. Their names usually start with the township.
#
# This script makes two files:
#  - 0-data/soils/township_cauv.csv, ODT's totals by township since 2017
#  - 0-data/soils/raw/parcels/township_soils.rds, the acres of each soil in each
#    township's CAUV parcels. It isn't committed because it's easy to remake.
#
# It covers the counties that mark their CAUV parcels on the state's parcel map.
#  It takes a few minutes. sf and terra aren't in renv.lock.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("readxl")
library("sf")
library("terra")
sf_use_s2(FALSE)

parcel_dir <- "0-data/soils/raw/parcels"
grid_dir   <- "0-data/soils/raw/grid"
pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE)

# Counties whose marked parcels come within 20% of the acres ODT reports
counties <- read_rds("0-data/soils/cauv_parcel_soils.rds") |>
  group_by(county) |>
  summarise(marked = sum(acres_cropped + acres_hay_pasture + acres_other)) |>
  inner_join(filter(pd32, year == 2025), by = "county") |>
  filter(between(marked / acres_cauv, 0.8, 1.2)) |>
  pull(county)

# ---- boundaries ---------------------------------------------------------

# Township boundaries, from the Ohio Department of Natural Resources. The server
#  sends a limited number at a time, so keep asking until there are none left.
township_file <- paste0(parcel_dir, "/ohio_townships.rds")
if (!file.exists(township_file)) {
  pages <- list()
  repeat {
    response <- httr::GET(
      paste0("https://gis.ohiodnr.gov/arcgis/rest/services/OIT_Services/",
             "odnr_landbase_v2/MapServer/2/query"),
      query = list(where = "1=1", outFields = "COUNTY_COD,TOWNSHIP_N",
                   orderByFields = "OBJECTID", resultRecordCount = 500,
                   resultOffset = 500 * length(pages), outSR = 4326,
                   f = "geojson"))
    httr::stop_for_status(response)
    page <- read_sf(httr::content(response, "text", encoding = "UTF-8"))
    if (nrow(page) == 0) break
    pages <- c(pages, list(page))
  }
  write_rds(bind_rows(pages), township_file)
}
townships <- read_rds(township_file)
townships <- townships[!st_is_empty(townships), ] |>
  st_make_valid() |>
  st_collection_extract("POLYGON")
townships$number <- seq_len(nrow(townships))
stopifnot(nrow(townships) > 1300)

# ---- soils --------------------------------------------------------------

tiles <- str_extract(list.files(grid_dir, "^use_"), "\\d+")
soils <- vrt(paste0(grid_dir, "/soils_", tiles, ".tif"))
use   <- vrt(paste0(grid_dir, "/use_", tiles, ".tif"))
township_shapes <- project(vect(townships), "EPSG:5070")

# The acres of each soil and land use in one county's CAUV parcels, by township.
#  The land use is 1 for crops, 2 for hay and pasture, and 3 for anything else.
read_county <- function(county) {
  parcels <- read_rds(paste0(parcel_dir, "/", county, ".rds"))
  parcels <- parcels[!st_is_empty(parcels), ] |>
    st_make_valid() |>
    st_collection_extract("POLYGON") |>
    vect() |>
    project("EPSG:5070")
  area <- ext(parcels) + 300
  grid <- crop(soils, area)
  
  tibble(mukey  = values(grid)[, 1], use = values(crop(use, area))[, 1],
         inside = values(rasterize(parcels, grid))[, 1],
         number = values(rasterize(township_shapes, grid,
                                   field = "number"))[, 1]) |>
    filter(!is.na(inside), !is.na(number), !is.na(use)) |>
    count(number, mukey, use, name = "squares") |>
    mutate(county = county)
}

township_soils <- map(counties, function(county) {
  suppressWarnings(read_county(county)) # sf warns about each shape it splits
}) |>
  bind_rows() |>
  mutate(county_code = townships$COUNTY_COD[number],
         township = townships$TOWNSHIP_N[number],
         acres = squares * 900 / 4046.8564)

# A few parcels touch the next county. Keep each county's own townships.
own <- township_soils |>
  count(county, county_code, wt = acres) |>
  slice_max(n, by = county)
township_soils <- township_soils |>
  semi_join(own, by = c("county", "county_code")) |>
  count(county, township, mukey, use, wt = acres, name = "acres")
write_rds(township_soils, paste0(parcel_dir, "/township_soils.rds"))

# ---- district-names -----------------------------------------------------

# ODT numbers the counties 1 to 88 in alphabetical order
county_numbers <- pd32 |>
  distinct(county) |>
  arrange(county) |>
  mutate(county_number = row_number())
stopifnot(nrow(county_numbers) == 88)

districts <- read_excel("0-data/odt/raw/rpuabs/rpuabs25.xlsx", sheet = 2,
                        col_names = FALSE, col_types = "text",
                        .name_repair = "unique_quiet") |>
  filter(str_detect(...1, "^\\d+$"), str_detect(...3, "^\\d+$")) |>
  transmute(county_number = as.numeric(...1), district = as.numeric(...3),
            name = ...4) |>
  distinct(county_number, district, .keep_all = TRUE) |>
  inner_join(county_numbers, by = "county_number") |>
  filter(county %in% counties)

letters_only <- function(x) str_remove_all(str_to_upper(x), "[^A-Z]")

# Are the letters of `short` all in `long`, in the same order? ODT shortens some
#  names, such as "WSHNGTN" for "WASHINGTON".
is_short_for <- function(short, long) {
  pattern <- paste(str_split_1(short, ""), collapse = ".*")
  str_detect(long, paste0("^", pattern))
}

# Find the township that a district's name starts with. Give up (NA) unless
#  exactly one township fits.
find_township <- function(county_wanted, name) {
  choices <- unique(township_soils$township[
    township_soils$county == county_wanted])
  start <- str_extract(name, "^.*?(?=[ /-]*\\b(TWP|TP|TWSP|T)\\b)")
  if (is.na(start)) start <- str_extract(name, "^[^-/]+")
  start <- letters_only(str_remove(start,
                                   "\\b(VIL|CITY|CORP|V|VILL|CY)\\b"))
  if (is.na(start) || start == "") return(NA_character_)
  
  long <- letters_only(choices)
  tries <- list(long == start,
                str_starts(long, start) | str_starts(start, long),
                is_short_for(start, long))
  for (fits in tries) if (sum(fits) == 1) return(choices[fits])
  NA_character_
}
districts$township <- map2_chr(districts$county, districts$name, find_township)

# ---- district-values ----------------------------------------------------

# The layout of ODT's district files changes from year to year. Each has the
#  CAUV acres, CAUV at 100%, CAUV at 35%, market value at 100%, and market value
#  at 35%, in that order, so find the columns that are 35% of the one before.
read_districts <- function(year) {
  file <- list.files("0-data/odt/raw/pd32", paste0("^cauv", year %% 100),
                     full.names = TRUE)
  stopifnot(length(file) == 1)
  sheet <- read_excel(file, col_names = FALSE, col_types = "text",
                      .name_repair = "unique_quiet")
  numbers <- suppressWarnings(sapply(sheet, as.numeric))
  
  is_35_percent <- map_lgl(2:ncol(numbers), function(j) {
    ratio <- numbers[, j] / numbers[, j - 1]
    ratio <- ratio[is.finite(ratio)]
    length(ratio) > 500 && abs(median(ratio) - 0.35) < 0.002
  })
  taxable <- which(is_35_percent) + 1
  stopifnot(length(taxable) >= 2)
  
  # Some years have the county and district together, such as "88-0010"
  code <- apply(sheet[, 1:3], 1, function(row) {
    str_extract(paste(na.omit(row), collapse = " "), "\\b\\d{1,2}-\\d+\\b")
  })
  if (sum(!is.na(code)) > 1000) {
    county_number <- as.numeric(str_extract(code, "^\\d+"))
    district      <- as.numeric(str_extract(code, "\\d+$"))
  } else {
    county_number <- numbers[, 2]
    district      <- numbers[, 3]
  }
  
  tibble(year, county_number, district,
         acres        = numbers[, taxable[1] - 2],
         cauv         = numbers[, taxable[1] - 1],
         market_value = numbers[, taxable[2] - 1]) |>
    filter(!is.na(county_number), !is.na(district), acres > 0)
}

values <- map(2017:2025, read_districts) |>
  bind_rows() |>
  inner_join(districts, by = c("county_number", "district"))

# ---- check --------------------------------------------------------------

# The districts should add up to ODT's county totals. ODT's county table is at
#  35%.
check <- values |>
  group_by(year, county) |>
  summarise(district_acres = sum(acres), district_cauv = sum(cauv),
            named = sum(acres[!is.na(township)]) / sum(acres),
            .groups = "drop") |>
  inner_join(pd32, by = c("year", "county")) |>
  group_by(year) |>
  summarise(acres = median(district_acres / acres_cauv),
            cauv = median(district_cauv / (cauv / 0.35)),
            named = mean(named))
cat("Districts compared with ODT's county totals, and the share of acres",
    "matched to a township:\n")
print(as.data.frame(check), digits = 3)
stopifnot(abs(check$acres - 1) < 0.02, abs(check$cauv - 1) < 0.02,
          check$named > 0.95)

# ---- save ---------------------------------------------------------------

township_cauv <- values |>
  filter(!is.na(township)) |>
  group_by(year, county, township) |>
  summarise(across(c(acres, cauv, market_value), sum), .groups = "drop")
write_csv(township_cauv, "0-data/soils/township_cauv.csv")
write_rds(township_cauv, "0-data/soils/township_cauv.rds")
