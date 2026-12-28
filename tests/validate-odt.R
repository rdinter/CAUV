# Check that the CAUV formula, applied to ODT's own official inputs,
#  reproduces the cropland values ODT publishes for each soil.
#
# Inputs:
#  - 0-data/odt/odt_values_used.csv: ODT's yields, prices, costs, rotation
#    and capitalization rate for each tax year (from the explainer PDFs)
#  - 0-data/soils/cauv_soils.csv: ODT's published value for each soil and
#    year, with each soil's 1984 yields (corn_base, soy_base, wheat_base)
#  - 3-proj/3-organic.csv: which soils are organic (50/50 corn-soy rotation)
#
# Outputs: tests/validate-odt-summary.csv (match rates by year),
#  tests/validate-odt-soils.csv (every soil and year; ignored by git).
#  Fails if any year reproduces fewer than 99% of ODT's values exactly. A
#  soil whose value can't be calculated counts as a miss.
#  Run from the repository root.

library("tidyverse")
source("R/cauv-formula.R")

# 2009 used an older formula (hay in the rotation), so start in 2010
odt <- odt_inputs() |>
  filter(year >= 2010)

organic <- read_csv("3-proj/3-organic.csv", show_col_types = FALSE) |>
  select(id, org_soil)

soils <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  filter(!is.na(cropland), year %in% odt$year) |>
  left_join(organic, by = "id") |>
  mutate(org_soil = coalesce(org_soil, FALSE))

calc <- cauv_values(soils, odt) |>
  arrange(id, year) |>
  group_by(id) |>
  mutate(prev_published = lag(cropland)) |>
  ungroup() |>
  mutate(phase_in = year %in% 2017:2019,
         calc     = cauv_phase_in(value, prev_published, year),
         diff     = calc - cropland)

write_csv(select(calc, id, year, prod_index, org_soil, cropland, calc,
                 value_raw, diff, net_return, net_rotation, net_organic,
                 corn_yield, soy_yield, wheat_yield),
          "tests/validate-odt-soils.csv")

# Three soils added in 2021 have no 1984 yields, so they can't be checked.
#  Any other soil without a calculated value is a problem (for example, a
#  soil name ODT changed, so it no longer matches its 1984 yields).
no_yields <- c("HENNEPIN-ALEXANDRIASIL18-25SW", "MINSTERSICL0-1SVP",
               "MINSTER,T-SUBSTSICL0-1SVP")
checked <- filter(calc, !(id %in% no_yields))
missing <- filter(checked, is.na(diff))
if (nrow(missing) > 0) {
  cat("Soils with no calculated value (counted as misses):\n")
  print(count(missing, year, name = "soils"), n = Inf)
}

summary <- checked |>
  group_by(year) |>
  summarise(soils         = n(),
            exact         = mean(!is.na(diff) & diff == 0),
            within_10     = mean(!is.na(diff) & abs(diff) <= 10),
            within_1pc    = mean(!is.na(diff) & abs(diff) <= 0.01 * cropland),
            median_diff   = median(diff, na.rm = TRUE),
            mean_abs_diff = mean(abs(diff), na.rm = TRUE),
            .groups = "drop")

print(summary, n = Inf)
write_csv(summary, "tests/validate-odt-summary.csv")

# Fail if any year reproduces fewer than 99% of ODT's values exactly
threshold <- 0.99
failing <- filter(summary, exact < threshold)
if (nrow(failing) > 0) {
  stop("Formula reproduces fewer than ", threshold * 100,
       "% of ODT's values in ", paste(failing$year, collapse = ", "))
}
cat("All years ", min(summary$year), "-", max(summary$year),
    " reproduce at least ", threshold * 100,
    "% of ODT's published values exactly.\n", sep = "")
