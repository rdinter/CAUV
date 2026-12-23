# Check that the CAUV formula, applied to ODT's own official inputs,
#  reproduces the cropland values ODT publishes for each soil.
#
# Inputs:
#  - 0-data/odt/odt_values_used.csv: ODT's yields, prices, costs, rotation
#    and capitalization rate for each tax year (from the explainer PDFs)
#  - 0-data/soils/cauv_soils.rds: ODT's published value for each soil and
#    year, with each soil's 1984 yields (corn_base, soy_base, wheat_base)
#  - 3-proj/3-organic.csv: which soils are organic (50/50 corn-soy rotation)
#
# Output: tests/validate-odt-soils.csv (one row per soil and year) and a
#  per-year summary printed to the console. Run from the repository root.

library("tidyverse")

# ODT rounds halves up (R's round() rounds halves to even)
round_half_up <- function(x, digits = 0) {
  floor(x * 10^digits + 0.5) / 10^digits
}

# ODT's 1984 statewide base yields (Exhibit A of each explainer)
base_1984 <- c(corn = 118, soy = 36.5, wheat = 44)

# 2009 used an older formula (hay in the rotation), so start in 2010
odt <- read_csv("0-data/odt/odt_values_used.csv", show_col_types = FALSE) |>
  filter(!is.na(corn_yield_odt), tax_year >= 2010) |>
  rename(year = tax_year)

organic <- read_csv("3-proj/3-organic.csv", show_col_types = FALSE) |>
  select(id, org_soil)

soils <- read_rds("0-data/soils/cauv_soils.rds") |>
  filter(!is.na(cropland), year %in% odt$year) |>
  left_join(organic, by = "id") |>
  mutate(org_soil = coalesce(org_soil, FALSE))

calc <- soils |>
  inner_join(odt, by = "year") |>
  mutate(
    # Each soil's 1984 yield, scaled by the statewide 10-year average
    corn_yield  = round_half_up(corn_base * corn_yield_odt / base_1984[["corn"]]),
    soy_yield   = round_half_up(soy_base * soy_yield_odt / base_1984[["soy"]]),
    wheat_yield = round_half_up(wheat_base * wheat_yield_odt /
                                  base_1984[["wheat"]]),

    net_corn  = corn_yield * corn_price_odt -
      (corn_cost_odt + corn_cost_add_odt * (corn_yield - corn_base_odt)),
    net_soy   = soy_yield * soy_price_odt -
      (soy_cost_odt + soy_cost_add_odt * (soy_yield - soy_base_odt)),
    net_wheat = wheat_yield * wheat_price_odt -
      (wheat_cost_odt + wheat_cost_add_odt * (wheat_yield - wheat_base_odt)),

    net_return = if_else(org_soil,
                         0.5 * net_corn + 0.5 * net_soy,
                         corn_rotate_odt * net_corn + soy_rotate_odt * net_soy +
                           wheat_rotate_odt * net_wheat),
    calc_raw = round_half_up(net_return / cap_rate_odt, -1),
    # Minimum value ($200 in 2010, $300 in 2011, $350 from 2012). Soils
    #  with a productivity index of 55 or less are assumed to be pasture
    #  and get the minimum.
    minimum  = case_when(year <= 2010 ~ 200, year == 2011 ~ 300, TRUE ~ 350),
    calc     = if_else(prod_index <= 55, minimum, pmax(calc_raw, minimum)),
  ) |>
  # Phase-in of the 2017 reform (H.B. 49): for 2017-2019 ODT published the
  #  new formula value plus half of any decrease from the previous year's
  #  published value. The half is rounded to $10 in 2018-2019 but not in
  #  2017, when ODT published values ending in $5.
  arrange(id, year) |>
  group_by(id) |>
  mutate(prev_published = lag(cropland)) |>
  ungroup() |>
  mutate(phase_in = year %in% 2017:2019,
         half     = 0.5 * pmax(prev_published - calc, 0),
         calc = case_when(year == 2017 ~ calc + half,
                          phase_in     ~ calc + round_half_up(half, -1),
                          TRUE         ~ calc),
         diff = calc - cropland)

write_csv(select(calc, id, year, prod_index, org_soil, cropland, calc,
                 calc_raw, diff, net_return, corn_yield, soy_yield,
                 wheat_yield),
          "tests/validate-odt-soils.csv")

summary <- calc |>
  # Three soils added in 2021 have no 1984 yields
  filter(!is.na(diff)) |>
  group_by(year) |>
  summarise(soils      = n(),
            exact      = mean(diff == 0),
            within_10  = mean(abs(diff) <= 10),
            within_1pc = mean(abs(diff) <= 0.01 * cropland),
            median_diff = median(diff),
            mean_abs_diff = mean(abs(diff)),
            .groups = "drop")

print(summary, n = Inf)
write_csv(summary, "tests/validate-odt-summary.csv")

# ---- organic-soils ------------------------------------------------------

# Most of the soils that miss in nearly every year are flagged as organic.
#  For each soil, count the years (outside the phase-in) where each
#  rotation reproduces ODT's value, to show which classification ODT uses.
organic_check <- calc |>
  filter(!is.na(diff), !phase_in) |>
  mutate(v_rotation = if_else(prod_index <= 55, minimum,
                              pmax(round_half_up((corn_rotate_odt * net_corn +
                                                    soy_rotate_odt * net_soy +
                                                    wheat_rotate_odt * net_wheat) /
                                                   cap_rate_odt, -1), minimum)),
         v_organic  = if_else(prod_index <= 55, minimum,
                              pmax(round_half_up((0.5 * net_corn + 0.5 * net_soy) /
                                                   cap_rate_odt, -1), minimum))) |>
  group_by(id) |>
  summarise(flagged_organic = first(org_soil),
            years           = n(),
            rotation_match  = sum(v_rotation == cropland),
            organic_match   = sum(v_organic == cropland),
            .groups = "drop") |>
  mutate(odt_treats_as = case_when(organic_match > rotation_match ~ "organic",
                                   rotation_match > organic_match ~ "rotation",
                                   TRUE ~ "either")) |>
  filter((flagged_organic & odt_treats_as == "rotation") |
           (!flagged_organic & odt_treats_as == "organic")) |>
  arrange(odt_treats_as, id)

write_csv(organic_check, "tests/validate-odt-organic.csv")
cat("\nSoils whose organic flag in 3-proj/3-organic.csv disagrees with ODT:",
    nrow(organic_check), "(see tests/validate-odt-organic.csv)\n")

# ---- check --------------------------------------------------------------

# Fail if any year reproduces fewer than 95% of ODT's values exactly
threshold <- 0.95
failing <- filter(summary, exact < threshold)
if (nrow(failing) > 0) {
  stop("Formula reproduces fewer than ", threshold * 100, "% of ODT's values in ",
       paste(failing$year, collapse = ", "))
}
cat("All years 2010-", max(summary$year), " reproduce at least ",
    threshold * 100, "% of ODT's published values exactly.\n", sep = "")
