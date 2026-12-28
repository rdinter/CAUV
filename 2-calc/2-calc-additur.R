# Projection of the tax additur adjustment in the capitalization rate
#
# The additur is 0.35 x the statewide average effective tax rate on farm
#  property, after the rollback, from the tax year before. That rate falls when
#  counties raise property values, because Ohio law cuts voted levies so that
#  they raise about the same money (R.C. 319.301). So:
#   1. Values: predict how much residential and agricultural value will grow in
#      each county at its next reappraisal or update, from home prices and CAUV
#      since the last one.
#   2. Rates: turn that growth into a change in the county's tax rate.
#   3. Average the rates over taxing districts, as ODT does.
# Both steps are fitted to past reappraisals and updates. caprate.qmd explains
#  the method.
#
# 2-calc-caprate.R uses the projected additur, and R/cauv-simulate.R uses the
#  test on past years to see how far off it could be.

# ---- start --------------------------------------------------------------

library("tidyverse")

cap <- "2-calc/cap"

# From 0-data/0-odt-additur.R
counties <- read_csv("0-data/odt/additur_counties.csv", show_col_types = FALSE)
state    <- read_csv("0-data/odt/additur_mills.csv", show_col_types = FALSE)

# The years each county gets new values, and the years since the last time
schedule <- read_csv("0-data/odt/tax_reappraisals.csv",
                     show_col_types = FALSE) |>
  transmute(county = tolower(county), year) |>
  arrange(county, year) |>
  mutate(gap = coalesce(year - lag(year), 3), .by = county)

# ---- home prices --------------------------------------------------------

prices_county <- read_csv("0-data/home_prices/ohio_home_prices_county.csv",
                          show_col_types = FALSE)
prices_state  <- read_csv("0-data/home_prices/ohio_home_prices.csv",
                          show_col_types = FALSE)

# Growth of the state index over the year before, for the quarters both have
state_growth <- function(y) {
  now    <- filter(prices_state, year == y)
  before <- filter(prices_state, year == y - 1, quarter %in% now$quarter)
  mean(now$index) / mean(before$index)
}

# Each county's index as known at the end of "known", extended to later years.
#  County indexes come out the March after, so the state's growth fills in the
#  year "known". Later years repeat that growth. Early in a year the newest
#  indexes may not be out yet, so this starts from the last ones that are.
index_known <- function(known, last) {
  last_county <- min(known - 1, max(prices_county$year))
  last_state  <- min(known, max(prices_state$year))
  growth <- tibble(year = (last_county + 1):last) |>
    mutate(growth = map_dbl(pmin(year, last_state), state_growth),
           growth = cumprod(growth))
  prices_county |>
    filter(year <= last_county) |>
    bind_rows(expand_grid(county = unique(prices_county$county),
                          year = growth$year)) |>
    left_join(growth, by = "year") |>
    arrange(county, year) |>
    group_by(county) |>
    fill(index) |>
    ungroup() |>
    mutate(index = index * coalesce(growth, 1)) |>
    select(county, year, index)
}

# ---- cauv ---------------------------------------------------------------

# Average cropland value across soils. Years ODT hasn't published repeat the
#  latest one.
cauv <- read_csv("0-data/soils/cauv_soils.csv", show_col_types = FALSE) |>
  summarise(cauv = mean(cropland, na.rm = TRUE), .by = year)

cauv_known <- function(known, last) {
  tibble(year = min(cauv$year):last) |>
    left_join(filter(cauv, year <= known), by = "year") |>
    arrange(year) |>
    fill(cauv)
}

# ---- drivers ------------------------------------------------------------

# For counties due in "years": growth of home prices and CAUV since the last
#  time. New values are for January 1, so home prices end the year before.
drivers <- function(years, known) {
  index <- index_known(known, max(years))
  soil  <- cauv_known(known, max(years))
  schedule |>
    filter(year %in% years) |>
    mutate(last_time = year - gap) |>
    left_join(transmute(index, county, year = year + 1, home = index),
              by = c("county", "year")) |>
    left_join(transmute(index, county, last_time = year + 1, home_0 = index),
              by = c("county", "last_time")) |>
    left_join(soil, by = "year") |>
    left_join(transmute(soil, last_time = year, cauv_0 = cauv),
              by = "last_time") |>
    transmute(county, year, home_growth = home / home_0 - 1,
              cauv_growth = cauv / cauv_0 - 1)
}

# ---- history ------------------------------------------------------------

# Growth of residential and agricultural value, and change in the tax rate
changes <- counties |>
  left_join(transmute(counties, county, year = year + 1,
                      value_0 = class_1_value,
                      farm_share = ag_value / class_1_value),
            by = c("county", "year")) |>
  filter(!is.na(mills_before), !is.na(value_0)) |>
  mutate(value_growth = class_1_value / value_0 - 1,
         rate_change = mills_same / mills_before - 1,
         weight = districts * mills_before) |>
  left_join(mutate(select(schedule, county, year), due = TRUE),
            by = c("county", "year")) |>
  mutate(due = coalesce(due, FALSE))

# Home prices matter by the share of value that is residential, and CAUV by the
#  share that is agricultural
add_drivers <- function(x, known) {
  x |>
    left_join(drivers(unique(x$year), known), by = c("county", "year")) |>
    mutate(home_part = (1 - farm_share) * home_growth,
           cauv_part = farm_share * cauv_growth)
}

# ---- fit ----------------------------------------------------------------

# Uses only what was published by the end of the year "known". The latest tax
#  rates are for the year before that.
fit <- function(known) {
  past <- filter(changes, year < known)
  due  <- add_drivers(filter(past, due), known)
  list(
    value = lm(value_growth ~ home_part + cauv_part, due),
    # If values grow by g, a levy that must raise the same money falls by
    #  g / (1 + g)
    rate  = lm(rate_change ~ I(value_growth / (1 + value_growth)), due,
               weights = weight),
    other = with(filter(past, !due), weighted.mean(rate_change, weight)))
}

# ---- project ------------------------------------------------------------

# The statewide rate for the years from "known" on
project <- function(known, years_ahead = 3) {
  models <- fit(known)
  now <- counties |>
    filter(year == known - 1) |>
    transmute(county, districts, mills, farm_share = ag_value / class_1_value)
  results <- c()
  for (y in known + seq_len(years_ahead) - 1) {
    due <- schedule |>
      filter(year == y) |>
      select(county, year) |>
      inner_join(now, by = "county") |>
      add_drivers(known)
    due$value_growth <- predict(models$value, due)
    due$change       <- predict(models$rate, due)
    now <- now |>
      left_join(select(due, county, change), by = "county") |>
      mutate(mills = mills * (1 + coalesce(change, models$other))) |>
      select(-change)
    results <- c(results, weighted.mean(now$mills, now$districts))
  }
  results
}

last_rates <- max(counties$year)
rollback   <- last(state$rollback, order_by = state$year)

additur <- tibble(tax_year = last_rates + 2:4,
                  mills_year = tax_year - 1,
                  mills = project(last_rates + 1),
                  # The rollback stays at its latest level. Farm property keeps
                  #  it by law (R.C. 319.302).
                  rollback = rollback,
                  additur = 0.35 * mills * (1 - rollback) / 1000)

write_csv(mutate(additur, across(c(mills, rollback, additur),
                                 \(x) round(x, 6))),
          paste0(cap, "/additur_projected.csv"))

# ---- test ---------------------------------------------------------------

# Project from the end of each past year, and compare with repeating the latest
#  rate
actual <- deframe(select(state, year, mills))
test <- map(2015:last_rates, \(known) {
  years <- known:min(known + 2, last_rates)
  latest <- actual[[as.character(known - 1)]]
  guess  <- project(known)[seq_along(years)]
  tibble(known, year = years, ahead = years - known + 1,
         actual = actual[as.character(years)], repeated = latest,
         projected = guess)
}) |>
  bind_rows()

write_csv(mutate(test, across(c(actual, repeated, projected),
                              \(x) round(x, 3))),
          paste0(cap, "/additur_test.csv"))

# ---- print --------------------------------------------------------------

models <- fit(last_rates + 1)

# The fitted numbers, for caprate.qmd
write_csv(map(c(value = "value", rate = "rate"), \(step) {
  tibble(term = names(coef(models[[step]])),
         estimate = round(coef(models[[step]]), 5),
         r_squared = round(summary(models[[step]])$r.squared, 4))
}) |>
  bind_rows(.id = "step"), paste0(cap, "/additur_fit.csv"))

cat("Value growth:\n")
print(round(coef(summary(models$value)), 3))
cat("R squared:", round(summary(models$value)$r.squared, 2), "\n\nRate change:\n")
print(round(coef(summary(models$rate)), 3))
cat("R squared:", round(summary(models$rate)$r.squared, 2), "\n")
cat("Change when not due:", round(models$other, 4), "\n\nAverage miss, mills:\n")
test |>
  mutate(period = if_else(known <= 2020, "2015-2020", "2021 on")) |>
  bind_rows(mutate(test, period = "all")) |>
  summarise(tests = n(), repeated = mean(abs(repeated - actual)),
            projected = mean(abs(projected - actual)),
            .by = c(period, ahead)) |>
  as.data.frame() |>
  print(digits = 3)
cat("\nProjected:\n")
print(as.data.frame(additur), digits = 5)
