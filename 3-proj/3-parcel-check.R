# Did each parcel's CAUV follow ODT's table?
# Run 0-data/0-county-soils.R, 0-data/0-parcel-values.R and
#  1-tidy/1-tidy-soil-match.R first.
#
# Fourteen auditors publish each parcel's CAUV for every year, and the acres of
#  each soil it has now. This script multiplies those acres by the ODT table
#  the county should have used in each year, and compares the result with the
#  parcel's CAUV. It only uses parcels with no homesite or other land at market
#  price, so their CAUV should be the value of their soils and nothing else.
#
# The acres are today's. If a county changed a parcel's acres or land use, the
#  years before the change won't fit, even if every soil value was right. So a
#  bad fit alone doesn't mean a county used wrong values. The results are
#  explained in county-soil-values.md.
#
# It writes totals by county or soil, never single parcels:
#  - 3-proj/parcel_check.csv, how well each county and year fits ODT's table
#  - 3-proj/parcel_soil_values.csv, soils that seem to have another value
#  - 3-proj/parcel_one_soil.csv, the CAUV per acre of parcels that are nearly all
#    one soil, which needs no assumption about other soils

# ---- start --------------------------------------------------------------

library("tidyverse")

county_dir <- "0-data/soils/raw/counties"
cauv <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  select(id, table = year, cropland, woodland)
soil_match <- read_csv("1-tidy/soils/soil_match.csv", guess_max = Inf) |>
  transmute(county = str_to_lower(county), symbol = str_to_upper(musym),
            soil = muname, id, farmable) |>
  distinct(county, symbol, .keep_all = TRUE)
pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE)

counties <- list.files(county_dir, "^values.csv.gz$", recursive = TRUE) |>
  dirname()
stopifnot(length(counties) == 14)

# The ODT table in use each year is from the last reappraisal or update
tables <- pd32 |>
  arrange(county, year) |>
  mutate(table = if_else(is.na(appraisal), NA, year)) |>
  group_by(county) |>
  fill(table) |>
  ungroup() |>
  # The records before 2010 are too different to compare
  filter(year >= 2010, table >= 2009) |>
  transmute(county, year, table, odt_total = cauv / 0.35 / 1e6)

# ---- read ---------------------------------------------------------------

read_attributes <- function(file, columns) {
  rows <- xml2::read_xml(file) |> xml2::xml_children()
  map(set_names(columns), function(x) xml2::xml_attr(rows, x)) |> as_tibble()
}

# Each parcel's soils, with land that isn't priced by its soil marked "none"
read_soils <- function(county) {
  soils <- read_attributes(paste0(county_dir, "/", county, "/Parcel Soil.xml"),
                           c("Property_ID", "Tax_Year", "Type", "Use", "Acres"))
  soils |>
    mutate(Tax_Year = as.numeric(Tax_Year)) |>
    filter(Tax_Year == max(Tax_Year)) |>
    transmute(county, parcel = Property_ID,
              symbol = str_to_upper(str_extract(Type, "^[^-]+")),
              acres = coalesce(as.numeric(Acres), 0),
              # Until 2026, ODT valued pasture as cropland
              use = case_when(str_detect(Use, "(?i)crop|till|past") ~ "farmed",
                              str_detect(Use, "(?i)wood")           ~ "woods",
                              str_detect(Use, "(?i)crp|grp|wrp|cons|program") ~
                                "conservation",
                              TRUE ~ "none")) |>
    group_by(county, parcel, symbol, use) |>
    summarise(acres = sum(acres), .groups = "drop") |>
    left_join(soil_match, by = c("county", "symbol"))
}

# Parcels with a homesite or other land at market price
read_market <- function(county) {
  read_attributes(paste0(county_dir, "/", county, "/Parcel Land.xml"),
                  c("Property_ID", "Type", "Final_Value")) |>
    filter(as.numeric(Final_Value) > 0,
           str_detect(Type, paste0("(?i)home ?site|residual|primary|secondary|",
                                   "undeveloped|small acreage|solar|trailer|",
                                   "tower|well site|non cauv"))) |>
    pull(Property_ID) |>
    unique()
}

# ---- check --------------------------------------------------------------

# The soils of each parcel at one table's values
price <- function(soils, table_year) {
  soils |>
    left_join(filter(cauv, table == table_year), by = "id") |>
    mutate(rate = case_when(use == "farmed"       ~ cropland,
                            use == "woods"        ~ woodland,
                            use == "conservation" ~ 230,
                            TRUE                  ~ 0)) |>
    select(-table, -cropland, -woodland)
}

# Work out the value the county seems to have used for each farmed soil. Take a
#  parcel's CAUV, take away its other soils, and divide by the acres of this
#  one. If most parcels give the same answer, that's the value used. Start from
#  ODT's values, and repeat, because one wrong soil also hides others.
find_values <- function(priced, values) {
  rates <- priced |>
    filter(use == "farmed") |>
    distinct(symbol, odt = rate) |>
    mutate(used = odt, parcels = NA_integer_, agree = NA_real_)
  for (round in 1:4) {
    now <- priced |>
      left_join(select(rates, symbol, used), by = "symbol") |>
      mutate(rate = if_else(use == "farmed", used, rate))
    found <- now |>
      group_by(parcel) |>
      mutate(total = sum(acres * rate), farmed = sum(acres[use == "farmed"])) |>
      ungroup() |>
      filter(use == "farmed", !is.na(total), acres >= 4, acres / farmed > 0.3) |>
      inner_join(values, by = "parcel") |>
      left_join(select(rates, symbol, odt), by = "symbol") |>
      mutate(implied = (cauv - (total - acres * rate)) / acres) |>
      group_by(symbol) |>
      summarise(parcels = n(),
                used = as.numeric(names(which.max(table(round(implied, -1))))),
                agree = mean(abs(implied - used) <= 12),
                agree_odt = mean(abs(implied - first(odt)) <= 12),
                odt = first(odt)) |>
      filter(parcels >= 8, agree >= 0.35, agree > 2 * agree_odt,
             abs(used - odt) >= 20)
    rates <- rates |>
      rows_update(select(found, symbol, used, parcels, agree), by = "symbol")
  }
  filter(rates, symbol %in% found$symbol)
}

results <- map(counties, function(x) {
  soils  <- read_soils(x)
  market <- read_market(x)
  values <- read_csv(paste0(county_dir, "/", x, "/values.csv.gz"),
                     col_types = "cnn")
  farmed_acres <- soils |>
    filter(use == "farmed") |>
    count(symbol, wt = acres, name = "acres")
  tested <- soils |>
    filter(!parcel %in% market) |>
    group_by(parcel) |>
    filter(sum(acres) > 5) |>
    ungroup()
  years <- filter(tables, county == x)

  # How well every year fits
  fit <- pmap(years, function(year, table, odt_total, ...) {
    this_year <- values[values$year == year, c("parcel", "cauv")]
    last_year <- values[values$year == year - 1, c("parcel", "cauv")]
    old_table <- years$table[match(year - 1, years$year)]
    if (nrow(this_year) == 0) return(NULL)
    expected <- price(tested, table) |>
      group_by(parcel) |>
      summarise(expected = sum(acres * rate))
    compared <- inner_join(expected, this_year, by = "parcel") |>
      filter(!is.na(expected), expected > 0) |>
      mutate(ratio = cauv / expected)
    both <- inner_join(this_year, last_year, by = "parcel")
    kept <- NA
    # With a new table, did the parcels it should have changed really change?
    changing <- NULL
    if (!is.na(old_table) && old_table != table) {
      changing <- price(tested, old_table) |>
        group_by(parcel) |>
        summarise(before = sum(acres * rate)) |>
        inner_join(expected, by = "parcel") |>
        filter(before > 0, abs(expected / before - 1) > 0.05) |>
        inner_join(both, by = "parcel")
      # How much more all the parcels that kept their old value are worth than
      #  with the new table, in millions. This includes parcels with homesites.
      kept <- inner_join(
        price(soils, old_table) |>
          group_by(parcel) |>
          summarise(before = sum(acres * rate, na.rm = TRUE)),
        price(soils, table) |>
          group_by(parcel) |>
          summarise(after = sum(acres * rate, na.rm = TRUE)), by = "parcel") |>
        inner_join(filter(both, cauv.x == cauv.y), by = "parcel") |>
        summarise(kept = sum(before - after) / 1e6) |>
        pull(kept)
    }
    tibble(county = x, year, table, parcels = nrow(compared),
           within_2pc = round(mean(abs(compared$ratio - 1) < 0.02), 2),
           median_ratio = round(median(compared$ratio), 3),
           total_ratio = round(sum(compared$cauv) / sum(compared$expected), 3),
           unchanged = if (nrow(both) > 0) {
             round(mean(both$cauv.x == both$cauv.y), 2) } else NA,
           should_change = if (is.null(changing)) NA else nrow(changing),
           stayed_same = if (is.null(changing)) NA else
             round(mean(changing$cauv.x == changing$cauv.y), 2),
           kept_millions = round(kept, 1),
           recorded_total = round(sum(this_year$cauv) / 1e6, 1),
           odt_total = round(odt_total, 1))
  }) |>
    bind_rows()

  # The value used for each soil, in the first year of each table, and in years
  #  when the county changed most of its parcels without a new table
  check_years <- fit |>
    filter(year == table | unchanged < 0.5) |>
    select(year, table)
  soil_values <- pmap(check_years, function(year, table) {
    find_values(price(tested, table), values[values$year == year, ]) |>
      mutate(county = x, year = year, table = table)
  }) |>
    bind_rows()
  # The soils with the same name that ODT gives the value that was used
  if (nrow(soil_values) > 0) {
    soil_values <- soil_values |>
      left_join(farmed_acres, by = "symbol") |>
      left_join(filter(soil_match, county == x), by = c("county", "symbol")) |>
      filter(farmable != "too steep") |>
      mutate(same_value = pmap_chr(list(symbol, soil, table, used),
                                   function(this, name, table_year, value) {
        soil_match |>
          filter(county == x, word(soil, 1) == word(name, 1),
                 symbol != this) |>
          inner_join(filter(cauv, table == table_year, cropland == value),
                     by = "id") |>
          pull(symbol) |>
          paste(collapse = " ")
      }))
  }

  # Parcels that are at least 93% one farmed soil
  one_soil <- tested |>
    group_by(parcel) |>
    mutate(all_acres = sum(acres)) |>
    ungroup() |>
    filter(use == "farmed", acres / all_acres > 0.93) |>
    inner_join(values, by = "parcel", relationship = "many-to-many") |>
    inner_join(check_years, by = "year") |>
    inner_join(cauv, by = c("id", "table")) |>
    group_by(county, year, symbol, soil, odt = cropland) |>
    summarise(parcels = n(),
              typical = median(cauv / all_acres),
              most_common = as.numeric(names(which.max(
                table(round(cauv / all_acres, -1))))), .groups = "drop") |>
    filter(parcels >= 5) |>
    mutate(typical = round(typical))

  list(fit = fit, soil_values = soil_values, one_soil = one_soil)
})

parcel_check <- map(results, "fit") |> bind_rows() |> arrange(county, year)
soil_values <- map(results, "soil_values") |>
  bind_rows() |>
  transmute(county, year, table, symbol, soil, acres = round(acres), parcels,
            agree = round(agree, 2), odt, used, difference = used - odt,
            total_millions = round(difference * acres / 1e6, 2), same_value) |>
  arrange(county, symbol, year)
one_soil <- map(results, "one_soil") |>
  bind_rows() |>
  arrange(county, symbol, year)

write_csv(parcel_check, "3-proj/parcel_check.csv")
write_csv(soil_values, "3-proj/parcel_soil_values.csv")
write_csv(one_soil, "3-proj/parcel_one_soil.csv")

# ---- show ---------------------------------------------------------------

options(width = 200)
cat("\nUpdates since 2012 where most parcels that should have changed didn't:\n")
filter(parcel_check, stayed_same > 0.5) |> as.data.frame() |> print()
cat("\nYears with no new table when most parcels changed:\n")
filter(parcel_check, year != table, unchanged < 0.5) |>
  as.data.frame() |> print()
cat("\nLorain:\n")
filter(parcel_check, county == "lorain") |> as.data.frame() |> print()
cat("\nSoils with another value, $1 million or more:\n")
soil_values |>
  filter(abs(total_millions) >= 1) |>
  arrange(desc(abs(total_millions))) |>
  mutate(soil = str_trunc(soil, 40)) |>
  as.data.frame() |>
  print()
