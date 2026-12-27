# What changed in Warren County's CAUV total in 2020?
# Run 0-data/0-odt-pd32.R and 0-data/0-odt-rpuabs.R first.
#
# ODT's CAUV total for Warren fell in 2020, with no new values. This script
#  compares two of ODT's own tables by tax district, in 2019 and 2020:
#  - pd32, the CAUV parcels, acres and value
#  - rpuabs, the taxable value of all agricultural property, which includes the
#    CAUV land and the buildings on it
# If only pd32 changed, the report changed, and not what owners were taxed on.
# The results are explained in county-cauv.md.
#
# It only prints a summary, because some districts have a single parcel.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("readxl")

warren_number <- 83

read_sheet <- function(folder, pattern, sheet = 1) {
  list.files(paste0("0-data/odt/raw/", folder), pattern, full.names = TRUE) |>
    read_excel(sheet = sheet, col_names = FALSE, col_types = "text",
               .name_repair = "unique_quiet")
}

# ---- cauv ---------------------------------------------------------------

# Each file has the CAUV parcels, acres, CAUV at 100%, CAUV at 35%, market value
#  at 100%, and market value at 35%, in that order. So find the columns that are
#  35% of the one before.
read_cauv <- function(year) {
  sheet <- read_sheet("pd32", paste0("^cauv", year %% 100))
  numbers <- suppressWarnings(sapply(sheet, as.numeric))
  taxable <- which(map_lgl(2:ncol(numbers), function(j) {
    ratio <- numbers[, j] / numbers[, j - 1]
    ratio <- ratio[is.finite(ratio)]
    length(ratio) > 500 && abs(median(ratio) - 0.35) < 0.002
  })) + 1
  # Some years have the county and district together, such as "83-0010"
  code <- apply(sheet[, 1:3], 1, function(row) {
    str_extract(paste(na.omit(row), collapse = " "), "\\b\\d{1,2}-\\d+\\b")
  })
  together <- sum(!is.na(code)) > 1000
  tibble(year,
         number = if (together) parse_number(str_extract(code, "^\\d+")) else
           numbers[, 2],
         district = if (together) parse_number(str_extract(code, "\\d+$")) else
           numbers[, 3],
         parcels = numbers[, taxable[1] - 3],
         acres = numbers[, taxable[1] - 2],
         cauv = numbers[, taxable[1] - 1],
         market_value = numbers[, taxable[2] - 1]) |>
    filter(number == warren_number, parcels > 0) |>
    select(-number)
}

# ---- agricultural property ----------------------------------------------

# Line 6 is the taxable value, and the first number is agricultural property
read_agricultural <- function(year) {
  sheet <- read_sheet("rpuabs", paste0("^rpuabs", year %% 100))
  names(sheet)[c(1, 3, 5, 6)] <- c("number", "district", "line", "label")
  rows <- filter(sheet, number == as.character(warren_number), line == "6")
  stopifnot(nrow(rows) > 50, all(rows$label == "Taxable property value"))
  tibble(year, district = as.numeric(rows$district),
         agricultural = as.numeric(rows[[8]]))
}

# ---- compare ------------------------------------------------------------

districts <- map(2019:2020, function(year) {
  inner_join(read_cauv(year), read_agricultural(year),
             by = c("year", "district"))
}) |>
  bind_rows() |>
  pivot_wider(names_from = year, values_from = -c(year, district)) |>
  drop_na() |>
  mutate(acres_change = acres_2020 - acres_2019,
         cauv_change = cauv_2020 - cauv_2019,
         market_change = market_value_2020 - market_value_2019,
         # At 100% of value, to compare with CAUV
         taxed_change = (agricultural_2020 - agricultural_2019) / 0.35)

same <- districts |>
  filter(parcels_2019 == parcels_2020) |>
  mutate(result = case_when(
    abs(cauv_change) < 100 & abs(market_change) < 100 ~ "no change",
    abs(cauv_change - market_change) < 100            ~ "fell equally",
    TRUE                                              ~ "other"))

options(width = 200)
cat("\nAll districts with CAUV land in both years, in millions:\n")
districts |>
  summarise(districts = n(), cauv = sum(cauv_change) / 1e6,
            market = sum(market_change) / 1e6,
            taxed = sum(taxed_change) / 1e6) |>
  as.data.frame() |>
  print()
cat("\nDistricts with the same number of CAUV parcels in both years:\n")
same |>
  group_by(result) |>
  summarise(districts = n(), parcels = sum(parcels_2019),
            acres = sum(acres_change), cauv = sum(cauv_change),
            taxed = sum(taxed_change),
            taxed_same = sum(abs(taxed_change) < 100),
            a_30000_acre = sum(abs(cauv_change / acres_change - 30000) < 100,
                               na.rm = TRUE)) |>
  as.data.frame() |>
  print()
cat("\nDistricts where CAUV and market value fell equally:\n")
same |>
  filter(result == "fell equally") |>
  transmute(parcels = parcels_2019, acres_change, cauv_change = round(cauv_change),
            taxed_change = round(taxed_change)) |>
  arrange(parcels) |>
  as.data.frame() |>
  print()
