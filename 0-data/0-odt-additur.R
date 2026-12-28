# The tax additur: the property tax part of the CAUV capitalization rate
# ODT's yearly explainer gives a "statewide average effective tax rate levied on
#  agricultural property", but doesn't say how it is averaged. This script works
#  it out from ODT's own tables, checks it against the explainers, and projects
#  it. See tax-additur.md for the explanation and results.
#
# ODT's average is a plain one: take every taxing district that has some
#  agricultural property, and average their Class I (residential and
#  agricultural) effective tax rates. Each district counts the same, whether it
#  has ten acres of farmland or ten thousand.
#
# The rates are in mills (dollars of tax per $1,000 of taxable value).
#  additur = 0.35 x mills after the rollback / 1000
# The 0.35 is there because property is taxed on 35% of its value.
#
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found. Not part of automated.R. Takes about a minute once the
#  files are downloaded.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

local_dir   <- folder_create("0-data/odt")
data_source <- folder_create("/raw", local_dir)
abstracts   <- paste0(data_series, "abstracts/")

rpuabs <- folder_create("/rpuabs", data_source)
dte93  <- folder_create("/dte93", data_source)

# ODT numbers the counties 1 to 88 in alphabetical order, which is how
#  ohio_counties (from 0-odt-functions.R) has them
stopifnot(length(ohio_counties) == 88, !is.unsorted(ohio_counties))

# When each county is reappraised or updated
schedule <- read_csv("0-data/odt/tax_reappraisals.csv",
                     show_col_types = FALSE) |>
  mutate(county = match(tolower(county), ohio_counties)) |>
  select(county, year, event = appraisal)

# ---- rates by taxing district, tax year 2018 on -------------------------

# The abstract of the tax duplicate has a column for agricultural property
new_files <- odt_download(2018:year(Sys.Date()),
                          paste0(abstracts, "rpuabsYY.xlsx"), rpuabs) |>
  filter(!is.na(file))

new_lines <- c("Taxable property value"              = "ag_value",
               "Effective rate"                      = "mills",
               "Non-business credit rollback factor" = "rollback")

read_new <- function(file, year) {
  sheet <- setdiff(excel_sheets(file), "Field Description")[1]
  suppressMessages(read_excel(file, sheet = sheet, skip = 3,
                              col_types = "text")) |>
    transmute(year,
              county   = match(tolower(str_squish(`County Name`)),
                               ohio_counties),
              district = as.numeric(`Taxing District Number`),
              line     = new_lines[str_squish(`Field Name`)],
              amount   = coalesce(as.numeric(Agricultural), 0)) |>
    filter(!is.na(line)) |>
    pivot_wider(names_from = line, values_from = amount)
}

# ---- rates by taxing district, tax years 2011-2017 ----------------------

# These abstracts put residential and agricultural property together. DTE-93 has
#  the agricultural value of each district, so it shows which ones to keep.
old_files <- odt_download(2011:2017, paste0(abstracts, "rpuabsYY.xls"), rpuabs)
old_values <- odt_download(2011:2017,
                           paste0(abstracts, c("absYYtd.xlsx", "absYYtd.xls")),
                           dte93)
stopifnot(!anyNA(old_files$file), !anyNA(old_values$file))

# The headings are spread over the first four rows, and change between years
read_sheet <- function(file) {
  sheet <- suppressMessages(read_excel(file, col_names = FALSE,
                                       col_types = "text"))
  names(sheet) <- map_chr(sheet, \(x) str_squish(
    str_c(na.omit(x[1:4]), collapse = " "))) |>
    make.unique()
  sheet
}
column <- function(sheet, pattern) {
  sheet[[str_which(names(sheet), pattern)[1]]]
}
number <- function(x) suppressWarnings(as.numeric(x))

read_old <- function(file, value_file, year) {
  rates <- read_sheet(file)
  county <- column(rates, "(^|\\d{4} )COUNTY( \\d| [A-Z]+$|$)")
  # The 2016 file has the county's name instead of its number
  rates <- tibble(year,
                  county = coalesce(number(county),
                                    match(tolower(county), ohio_counties)),
                  district = number(column(rates, "^TAXING DISTRICT( \\d|$)")),
                  mills = number(column(rates, "RES/AGR.*EFFECTIVE RATE"))) |>
    filter(!is.na(county), !is.na(district))

  values <- read_sheet(value_file)
  flag <- str_which(names(values), "^FLAG")[1]
  # The agricultural value is always the first column after the flag
  values <- tibble(county = number(column(values, "^COUNTY")),
                   district = number(column(values, "^TAXING DISTRICT ?#")),
                   ag_value = number(values[[flag + 1]])) |>
    filter(!is.na(county), !is.na(ag_value)) |>
    summarise(ag_value = max(ag_value), .by = c(county, district))

  left_join(rates, values, by = c("county", "district"))
}

districts <- bind_rows(
  pmap(list(old_files$file, old_values$file, old_files$year), read_old),
  map2(new_files$file, new_files$year, read_new)) |>
  filter(coalesce(ag_value, 0) > 0, mills > 0)

# Stop if a file was misread: about 3,750 districts have agricultural property
stopifnot(all(count(districts, year)$n > 3700),
          all(count(distinct(districts, year, county), year)$n == 88))

# ---- compare with ODT ---------------------------------------------------

printed <- read_csv("0-data/cap_rate/capitalization_rate.csv",
                    show_col_types = FALSE, na = c("", "NA")) |>
  select(year = tax_year, mills_odt = mills_post_reduction_odt,
         mills_after_rollback_odt = mills_post_rollback_odt)

mills <- districts |>
  summarise(districts = n(),
            mills = mean(mills),
            # A few districts have no rollback factor in 2024 and 2025
            rollback = mean(rollback[rollback > 0]),
            .by = year) |>
  mutate(mills_after_rollback = mills * (1 - rollback),
         additur = 0.35 * mills_after_rollback / 1000) |>
  left_join(printed, by = "year") |>
  mutate(difference = mills - mills_odt)

write_csv(mutate(mills, across(where(is.double), \(x) round(x, 6))),
          "0-data/odt/additur_mills.csv")

cat("Calculated and printed mills:\n")
print(as.data.frame(mills), digits = 5)

# Since tax year 2014 every year has matched to within 0.05 mill
stopifnot(all(abs(filter(mills, year >= 2014)$difference) < 0.06, na.rm = TRUE))

# ---- early look ---------------------------------------------------------

# ODT's table of tax rates by taxing district (DTE-27) can come out before the
#  abstract. It doesn't say which districts have agricultural property, but
#  that hardly changes, so last year's list works.
early_files <- odt_download(2021:year(Sys.Date()),
                            paste0(abstracts, "tdratesYY.xlsx"),
                            folder_create("/dte27", data_source)) |>
  filter(!is.na(file))

read_rates <- function(file, year) {
  sheet <- suppressMessages(read_excel(file, col_names = FALSE,
                                       col_types = "text"))
  # The headings are in the row that says "TAXING DISTRICT NUMBER"
  top <- which(apply(sheet, 1, \(x) "TAXING DISTRICT NUMBER" %in% x))[1]
  names(sheet) <- make.unique(coalesce(unlist(sheet[top, ]), "blank"))
  sheet <- slice(sheet, -(1:top))
  tibble(year,
         county = number(column(sheet, "^COUNTY NUMBER")),
         district = number(column(sheet, "^TAXING DISTRICT NUMBER")),
         mills = number(column(sheet, "Class I\\) MILLAGE RATE$")))
}

early <- pmap(early_files[c("file", "year")], read_rates) |>
  bind_rows() |>
  semi_join(transmute(districts, year = year + 1, county, district),
            by = c("year", "county", "district")) |>
  summarise(early_mills = mean(mills, na.rm = TRUE), .by = year) |>
  left_join(select(mills, year, mills, mills_odt), by = "year")

cat("\nEarly look, from the district tax rates:\n")
print(as.data.frame(early), digits = 5)

# ---- why it changes -----------------------------------------------------

# Compare each district's rate with its rate the year before
changes <- districts |>
  inner_join(transmute(districts, year = year + 1, county, district,
                       before = mills),
             by = c("year", "county", "district")) |>
  left_join(schedule, by = c("county", "year")) |>
  mutate(event = coalesce(event, "neither"))

by_event <- changes |>
  summarise(districts = n(), change = sum(mills) / sum(before) - 1,
            .by = c(year, event)) |>
  arrange(year, event)

write_csv(mutate(by_event, change = round(change, 5)),
          "0-data/odt/additur_changes.csv")

# ---- project ------------------------------------------------------------

# Move each district's rate forward by the average change over the last three
#  years for districts in the same position: reappraised, updated or neither
project <- function(from, years_ahead, window = 3) {
  typical <- changes |>
    filter(year > from - window, year <= from) |>
    summarise(growth = sum(mills) / sum(before), .by = event)
  now <- filter(districts, year == from) |> select(county, district, mills)
  results <- c()
  for (i in seq_len(years_ahead)) {
    now <- now |>
      left_join(filter(schedule, year == from + i), by = "county") |>
      mutate(event = coalesce(event, "neither")) |>
      left_join(typical, by = "event") |>
      mutate(mills = mills * growth) |>
      select(county, district, mills)
    results[i] <- mean(now$mills)
  }
  results
}

# Test: project from each past year, and compare with leaving the rate flat
last_year <- max(districts$year)
rate_in <- deframe(select(mills, year, mills))
test <- map(2014:(last_year - 1), \(from) {
  ahead <- seq_len(min(3, last_year - from))
  now <- rate_in[[as.character(from)]]
  guess <- project(from, max(ahead))
  tibble(from, ahead, actual = rate_in[as.character(from + ahead)],
         flat = now,
         projected = guess)
}) |>
  bind_rows()

write_csv(mutate(test, across(c(actual, flat, projected), \(x) round(x, 3))),
          "0-data/odt/additur_test.csv")

cat("\nAverage miss in mills, by years ahead:\n")
test |>
  mutate(period = if_else(from >= 2020, "from 2020 on", "from 2014 to 2019")) |>
  summarise(tests = n(), flat = mean(abs(flat - actual)),
            projected = mean(abs(projected - actual)),
            .by = c(period, ahead)) |>
  as.data.frame() |>
  print(digits = 3)

last_rollback <- mills$rollback[mills$year == last_year]
projected <- tibble(year = last_year + 1:3,
                    mills = project(last_year, 3),
                    rollback = last_rollback) |>
  mutate(mills_after_rollback = mills * (1 - rollback),
         additur = 0.35 * mills_after_rollback / 1000,
         used_in_tax_year = year + 1)

write_csv(mutate(projected, across(where(is.double), \(x) round(x, 6))),
          "0-data/odt/additur_projected.csv")

cat("\nProjected:\n")
print(as.data.frame(projected), digits = 5)
