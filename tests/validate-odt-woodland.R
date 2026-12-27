# Check that ODT's woodland values follow from its cropland values:
#  woodland = cropland - clearing cost - drainage cost, with a minimum
#  ($100 in 2009, $120 in 2010, $200 in 2011, $230 since 2012).
#
# Inputs:
#  - 0-data/soils/cauv_soils.csv: ODT's published cropland and woodland
#    value for each soil and year
#  - tests/validate-odt-soils.csv (from tests/validate-odt.R): each soil's
#    formula cropland value before the 2017-2019 phase-in
#  - tests/woodland_costs.csv: ODT's per-acre conversion costs by tax year
#    (clearing, tile drainage, surface drainage) and woodland minimum, from
#    the explainer PDFs (2009-2019 read from the OCR text).
#
# Drainage cost depends on the soil: surface drainage for the series ODT
#  lists (heavy, slowly permeable soils; the list was shortened in 2017),
#  tile drainage for other somewhat poorly to very poorly drained soils
#  (SWP, P, VP), and none otherwise. The surface cost goes only to soils
#  named by the series alone ("TOLEDO"). Phases, variants and complexes of a
#  listed series ("TOLEDO, PONDED PHASE", "CONDIT-BENNINGTON") get the tile
#  cost. The explainers don't say so, but the published values follow it.
#
# 2017-2019 phase-in: as for cropland, the published woodland value is the
#  formula woodland value plus half of any decrease from the previous year's
#  published woodland value (the half rounded to $10 in 2018-2019). The
#  formula woodland value uses the formula cropland value, not the phased-in
#  one.
#
# Outputs: tests/validate-odt-woodland-summary.csv (match rates by year).
#  Fails if any year from 2010 reproduces fewer than 99% of ODT's woodland
#  values exactly. 2009 (99.0%) is reported but not held to the threshold:
#  it used the older cropland formula, which tests/validate-odt.R also
#  leaves out. errata.md describes its misses. Run from the repository root.

suppressPackageStartupMessages(library("tidyverse"))

wood_costs <- read_csv("tests/woodland_costs.csv", show_col_types = FALSE)

surface_series_2017 <- c("BLANCHESTER", "BONO", "CLERMONT", "CONDIT", "CONNEAUT",
                    "DARIEN", "FRIES", "GINAT", "ILION", "LATTY", "LORAIN",
                    "MCGUFFEY", "MILL", "MINER", "MONTGOMERY", "MUSKEGO",
                    "PAULDING", "PEOGA", "PIOPOLIS", "PURDY", "ROSELMS",
                    "SHEFFIELD", "TOLEDO", "TRUMBULL", "WABASH", "WABASHA",
                    "WARNERS", "WAYLAND")

# Through 2016 the list also had nine more series ("Pauling" in the
#  explainers is Paulding)
surface_series_2009 <- c(surface_series_2017, "ALLIS", "ATKINS", "CANADICE",
                         "DELMAR", "FRENCHTOWN", "SWANTON", "VALLEY",
                         "WILLETTE", "ZIPP")

formula_values <- read_csv("tests/validate-odt-soils.csv",
                           show_col_types = FALSE) |>
  select(id, year, value_raw)

round_10 <- function(x) floor(x / 10 + 0.5) * 10

wood <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  filter(!is.na(cropland), !is.na(woodland)) |>
  arrange(id, year) |>
  group_by(id) |>
  mutate(prev_woodland = lag(woodland)) |>
  ungroup() |>
  left_join(formula_values, by = c("id", "year")) |>
  inner_join(wood_costs, by = c("year" = "tax_year")) |>
  mutate(series     = str_squish(str_remove(soil_series, " *\\(.*\\)")),
         drain_cost = case_when(
           year <= 2016 & series %in% surface_series_2009 ~ surface_drainage,
           year >= 2017 & series %in% surface_series_2017 ~ surface_drainage,
           drainage %in% c("SWP", "P", "VP") ~ tile_drainage,
           TRUE ~ 0),
         phase_in = year %in% 2017:2019,
         base = if_else(phase_in, value_raw, cropland),
         calc = pmax(woodland_min, base - clearing - drain_cost),
         half = if_else(phase_in, pmax(0, prev_woodland - calc) / 2, 0),
         half = if_else(year %in% 2018:2019, round_10(half), half),
         calc = calc + half,
         diff = calc - woodland)

summary <- wood |>
  group_by(year) |>
  summarise(soils         = n(),
            # A soil with no calculated value counts as a miss
            exact         = mean(!is.na(diff) & diff == 0),
            mean_abs_diff = mean(abs(diff), na.rm = TRUE),
            .groups = "drop")

print(summary, n = Inf)
write_csv(summary, "tests/validate-odt-woodland-summary.csv")

threshold <- 0.99
failing <- filter(summary, exact < threshold, year >= 2010)
if (nrow(failing) > 0) {
  print(filter(wood, diff != 0, year %in% failing$year) |>
          count(year, series, drainage, diff), n = 30)
  stop("Woodland rule reproduces fewer than ", threshold * 100,
       "% of ODT's values in ", paste(failing$year, collapse = ", "))
}
cat("All years 2010-", max(summary$year),
    " reproduce at least ", threshold * 100,
    "% of ODT's published woodland values exactly.\n", sep = "")
