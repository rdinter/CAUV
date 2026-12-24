# The CAUV cropland formula for each soil, shared by the projections
#  (3-proj/), the organic-soil flags (3-proj/3-organic.R) and the check
#  against ODT's published values (tests/validate-odt.R).
#
# The rules follow ODT's "Explanation of YYYY calculations" PDFs; see
#  formula.md and the Validation section of AGENTS.md. Applied to ODT's
#  own inputs, this reproduces every published cropland value exactly in
#  every tax year 2010-2026.

library("dplyr")

# ODT rounds halves up (away from zero); R's round() rounds halves to
#  even. The small epsilon stops floating-point noise (e.g. 54.99999999
#  for an exact 55) from rounding a half down.
round_half_up <- function(x, digits = 0) {
  sign(x) * floor(abs(x) * 10^digits + 0.5 + 1e-9) / 10^digits
}

# ODT's spreadsheets truncate each crop's share of the rotational net
#  return to whole cents before adding them up (not stated in the
#  explainers; found by matching the published values)
trunc_cents <- function(x) {
  trunc(x * 100 + sign(x) * 1e-9) / 100
}

# ODT's 1984 statewide base yields (Exhibit A of each explainer)
cauv_base_1984 <- c(corn = 118, soy = 36.5, wheat = 44)

# Minimum cropland value per acre for a tax year
cauv_minimum <- function(year) {
  case_when(year <= 2010 ~ 200, year == 2011 ~ 300, TRUE ~ 350)
}

# Compute each soil's unadjusted CAUV cropland value.
#
# soils:  one row per soil (and year, if inputs vary by year) with
#         corn_base, soy_base, wheat_base (the soil's 1984 yields),
#         prod_index, org_soil (TRUE for organic soils) and the columns
#         of `inputs` or the column given by `by`.
# inputs: one row per year (or scenario) with the formula inputs, named
#         as in 0-data/odt/odt_values_used.csv after removing the
#         suffix: corn_yield, corn_price, corn_cost, corn_cost_add,
#         corn_base, corn_rotate (and the same for soy and wheat), and
#         cap_rate. corn_base here is the budget base yield; the soil's
#         1984 yield is renamed internally.
# by:     columns shared by soils and inputs (default "year"). The
#         result must have a year column, for the minimum value.
#
# Returns soils with the adjusted yields, net returns per crop, the
#  rotational net return, the rounded value (value_raw) and the value
#  after the minimum and the low-productivity rule (value).
cauv_input_names <- c(
  paste0(rep(c("corn", "soy", "wheat"), each = 6), "_",
         c("yield", "price", "cost", "cost_add", "base", "rotate")),
  "cap_rate"
)

cauv_values <- function(soils, inputs, by = "year") {
  # Prefix the formula inputs; other columns (a scenario label, say)
  #  pass through to the result
  inputs <- rename_with(inputs, ~ paste0("in_", .x),
                        any_of(setdiff(cauv_input_names, by)))
  soils |>
    inner_join(inputs, by = by, relationship = "many-to-many") |>
    mutate(
      # Each soil's 1984 yield, scaled by the statewide 10-year average.
      #  ODT rounds the factor (average / 1984 base) to six decimals, as
      #  printed in Exhibit A, before multiplying. This decides soils whose
      #  unrounded yield is exactly a half bushel (55 x 69.2 / 44 = 86.5,
      #  but 55 x 1.572727 = 86.499985)
      corn_yield  = round_half_up(corn_base * round_half_up(
        in_corn_yield / cauv_base_1984[["corn"]], 6)),
      soy_yield   = round_half_up(soy_base * round_half_up(
        in_soy_yield / cauv_base_1984[["soy"]], 6)),
      wheat_yield = round_half_up(wheat_base * round_half_up(
        in_wheat_yield / cauv_base_1984[["wheat"]], 6)),

      # Revenue less the base cost and the cost of yield above the base
      net_corn  = corn_yield * in_corn_price -
        (in_corn_cost + in_corn_cost_add * (corn_yield - in_corn_base)),
      net_soy   = soy_yield * in_soy_price -
        (in_soy_cost + in_soy_cost_add * (soy_yield - in_soy_base)),
      net_wheat = wheat_yield * in_wheat_price -
        (in_wheat_cost + in_wheat_cost_add * (wheat_yield - in_wheat_base)),

      # Each crop's share is truncated to cents. Organic soils use 50%
      #  corn and 50% soybeans
      net_rotation = trunc_cents(in_corn_rotate * net_corn) +
        trunc_cents(in_soy_rotate * net_soy) +
        trunc_cents(in_wheat_rotate * net_wheat),
      net_organic  = trunc_cents(0.5 * net_corn) + trunc_cents(0.5 * net_soy),
      net_return   = if_else(org_soil, net_organic, net_rotation),

      value_raw = round_half_up(net_return / in_cap_rate, -1),
      # Minimum value, and from 2011 soils with a productivity index of
      #  55 or less are assumed to be pasture and get the minimum (in
      #  2010 all 987 such soils were valued by the formula)
      minimum = cauv_minimum(year),
      value = if_else(prod_index <= 55 & year >= 2011, minimum,
                      pmax(value_raw, minimum))
    ) |>
    select(-starts_with("in_"))
}

# ODT's official inputs by tax year, renamed for cauv_values()
odt_inputs <- function(path = "0-data/odt/odt_values_used.csv") {
  readr::read_csv(path, show_col_types = FALSE) |>
    filter(!is.na(corn_yield_odt)) |>
    select(year = tax_year, ends_with("_odt"), -starts_with("hay")) |>
    rename_with(~ sub("_odt$", "", .x))
}

# The phase-in of the 2017 reform (H.B. 49) for 2017-2019: ODT published
#  the new formula value plus half of any decrease from the previous
#  year's published value. The half is rounded to $10 in 2018-2019 but
#  not in 2017, when ODT published values ending in $5.
cauv_phase_in <- function(value, previous, year) {
  half <- 0.5 * pmax(previous - value, 0)
  case_when(year == 2017 ~ value + half,
            year %in% 2018:2019 ~ value + round_half_up(half, -1),
            TRUE ~ value)
}
