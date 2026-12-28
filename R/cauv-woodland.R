# What it costs to drain woodland before it can be farmed, by soil. ODT's
#  woodland value is the cropland value less the costs of clearing and
#  draining, with a minimum. Shared by the check against ODT's values
#  (tests/validate-odt-woodland.R) and the formula history page.
#
# ODT's explainers list the heavy, slowly permeable soils that get the surface
#  drainage cost. Other somewhat poorly to very poorly drained soils (SWP, P,
#  VP) get the tile drainage cost, and the rest get none.

library("dplyr")

cauv_surface_series_2017 <- c(
  "BLANCHESTER", "BONO", "CLERMONT", "CONDIT", "CONNEAUT", "DARIEN", "FRIES",
  "GINAT", "ILION", "LATTY", "LORAIN", "MCGUFFEY", "MILL", "MINER",
  "MONTGOMERY", "MUSKEGO", "PAULDING", "PEOGA", "PIOPOLIS", "PURDY",
  "ROSELMS", "SHEFFIELD", "TOLEDO", "TRUMBULL", "WABASH", "WABASHA",
  "WARNERS", "WAYLAND")

# Through 2016 the list also had nine more series ("Pauling" in the
#  explainers is Paulding)
cauv_surface_series_2009 <- c(
  cauv_surface_series_2017, "ALLIS", "ATKINS", "CANADICE", "DELMAR",
  "FRENCHTOWN", "SWANTON", "VALLEY", "WILLETTE", "ZIPP")

# The surface cost goes only to soils named by the series alone ("TOLEDO").
#  Phases, variants and complexes of a listed series ("TOLEDO, PONDED PHASE",
#  "CONDIT-BENNINGTON") get the tile cost. The explainers don't say so, but the
#  published values follow it.
cauv_drainage_cost <- function(soil_series, drainage, year, tile, surface) {
  series <- trimws(gsub("\\s+", " ", gsub(" *\\(.*\\)", "", soil_series)))
  case_when(
    year <= 2016 & series %in% cauv_surface_series_2009 ~ surface,
    year >= 2017 & series %in% cauv_surface_series_2017 ~ surface,
    drainage %in% c("SWP", "P", "VP") ~ tile,
    TRUE ~ 0)
}
