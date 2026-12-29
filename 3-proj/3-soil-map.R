# Map the CAUV of Ohio's cropland, and where its woods and pasture are
# Run 1-tidy/1-tidy-soil-match.R and 0-data/0-soil-grid.R first.
#
# Every 30-meter square of cropland gets the CAUV of the soil under it. The map
#  shows averages over 300-meter squares, which are about 22 acres each. Squares
#  that are less than a quarter cropland show what covers most of them instead:
#  woods, hay and pasture, or neither.
#
# Woods get one color because they have one value. ODT's table has had $230 an
#  acre for the woodland on every soil since 2024.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("terra")
library("sf")

grid_dir   <- "0-data/soils/raw/grid"
soil_match <- read_csv("1-tidy/soils/soil_match.csv", guess_max = Inf)
map_year   <- 2026

# The same kind of equal-area projection as the grid, centered on Ohio
ohio_projection <- paste("+proj=aea +lat_1=38.5 +lat_2=42 +lat_0=38 +lon_0=-82.7",
                         "+datum=NAD83 +units=m")

# ---- counties -----------------------------------------------------------

# The Census Bureau's county outlines. The ones in the maps package are about a
#  mile too far north along the Michigan border.
county_file <- paste0(grid_dir, "/cb_2023_us_county_500k.zip")
if (!file.exists(county_file)) {
  download.file(paste0("https://www2.census.gov/geo/tiger/GENZ2023/shp/",
                       basename(county_file)), county_file, mode = "wb")
}
counties <- st_read(paste0("/vsizip/", county_file), quiet = TRUE) |>
  filter(STATEFP == "39") |>
  st_transform(ohio_projection)

# ---- values -------------------------------------------------------------

# Swap each map unit number for its value
values_by_soil <- soil_match |>
  filter(farmable %in% c("cropland", "pasture or woodland", "too steep")) |>
  select(mukey, value = all_of(paste0("cropland_", map_year))) |>
  filter(!is.na(value))
stopifnot(all(soil_match[[paste0("woodland_", map_year)]] %in% c(230, NA)))

# The crop maps' codes for woods. The years are the ones in 0-soil-grid.R.
wood_codes <- c(63, 141:143, 190)
crop_years <- 2020:2023

tiles <- list.files(grid_dir, "^use_\\d+\\.tif$") |> str_extract("\\d+")

land_map <- map(tiles, function(tile) {
  soils <- rast(paste0(grid_dir, "/soils_", tile, ".tif"))
  use   <- rast(paste0(grid_dir, "/use_", tile, ".tif"))

  square <- values_by_soil$value[match(values(soils)[, 1],
                                       values_by_soil$mukey)]
  # Keep only the squares with crops on them
  square[!values(use)[, 1] %in% 1] <- NA
  values(soils) <- square
  # The larger square has no value unless a quarter of it is cropped
  share <- aggregate(!is.na(soils), 10, mean)
  value <- mask(aggregate(soils, 10, mean, na.rm = TRUE), share >= 0.25,
                maskvalues = FALSE)

  # Land that was woods in at least two of the four years
  wooded <- map(crop_years, function(y) {
    crops <- rast(paste0(grid_dir, "/crops", y, "_", tile, ".tif"))
    values(crops)[, 1] %in% wood_codes
  }) |>
    reduce(`+`)
  # 1 is woods, 2 is hay and pasture, 3 is cropland, and 4 is everything else
  land  <- values(use)[, 1]
  cover <- use
  values(cover) <- case_when(is.na(land) ~ NA,
                             land == 1   ~ 3,
                             land == 2   ~ 2,
                             wooded >= 2 ~ 1,
                             TRUE        ~ 4)
  cover <- aggregate(cover, 10, "modal", na.rm = TRUE)

  both <- c(value, cover)
  names(both) <- c("value", "cover")
  both
}) |>
  sprc() |>
  merge() |>
  # Turn the map so that north is up in the middle of Ohio
  project(ohio_projection, method = "near", res = 300)

# ---- draw ---------------------------------------------------------------

# Light, grayish colors that can't be mistaken for one on the cropland scale
cover_colors <- c("Woods ($230)" = "#c4bdde", "Hay and pasture" = "#ead9d3")

squares <- as.data.frame(land_map, xy = TRUE, na.rm = FALSE) |>
  as_tibble() |>
  mutate(x = round(x), y = round(y), cover = names(cover_colors)[cover])
other_land <- filter(squares, is.na(value), !is.na(cover))
cropland   <- filter(squares, !is.na(value))

soil_map <- ggplot() +
  geom_sf(data = counties, fill = "#f4f4f1", color = NA) +
  geom_raster(data = other_land, aes(x, y),
              fill = cover_colors[other_land$cover]) +
  geom_raster(data = cropland, aes(x, y, fill = value)) +
  # These points aren't drawn. They put the other land in the legend.
  geom_point(data = tibble(cover = fct_inorder(names(cover_colors))),
             aes(color = cover), x = NA_real_, y = NA_real_, na.rm = TRUE) +
  scale_color_manual(name = "Other land", values = cover_colors,
                     guide = guide_legend(order = 2, override.aes =
                                            list(shape = 15, size = 7))) +
  geom_sf(data = counties, fill = NA, color = "#8a8a85", linewidth = 0.2) +
  # Colors that color-blind readers can tell apart. Darker is a higher value.
  scale_fill_viridis_c(name = "Cropland,\nCAUV per acre", direction = -1,
                       labels = scales::label_dollar(),
                       breaks = seq(0, 5000, 500),
                       guide = guide_colorbar(barheight = 16, order = 1)) +
  coord_sf(crs = ohio_projection, expand = FALSE) +
  labs(title = paste0("CAUV of Ohio's farmland, tax year ", map_year, " table"),
       subtitle = paste0("Cropland is averaged over 300-meter squares, where ",
                         "crops grew in two or more years of 2020-2023"),
       caption = paste0("Sources: Ohio Department of Taxation (values), ",
                        "USDA NRCS (soils), USDA NASS (land cover).\n",
                        "Woods and pasture are shown whether or not they're ",
                        "in CAUV. Pale gray is mostly developed land.")) +
  theme_void(base_size = 12) +
  theme(plot.background = element_rect(fill = "white", color = NA),
        plot.margin = margin(12, 12, 12, 12),
        plot.title = element_text(face = "bold", size = 16),
        plot.subtitle = element_text(color = "#55554f",
                                     margin = margin(4, 0, 8, 0)),
        plot.caption = element_text(color = "#55554f", hjust = 0, size = 9),
        legend.position = "right")

ggsave(paste0("3-proj/figures/cauv_soil_map_", map_year, ".png"), soil_map,
       width = 9, height = 9, dpi = 200)
