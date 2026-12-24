# Map the CAUV of Ohio's cropland
# Run 1-tidy/1-tidy-soil-match.R and 0-data/0-soil-grid.R first. The terra and sf
#  packages are not in renv.lock, so install them first.
#
# Every 30-meter square of cropland gets the CAUV of the soil under it. The map
#  shows averages over 300-meter squares, which are about 22 acres each.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("terra")
library("sf")

grid_dir   <- "0-data/soils/raw/grid"
soil_match <- read_rds("1-tidy/soils/soil_match.rds")
map_year   <- 2026

# The same kind of equal-area projection as the grid, centered on Ohio
ohio_projection <- paste("+proj=aea +lat_1=38.5 +lat_2=42 +lat_0=38 +lon_0=-82.7",
                         "+datum=NAD83 +units=m")

# ---- values -------------------------------------------------------------

# Swap each map unit number for its value
values_by_soil <- soil_match |>
  filter(farmable %in% c("cropland", "pasture or woodland", "too steep")) |>
  select(mukey, value = all_of(paste0("cropland_", map_year))) |>
  filter(!is.na(value))

tiles <- list.files(grid_dir, "^use_\\d+\\.tif$") |> str_extract("\\d+")

value_map <- map(tiles, function(tile) {
  soils <- rast(paste0(grid_dir, "/soils_", tile, ".tif"))
  use   <- rast(paste0(grid_dir, "/use_", tile, ".tif"))

  square <- values_by_soil$value[match(values(soils)[, 1],
                                       values_by_soil$mukey)]
  # Keep only the squares with crops on them
  square[!values(use)[, 1] %in% 1] <- NA
  values(soils) <- square
  # The larger square is blank unless a quarter of it is cropped
  share <- aggregate(!is.na(soils), 10, mean)
  mask(aggregate(soils, 10, mean, na.rm = TRUE), share >= 0.25,
       maskvalues = FALSE)
}) |>
  sprc() |>
  merge() |>
  # Turn the map so that north is up in the middle of Ohio
  project(ohio_projection, method = "near", res = 300)

# ---- draw ---------------------------------------------------------------

counties <- maps::map("county", "ohio", plot = FALSE, fill = TRUE) |>
  st_as_sf() |>
  st_transform(ohio_projection)

breaks <- c(0, 500, 1000, 1500, 2000, 2500, 3000, Inf)
labels <- c("under $500", "$500 to 999", "$1,000 to 1,499", "$1,500 to 1,999",
            "$2,000 to 2,499", "$2,500 to 2,999", "$3,000 or more")
# One color, from light to dark
blues  <- c("#cce3fd", "#9dc8f7", "#6aabf1", "#338ced", "#2370cd", "#1757ac",
            "#0e3d7e")

squares <- as.data.frame(value_map, xy = TRUE) |>
  set_names(c("x", "y", "value")) |>
  mutate(x = round(x), y = round(y),
         group = cut(value, breaks, labels, right = FALSE))

soil_map <- ggplot() +
  geom_sf(data = counties, fill = "#f4f4f1", color = NA) +
  geom_raster(data = squares, aes(x, y, fill = group)) +
  geom_sf(data = counties, fill = NA, color = "#8a8a85", linewidth = 0.2) +
  scale_fill_manual(values = set_names(blues, labels), drop = FALSE,
                    name = "CAUV per acre") +
  coord_sf(crs = ohio_projection, expand = FALSE) +
  labs(title = paste0("CAUV of Ohio's cropland, tax year ", map_year, " table"),
       subtitle = paste0("Average over 300-meter squares where crops were ",
                         "grown in at least two years of 2020-2023"),
       caption = paste0("Sources: Ohio Department of Taxation (values), ",
                        "USDA NRCS (soils), USDA NASS (cropland). ",
                        "Gray areas have little or no cropland.")) +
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
