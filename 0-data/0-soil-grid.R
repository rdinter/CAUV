# Where each soil is in Ohio, and how much of it is farmed
#
# This overlays two maps, both made of 30-meter squares:
#   - NRCS's soil map (gSSURGO), where each square has a map unit number (mukey).
#     The server only has the newest yearly edition. In December 2026 that was
#     fiscal year 2027 (see "vintage" in its mukey-grids.json file).
#   - USDA NASS's Cropland Data Layer, which has the crop in each square, by year
#
# It writes the acres of each soil that are cropped, and saves the maps
#  themselves in 0-data/soils/raw/grid (not in the repository, about 400 MB) for
#  drawing the CAUV map. The first run takes about 10 minutes. After that it
#  only downloads what's missing.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("httr")
library("soilDB")
library("terra")

# Create a directory for the data
local_dir <- "0-data/soils"
grid_dir  <- paste0(local_dir, "/raw/grid")
if (!file.exists(grid_dir)) dir.create(grid_dir, recursive = TRUE)

# NASS's own server fails for bulk requests. This is USDA's copy on its research
#  network. As of December 2026 only its 2020 to 2023 maps are real. The others
#  are placeholders, where every square is 1 or 254. get_crops() stops if it gets
#  one of those, so it's safe to try adding a newer year.
crop_server <- paste0("https://pdi.scinet.usda.gov/image/rest/services/",
                      "CDL_WM/ImageServer")
crop_years  <- 2020:2023

# The crop layer's codes. Alfalfa and other hay are counted with pasture, because
#  the CAUV formula is about corn, soybeans and wheat.
crop_codes    <- c(1:6, 10:14, 21:35, 38:39, 41:57, 61, 66:72, 74:77, 204:250)
pasture_codes <- c(36, 37, 58:60, 176)

# ---- tiles --------------------------------------------------------------

# Split Ohio into 90 km squares, lined up with the grid that both maps use
#  (EPSG:5070, an equal-area projection, so every square is the same size)
ohio <- vect(ext(-84.83, -80.51, 38.39, 41.99), crs = "EPSG:4326") |>
  densify(10000) |>
  project("EPSG:5070") |>
  ext()

cells     <- 3000
tile_size <- cells * 30
tiles <- expand_grid(
  xmin = seq(floor(ohio$xmin / tile_size) * tile_size, ohio$xmax, tile_size),
  ymin = seq(floor(ohio$ymin / tile_size) * tile_size, ohio$ymax, tile_size)) |>
  # The grid's lines are 15 meters off the round numbers
  mutate(xmin = xmin + 15, ymin = ymin + 15, tile = row_number())

# ---- download -----------------------------------------------------------

# The number the server uses for each year's map
layers <- GET(paste0(crop_server, "/query"),
              query = list(where = "1=1", outFields = "OBJECTID,Year",
                           returnGeometry = "false", f = "json")) |>
  content(as = "text", encoding = "UTF-8") |>
  jsonlite::fromJSON()
layers <- layers$features$attributes

get_soils <- function(x, y, file) {
  if (file.exists(file)) return(rast(file))
  area  <- vect(ext(x, x + tile_size, y, y + tile_size), crs = "EPSG:5070")
  soils <- mukey.wcs(area, db = "gSSURGO", res = 30, quiet = TRUE)
  # Outside the country there is no map
  if (inherits(soils, "try-error") || is.null(soils)) {
    stop("No soil map for tile ", file)
  }
  soils <- as.int(catalyze(soils))
  writeRaster(soils, file, datatype = "INT4S")
  rast(file)
}

get_crops <- function(x, y, year, file) {
  if (file.exists(file)) return(rast(file))
  layer <- layers$OBJECTID[match(year, layers$Year)]
  resp <- RETRY("GET", paste0(crop_server, "/exportImage"), times = 5,
                pause_base = 5, timeout(300),
                query = list(
                  bbox = paste(x, y, x + tile_size, y + tile_size, sep = ","),
                  bboxSR = 5070, imageSR = 5070,
                  size = paste(cells, cells, sep = ","), format = "tiff",
                  interpolation = "RSP_NearestNeighbor", f = "image",
                  mosaicRule = paste0('{"mosaicMethod":"esriMosaicLockRaster",',
                                      '"lockRasterIds":[', layer, ']}')))
  stop_for_status(resp)
  if (!str_detect(headers(resp)$`content-type`, "tiff")) {
    stop("The crop server didn't send a map for ", file)
  }
  temp <- tempfile(fileext = ".tif")
  writeBin(content(resp, "raw"), temp)
  crops <- rast(temp)
  # A real map has many kinds of land cover. A placeholder has two.
  if (nrow(unique(crops)) == 2) stop("Bad crop map for ", year, " in ", file)
  writeRaster(crops, file, datatype = "INT1U", gdal = "COMPRESS=DEFLATE")
  rast(file)
}

# ---- overlay ------------------------------------------------------------

ohio_soils <- read_rds("0-data/soils/nrcs_map_units.rds")$mukey

# For each tile, find the squares that were cropped in at least two of the four
#  years, and the rest that were hay or pasture in at least two
overlay <- function(xmin, ymin, tile) {
  name  <- function(x) paste0(grid_dir, "/", x, "_", tile, ".tif")
  soils <- get_soils(xmin, ymin, name("soils"))

  # Skip tiles with no Ohio soil
  in_ohio <- values(soils)[, 1] %in% ohio_soils
  if (!any(in_ohio)) return(NULL)

  years <- map(crop_years, function(y) {
    values(get_crops(xmin, ymin, y, name(paste0("crops", y))))[, 1]
  })
  cropped <- reduce(map(years, function(v) v %in% crop_codes), `+`)
  pasture <- reduce(map(years, function(v) v %in% pasture_codes), `+`)
  use     <- case_when(!in_ohio     ~ NA,
                       cropped >= 2 ~ 1,
                       pasture >= 2 ~ 2,
                       TRUE         ~ 3)

  # Save the land use for the map
  land <- soils
  values(land) <- use
  writeRaster(land, name("use"), datatype = "INT1U", overwrite = TRUE,
              gdal = "COMPRESS=DEFLATE")

  tibble(mukey = values(soils)[, 1], use = use) |>
    filter(!is.na(use)) |>
    count(mukey, use)
}

squares <- pmap(tiles, overlay) |> bind_rows()

# ---- save ---------------------------------------------------------------

# One 30-meter square is 900 square meters, or 0.2224 acres
soil_use <- squares |>
  mutate(acres = n * 900 / 4046.8564,
         use   = c("acres_cropped", "acres_hay_pasture", "acres_other")[use]) |>
  group_by(mukey, use) |>
  summarise(acres = sum(acres), .groups = "drop") |>
  pivot_wider(names_from = use, values_from = acres, values_fill = 0) |>
  mutate(mukey = as.integer(mukey),
         across(starts_with("acres"), function(x) round(x, 1)))

write_csv(soil_use, paste0(local_dir, "/nrcs_soil_use.csv"))
write_rds(soil_use, paste0(local_dir, "/nrcs_soil_use.rds"))
