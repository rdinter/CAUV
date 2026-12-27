# What changed in Stark County's CAUV total in 2010 and 2019?
# Run 0-data/0-odt-pd32.R first, and download Stark's records by hand (see the
#  top of 0-data/0-county-soils.R).
#
# ODT's CAUV total for Stark fell in 2010 and rose in 2019, with no new values
#  in either year. Stark's records have the land value that each parcel was
#  taxed on in every year since 2010. This script adds up those values for the
#  parcels that are in CAUV now, and compares them with ODT's totals. The
#  results are explained in county-cauv.md.
#
# Parcels that have left CAUV aren't included, so the early years are a little
#  low.
#
# It writes county totals to 3-proj/stark_check.csv. The check by tax district
#  is only summed up on screen, because some districts have a single parcel.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("readxl")

file <- "0-data/soils/raw/counties/stark/cama_data_stark_oh.zip"
pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE) |>
  filter(county == "stark")
stark_number <- 76

# ---- parcels ------------------------------------------------------------

# Read only the columns we need, and leave the names in the zip file
parcels <- read_csv(unz(file, "SC_EXP_BASE.csv"),
                    col_select = c(PARCEL_ID, TAX_DISTRICT,
                                   CAUV_MKT_VAL_DEFERRED),
                    col_types = cols(CAUV_MKT_VAL_DEFERRED = "d",
                                     .default = "c")) |>
  filter(CAUV_MKT_VAL_DEFERRED > 0) |>
  distinct(PARCEL_ID, .keep_all = TRUE) |>
  transmute(PARCEL_ID, district = parse_number(TAX_DISTRICT))

# Land that's valued at market price: homesites, and other land that isn't
#  farmed or woods. These are the land types in the records now.
market <- read_csv(unz(file, "SC_EXP_LAND.csv"),
                   col_select = c(PARCEL_ID, LAND_TYPE, PRICE, OVERRIDE_VAL),
                   col_types = cols(PRICE = "d", OVERRIDE_VAL = "d",
                                    .default = "c")) |>
  semi_join(parcels, by = "PARCEL_ID") |>
  filter(!str_sub(LAND_TYPE, 1, 2) %in% c("90", "45", "97"),
         coalesce(OVERRIDE_VAL, PRICE, 0) > 0) |>
  distinct(PARCEL_ID)

values <- read_csv(unz(file, "SC_EXP_MARKET_VALUES.csv"),
                   col_select = c(PARCEL_ID, TAX_YEAR, LAND_VALUE),
                   col_types = cols(PARCEL_ID = "c", .default = "d")) |>
  inner_join(parcels, by = "PARCEL_ID") |>
  # Before 2010 there is only 1999, and a few parcels in 2008 and 2009
  filter(TAX_YEAR >= 2010, TAX_YEAR <= max(pd32$year)) |>
  mutate(has_market = PARCEL_ID %in% market$PARCEL_ID)

# ---- county -------------------------------------------------------------

stark_check <- values |>
  group_by(year = TAX_YEAR) |>
  summarise(parcels = n(), taxed_millions = round(sum(LAND_VALUE) / 1e6, 1)) |>
  inner_join(transmute(pd32, year, odt_parcels = parcels,
                       odt_millions = round(cauv / 0.35 / 1e6, 1)),
             by = "year") |>
  mutate(odt_share = round(odt_millions / taxed_millions, 2))
write_csv(stark_check, "3-proj/stark_check.csv")

# ---- districts ----------------------------------------------------------

# Each of ODT's district files has the CAUV parcels, acres, CAUV at 100%, CAUV
#  at 35%, market value at 100%, and market value at 35%, in that order. So find
#  the columns that are 35% of the one before.
read_stark <- function(year) {
  sheet <- list.files("0-data/odt/raw/pd32", paste0("^cauv", year %% 100),
                      full.names = TRUE) |>
    read_excel(col_names = FALSE, col_types = "text",
               .name_repair = "unique_quiet")
  numbers <- suppressWarnings(sapply(sheet, as.numeric))
  taxable <- which(map_lgl(2:ncol(numbers), function(j) {
    ratio <- numbers[, j] / numbers[, j - 1]
    ratio <- ratio[is.finite(ratio)]
    length(ratio) > 500 && abs(median(ratio) - 0.35) < 0.002
  })) + 1
  # Some years have the county and district together, such as "76-0010"
  code <- apply(sheet[, 1:3], 1, function(row) {
    str_extract(paste(na.omit(row), collapse = " "), "\\b\\d{1,2}-\\d+\\b")
  })
  together <- sum(!is.na(code)) > 1000
  tibble(year,
         number = if (together) parse_number(str_extract(code, "^\\d+")) else
           numbers[, 2],
         district = if (together) parse_number(str_extract(code, "\\d+$")) else
           numbers[, 3],
         odt_parcels = numbers[, taxable[1] - 3],
         cauv = numbers[, taxable[1] - 1],
         market_value = numbers[, taxable[2] - 1]) |>
    filter(number == stark_number, odt_parcels > 0) |>
    select(-number)
}

districts <- values |>
  filter(TAX_YEAR %in% 2018:2019) |>
  group_by(year = TAX_YEAR, district) |>
  summarise(parcels = n(), taxed = sum(LAND_VALUE),
            has_market = any(has_market), .groups = "drop") |>
  inner_join(bind_rows(read_stark(2018), read_stark(2019)),
             by = c("year", "district"))

# Districts where our parcels add up to ODT's total in 2019, with the same
#  number of parcels in both years, so they should be the same parcels
same <- districts |>
  pivot_wider(names_from = year,
              values_from = c(parcels, taxed, has_market, odt_parcels, cauv,
                              market_value)) |>
  filter(parcels_2018 == odt_parcels_2018, parcels_2019 == odt_parcels_2019,
         parcels_2018 == parcels_2019,
         abs(cauv_2019 - taxed_2019) < 100) |>
  transmute(parcels = parcels_2019, has_market = has_market_2019,
            taxed_change = taxed_2019 - taxed_2018,
            missing_2018 = round(taxed_2018 - cauv_2018),
            cauv_change = round(cauv_2019 - cauv_2018),
            market_change = round(market_value_2019 - market_value_2018))

# ---- show ---------------------------------------------------------------

options(width = 200)
cat("\nLand value of the parcels in CAUV now, and ODT's CAUV total:\n")
as.data.frame(stark_check) |> print()
cat("\nParcels with the same taxed land value in 2018 and 2019:\n")
values |>
  filter(TAX_YEAR %in% 2018:2019) |>
  group_by(PARCEL_ID) |>
  filter(n() == 2) |>
  summarise(same = n_distinct(LAND_VALUE) == 1) |>
  summarise(parcels = n(), same = mean(same)) |>
  as.data.frame() |>
  print()
cat("\nDistricts with the same parcels as ODT's total:\n")
as.data.frame(same) |> print()
