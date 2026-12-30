# Which counties leave homesites out of ODT's CAUV totals?
# Run 0-data/0-odt-pd32.R, 0-data/0-odt-dte93.R and 3-proj/3-county-cauv.R
#  first.
#
# A farm in CAUV also has land that's taxed at market price, mostly the acre
#  under the house. Some counties' CAUV totals (pd32) include that land, and
#  some don't. Owners are taxed on it either way. So this script compares pd32
#  with the taxable value of all agricultural land, without buildings, from
#  ODT's abstract of real property (DTE-93, line 16).
#
# If CAUV changes and the taxed land doesn't, the report changed, not the
#  values. That's easiest to see in years with no reappraisal or update. In a
#  year with one, soil values change too, so we take away the change that ODT's
#  new soil values say to expect (3-proj/county_cauv_updates.csv, since 2012).
#
# DTE-93 can't replace pd32. It also has farmland that isn't in CAUV. So a gap
#  between the two doesn't prove that a county leaves homesites out. And a
#  change can have another cause: Coshocton's 2024 total counted forest that
#  isn't in CAUV, and its 2025 total didn't. It can miss counties too. Pike
#  left out homesites starting in 2020, an update year, and isn't flagged.
#
# It writes 3-proj/cauv_land_check.csv, with a row for each county and year.
#  Amounts are in millions of dollars, at 100% of value. The results are
#  explained in county-cauv.md.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("readxl")

pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE) |>
  transmute(county, year, appraisal, parcels, acres = acres_cauv,
            cauv = cauv / 0.35 / 1e6, market_value = market_value / 0.35 / 1e6)
updates <- read_csv("3-proj/county_cauv_updates.csv",
                    show_col_types = FALSE) |>
  select(county, year, expected_change)

# ODT numbers the counties 1 to 88 in alphabetical order
county_names <- sort(unique(pd32$county))
stopifnot(length(county_names) == 88)

# ---- taxed land ---------------------------------------------------------

# The columns are in a different order in some years, so find them by name. ODT
#  only has 1999 to 2001 as Windows programs, so those years are missing.
read_land <- function(file) {
  short <- as.numeric(str_extract(basename(file), "\\d{2}"))
  sheet <- read_excel(file, col_names = FALSE, col_types = "text",
                      .name_repair = "unique_quiet")
  top <- toupper(as.matrix(sheet[1:9, ]))
  header <- which(apply(top == "LINE", 1, any, na.rm = TRUE))[1]
  names <- top[header, ]
  flag_column <- which(names == "FLAG")
  tibble(year = if_else(short > 50, 1900, 2000) + short,
         county = suppressWarnings(
           as.numeric(sheet[[which(names == "COUNTY")]])),
         line = suppressWarnings(
           as.numeric(sheet[[which(names == "LINE")]])),
         flag = str_sub(sheet[[flag_column]], 1, 1),
         # Agricultural property is always the first column after the flag
         land = suppressWarnings(as.numeric(sheet[[flag_column + 1]]))) |>
    filter(line == 16, flag == "L") |>
    group_by(year, county) |>
    summarise(taxed_land = sum(land, na.rm = TRUE) / 0.35 / 1e6,
              .groups = "drop") |>
    mutate(county = county_names[county])
}

land <- list.files("0-data/odt/raw/dte93", "^abs\\d{2}td.*\\.xlsx?$",
                   full.names = TRUE) |>
  map(read_land) |>
  bind_rows()
stopifnot(all(count(land, year)$n == 88))

# ---- compare ------------------------------------------------------------

check <- land |>
  inner_join(pd32, by = c("county", "year")) |>
  left_join(updates, by = c("county", "year")) |>
  arrange(county, year) |>
  group_by(county) |>
  mutate(gap = taxed_land - cauv,
         next_year = year == lag(year) + 1,
         cauv_before = lag(cauv),
         cauv_change = cauv - lag(cauv),
         market_change = market_value - lag(market_value),
         land_change = taxed_land - lag(taxed_land),
         gap_change = gap - lag(gap)) |>
  ungroup() |>
  mutate(across(c(cauv_before, cauv_change, market_change, land_change,
                  gap_change), function(x) if_else(next_year, x, NA)),
         # The part of the change that new soil values don't explain
         unexplained = if_else(is.na(appraisal), cauv_change,
                               cauv_change - expected_change * acres / 1e6),
         # Did the report change? In a year with no new values, CAUV moves by 8%
         #  or more, market value moves by a similar amount, and the taxed land
         #  doesn't follow.
         report_changed = is.na(appraisal) &
           abs(cauv_change) >= 0.08 * cauv_before & abs(cauv_change) >= 5 &
           between(market_change / cauv_change, 0.6, 1.67) &
           land_change / cauv_change < 0.3,
         report_changed = coalesce(report_changed, FALSE))

check |>
  transmute(county, year, appraisal, parcels,
            across(c(taxed_land, cauv, gap, cauv_change, market_change,
                     land_change, gap_change, unexplained),
                   function(x) round(x, 1)),
            gap_per_parcel = round(gap * 1e6 / parcels),
            report_changed) |>
  write_csv("3-proj/cauv_land_check.csv")

# ---- show ---------------------------------------------------------------

options(width = 200)
show <- function(rows) {
  rows |>
    transmute(county, year, cauv_before, cauv_change, market_change,
              land_change, gap_change, unexplained) |>
    as.data.frame() |>
    print(digits = 3)
}
cat("\nYears with no new values when the report seems to have changed:\n")
filter(check, report_changed) |> show()
cat("\nReappraisals and updates where CAUV moved by 8% more or less than the",
    "soils say to expect, and the gap moved the other way:\n")
check |>
  filter(!is.na(appraisal), abs(unexplained) >= 0.08 * pmax(cauv, cauv_before),
         abs(unexplained) >= 5, gap_change / unexplained < -0.5) |>
  show()
cat("\nCounties with CAUV below the value of their soils in the latest year,",
    "and more taxed land than CAUV:\n")
read_csv("3-proj/county_cauv.csv", show_col_types = FALSE) |>
  filter(other_value < 0) |>
  select(county, year, reported_value, soil_value, source) |>
  inner_join(check, by = c("county", "year")) |>
  mutate(gap_per_parcel = gap * 1e6 / parcels) |>
  filter(gap_per_parcel > 1000) |>
  arrange(desc(gap_per_parcel)) |>
  select(county, reported_value, soil_value, taxed_land, cauv, gap,
         gap_per_parcel) |>
  as.data.frame() |>
  print(digits = 4)
