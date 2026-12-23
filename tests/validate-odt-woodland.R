# Check that ODT's woodland values follow from its cropland values:
#  woodland = cropland - clearing cost - drainage cost, minimum $230.
#
# Inputs:
#  - 0-data/soils/cauv_soils.rds: ODT's published cropland and woodland
#    value for each soil and year
#  - tests/woodland_costs.csv: ODT's per-acre conversion costs by tax year
#    (clearing, tile drainage, surface drainage), from the explainer PDFs.
#    Only 2020-2026 so far.
#
# Drainage cost depends on the soil: surface drainage for the series in
#  `surface_series` (heavy, slowly permeable soils), tile drainage for
#  other somewhat poorly to very poorly drained soils (SWP, P, VP), and
#  none otherwise.
#
# Outputs: tests/validate-odt-woodland-summary.csv (match rates by year).
#  Fails if any year reproduces fewer than 99% of ODT's woodland values
#  exactly. Run from the repository root.

suppressPackageStartupMessages(library("tidyverse"))

wood_costs <- read_csv("tests/woodland_costs.csv", show_col_types = FALSE)

surface_series <- c("BLANCHESTER", "BONO", "CLERMONT", "CONDIT", "CONNEAUT",
                    "DARIEN", "FRIES", "GINAT", "ILION", "LATTY", "LORAIN",
                    "MCGUFFEY", "MILL", "MINER", "MONTGOMERY", "MUSKEGO",
                    "PAULDING", "PEOGA", "PIOPOLIS", "PURDY", "ROSELMS",
                    "SHEFFIELD", "TOLEDO", "TRUMBULL", "WABASH", "WABASHA",
                    "WARNERS", "WAYLAND")

wood <- read_rds("0-data/soils/cauv_soils.rds") |>
  filter(!is.na(cropland), !is.na(woodland)) |>
  inner_join(wood_costs, by = c("year" = "tax_year")) |>
  mutate(series     = str_remove(soil_series, "[,-].*"),
         drain_cost = case_when(
           series %in% surface_series ~ surface_drainage,
           drainage %in% c("SWP", "P", "VP") ~ tile_drainage,
           TRUE ~ 0),
         calc = pmax(230, cropland - clearing - drain_cost),
         diff = calc - woodland)

summary <- wood |>
  group_by(year) |>
  summarise(soils         = n(),
            exact         = mean(diff == 0),
            mean_abs_diff = mean(abs(diff)),
            .groups = "drop")

print(summary, n = Inf)
write_csv(summary, "tests/validate-odt-woodland-summary.csv")

threshold <- 0.99
failing <- filter(summary, exact < threshold)
if (nrow(failing) > 0) {
  print(filter(wood, diff != 0, year %in% failing$year) |>
          count(year, series, drainage, diff), n = 30)
  stop("Woodland rule reproduces fewer than ", threshold * 100,
       "% of ODT's values in ", paste(failing$year, collapse = ", "))
}
cat("All years ", min(summary$year), "-", max(summary$year),
    " reproduce at least ", threshold * 100,
    "% of ODT's published woodland values exactly.\n", sep = "")
