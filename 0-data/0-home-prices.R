# House price indexes for Ohio and its counties, from the Federal Housing
#  Finance Agency (FHFA): https://www.fhfa.gov/data/hpi/datasets
#
# Property tax rates fall when counties raise property values, and those values
#  follow home prices from the years before. 2-calc/2-calc-additur.R uses this
#  to project the tax additur.
#
# The state index comes out every quarter, and the county ones once a year
#  (around March). FHFA revises the past a little each time.
# automated.R --download runs this every week.

# ---- start --------------------------------------------------------------

library("httr")
library("readxl")
library("tidyverse")

local_dir   <- "0-data/home_prices"
data_source <- paste0(local_dir, "/raw")
if (!file.exists(data_source)) dir.create(data_source, recursive = TRUE)

fhfa <- "https://www.fhfa.gov/hpi/download/"

state_file  <- paste0(data_source, "/hpi_at_state.csv")
county_file <- paste0(data_source, "/hpi_at_county.xlsx")

# ---- download -----------------------------------------------------------

get_file <- function(url, save_as) {
  temp <- tempfile()
  resp <- RETRY("GET", url, write_disk(temp, overwrite = TRUE), timeout(120),
                times = 4, quiet = TRUE)
  stop_for_status(resp)
  if (grepl("html", http_type(resp))) stop("Not a data file: ", url)
  file.copy(temp, save_as, overwrite = TRUE)
}
get_file(paste0(fhfa, "quarterly_datasets/hpi_at_state.csv"), state_file)
get_file(paste0(fhfa, "annual/hpi_at_county.xlsx"), county_file)

# ---- tidy ---------------------------------------------------------------

state <- read_csv(state_file, show_col_types = FALSE,
                  col_names = c("state", "year", "quarter", "index")) |>
  filter(state == "OH") |>
  select(year, quarter, index)

# The headings are in the sixth row
county <- read_excel(county_file, skip = 5, col_types = "text") |>
  filter(State == "OH") |>
  transmute(county = tolower(County), year = as.numeric(Year),
            # FHFA writes "." where there were too few sales
            index = as.numeric(na_if(HPI, "."))) |>
  filter(!is.na(index), year >= 2000)

stopifnot(n_distinct(county$county) == 88, nrow(state) > 150)

write_csv(state, paste0(local_dir, "/ohio_home_prices.csv"))
write_csv(county, paste0(local_dir, "/ohio_home_prices_county.csv"))
