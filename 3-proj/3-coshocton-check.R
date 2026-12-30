# Why did Coshocton County's CAUV total fall in 2025?
# Run 0-data/0-odt-pd32.R first.
#
# ODT's CAUV total for Coshocton fell 9% in 2025, with no new values. The
#  auditor's public records have every parcel's land value, land lines and CAUV
#  soils by year. This script sorts the parcels with a CAUV value by whether they
#  have any CAUV soils, and compares both groups with ODT's totals. ODT's 2024
#  total only fits with the parcels that have none, and its 2025 total only fits
#  without them. The results are explained in county-cauv.md.
#
# Most of the parcels without soils have the land use codes for the Forest Tax
#  Law (123 and 124). It's a separate program that taxes certified forest at half
#  the local rate, and the same land can't be in CAUV too.
#
# The download is about 190 MB and has owners' names, so it's deleted once it has
#  been read. The parcels are saved without names in 0-data/soils/raw/counties,
#  which stays out of the repository. To get newer records, delete
#  coshocton/parcels.csv.gz there. The auditor can change past years, so newer
#  records may not match ODT's totals as closely.
#
# It writes county totals to 3-proj/coshocton_check.csv. The check by tax
#  district is only summed up on screen, because some have a single parcel.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("httr")
library("readxl")

url <- "https://www.coshcoauditor.org/media/Documents/PublicExtract.zip"
parcel_file <- "0-data/soils/raw/counties/coshocton/parcels.csv.gz"
years <- 2024:2025
coshocton_number <- 16

# ---- download -----------------------------------------------------------

# The files are large, so read them in pieces, straight from the zip file. Each
#  row is one tag, such as <Parcel_Value ... />. Keep only the columns and years
#  we need.
read_tags <- function(zipped, name, columns) {
  xml <- unz(zipped, paste0(str_replace(name, "_", " "), ".xml"), open = "rb")
  on.exit(close(xml))
  left_over <- ""
  pieces <- list()
  repeat {
    bytes <- readBin(xml, "raw", 2e7)
    if (length(bytes) == 0) break
    text <- paste0(left_over, iconv(rawToChar(bytes[bytes != 0]), "latin1",
                                    "UTF-8"))
    # Keep the unfinished tag at the end for the next piece
    last <- max(gregexpr(">", text, fixed = TRUE)[[1]])
    left_over <- substr(text, last + 1, nchar(text))
    tags <- str_extract_all(substr(text, 1, last),
                            paste0("<", name, " [^>]*>"))[[1]]
    pieces[[length(pieces) + 1]] <- columns |>
      map(\(column) str_match(tags, paste0(" ", column, "=\"([^\"]*)\""))[, 2]) |>
      as_tibble() |>
      filter(year %in% years)
  }
  bind_rows(pieces) |> mutate(year = as.numeric(year))
}

if (!file.exists(parcel_file)) {
  zipped <- tempfile(fileext = ".zip")
  RETRY("GET", url, write_disk(zipped), times = 3, pause_base = 10,
        timeout(1200)) |>
    stop_for_status()

  # "Starting Value" is the value for the year. Other rows are later changes.
  values <- read_tags(zipped, "Parcel_Value",
                      c(parcel = "Property_ID", year = "Tax_Year",
                        style = "Style", use = "Land_Use_Code",
                        district = "District_Code",
                        market_value = "Appraised_Land_100",
                        cauv = "CAUV_Land_100")) |>
    mutate(across(c(district, market_value, cauv), as.numeric)) |>
    filter(style == "Starting Value", cauv > 0) |>
    select(-style)
  soils <- read_tags(zipped, "Parcel_Soil",
                     c(parcel = "Property_ID", year = "Tax_Year",
                       value = "Value")) |>
    group_by(parcel, year) |>
    summarise(soil_value = sum(as.numeric(value), na.rm = TRUE),
              .groups = "drop")
  woods <- read_tags(zipped, "Parcel_Land",
                     c(parcel = "Property_ID", year = "Tax_Year",
                       type = "Type", value = "Final_Value")) |>
    filter(str_detect(type, "WOODLAND")) |>
    group_by(parcel, year) |>
    summarise(woods_market = sum(as.numeric(value), na.rm = TRUE),
              .groups = "drop")
  unlink(zipped)

  parcels <- values |>
    left_join(soils, by = c("parcel", "year")) |>
    left_join(woods, by = c("parcel", "year"))
  stopifnot(nrow(parcels) > 10000)
  dir.create(dirname(parcel_file), showWarnings = FALSE, recursive = TRUE)
  write_csv(parcels, parcel_file)
}

# ---- county -------------------------------------------------------------

parcels <- read_csv(parcel_file, show_col_types = FALSE,
                    col_types = cols(parcel = "c", use = "c")) |>
  mutate(has_soils = !is.na(soil_value))

# Amounts are in millions of dollars, at 100% of value
pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE) |>
  filter(county == "coshocton", year %in% years) |>
  transmute(year, odt_parcels = parcels, odt_cauv = cauv / 0.35 / 1e6,
            odt_market = market_value / 0.35 / 1e6)

coshocton_check <- parcels |>
  group_by(year) |>
  summarise(parcels_with_soils = sum(has_soils),
            cauv_with_soils = sum(cauv[has_soils]) / 1e6,
            soils_alone = sum(soil_value, na.rm = TRUE) / 1e6,
            market_with_soils = sum(market_value[has_soils]) / 1e6,
            parcels_without = sum(!has_soils),
            cauv_without = sum(cauv[!has_soils]) / 1e6,
            market_without = sum(market_value[!has_soils]) / 1e6,
            forest_tax_codes = sum(!has_soils & use %in% c("123", "124"))) |>
  inner_join(pd32, by = "year") |>
  mutate(across(where(is.double) & !year, \(x) round(x, 1)))
write_csv(coshocton_check, "3-proj/coshocton_check.csv")

# ---- districts ----------------------------------------------------------

# ODT's CAUV at 100% is the column before the one that's 35% of it
read_districts <- function(year) {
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
  tibble(year, number = numbers[, 3], odt_cauv = numbers[, taxable[1] - 1]) |>
    filter(number == coshocton_number, odt_cauv > 0) |>
    select(-number)
}
odt <- map(years, read_districts) |> bind_rows()

# The auditor and ODT number the districts differently. So for each of the
#  auditor's totals, see if any of ODT's is within $300. Only the districts with
#  parcels of both kinds can tell the two apart.
in_odt <- function(this_year, total) {
  map2_lgl(this_year, total, \(y, x) any(abs(odt$odt_cauv[odt$year == y] - x) < 300))
}
districts <- parcels |>
  group_by(year, district) |>
  summarise(both_kinds = any(has_soils) && any(!has_soils),
            all_parcels = sum(cauv), only_with_soils = sum(cauv[has_soils]),
            soils_alone = sum(soil_value, na.rm = TRUE), .groups = "drop") |>
  filter(both_kinds) |>
  mutate(across(all_parcels:soils_alone, \(x) in_odt(year, x)))

# ---- show ---------------------------------------------------------------

options(width = 200)
cat("\nThe auditor's parcels, and ODT's total ($ millions):\n")
as.data.frame(coshocton_check) |> print()
cat("\nParcels without soils whose CAUV is the market value with the woods at",
    "half:\n")
parcels |>
  filter(!has_soils) |>
  group_by(year) |>
  summarise(parcels = n(),
            half = sum(abs(cauv - (market_value - woods_market / 2)) <= 30,
                       na.rm = TRUE)) |>
  as.data.frame() |>
  print()
cat("\nDistricts with both kinds of parcels, and how many match ODT:\n")
districts |>
  group_by(year) |>
  summarise(districts = n(), across(all_parcels:soils_alone, sum)) |>
  as.data.frame() |>
  print()
