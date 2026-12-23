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
nonland_proj <- j5 %>% 
  arrange(year) %>% 
  select(-contains("odt"))

odt_nonland <- tibble(year = cauv_future_years(j5$year)) %>% 
  bind_rows(j5) %>% 
  arrange(year) %>% 
  select(year, contains("odt")) %>% 
  distinct()

# For a tax year, Ohio will use state-wide costs for the previous 6 to current
#  year of official Ohio State Extension values. For example, the 2019 tax year
#  will use cost data from 2013 to 2019.

# Olympic average for each component in costs over a seven-year average without
#  any lags since 2015 (it was a 1 year lag before). This is a very involved
#  calculation! But one thing we need to do is carry forward the last year's
#  budget values for our projections if no preliminary estimates exist yet.

# Carry the latest budget year's values forward through the last
#  projected tax year (R/cauv-years.R). Budgets after the last ODT year
#  are preliminary estimates and are used as they are.
last_budget <- max(nonland_proj$year)
future      <- cauv_future_years(nonland_proj$year)
if (length(future) > 0) {
  nonland_proj <- nonland_proj %>% 
    filter(year == last_budget) %>% 
    select(-year) %>% 
    crossing(year = future) %>% 
    bind_rows(nonland_proj, .) %>% 
    arrange(year)
}

non_exp <- nonland_proj %>%
  select(year, item, crop, level, val) %>%
  spread(item, val) %>%
  # ODT applies the corn budget's interest rate to all three crops
  #  (Exhibit D, "Interest - Variable Costs")
  group_by(year, level) %>%
  mutate(interest = interest[crop == "corn"][1]) %>%
  # Exhibit D also has one lime price for all three crops, and one P2O5 and
  #  one K2O price for corn and soybeans, all the corn budget's. Wheat has
  #  its own P2O5 and K2O prices from budget year 2014; before that it used
  #  corn's too (2011 wheat: $0.70 and $0.50, not OSU's $0.65 and $0.42).
  mutate(lime = ifelse(level == "cost", lime[crop == "corn"][1], lime),
         p2o5 = ifelse(level == "cost" & (crop == "soy" | year <= 2013),
                       p2o5[crop == "corn"][1], p2o5),
         k2o  = ifelse(level == "cost" & (crop == "soy" | year <= 2013),
                       k2o[crop == "corn"][1], k2o)) %>%
  ungroup() %>%
  # Exhibit D prints each budget year's fertilizer and lime prices to the
  #  cent, and ODT averages those printed prices (TY2026: 2025 corn N is
  #  $0.47 for OSU's $0.4695). It does the same with seed prices in recent
  #  tax years but not in 2011 (see odt_rules() below), so keep both.
  mutate(seed_printed = seed) %>%
  mutate_at(vars(n, p2o5, k2o, lime, seed_printed),
            ~ifelse(level == "cost", round_half_up(., 2), .)) %>%
  # Yields as ODT recorded them (Exhibit D): corn to OSU's decimals,
  #  soybeans and wheat in whole bushels through tax year 2021. (The 2017
  #  wheat yields ODT used are in "osu_budgets - odt adjustments.csv".)
  #  With these, the Olympic average rounded half up gives every base yield
  #  ODT used from 2011 to 2026 except 2026 corn (147, where ODT used 145).
  mutate(yield = if_else(crop != "corn" & year <= 2021,
                         round_half_up(yield), yield)) %>%
  group_by(crop, level) %>% 
  arrange(year) %>% 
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
                                         1, variable_miscellaneous)) %>% 
  ungroup()


# ---- calc-components -----------------------------------------------------

# Calculate the 7 year olympic average, except for fixed misc because there 
#  are not enough observations. Do not do for fixed misc as it started in 2015
non_land_inter <- non_exp %>% 
  group_by(crop, level) %>% 
  arrange(year) %>% 
  mutate_at(vars(-fixed_miscellaneous1, -year, -crop, -level),
            list(~ifelse(year > 2014,
                        rollapplyr(., width = 7, FUN =  mean,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(.), width = 7, FUN =  mean,
                                   trim = 1/7, na.rm = T, fill = NA)))) %>% 
  # Round the averages to the nearest cent, except the interest rate, which
  #  ODT keeps to hundredths of a percent (6.32% in 2026). From tax year
  #  2025, ODT's soybean and wheat budgets use the unrounded averages of
  #  the prices (wheat seed: 1,400 x $0.034, where the average of the
  #  yearly $0.03 and $0.04 is $0.034); its corn budget still rounds them
  #  (2026 corn N: 159.9 lb x $0.53, not $0.528).
  mutate_at(vars(-group_cols(), -interest),
            ~ifelse(level == "cost" & crop != "corn" & year >= 2025,
                    ., round(., digits = 2))) %>%
  mutate(interest = round(interest, digits = 4)) %>%
  # And round the months/yields to the nearest full value
  mutate(yield = round_half_up(yield), months = round(months))

# # And repeat for high and low projections

non_high_costs <- non_exp %>%
  group_by(crop, level) %>%
  arrange(year) %>%
  mutate_at(vars(-fixed_miscellaneous1, -yield, -year, -crop, -level),
            list(~ifelse(year > 2014,
                        rollapplyr(., width = 7, FUN =  mean_high,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(.), width = 7, FUN =  mean_high,
                                   trim = 1/7, na.rm = T, fill = NA)))) %>% 
  # Yield affects the additive portion, need this to be the inverse
  mutate(yield = ifelse(year > 2014,
                        rollapplyr(yield, width = 7, FUN =  mean_low,
                                   trim = 1/7, na.rm = T, fill = NA),
                        rollapplyr(lag(yield), width = 7, FUN =  mean_low,
                                   trim = 1/7, na.rm = T, fill = NA)))

non_low_costs <- non_exp %>%
  group_by(crop, level) %>%
  arrange(year) %>%
  mutate_at(vars(-fixed_miscellaneous1, -yield, -year, -crop, -level),
            list(~ifelse(year > 2014,
                         rollapplyr(., width = 7, FUN =  mean_low,
                                    trim = 1/7, na.rm = T, fill = NA),
                         rollapplyr(lag(.), width = 7, FUN =  mean_low,
                                    trim = 1/7, na.rm = T, fill = NA)))) %>% 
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
  x %>% 
    mutate(crop_insurance = if_else(year < 2012, 0, crop_insurance),
           seed = if_else(year >= 2012, seed_printed, seed)) %>% 
    select(-seed_printed)
}
non_land_inter <- odt_rules(non_land_inter)
non_high_costs <- odt_rules(non_high_costs)
non_low_costs  <- odt_rules(non_low_costs)

# ---- calc-costs ---------------------------------------------------------

# Function for computing the costs based on level
base_value <- function(var, lev) var[lev == "l1_low"]*var[lev == "cost"]
add_value  <- function(var, lev) {
  (var[lev == "l2_med"] - var[lev == "l1_low"])*var[lev == "cost"]
}

non_land <- non_land_inter %>% 
  ungroup() %>% 
  group_by(year, crop) %>% 
  summarise(yield_adj = yield[level == "l2_med"] - yield[level == "l1_low"],
            base_yield = yield[level == "l1_low"],
            # Variable Costs except interest
            base1 = base_value(seed, level) + base_value(n, level) +
              base_value(p2o5, level) + base_value(k2o, level) +
              base_value(lime, level) + chemicals[level == "cost"] +
              fuel_oil_grease[level == "l1_low"] +
              repairs[level == "l1_low"] +
              crop_insurance[level == "l2_med"] +
              variable_miscellaneous[level == "l1_low"] +
              drying[level == "cost"]*yield[level == "l1_low"] +
              trucking[level == "cost"]*yield[level == "l1_low"],
            # Interest on variable costs except drying, hauling, crop insurance
            #  looks like they only round to the third decimal place
            interest_rate = round(interest[level == "cost"] *
                                    months[level == "cost"]/12, digits = 3),
            interest_cost = interest_rate * 
              (base1 - crop_insurance[level == "l2_med"] -
                 drying[level == "cost"]*yield[level == "l1_low"] -
                 trucking[level == "cost"]*yield[level == "l1_low"]),
            # Add in fixed costs
            base = base1 + interest_cost +
              labor[level == "cost"] + machine[level == "cost"] +
              ifelse(is.na(fixed_miscellaneous1[level == "l1_low"]), 0,
                     fixed_miscellaneous1[level == "l1_low"]),
            add1 = add_value(seed, level)/yield_adj +
              add_value(n, level)/yield_adj +
              add_value(p2o5, level)/yield_adj +
              add_value(k2o, level)/yield_adj +
              add_value(lime, level)/yield_adj +
              add_value(variable_miscellaneous, level)/yield_adj +
              drying[level == "cost"] + trucking[level == "cost"],
            add = (1 + interest_rate*(add1 - drying[level == "cost"] -
                                        trucking[level == "cost"]))*add1) %>% 
  arrange(desc(year)) %>%
  select(year, crop, cost_cauv = base, cost_add_cauv = add,
         base_cauv = base_yield) %>% 
  gather(var, val, -year, -crop) %>% 
  unite(temp, crop, var) %>% 
  spread(temp, val)

# Now the projections...
non_high <- non_high_costs %>% 
  ungroup() %>% 
  group_by(year, crop) %>% 
  summarise(yield_adj = yield[level == "l2_med"] - yield[level == "l1_low"],
            base_yield = yield[level == "l1_low"],
            # Variable Costs except interest
            base1 = base_value(seed, level) + base_value(n, level) +
              base_value(p2o5, level) + base_value(k2o, level) +
              base_value(lime, level) + chemicals[level == "cost"] +
              fuel_oil_grease[level == "l1_low"] +
              repairs[level == "l1_low"] +
              crop_insurance[level == "l2_med"] +
              variable_miscellaneous[level == "l1_low"] +
              drying[level == "cost"]*yield[level == "l1_low"] +
              trucking[level == "cost"]*yield[level == "l1_low"],
            # Interest on variable costs except drying, hauling, crop insurance
            interest_rate = round(interest[level == "cost"] *
                                    months[level == "cost"]/12, digits = 3),
            interest_cost = interest_rate *
              (base1 - crop_insurance[level == "l2_med"] -
                 drying[level == "cost"]*yield[level == "l1_low"] -
                 trucking[level == "cost"]*yield[level == "l1_low"]),
            # Add in fixed costs
            base = base1 + interest_cost +
              labor[level == "cost"] + machine[level == "cost"] +
              ifelse(is.na(fixed_miscellaneous1[level == "l1_low"]), 0,
                     fixed_miscellaneous1[level == "l1_low"]),
            add1 = add_value(seed, level)/yield_adj +
              add_value(n, level)/yield_adj +
              add_value(p2o5, level)/yield_adj +
              add_value(k2o, level)/yield_adj +
              add_value(lime, level)/yield_adj +
              add_value(variable_miscellaneous, level)/yield_adj +
              drying[level == "cost"] + trucking[level == "cost"],
            add = (1 + interest_rate*(add1 - drying[level == "cost"] -
                                        trucking[level == "cost"]))*add1) %>% 
  arrange(desc(year)) %>%
  select(year, crop, cost_cauv_h = base, cost_add_cauv_h = add,
         base_cauv_h = base_yield) %>% 
  gather(var, val, -year, -crop) %>% 
  unite(temp, crop, var) %>% 
  spread(temp, val)

non_low <- non_low_costs %>% 
  ungroup() %>% 
  group_by(year, crop) %>% 
  summarise(yield_adj = yield[level == "l2_med"] - yield[level == "l1_low"],
            base_yield = yield[level == "l1_low"],
            # Variable Costs except interest
            base1 = base_value(seed, level) + base_value(n, level) +
              base_value(p2o5, level) + base_value(k2o, level) +
              base_value(lime, level) + chemicals[level == "cost"] +
              fuel_oil_grease[level == "l1_low"] +
              repairs[level == "l1_low"] +
              crop_insurance[level == "l2_med"] +
              variable_miscellaneous[level == "l1_low"] +
              drying[level == "cost"]*yield[level == "l1_low"] +
              trucking[level == "cost"]*yield[level == "l1_low"],
            # Interest on variable costs except drying, hauling, crop insurance
            interest_rate = round(interest[level == "cost"] *
                                    months[level == "cost"]/12, digits = 3),
            interest_cost = interest_rate *
              (base1 - crop_insurance[level == "l2_med"] -
                 drying[level == "cost"]*yield[level == "l1_low"] -
                 trucking[level == "cost"]*yield[level == "l1_low"]),
            # Add in fixed costs
            base = base1 + interest_cost +
              labor[level == "cost"] + machine[level == "cost"] +
              ifelse(is.na(fixed_miscellaneous1[level == "l1_low"]), 0,
                     fixed_miscellaneous1[level == "l1_low"]),
            add1 = add_value(seed, level)/yield_adj +
              add_value(n, level)/yield_adj +
              add_value(p2o5, level)/yield_adj +
              add_value(k2o, level)/yield_adj +
              add_value(lime, level)/yield_adj +
              add_value(variable_miscellaneous, level)/yield_adj +
              drying[level == "cost"] + trucking[level == "cost"],
            add = (1 + interest_rate*(add1 - drying[level == "cost"] -
                                        trucking[level == "cost"]))*add1) %>% 
  arrange(desc(year)) %>%
  select(year, crop, cost_cauv_l = base, cost_add_cauv_l = add,
         base_cauv_l = base_yield) %>% 
  gather(var, val, -year, -crop) %>% 
  unite(temp, crop, var) %>% 
  spread(temp, val)

### Bring them together
non_land_costs <- non_land %>% 
  left_join(non_low) %>% 
  left_join(non_high) %>% 
  left_join(odt_nonland) %>% 
  mutate_at(vars(contains("base")), round_half_up) %>% 
  mutate_at(vars(-group_cols()), round, 2)

write.csv(non_land_costs, paste0(nonland, "/ohio_forecast_nonland.csv"),
          row.names = F)
write_rds(non_land_costs, paste0(nonland, "/ohio_forecast_nonland.rds"))


# ---- components ---------------------------------------------------------

non_land_inter %>% 
  ungroup() %>% 
  filter(year == last_budget) %>% 
  pivot_longer(-c(crop, year, level)) %>% 
  filter(!is.na(value)) %>% 
  knitr::kable()

# ---- corn-base ----------------------------------------------------------

non_land_costs %>% 
  filter(year > 2005) %>% 
  select("Year" = year, "ODT Base Cost" = corn_cost_odt,
         "Low Projection" = corn_cost_cauv_l,
         "Expected Projection" = corn_cost_cauv,
         "High Projection" = corn_cost_cauv_h) %>% 
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  is.na(.), "-")) %>% 
  knitr::kable()

# ---- corn-add -----------------------------------------------------------

non_land_costs %>% 
  filter(year > 2005) %>% 
  select("Year" = year, "ODT Add Cost" = corn_cost_add_odt,
         "Low Projection" = corn_cost_add_cauv_l,
         "Expected Projection" = corn_cost_add_cauv,
         "High Projection" = corn_cost_add_cauv_h) %>% 
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  is.na(.), "-")) %>% 
  knitr::kable()

# ---- soy-base ----------------------------------------------------------

non_land_costs %>% 
  filter(year > 2005) %>% 
  select("Year" = year, "ODT Base Cost" = soy_cost_odt,
         "Low Projection" = soy_cost_cauv_l,
         "Expected Projection" = soy_cost_cauv,
         "High Projection" = soy_cost_cauv_h) %>% 
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  is.na(.), "-")) %>% 
  knitr::kable()

# ---- soy-add -----------------------------------------------------------

non_land_costs %>% 
  filter(year > 2005) %>% 
  select("Year" = year, "ODT Add Cost" = soy_cost_add_odt,
         "Low Projection" = soy_cost_add_cauv_l,
         "Expected Projection" = soy_cost_add_cauv,
         "High Projection" = soy_cost_add_cauv_h) %>% 
  mutate_at(vars(-Year), ~replace(replace(scales::dollar(., accuracy = 0.01),
                                          is.na(.), "-"), is.na(.), "-")) %>% 
  knitr::kable()

# ---- wheat-base ----------------------------------------------------------

non_land_costs %>% 
  filter(year > 2005) %>% 
  select("Year" = year, "ODT Base Cost" = wheat_cost_odt,
         "Low Projection" = wheat_cost_cauv_l,
         "Expected Projection" = wheat_cost_cauv,
         "High Projection" = wheat_cost_cauv_h) %>% 
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  is.na(.), "-")) %>% 
  knitr::kable()

# ---- wheat-add -----------------------------------------------------------

non_land_costs %>% 
  filter(year > 2005) %>% 
  select("Year" = year, "ODT Add Cost" = wheat_cost_add_odt,
         "Low Projection" = wheat_cost_add_cauv_l,
         "Expected Projection" = wheat_cost_add_cauv,
         "High Projection" = wheat_cost_add_cauv_h) %>% 
  mutate_at(vars(-Year), ~replace(scales::dollar(., accuracy = 0.01),
                                  is.na(.), "-")) %>% 
  knitr::kable()

