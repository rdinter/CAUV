# The statewide average effective tax rate behind the tax additur
# ODT's yearly explainer gives a "statewide average effective tax rate ...
#  levied on agricultural property", in mills (dollars of tax per $1,000 of
#  taxable value). The tax additur adjustment in the capitalization rate is
#  0.35 x that rate after the rollback / 1000. See caprate.qmd.
#
# This script works the rate out from two of ODT's tables:
#  DTE-27  the tax rate of every taxing district
#  RPUAbs  the abstract of the tax duplicate, which shows which districts have
#          agricultural property (DTE-93 does, before tax year 2018)
# It is the plain average of the Class I (residential and agricultural)
#  effective rate over the districts with agricultural property. ODT doesn't
#  say so. It's the calculation that gives ODT's numbers.
#
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found. ODT posts them between March and May, before its June
#  hearing.
#
# Years that are already in the output files are kept, so this only downloads
#  new ones (about 12 MB a year). automated.R --download runs it every week. To
#  redo every year, which takes a few hundred MB:
#   Rscript 0-data/0-odt-additur.R --all

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

local_dir   <- folder_create("0-data/odt")
data_source <- folder_create("/raw", local_dir)
abstracts   <- paste0(data_series, "abstracts/")

rpuabs <- folder_create("/rpuabs", data_source)
dte27  <- folder_create("/dte27", data_source)
dte93  <- folder_create("/dte93", data_source)

# ODT numbers the counties 1 to 88 in alphabetical order, which is how
#  ohio_counties (from 0-odt-functions.R) has them
stopifnot(length(ohio_counties) == 88, !is.unsorted(ohio_counties))

# ---- years --------------------------------------------------------------

mills_file    <- "0-data/odt/additur_mills.csv"
counties_file <- "0-data/odt/additur_counties.csv"

done <- c()
if (!"--all" %in% commandArgs(trailingOnly = TRUE) &&
    file.exists(mills_file) && file.exists(counties_file)) {
  mills_done    <- read_csv(mills_file, show_col_types = FALSE)
  counties_done <- read_csv(counties_file, show_col_types = FALSE)
  done <- intersect(mills_done$year, counties_done$year)
}
years <- setdiff(2011:year(Sys.Date()), done)

# The year before is needed too, to see how rates changed
rate_files <- odt_download(sort(union(years, setdiff(years - 1, 2010))),
                           paste0(abstracts, c("tdratesYY.xlsx",
                                               "tdrateYY.xlsx")), dte27) |>
  filter(!is.na(file))
# The rates come out before the abstract
years <- intersect(years, rate_files$year)

# ---- reading ------------------------------------------------------------

# The headings are spread over the first few rows, and change between years.
#  These find a column by its heading.
read_sheet <- function(file, heading_rows) {
  sheet <- suppressMessages(read_excel(file, col_names = FALSE,
                                       col_types = "text"))
  names(sheet) <- map_chr(sheet, \(x) str_squish(
    str_c(na.omit(x[heading_rows]), collapse = " "))) |>
    make.unique()
  sheet
}
column <- function(sheet, pattern) {
  sheet[[str_which(names(sheet), pattern)[1]]]
}
number <- function(x) suppressWarnings(as.numeric(x))

# ---- abstract, tax year 2018 on -----------------------------------------

new_files <- odt_download(years[years >= 2018],
                          paste0(abstracts, "rpuabsYY.xlsx"), rpuabs) |>
  filter(!is.na(file))

new_lines <- c("Taxable property value"              = "value",
               "Non-business credit rollback factor" = "rollback")

read_new <- function(file, year) {
  sheet <- setdiff(excel_sheets(file), "Field Description")[1]
  suppressMessages(read_excel(file, sheet = sheet, skip = 3,
                              col_types = "text")) |>
    transmute(year,
              county   = match(tolower(str_squish(`County Name`)),
                               ohio_counties),
              district = number(`Taxing District Number`),
              line     = new_lines[str_squish(`Field Name`)],
              ag       = coalesce(number(Agricultural), 0),
              class_1  = coalesce(number(`Total Class 1`), 0)) |>
    filter(!is.na(line)) |>
    pivot_wider(names_from = line, values_from = c(ag, class_1)) |>
    select(year, county, district, ag_value, class_1_value,
           rollback = ag_rollback)
}

# ---- abstract, tax years 2011-2017 --------------------------------------

# These put residential and agricultural property together. DTE-93 has the
#  agricultural value of each district.
old_years  <- years[years < 2018]
old_files  <- odt_download(old_years, paste0(abstracts, "rpuabsYY.xls"), rpuabs)
old_values <- odt_download(old_years,
                           paste0(abstracts, c("absYYtd.xlsx", "absYYtd.xls")),
                           dte93)
stopifnot(!anyNA(old_files$file), !anyNA(old_values$file))

read_old <- function(file, value_file, year) {
  abstract <- read_sheet(file, 1:4)
  county   <- column(abstract, "(^|\\d{4} )COUNTY( \\d| [A-Z]+$|$)")
  # The 2016 file has the county's name instead of its number
  abstract <- tibble(year,
                     county = coalesce(number(county),
                                       match(tolower(county), ohio_counties)),
                     district = number(column(abstract,
                                              "^TAXING DISTRICT( \\d|$)")),
                     class_1_value = number(column(abstract,
                                                   "RES/AGR.*TAX VALUE"))) |>
    filter(!is.na(county), !is.na(district))

  values <- read_sheet(value_file, 1:4)
  flag   <- str_which(names(values), "^FLAG")[1]
  # The agricultural value is always the first column after the flag
  values <- tibble(county   = number(column(values, "^COUNTY")),
                   district = number(column(values, "^TAXING DISTRICT ?#")),
                   ag_value = number(values[[flag + 1]])) |>
    filter(!is.na(county), !is.na(ag_value)) |>
    summarise(ag_value = max(ag_value), .by = c(county, district))

  left_join(abstract, values, by = c("county", "district")) |>
    mutate(ag_value = coalesce(ag_value, 0),
           class_1_value = coalesce(class_1_value, 0))
}

# ---- tax rates ----------------------------------------------------------

read_rates <- function(file, year) {
  top <- suppressMessages(read_excel(file, col_names = FALSE, n_max = 10,
                                     col_types = "text"))
  # The headings are in the row that says "TAXING DISTRICT NUMBER"
  top   <- which(apply(top, 1, \(x) "TAXING DISTRICT NUMBER" %in% x))[1]
  sheet <- read_sheet(file, top)
  tibble(year,
         county   = number(column(sheet, "^COUNTY NUMBER")),
         district = number(column(sheet, "^TAXING DISTRICT NUMBER")),
         mills    = number(column(sheet, "Class I\\) MILLAGE RATE$"))) |>
    filter(!is.na(county), !is.na(district)) |>
    distinct(county, district, .keep_all = TRUE)
}

# ---- combine ------------------------------------------------------------

rates <- bind_rows(map2(rate_files$file, rate_files$year, read_rates))

# The empty table gives the column names, in case there are no new years
districts <- bind_rows(
  tibble(year = numeric(), county = numeric(), district = numeric(),
         ag_value = numeric(), class_1_value = numeric(),
         rollback = numeric()),
  pmap(list(old_files$file, old_values$file, old_files$year), read_old),
  map2(new_files$file, new_files$year, read_new)) |>
  left_join(rates, by = c("year", "county", "district"))

farm <- filter(districts, ag_value > 0, mills > 0)

# Stop if a file was misread: about 3,750 districts have agricultural property
stopifnot(all(count(farm, year)$n > 3700),
          all(count(distinct(farm, year, county), year)$n == 88))

# ---- statewide ----------------------------------------------------------

printed <- read_csv("0-data/cap_rate/capitalization_rate.csv",
                    show_col_types = FALSE, na = c("", "NA")) |>
  select(year = tax_year, mills_odt = mills_post_reduction_odt,
         mills_after_rollback_odt = mills_post_rollback_odt)

new_mills <- farm |>
  summarise(districts = n(),
            mills = mean(mills),
            # A few districts have no rollback factor in 2024 and 2025
            rollback = mean(rollback[rollback > 0]),
            .by = year) |>
  mutate(mills_after_rollback = mills * (1 - rollback),
         additur = 0.35 * mills_after_rollback / 1000)

if (length(done) > 0) {
  new_mills <- mills_done |>
    filter(year %in% done) |>
    select(-ends_with("_odt")) |>
    bind_rows(new_mills)
}
mills <- new_mills |>
  arrange(year) |>
  left_join(printed, by = "year")

cat("Calculated and printed mills:\n")
print(as.data.frame(mills), digits = 5)

# Every year since 2014 has matched to within 0.04 mill
stopifnot(all(abs(mills$mills - mills$mills_odt)[mills$year >= 2014] < 0.05,
              na.rm = TRUE))

write_csv(mutate(mills, across(where(is.double), \(x) round(x, 6))),
          mills_file)

# ---- by county ----------------------------------------------------------

# What 2-calc/2-calc-additur.R needs. mills_before is the rate the year before,
#  in the districts that have a rate in both years.
county_rates <- farm |>
  left_join(filter(rates, mills > 0) |>
              transmute(year = year + 1, county, district, before = mills),
            by = c("year", "county", "district")) |>
  summarise(districts = n(),
            mills_same = mean(mills[!is.na(before)]),
            mills_before = mean(before, na.rm = TRUE),
            mills = mean(mills),
            .by = c(year, county))

counties <- districts |>
  summarise(class_1_value = sum(class_1_value), ag_value = sum(ag_value),
            .by = c(year, county)) |>
  left_join(county_rates, by = c("year", "county")) |>
  arrange(year, county) |>
  mutate(county = ohio_counties[county],
         across(starts_with("mills"), \(x) round(x, 5)))

if (length(done) > 0) {
  counties <- counties_done |>
    filter(year %in% done) |>
    bind_rows(counties) |>
    arrange(year, county)
}
write_csv(counties, counties_file, na = "")
