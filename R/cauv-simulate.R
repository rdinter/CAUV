# Simulate the inputs of the CAUV formula, to see how far a projection could be
#  off. Shared by 3-proj/3-projection.R and tests/test-range.R.
#
# The idea: take the years nobody knows yet, and let them change the way past
#  years did. For each unknown year, pick a year from the past at random and
#  copy how much prices, costs, acres and interest rates changed in it.
#  Everything comes from the same past year, because these move together: in
#  2022, for example, prices and costs both jumped. Three inputs have a better
#  starting point, and are off by as much as it was in past years instead:
#  USDA's forecast of a price, OSU's first estimate of a budget, and our
#  projection of the tax additur (2-calc/2-calc-additur.R). Do that many times, run each one through the formula, and
#  the spread of the results is the range.
#
# Two choices keep the middle of the range near the expected projection:
#  - The average past change is taken out first, so the simulation adds
#    uncertainty but no trend of its own.
#  - Only the difference a simulated year makes is added to the expected inputs.
#
# Source R/cauv-formula.R first, and run from the repository root.

library("tidyverse")

crops <- c("corn", "soy", "wheat")
of_crops <- function(item) paste0(crops, "_", item)

# ---- history ------------------------------------------------------------

# The tax rate behind the tax additur, by its own tax year. The rollback can't
#  be calculated before 2018, so those years use the one ODT printed.
additur_mills <- function() {
  read_csv("0-data/odt/additur_mills.csv", show_col_types = FALSE) |>
    mutate(rollback = coalesce(rollback,
                               1 - mills_after_rollback_odt / mills_odt),
           additur = 0.35 * mills * (1 - rollback) / 1000)
}

# One row per calendar year, with what was known that year. NA means not known.
input_history <- function(last = 2060) {
  prices <- read_csv("2-calc/prices/ohio_forecast_prices.csv",
                     show_col_types = FALSE) |>
    select(year, all_of(of_crops("price")), corn_prod = corn_grain_prod_bu,
           soy_prod = soy_prod_bu, wheat_prod = wheat_prod_bu)
  yields <- read_csv("2-calc/yields/ohio_forecast_crops.csv",
                     show_col_types = FALSE) |>
    select(year, corn_yield = corn_grain_yield, soy_yield, wheat_yield)
  acres <- read_csv("2-calc/rot/ohio_forecast_rotate.csv",
                    show_col_types = FALSE) |>
    select(year, corn_acres = corn_grain_acres_harvest,
           soy_acres = soy_acres_harvest, wheat_acres = wheat_acres_harvest)
  costs <- read_csv("2-calc/nonland/ohio_budget_costs.csv",
                    show_col_types = FALSE) |>
    filter(final) |>
    select(year, crop, cost) |>
    pivot_wider(names_from = crop, values_from = cost, names_glue = "{crop}_cost")
  rates <- read_csv("2-calc/cap/ohio_forecast_caprate.csv",
                    show_col_types = FALSE) |>
    transmute(year, loan = interest_rate_25_odt, loan_15 = interest_rate_15_odt,
              equity = equity_rate_usda)
  # By the tax year that uses it, which is the one after the tax rate's
  additur <- transmute(additur_mills(), year = year + 1, additur)

  tibble(year = 1960:last) |>
    left_join(prices, by = "year") |>
    left_join(yields, by = "year") |>
    left_join(acres, by = "year") |>
    left_join(costs, by = "year") |>
    left_join(rates, by = "year") |>
    left_join(additur, by = "year")
}

# The tax additur that 2-calc/2-calc-additur.R would have projected at the end
#  of past years ("known"), and what it turned out to be. ahead counts tax years
#  after the last one whose additur was known.
additur_tests <- function() {
  mills <- additur_mills()
  read_csv("2-calc/cap/additur_test.csv", show_col_types = FALSE) |>
    left_join(transmute(mills, known = year + 1, rollback), by = "known") |>
    left_join(select(mills, year, additur), by = "year") |>
    transmute(known, ahead, year = year + 1,
              projected = 0.35 * projected * (1 - rollback) / 1000,
              additur, miss = additur - projected)
}

# How much OSU's first estimate of a budget differed from its final one, as a
#  log ratio. One row per budget year.
estimate_errors <- function() {
  read_csv("2-calc/nonland/ohio_budget_costs.csv", show_col_types = FALSE) |>
    filter(final, !is.na(first_estimate)) |>
    transmute(year, crop, error = log(cost / first_estimate)) |>
    pivot_wider(names_from = crop, values_from = error,
                names_glue = "{crop}_cost")
}

# What to expect for a price that isn't out yet, from USDA's monthly forecast
#  (2-calc/2-calc-prices.R), and how far off the forecasts of the same month
#  were in past years, as a log ratio.
#
# history: from input_history(), with NA for what isn't known yet
# as_of:   only use reports up to this date
# Returns NULL if the newest forecast is for a year whose price is known.
price_forecast <- function(history, as_of = Sys.Date()) {
  forecasts <- read_csv("2-calc/prices/ohio_price_forecasts.csv",
                        show_col_types = FALSE) |>
    filter(report <= as_of)
  newest  <- slice_max(forecasts, report)
  unknown <- history$year[is.na(history$corn_price)]
  if (!newest$year %in% unknown || is.na(newest$corn_price)) return(NULL)
  past <- forecasts |>
    filter(month(report) == month(newest$report), year >= 2004,
           year < newest$year, !is.na(corn_actual))
  list(price  = select(newest, year, all_of(of_crops("price"))),
       errors = transmute(past, year,
                          corn_price  = log(corn_actual / corn_price),
                          soy_price   = log(soy_actual / soy_price),
                          wheat_price = log(wheat_actual / wheat_price)))
}

# The change in each input from the year before, one row per year: percent
#  changes (logs) for prices, costs and acres, points for the loan rate. Equity
#  returns jump around instead of drifting, so those are the
#  return itself. Years with no price or budget yet are left out.
past_changes <- function(history, first = 2004) {
  relative <- c(of_crops("price"), of_crops("cost"), of_crops("acres"))
  history |>
    mutate(across(all_of(relative), ~ log(.x / lag(.x))),
           # The 25-year loan rate starts in 2009
           loan = coalesce(loan - lag(loan), loan_15 - lag(loan_15))) |>
    filter(year >= first, !is.na(corn_cost), !is.na(corn_price)) |>
    select(year, all_of(relative), loan, equity) |>
    mutate(across(c(all_of(relative), loan),
                  ~ coalesce(.x - mean(.x, na.rm = TRUE), 0)),
           equity = coalesce(equity, mean(equity, na.rm = TRUE)))
}

# ---- expected -----------------------------------------------------------

# Fill the unknown years the way the 2-calc/ scripts do: 30-year trends for
#  yields and acres, USDA's forecast for a price that isn't out yet, and the
#  latest value for everything else.
fill_expected <- function(history, estimate = NULL, forecast = NULL) {
  trend <- function(value, year) {
    last <- max(year[!is.na(value)])
    fit  <- lm(value ~ year, subset = year > last - 30)
    if_else(is.na(value) & year > last,
            predict(fit, data.frame(year = year)), value)
  }
  if (!is.null(estimate)) {
    history <- history |>
      rows_patch(estimate, by = "year")
  }
  if (!is.null(forecast)) {
    history <- history |>
      rows_patch(forecast$price, by = "year")
  }
  history |>
    mutate(across(all_of(c(of_crops("yield"), of_crops("acres"))),
                  ~ trend(.x, year))) |>
    fill(all_of(c(of_crops("price"), of_crops("prod"), of_crops("cost"))),
         loan, equity, additur, .direction = "down")
}

# ---- averages -----------------------------------------------------------

# The formula's inputs for one tax year, from yearly data (a matrix with years
#  as row names). See formula.md. Costs are averaged as a total here, while
#  ODT averages them item by item, so only use differences between two of these.
formula_averages <- function(yearly, tax_year) {
  get <- function(years, columns) yearly[as.character(years), columns]
  olympic <- function(x) mean(sort(x)[2:6])
  out <- c()
  for (crop in crops) {
    price <- get(tax_year - 7:1, paste0(crop, "_price"))
    prod  <- get(tax_year - 7:1, paste0(crop, "_prod"))
    middle <- order(price, prod)[2:6]
    out[paste0(crop, "_price")] <-
      0.95 * weighted.mean(price[middle], prod[middle])
    out[paste0(crop, "_yield")] <-
      mean(get(tax_year - 10:1, paste0(crop, "_yield")))
    out[paste0(crop, "_cost")] <-
      olympic(get(tax_year - 6:0, paste0(crop, "_cost")))
  }
  acres <- get(tax_year - 5:1, of_crops("acres"))
  out[of_crops("rotate")] <- colMeans(acres / rowSums(acres))

  loan   <- olympic(get(tax_year - 6:0, "loan"))
  equity <- max(mean(get(tax_year - 26:2, "equity")), loan)
  payment <- loan * (1 + loan)^25 / ((1 + loan)^25 - 1)
  sinking <- equity / ((1 + equity)^25 - 1)
  out["cap_rate"] <- 0.8 * payment + 0.2 * equity - 0.8 * sinking +
    get(tax_year, "additur")
  out
}

# ---- limits -------------------------------------------------------------

# How low and high the price averages can go when only one price is missing.
#  The formula drops the highest and lowest of seven years, so a price outside
#  the other six is dropped, however extreme it is. With two or more missing
#  prices there is no such limit.
#
# yearly: the yearly data, a matrix with years as row names, with the expected
#         price filled in for the missing year
# Returns one row per crop.
price_limits <- function(yearly, tax_year, missing) {
  others <- as.character(setdiff(tax_year - 7:1, missing))
  map(crops, function(crop) {
    column <- paste0(crop, "_price")
    known  <- yearly[others, column]
    # The average only turns where the missing price passes a known one, so
    #  trying just below and above each of them finds its lowest and highest
    tries <- c(known * (1 - 1e-9), known * (1 + 1e-9))
    averages <- map_dbl(tries, function(price) {
      yearly[as.character(missing), column] <- price
      formula_averages(yearly, tax_year)[[column]]
    })
    tibble(crop, floor = min(averages),
           expected = formula_averages(yearly, tax_year)[[column]],
           ceiling = max(averages),
           lowest_known = min(known), highest_known = max(known))
  }) |>
    list_rbind()
}

# ---- simulate -----------------------------------------------------------

# Which yearly inputs belong to each part of the formula
components <- list(
  prices   = of_crops("price"),
  costs    = of_crops("cost"),
  yields   = of_crops("yield"),
  rotation = of_crops("acres"),
  cap_rate = c("loan", "equity", "additur")
)

# Simulate the formula's inputs for some tax years.
#
# history:   from input_history(), with NA for what isn't known yet
# expected:  the expected inputs, one row per tax year. The simulated inputs
#            are these plus the difference that the simulated years make.
# n:         number of simulations
# vary:      which components are uncertain. The others stay as expected.
# estimate:  OSU's estimated costs for a year with no final budget, if any:
#            year, corn_cost, soy_cost, wheat_cost
# errors:    from estimate_errors()
# forecast:  from price_forecast(), if there is a forecast to use
# tests:     from additur_tests()
#
# Returns one row per simulation and tax year. Simulation 0 is the expected one.
simulate_inputs <- function(history, expected, n = 1000,
                            vary = names(components), estimate = NULL,
                            errors = NULL, forecast = NULL,
                            tests = additur_tests(),
                            seed = 1) {
  history <- filter(history, year <= max(expected$year))
  changes <- past_changes(history)
  change_matrix <- as.matrix(select(changes, -year))
  if (!is.null(errors)) {
    errors <- as.matrix(select(errors, -year))
    errors <- sweep(errors, 2, colMeans(errors))
  }
  if (!is.null(forecast)) {
    price_errors <- as.matrix(select(forecast$errors, -year))
    price_errors <- sweep(price_errors, 2, colMeans(price_errors))
  }

  # How far off the projected tax additur was: a row for each past projection
  #  that all three years are known for, a column for each year ahead
  misses <- tests |>
    select(known, ahead, miss) |>
    pivot_wider(names_from = ahead, values_from = miss, names_sort = TRUE) |>
    drop_na() |>
    select(-known) |>
    as.matrix()
  misses <- sweep(misses, 2, colMeans(misses))
  last_additur <- max(history$year[!is.na(history$additur)])
  set.seed(seed)
  additur_picks <- sample(nrow(misses), n, replace = TRUE)

  set.seed(seed)
  base <- fill_expected(history, estimate, forecast)
  # How far yields were from their trend. The weather is different every year,
  #  so these don't carry over to the next year as the other changes do.
  recent <- filter(history, !is.na(corn_yield)) |> slice_max(year, n = 30)
  yield_misses <- sapply(of_crops("yield"), function(column) {
    resid(lm(recent[[column]] ~ recent$year))
  })

  to_matrix <- function(x) {
    m <- as.matrix(select(x, -year))
    rownames(m) <- x$year
    m
  }
  unknown <- is.na(to_matrix(history))
  base    <- to_matrix(base)
  years   <- as.character(expected$year)
  # The first year with anything unknown, through the last tax year
  open <- rownames(unknown)[rowSums(unknown[, unlist(components)]) > 0]
  open <- open[as.numeric(open) >= min(expected$year) - 2]
  varied <- unlist(components[vary])

  base_averages <- map(expected$year, ~ formula_averages(base, .x))

  one <- function(sim) {
    yearly <- base
    if (sim > 0) {
      total <- change_matrix[1, ] * 0
      for (year in open) {
        change <- change_matrix[sample(nrow(change_matrix), 1), ]
        # A budget with an estimate changes by as much as past estimates did
        if (!is.null(estimate) && year %in% estimate$year) {
          change[of_crops("cost")] <-
            errors[sample(nrow(errors), 1), of_crops("cost")]
        }
        # A price with a USDA forecast, by as much as past forecasts were off
        if (!is.null(forecast) && year %in% forecast$price$year) {
          change[of_crops("price")] <-
            price_errors[sample(nrow(price_errors), 1), of_crops("price")]
        }
        miss <- yield_misses[sample(nrow(yield_misses), 1), ]
        # Changes add up from the first unknown year on
        total <- total + change * unknown[year, names(change)]
        for (column in varied[unknown[year, varied]]) {
          yearly[year, column] <- if (column %in% of_crops("yield")) {
            base[year, column] + miss[[column]]
          } else if (column == "equity") {
            change[["equity"]]
          } else if (column == "loan") {
            max(base[year, column] + total[[column]], 0.02)
          } else if (column == "additur") {
            ahead <- min(as.numeric(year) - last_additur, ncol(misses))
            base[year, column] + misses[additur_picks[sim], ahead]
          } else {
            base[year, column] * exp(total[[column]])
          }
        }
      }
    }
    map(seq_along(years), function(i) {
      moved <- formula_averages(yearly, expected$year[i]) - base_averages[[i]]
      as_tibble_row(moved) |>
        mutate(year = expected$year[i], sim = sim)
    }) |>
      list_rbind()
  }

  moved <- map(0:n, one) |> list_rbind()
  # Add the differences to the expected inputs, rounded as ODT rounds them
  keep <- expected[match(moved$year, expected$year), ]
  plus <- function(column, digits) {
    round_half_up(keep[[column]] + moved[[column]], digits)
  }
  out <- mutate(keep, sim = moved$sim)
  for (column in of_crops("price"))  out[[column]] <- plus(column, 2)
  for (column in of_crops("cost"))   out[[column]] <- plus(column, 2)
  for (column in of_crops("yield"))  out[[column]] <- plus(column, 1)
  for (column in of_crops("rotate")) out[[column]] <- plus(column, 3)
  out$cap_rate <- plus("cap_rate", 3)
  # The cost of one more bushel changes by the same percent as the base cost
  for (column in of_crops("cost")) {
    add <- paste0(column, "_add")
    out[[add]] <- round_half_up(keep[[add]] * out[[column]] / keep[[column]], 2)
  }
  out
}

# ---- values -------------------------------------------------------------

# Many soils have the same yields and index, so value each kind once
soil_kinds <- function(soils) {
  soils |>
    distinct(corn_base, soy_base, wheat_base, prod_index, org_soil) |>
    mutate(kind = row_number())
}

simulated_values <- function(kinds, inputs) {
  # In batches, to save memory
  split(inputs, inputs$sim %/% 100) |>
    map(function(batch) {
      crossing(kinds, distinct(batch, year, sim)) |>
        cauv_values(batch, by = c("year", "sim")) |>
        select(kind, year, sim, value)
    }) |>
    list_rbind()
}

# Run a function on each item, several at once where the computer allows it
#  (Windows doesn't). Every simulation sets its own seed, so the results are the
#  same either way.
side_by_side <- function(items, f) {
  cores <- if (.Platform$OS.type == "windows") 1 else
    max(1, min(4, parallel::detectCores() - 1, na.rm = TRUE))
  out <- parallel::mclapply(items, f, mc.cores = cores)
  failed <- map_lgl(out, inherits, "try-error")
  if (any(failed)) stop(out[[which(failed)[1]]])
  out
}

# Two ranges: "mid" holds the middle half of the simulations (50 percent), and
#  low to high holds 95 percent. Use it as across(value, ranges).
ranges <- list(
  low      = function(x) quantile(x, 0.025, names = FALSE),
  mid_low  = function(x) quantile(x, 0.25, names = FALSE),
  mid_high = function(x) quantile(x, 0.75, names = FALSE),
  high     = function(x) quantile(x, 0.975, names = FALSE)
)
scenarios <- c("low", "mid_low", "expected", "mid_high", "high")

# The expected value (simulation 0) and both ranges, for each group in `by`.
#  Needs the columns sim and value.
value_ranges <- function(simulated, by) {
  expected <- simulated |>
    filter(sim == 0) |>
    select(all_of(by), expected = value)
  simulated |>
    filter(sim > 0) |>
    summarise(across(value, ranges, .names = "{.fn}"), .by = all_of(by)) |>
    left_join(expected, by = by) |>
    select(all_of(by), all_of(scenarios))
}
