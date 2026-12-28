# Providing a calculation/projection of the Nonland Costs in Ohio

# ---- start --------------------------------------------------------------

library("tidyverse")
source("R/cauv-years.R")
source("R/cauv-formula.R") # round_half_up()
library("zoo")

# Create a directory for the data
local_dir <- "2-calc"
nonland   <- paste0(local_dir, "/nonland")
if (!file.exists(local_dir)) dir.create(local_dir, recursive = T)
if (!file.exists(nonland)) dir.create(nonland, recursive = T)

# Take the vector of costs that are averaged and replaced the most recent with
#  a 0 for high and Inf for low -- these reference the CAUV projection
mean_high <- function(x, ...) {
  n    <- length(x)
  x[n] <- 0
  mean(x, ...)
}
mean_low <- function(x, ...) {
  n    <- length(x)
  x[n] <- Inf
  mean(x, ...)
}


# ---- data ---------------------------------------------------------------


j5 <- read_rds("1-tidy/nonland/ohio_nonland.rds")

# Add on an additional year for Nonland Costs:
nonland_proj <- j5 |>
  arrange(year) |>
  select(-contains("odt"))

odt_nonland <- tibble(year = cauv_future_years(j5$year)) |>
  bind_rows(j5) |>
  arrange(year) |>
  select(year, contains("odt")) |>
  distinct()

# For a tax year, Ohio will use state-wide costs for the previous 6 to current
#  year of official Ohio State Extension values. For example, the 2019 tax year
#  will use cost data from 2013 to 2019.

# Olympic average for each component in costs over a seven-year average without
#  any lags since 2015 (it was a 1 year lag before). This is a very involved
#  calculation! But one thing we need to do is carry forward the last year's
#  budget values for our projections if no preliminary estimates exist yet.

# For budget years OSU has no final budget for yet, use its newest estimate
#  (0-osu-budgets.R). ODT will use the final budget, which OSU usually posts
#  in May, so until then the estimate stands in for it in the projections.
osu_estimates <- read_csv("0-data/osu_budget/osu_budgets - estimates.csv",
                          show_col_types = F) |>
  filter(year > max(nonland_proj$year)) |>
  # The newest version for each crop: OSU doesn't always update all three
  group_by(year, crop) |>
  filter(released == max(released)) |>
  ungroup() |>
  select(all_of(names(nonland_proj)))

nonland_proj <- bind_rows(nonland_proj, osu_estimates)

# Carry the latest budget's values forward through the last projected tax
#  year (R/cauv-years.R). Do this one crop at a time: OSU may have posted
#  next year's estimate for some crops and not yet for others.
last_budget <- max(nonland_proj$year)
carry_forward <- function(x) {
  latest <- x |>
    filter(year == max(year)) |>
    select(-year)
  bind_rows(x, crossing(latest, year = cauv_future_years(x$year)))
}
nonland_proj <- nonland_proj |>
  split(~crop) |>
  map(carry_forward) |>
  bind_rows() |>
  arrange(year)

# The seed and fertilizer one more bushel needs, for each budget year and
#  crop: the difference between the middle- and low-yield amounts, divided by
#  the difference between the two yields. ODT averages these yearly amounts
#  per bushel. That isn't the same as averaging the amounts first and then
#  taking the difference: TY2024 corn N is 0.80 lb a bushel (Exhibit D-1),
#  which is the average of the yearly 1.36, ..., 0.36, 0.40.
per_bushel <- function(x) {
  x |>
    group_by(year, crop) |>
    mutate(yield_gap = yield[level == "l2_med"] - yield[level == "l1_low"],
           across(c(seed, seed_printed, n, p2o5, k2o, lime),
                  ~(.x[level == "l2_med"] - .x[level == "l1_low"])/yield_gap)) |>
    ungroup() |>
    filter(level == "l1_low") |>
    # Only the columns above are amounts per bushel, so blank the others
    mutate(across(-c(year, crop, level, seed, seed_printed, n, p2o5, k2o, lime),
                  ~NA_real_),
           level = "per_bushel") |>
    select(-yield_gap)
}

yearly_items <- function(budgets) {
  x <- budgets |>
  select(year, item, crop, level, val) |>
  spread(item, val) |>
  # ODT applies the corn budget's interest rate to all three crops
  #  (Exhibit D, "Interest - Variable Costs")
  group_by(year, level) |>
  mutate(interest = interest[crop == "corn"][1]) |>
  # Exhibit D also has one lime price for all three crops, and one P2O5 and
  #  one K2O price for corn and soybeans, all the corn budget's. Wheat has
  #  its own P2O5 and K2O prices from budget year 2014; before that it used
  #  corn's too (2011 wheat: $0.70 and $0.50, not OSU's $0.65 and $0.42).
  mutate(lime = ifelse(level == "cost", lime[crop == "corn"][1], lime),
         p2o5 = ifelse(level == "cost" & (crop == "soy" | year <= 2013),
                       p2o5[crop == "corn"][1], p2o5),
         k2o  = ifelse(level == "cost" & (crop == "soy" | year <= 2013),
                       k2o[crop == "corn"][1], k2o)) |>
  ungroup() |>
  # Exhibit D prints each budget year's fertilizer and lime prices to the
  #  cent, and ODT averages those printed prices (TY2026: 2025 corn N is
  #  $0.47 for OSU's $0.4695). It does the same with seed prices in recent
  #  tax years but not in 2011 (see odt_rules() below), so keep both.
  mutate(seed_printed = seed) |>
  mutate_at(vars(n, p2o5, k2o, lime, seed_printed),
            ~ifelse(level == "cost", round_half_up(., 2), .)) |>
  # Yields as ODT recorded them (Exhibit D): corn to OSU's decimals,
  #  soybeans and wheat in whole bushels through tax year 2021. (The 2017
  #  wheat yields ODT used are in "osu_budgets - odt adjustments.csv".)
  #  With these, the Olympic average rounded half up gives every base yield
  #  ODT used from 2011 to 2026 except 2026 corn (147, where ODT kept 2025's 145).
  mutate(yield = if_else(crop != "corn" & year <= 2021,
                         round_half_up(yield), yield))

  bind_rows(x, per_bushel(x)) |>
  group_by(crop, level) |>
  arrange(year) |>
  # Fixed miscellaneous starts in the 2015 budgets. Until there are seven
  #  years of it, use the mean of the years available; from tax year 2021,
  #  the 7-year Olympic average like every other item (ODT Exhibit D).
  #  Wheat has no 2015 value, so its 2021 average stays the 6-year mean.
  mutate(fixed_miscellaneous1 = coalesce(
           ifelse(year >= 2021,
                  rollapplyr(fixed_miscellaneous, width = 7, FUN = mean,
                             trim = 1/7, fill = NA),
                  NA),
           rollapplyr(fixed_miscellaneous, 6, mean, na.rm = T, fill = NA)),
         variable_miscellaneous = ifelse(level == "cost",
                                         1, variable_miscellaneous)) |>
  ungroup()
}
non_exp <- yearly_items(nonland_proj)


# ---- calc-components -----------------------------------------------------

# Calculate the 7 year olympic average, except for fixed misc because there
#  are not enough observations. Do not do for fixed misc as it started in 2015
non_land_inter <- non_exp |>
  group_by(crop, level) |>
  arrange(year) |>
  mutate_at(vars(-fixed_miscellaneous1, -year, -crop, -level),
            list(~ifelse(year > 2014,
                        rollapplyr(., width = 7, FUN =  mean,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(.), width = 7, FUN =  mean,
                                   trim = 1/7, na.rm = T, fill = NA)))) |>
  # Round the averages to the nearest cent, except the interest rate, which
  #  ODT keeps to hundredths of a percent (6.32% in 2026). From tax year
  #  2025, ODT's soybean and wheat budgets use the unrounded averages of
  #  the prices (wheat seed: 1,400 x $0.034, where the average of the
  #  yearly $0.03 and $0.04 is $0.034); its corn budget still rounds them
  #  (2026 corn N: 159.9 lb x $0.53, not $0.528).
  mutate_at(vars(-group_cols(), -interest),
            ~ifelse(level == "cost" & crop != "corn" & year >= 2025,
                    ., round(., digits = 2))) |>
  mutate(interest = round(interest, digits = 4)) |>
  # And round the months/yields to the nearest full value
  mutate(yield = round_half_up(yield), months = round(months))

# # And repeat for high and low projections

non_high_costs <- non_exp |>
  group_by(crop, level) |>
  arrange(year) |>
  mutate_at(vars(-fixed_miscellaneous1, -yield, -year, -crop, -level),
            list(~ifelse(year > 2014,
                        rollapplyr(., width = 7, FUN =  mean_high,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(.), width = 7, FUN =  mean_high,
                                   trim = 1/7, na.rm = T, fill = NA)))) |>
  # Yield affects the additive portion, need this to be the inverse
  mutate(yield = ifelse(year > 2014,
                        rollapplyr(yield, width = 7, FUN =  mean_low,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(yield), width = 7, FUN =  mean_low,
                                   trim = 1/7, na.rm = T, fill = NA)))

non_low_costs <- non_exp |>
  group_by(crop, level) |>
  arrange(year) |>
  mutate_at(vars(-fixed_miscellaneous1, -yield, -year, -crop, -level),
            list(~ifelse(year > 2014,
                         rollapplyr(., width = 7, FUN =  mean_low,
                                    trim = 1/7, na.rm = T, fill = NA),
                         rollapplyr(lag(.), width = 7, FUN =  mean_low,
                                    trim = 1/7, na.rm = T, fill = NA)))) |>
  # Yield affects the additive portion, need this to be the inverse
  mutate(yield = ifelse(year > 2014,
                        rollapplyr(yield, width = 7, FUN =  mean_high,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(yield), width = 7, FUN =  mean_high,
                                   trim = 1/7, na.rm = T, fill = NA)))


# Two rules that depend on the tax year:
#  - Crop insurance entered ODT's non-land costs in tax year 2012 ("For
#    2012, crop insurance costs are included", TY2012 explainer), so leave
#    it out of earlier years.
#  - Seed: in tax year 2011 ODT averaged OSU's unrounded seed prices (wheat:
#    $0.02 from yearly prices printed as $0.01 and $0.02); later it averages
#    the printed prices (wheat 2025: 1,400 x $0.032).
odt_rules <- function(x) {
  x |>
    mutate(crop_insurance = if_else(year < 2012, 0, crop_insurance),
           seed = if_else(year >= 2012, seed_printed, seed)) |>
    select(-seed_printed)
}
non_land_inter <- odt_rules(non_land_inter)
non_high_costs <- odt_rules(non_high_costs)
non_low_costs  <- odt_rules(non_low_costs)

# ODT rounds the averaged fertilizer amounts: corn's to tenths of a pound
#  (TY2013 K2O: 35.5 lb, where the Olympic average is 35.54), and through
#  tax year 2019 wheat's to whole pounds (TY2014 N: 44 lb for 43.5; TY2019
#  K2O: 41 lb x $0.32 = $13.12). From 2020 wheat keeps the decimals (54.8 lb
#  of N). Soybean amounts are not rounded (TY2013 P2O5: 28.64 lb).
round_amounts <- function(x) {
  x |>
    mutate_at(vars(n, p2o5, k2o),
              ~case_when(level %in% c("cost", "per_bushel") ~ .,
                         crop == "corn" ~ round_half_up(., 1),
                         crop == "wheat" & year <= 2019 ~ round_half_up(.),
                         crop == "soy" & year %in% 2016:2019 ~ round_half_up(.),
                         T ~ .))
}
non_land_inter <- round_amounts(non_land_inter)
non_high_costs <- round_amounts(non_high_costs)
non_low_costs  <- round_amounts(non_low_costs)

# A few averaged values in ODT's budget sheets don't follow from the budgets,
#  most often a cell ODT didn't update (it kept TY2012's corn seeding rate of
#  27.6 thousand through TY2018). 0-data/odt/odt_nonland_overrides.csv lists
#  each one with the value calculated here (calc) and its source.
odt_overrides <- read_csv("0-data/odt/odt_nonland_overrides.csv",
                          show_col_types = F) |>
  select(year = tax_year, crop, item, level, odt = val)
use_overrides <- function(x) {
  x |>
    pivot_longer(-c(year, crop, level), names_to = "item") |>
    left_join(odt_overrides, by = c("year", "crop", "item", "level")) |>
    mutate(value = coalesce(odt, value)) |>
    select(-odt) |>
    pivot_wider(names_from = item, values_from = value)
}
non_land_inter <- use_overrides(non_land_inter)
non_high_costs <- use_overrides(non_high_costs)
non_low_costs  <- use_overrides(non_low_costs)

# ---- calc-costs ---------------------------------------------------------

# Base cost per acre and add-on cost per bushel, following ODT's budget
#  sheets (Exhibits D-1 to D-3). How ODT figured interest and crop insurance
#  changed over the years:
#  - Interest: through tax year 2017, the averaged rate times months/12,
#    not rounded, on the whole variable-cost subtotal (TY2013 corn: 7.5%/12
#    x 7 = 0.04375 x $269.29 = $11.78). From 2018, the rate rounded to
#    tenths of a percent, on variable costs except drying, hauling and crop
#    insurance ("Interest rate of 2.7% on all variable costs except drying,
#    hauling and crop insurance", TY2018).
#  - Crop insurance: the low (base) yield's premium through tax year 2015,
#    the middle yield's from 2016 ("CROP INSURANCE (Middle yield)").
calc_costs <- function(x) {
  base_value <- function(var, lev) var[lev == "l1_low"]*var[lev == "cost"]
  # Seed, fertilizer and lime: the averaged amount per bushel times the price
  add_value  <- function(var, lev) {
    var[lev == "per_bushel"]*var[lev == "cost"]
  }
  # Items budgeted in dollars: the middle yield's average less the low
  #  yield's, per bushel. Repairs first differ by yield in OSU's 2026 wheat
  #  budget ($0.03 a bushel in TY2026 Exhibit D-3).
  add_dollars <- function(var, lev) {
    var[lev == "l2_med"] - var[lev == "l1_low"]
  }
  x |>
    ungroup() |>
    group_by(year, crop) |>
    summarise(yield_adj = yield[level == "l2_med"] - yield[level == "l1_low"],
              base_yield = yield[level == "l1_low"],
              insurance = ifelse(year[1] <= 2015,
                                 crop_insurance[level == "l1_low"],
                                 crop_insurance[level == "l2_med"]),
              drying_base   = drying[level == "cost"]*base_yield,
              trucking_base = trucking[level == "cost"]*base_yield,
              # Variable Costs except interest
              base1 = base_value(seed, level) + base_value(n, level) +
                base_value(p2o5, level) + base_value(k2o, level) +
                base_value(lime, level) + chemicals[level == "cost"] +
                fuel_oil_grease[level == "l1_low"] +
                repairs[level == "l1_low"] + insurance +
                variable_miscellaneous[level == "l1_low"] +
                drying_base + trucking_base,
              add1 = add_value(seed, level) + add_value(n, level) +
                add_value(p2o5, level) + add_value(k2o, level) +
                add_value(lime, level) +
                add_dollars(variable_miscellaneous, level)/yield_adj +
                add_dollars(repairs, level)/yield_adj +
                drying[level == "cost"] + trucking[level == "cost"],
              # Interest on variable costs
              interest_rate = interest[level == "cost"]*months[level == "cost"]/12,
              interest_rate = ifelse(year[1] <= 2017, interest_rate,
                                     round(interest_rate, digits = 3)),
              interest_cost = ifelse(year[1] <= 2017,
                                     interest_rate*base1,
                                     interest_rate*(base1 - insurance -
                                                      drying_base -
                                                      trucking_base)),
              # Add in fixed costs
              base = base1 + interest_cost +
                labor[level == "cost"] + machine[level == "cost"] +
                ifelse(is.na(fixed_miscellaneous1[level == "l1_low"]), 0,
                       fixed_miscellaneous1[level == "l1_low"]),
              add = ifelse(year[1] <= 2017,
                           (1 + interest_rate)*add1,
                           # Interest on everything except drying and hauling
                           add1 + interest_rate*(add1 -
                                                   drying[level == "cost"] -
                                                   trucking[level == "cost"])),
              .groups = "drop") |>
    arrange(desc(year)) |>
    select(year, crop, cost_cauv = base, cost_add_cauv = add,
           base_cauv = base_yield)
}

# What each year's budget comes to on its own, before any averaging. ODT
#  averages item by item, so these aren't in its formula. 3-proj/3-range.R uses
#  them to see how much costs change from one year to the next, and from OSU's
#  estimate in the fall to its final budget in May.
one_year <- function(budgets) {
  calc_costs(odt_rules(yearly_items(budgets))) |>
    filter(is.finite(cost_cauv)) |>
    select(year, crop, cost = cost_cauv)
}

estimate_costs <- read_csv("0-data/osu_budget/osu_budgets - estimates.csv",
                           show_col_types = F) |>
  filter(year <= max(j5$year)) |>
  # The first estimate for each crop, put in place of that year's final budget
  #  (2019 to 2021 have only one version, with no date)
  mutate(released = coalesce(released, make_date(year))) |>
  group_by(year, crop) |>
  filter(released == min(released)) |>
  ungroup() |>
  split(~year) |>
  map(function(est) {
    finals <- anti_join(filter(nonland_proj, year <= max(j5$year)), est,
                        by = c("year", "crop"))
    one_year(bind_rows(finals, est[names(nonland_proj)])) |>
      semi_join(est, by = c("year", "crop"))
  }) |>
  bind_rows() |>
  rename(first_estimate = cost)

one_year(filter(nonland_proj, year <= last_budget)) |>
  left_join(estimate_costs, by = c("year", "crop")) |>
  mutate(final = year <= max(j5$year),
         across(c(cost, first_estimate), ~round(., 2))) |>
  arrange(crop, year) |>
  write_csv(paste0(nonland, "/ohio_budget_costs.csv"))

# Spread to one column per crop and measure, with a suffix for the scenario
spread_costs <- function(x, suffix = "") {
  x |>
    gather(var, val, -year, -crop) |>
    mutate(var = paste0(var, suffix)) |>
    unite(temp, crop, var) |>
    spread(temp, val)
}

non_land <- spread_costs(calc_costs(non_land_inter))

# Now the projections...
non_high <- spread_costs(calc_costs(non_high_costs), "_h")
non_low  <- spread_costs(calc_costs(non_low_costs), "_l")

### Bring them together
non_land_costs <- non_land |>
  left_join(non_low) |>
  left_join(non_high) |>
  left_join(odt_nonland) |>
  mutate_at(vars(contains("base")), round_half_up) |>
  mutate_at(vars(-group_cols()), round, 2)

# The low and high costs replace the newest budget in the average. Once OSU
#  has published its final budget for that year there is nothing left to
#  guess, so for the projected tax years use the expected cost instead. An
#  estimate doesn't count as final. (Past years keep the range they would have
#  had before their last budget came out.)
last_final <- tapply(j5$year, j5$crop, max)
for (crop in names(last_final)) {
  settled <- non_land_costs$year >= min(cauv_proj_years()) &
    non_land_costs$year <= last_final[[crop]]
  for (item in c("_cost_cauv", "_cost_add_cauv", "_base_cauv")) {
    expected <- non_land_costs[[paste0(crop, item)]]
    for (sfx in c("_l", "_h")) {
      col <- paste0(crop, item, sfx)
      non_land_costs[[col]] <- if_else(settled, expected,
                                       non_land_costs[[col]])
    }
  }
}

write.csv(non_land_costs, paste0(nonland, "/ohio_forecast_nonland.csv"),
          row.names = F)
write_rds(non_land_costs, paste0(nonland, "/ohio_forecast_nonland.rds"))


# ---- components ---------------------------------------------------------

non_land_inter |>
  ungroup() |>
  filter(year == last_budget) |>
  pivot_longer(-c(crop, year, level)) |>
  filter(!is.na(value)) |>
  knitr::kable()

# The tables below go on the website page nonland.md. Years without enough
#  budgets for an average (NA or Inf) are shown as "-".

# ---- corn-base ----------------------------------------------------------

non_land_costs |>
  filter(year > 2005) |>
  select("Year" = year, "ODT Base Cost" = corn_cost_odt,
         "Low Projection" = corn_cost_cauv_l,
         "Expected Projection" = corn_cost_cauv,
         "High Projection" = corn_cost_cauv_h) |>
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  !is.finite(.), "-")) |>
  knitr::kable()

# ---- corn-add -----------------------------------------------------------

non_land_costs |>
  filter(year > 2005) |>
  select("Year" = year, "ODT Add Cost" = corn_cost_add_odt,
         "Low Projection" = corn_cost_add_cauv_l,
         "Expected Projection" = corn_cost_add_cauv,
         "High Projection" = corn_cost_add_cauv_h) |>
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  !is.finite(.), "-")) |>
  knitr::kable()

# ---- soy-base ----------------------------------------------------------

non_land_costs |>
  filter(year > 2005) |>
  select("Year" = year, "ODT Base Cost" = soy_cost_odt,
         "Low Projection" = soy_cost_cauv_l,
         "Expected Projection" = soy_cost_cauv,
         "High Projection" = soy_cost_cauv_h) |>
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  !is.finite(.), "-")) |>
  knitr::kable()

# ---- soy-add -----------------------------------------------------------

non_land_costs |>
  filter(year > 2005) |>
  select("Year" = year, "ODT Add Cost" = soy_cost_add_odt,
         "Low Projection" = soy_cost_add_cauv_l,
         "Expected Projection" = soy_cost_add_cauv,
         "High Projection" = soy_cost_add_cauv_h) |>
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  !is.finite(.), "-")) |>
  knitr::kable()

# ---- wheat-base ----------------------------------------------------------

non_land_costs |>
  filter(year > 2005) |>
  select("Year" = year, "ODT Base Cost" = wheat_cost_odt,
         "Low Projection" = wheat_cost_cauv_l,
         "Expected Projection" = wheat_cost_cauv,
         "High Projection" = wheat_cost_cauv_h) |>
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  !is.finite(.), "-")) |>
  knitr::kable()

# ---- wheat-add -----------------------------------------------------------

non_land_costs |>
  filter(year > 2005) |>
  select("Year" = year, "ODT Add Cost" = wheat_cost_add_odt,
         "Low Projection" = wheat_cost_add_cauv_l,
         "Expected Projection" = wheat_cost_add_cauv,
         "High Projection" = wheat_cost_add_cauv_h) |>
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  !is.finite(.), "-")) |>
  knitr::kable()

