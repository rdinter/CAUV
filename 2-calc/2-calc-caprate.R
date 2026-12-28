# Calculation and projection of ODT's capitalization rate.
#
# Input:  1-tidy/cap/ohio_caprate.rds (from 0-data/cap_rate/capitalization_rate.csv)
#         0-data/odt/additur_mills.csv (from 0-data/0-odt-additur.R)
#         2-calc/cap/additur_projected.csv (from 2-calc/2-calc-additur.R)
# Output: 2-calc/cap/ohio_forecast_caprate.{csv,rds}: one row per year, with
#           ODT's values (*_odt), the reconstruction (*_cauv), and expected,
#           low-value and high-value projections for the projected tax years
#           (R/cauv-years.R)
#         2-calc/cap/caprate_check.csv: reconstruction against ODT's published
#           cap rates
#
# ODT's mortgage-equity cap rate for tax year t (since 2017, H.B. 49):
#   0.8 x mortgage constant(FCS rate, 25 years)
#   + 0.2 x equity rate
#   - 0.8 x sinking fund factor(equity rate, 25 years)
#   + tax additur
# FCS rate:     Olympic average of the Farm Credit Services 25-year rates for
#               calendar years t-6..t (drop the highest and lowest of seven).
# Equity rate:  25-year average of USDA-ERS "total rate of return on farm
#               equity" for calendar years t-26..t-2, or the averaged FCS rate
#               if that is higher (R.C. 5715.01(A)(2)(a)). The equity average
#               was the higher of the two in every year from 2017 to 2026.
# Tax additur:  0.35 x effective agricultural mills after the rollback for
#               tax year t-1, / 1000.
# ODT rounds the result to 0.1% before using it (see errata.md).
#
# Before 2017 the formula differed: a 5-year holding period with 5%
# appreciation, a 7-year Olympic average for the equity rate, and (before
# 2015) a 15-year mortgage with a 60% loan. Those years use the old terms.

# ---- start --------------------------------------------------------------

suppressPackageStartupMessages({
  library("tidyverse")
  library("zoo")
})
source("R/cauv-years.R")

local_dir <- "2-calc"
cap       <- paste0(local_dir, "/cap")
if (!file.exists(cap)) dir.create(cap, recursive = T)

hb49_year  <- 2017 # first tax year of the H.B. 49 formula
fcs25_year <- 2015 # first tax year using the 25-year FCS rate

# Projection assumptions for calendar years with no data yet. The low-value
#  scenario is a higher cap rate (higher FCS rate, equity rate and additur);
#  the high-value scenario is the reverse.
fcs_shift      <- 0.01  # +/- 1 percentage point on future FCS rates
equity_shift   <- 0.05  # +/- 5 points on future USDA equity returns
additur_shift  <- 0.001 # +/- 0.1 point on the tax additur

caprate <- read_rds("1-tidy/cap/ohio_caprate.rds")

last_odt   <- max(caprate$year[!is.na(caprate$cap_rate_odt)])
proj_years <- cauv_future_years(last_odt)

debt_service <- function(r, n) (r * (1 + r)^n) / ((1 + r)^n - 1)
sinking_fund <- function(r, n) r / ((1 + r)^n - 1)
# Share of a mortgage still owed after x of n years (pre-2017 formula)
mortgage_rem <- function(r, n, x) {
  pmt <- r / (1 - 1 / (1 + r)^n)
  1 - pmt * (1 - 1 / (1 + r)^(n - x)) / r
}
olympic7 <- function(x) {
  rollapplyr(x, width = 7, fill = NA, FUN = function(v) {
    if (any(is.na(v))) return(NA_real_)
    mean(sort(v)[2:6])
  })
}
mean25_lag2 <- function(x) {
  rollapplyr(lag(x, 2), width = 25, fill = NA, FUN = function(v) {
    if (any(is.na(v))) NA_real_ else mean(v)
  })
}

cap_rate <- function(fcs, equity, additur, year, loan = 0.8, term = 25,
                     hold = 25) {
  ifelse(year >= hb49_year,
         loan * debt_service(fcs, term) + (1 - loan) * equity -
           loan * sinking_fund(equity, term) + additur,
         loan * debt_service(fcs, term) + (1 - loan) * equity -
           (0.05 * sinking_fund(equity, hold) +
              loan * mortgage_rem(fcs, term, hold) *
              sinking_fund(equity, hold)) + additur)
}

# ---- scenarios ----------------------------------------------------------

# Future rows carry the last tax year's loan terms. Unknown future FCS rates
#  and equity returns are set to the last observed value plus the scenario
#  shift. The tax additur is the projected one plus its shift.
last_obs <- function(x) last(x[!is.na(x)])

# The tax additur for years ODT hasn't published: calculated from ODT's tax
#  tables if they're out, and projected after that. Tax year t uses the rate
#  from tax year t-1.
additur_ahead <- bind_rows(
  read_csv("0-data/odt/additur_mills.csv", show_col_types = FALSE) |>
    transmute(year = year + 1, additur),
  read_csv(paste0(cap, "/additur_projected.csv"), show_col_types = FALSE) |>
    select(year = tax_year, additur)) |>
  full_join(tibble(year = proj_years), by = "year") |>
  arrange(year)
if (any(is.na(additur_ahead$additur))) {
  cat("No projected tax additur for",
      toString(additur_ahead$year[is.na(additur_ahead$additur)]),
      "- repeating the latest. Rerun 0-data/0-odt-additur.R.\n")
  additur_ahead <- fill(additur_ahead, additur)
}
additur_in <- deframe(additur_ahead)

base <- caprate |>
  filter(year <= last_odt | year %in% proj_years) |>
  full_join(tibble(year = proj_years), by = "year") |>
  arrange(year) |>
  fill(mortgage_pct_odt, mortgage_years_odt, sinking_years_odt,
       .direction = "down")

scenario <- function(df, s) {
  fcs_last    <- last_obs(df$interest_rate_25_odt)
  equity_last <- last_obs(df$equity_rate_usda)
  df |>
    mutate(
      fcs = if_else(is.na(interest_rate_25_odt) & year > last_odt,
                    fcs_last + s * fcs_shift,
                    coalesce(interest_rate_25_odt, interest_rate_15_odt)),
      equity_in = if_else(is.na(equity_rate_usda) & year > last_odt,
                          equity_last + s * equity_shift, equity_rate_usda),
      interest_rate = olympic7(fcs),
      # By law the equity rate can't be lower than the loan rate
      equity_rate = ifelse(year >= hb49_year,
                           pmax(mean25_lag2(equity_in), interest_rate),
                           olympic7(equity_rate_bankrate)),
      additur = if_else(year > last_odt,
                        additur_in[as.character(year)] + s * additur_shift,
                        tax_additur_odt),
      cap = cap_rate(interest_rate, equity_rate, additur, year,
                     mortgage_pct_odt, mortgage_years_odt, sinking_years_odt)) |>
    select(year, interest_rate, equity_rate, additur, cap)
}

expected <- scenario(base, 0)
low_val  <- scenario(base, 1)  # higher cap rate, lower CAUV
high_val <- scenario(base, -1) # lower cap rate, higher CAUV

ohio <- base |>
  left_join(rename_with(expected, ~paste0(., "_cauv"), -year), by = "year") |>
  left_join(transmute(low_val, year, cap_rate_cauv_l = cap), by = "year") |>
  left_join(transmute(high_val, year, cap_rate_cauv_h = cap), by = "year") |>
  rename(interest_rate_cauv = interest_rate_cauv,
         equity_rate_cauv = equity_rate_cauv,
         tax_additur_cauv = additur_cauv,
         cap_rate_cauv = cap_cauv) |>
  mutate(cap_rate_cauv_exp = cap_rate_cauv,
         cap_rate_cauv_round = round(cap_rate_cauv, 3))

write_csv(ohio, paste0(cap, "/ohio_forecast_caprate.csv"))
write_rds(ohio, paste0(cap, "/ohio_forecast_caprate.rds"))

# ---- check --------------------------------------------------------------

# 1. ODT's formula on ODT's own published averages (interest_rate_odt,
#    equity_rate_odt, tax_additur_odt) should give ODT's cap rate.
# 2. The FCS Olympic average from the Exhibit E rates should equal ODT's.
# 3. The 25-year equity average from today's ERS data differs from ODT's,
#    because ERS revises past years; the gap is reported, not tested.
check <- ohio |>
  filter(year >= hb49_year, year <= last_odt) |>
  mutate(cap_from_odt_inputs = cap_rate(interest_rate_odt, equity_rate_odt,
                                        tax_additur_odt, year,
                                        mortgage_pct_odt, mortgage_years_odt,
                                        sinking_years_odt),
         formula_ok = round(cap_from_odt_inputs, 3) == round(cap_rate_odt, 3),
         fcs_ok = round(interest_rate_cauv, 4) == round(interest_rate_odt, 4),
         equity_gap = equity_rate_cauv - equity_rate_odt) |>
  select(year, cap_rate_odt, cap_from_odt_inputs, formula_ok,
         interest_rate_odt, interest_rate_cauv, fcs_ok,
         equity_rate_odt, equity_rate_cauv, equity_gap,
         cap_rate_cauv_round)

write_csv(check, paste0(cap, "/caprate_check.csv"))

cat("ODT's formula on ODT's published inputs:\n")
print(select(check, year, cap_rate_odt, cap_from_odt_inputs, formula_ok,
             fcs_ok, equity_gap), n = Inf)
stopifnot(all(check$formula_ok), all(check$fcs_ok))

cat("\nProjected cap rates (ODT rounds to 0.1%):\n")
ohio |>
  filter(year %in% proj_years) |>
  select(year, interest_rate_cauv, equity_rate_cauv, tax_additur_cauv,
         expected = cap_rate_cauv, low_value = cap_rate_cauv_l,
         high_value = cap_rate_cauv_h) |>
  print()

# ---- values -------------------------------------------------------------

# Table for the caprate page: ODT's published rate and the expected, low
#  and high projections ("Low" is the low-value scenario, a higher rate).
#  Reads the saved output, since the page runs this chunk on its own.
read_rds("2-calc/cap/ohio_forecast_caprate.rds") |>
  filter(year >= 2010) |>
  transmute(Year = year,
            `ODT Value` = cap_rate_odt,
            Expected = cap_rate_cauv,
            Low = cap_rate_cauv_l,
            High = cap_rate_cauv_h) |>
  mutate(across(-Year, ~ replace(scales::percent(.x, accuracy = 0.1),
                                 is.na(.x), "-"))) |>
  knitr::kable()
