# Which land is enrolled in CAUV, and how much of it is farmed
#
# Ohio publishes a map of every parcel in the state, put together from the
#  counties' records. Its land use codes mark the parcels that qualify for CAUV,
#  though some counties leave the codes out. This script lays those parcels over
#  the soil and crop maps from 0-soil-grid.R, so run that first.
#
# It writes the acres of each soil inside each county's CAUV parcels, split into
#  cropped, hay and pasture, and other. Only the parcels' shapes and codes are
#  downloaded, never the owners' addresses. The shapes are kept in
#  0-data/soils/raw/parcels, which isn't in the repository. The first run takes
#  about 15 minutes.
#
# The map is a snapshot. Its CurrentTo field ("Export Date") was between April
#  and December 2023 in 52 of the 53 counties we use, when checked in December
#  2026. Clinton's was blank. So these are the parcels in CAUV in 2023.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("httr")
library("sf")
library("terra")

# Create a directory for the data
local_dir  <- "0-data/soils"
grid_dir   <- paste0(local_dir, "/raw/grid")
parcel_dir <- paste0(local_dir, "/raw/parcels")
if (!file.exists(parcel_dir)) dir.create(parcel_dir, recursive = TRUE)

# The state's parcel map: https://ohioparcels-geohio.hub.arcgis.com
parcel_server <- paste0("https://services2.arcgis.com/MlJ0G8iWUyC7jAmu/arcgis/",
                        "rest/services/OhioStatewidePacels_full_view/",
                        "FeatureServer/0/query")

ask <- function(...) {
  RETRY("POST", parcel_server, body = list(...), encode = "form", times = 5,
        pause_base = 5, timeout(180)) |>
    stop_for_status() |>
    content(as = "text", encoding = "UTF-8")
}

# ---- counties -----------------------------------------------------------

# The number of CAUV parcels marked in each county. Leave out the counties that
#  mark only a few.
marked <- ask(where = "StateLUC LIKE '%CAUV%'", f = "json",
              groupByFieldsForStatistics = "County",
              outStatistics = paste0('[{"statisticType":"count",',
                                     '"onStatisticField":"OBJECTID",',
                                     '"outStatisticFieldName":"parcels"}]')) |>
  jsonlite::fromJSON()
marked <- marked$features$attributes |>
  filter(parcels >= 500) |>
  arrange(County)

# ---- download -----------------------------------------------------------

# The server sends a limited number of shapes at a time
get_parcels <- function(name) {
  file <- paste0(parcel_dir, "/", str_to_lower(name), ".rds")
  if (file.exists(file)) return(read_rds(file))
  message("Downloading ", name)

  ids <- jsonlite::fromJSON(
    ask(where = paste0("County='", name, "' AND StateLUC LIKE '%CAUV%'"),
        returnIdsOnly = "true", f = "json"))$objectIds
  groups <- split(ids, ceiling(seq_along(ids) / 400))

  parcels <- map(groups, function(x) {
    shapes <- read_sf(ask(objectIds = paste(x, collapse = ","),
                          outFields = "StateLUC", outSR = 4326,
                          geometryPrecision = 6, f = "geojson"))
    # A failed request has no shapes in it
    if (nrow(shapes) != length(x)) stop("Missing parcels in ", name)
    select(shapes, StateLUC)
  }) |>
    bind_rows()
  write_rds(parcels, file, compress = "gz")
  parcels
}

# ---- overlay ------------------------------------------------------------

# The maps are saved in tiles, so join them up
tiles <- str_extract(list.files(grid_dir, "^use_"), "\\d+")
soils <- vrt(paste0(grid_dir, "/soils_", tiles, ".tif"))
use   <- vrt(paste0(grid_dir, "/use_", tiles, ".tif"))
sf_use_s2(FALSE)

overlay <- function(name) {
  parcels <- get_parcels(name)
  # Some parcels have no shape, and some have shapes that cross themselves
  parcels <- parcels[!st_is_empty(parcels), ] |>
    st_make_valid() |>
    st_collection_extract("POLYGON") |>
    suppressWarnings() |>
    vect() |>
    project("EPSG:5070")

  area   <- ext(parcels) + 300
  inside <- rasterize(parcels, crop(soils, area))
  tibble(inside = values(inside)[, 1], mukey = values(crop(soils, area))[, 1],
         use = values(crop(use, area))[, 1]) |>
    filter(!is.na(inside), !is.na(use)) |>
    count(mukey, use) |>
    mutate(county = str_to_lower(name))
}

squares <- map(marked$County, overlay) |> bind_rows()

# ---- save ---------------------------------------------------------------

# One 30-meter square is 900 square meters, or 0.2224 acres
parcel_soils <- squares |>
  mutate(acres = n * 900 / 4046.8564,
         use   = c("acres_cropped", "acres_hay_pasture", "acres_other")[use]) |>
  group_by(county, mukey, use) |>
  summarise(acres = sum(acres), .groups = "drop") |>
  pivot_wider(names_from = use, values_from = acres, values_fill = 0) |>
  mutate(mukey = as.integer(mukey),
         across(starts_with("acres"), function(x) round(x, 1))) |>
  arrange(county, mukey)

write_csv(parcel_soils, paste0(local_dir, "/cauv_parcel_soils.csv"))
write_rds(parcel_soils, paste0(local_dir, "/cauv_parcel_soils.rds"))

cat("CAUV parcels, compared with the acres ODT reports:\n")
read_csv("0-data/odt/pd32.csv", show_col_types = FALSE) |>
  filter(year == max(year)) |>
  select(county, acres_cauv) |>
  inner_join(summarise(group_by(parcel_soils, county),
                       mapped = sum(acres_cropped + acres_hay_pasture +
                                      acres_other)), by = "county") |>
  mutate(share = round(mapped / acres_cauv, 2)) |>
  arrange(share) |>
  as.data.frame() |>
  print()
