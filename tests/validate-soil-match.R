# Check the match between NRCS's soil maps and ODT's CAUV table
# Run 1-tidy/1-tidy-soil-match.R first.
#
# There are five checks:
#   1. County auditors look up their own soils in ODT's table. Six publish the
#      values they use for each symbol on their soil map. How many are the same?
#   2. NRCS has its own productivity index for most map units, and it's the
#      same index ODT uses. Does it agree with the matched soil's?
#   3. Twenty-four auditors publish the value and acres of every soil line on
#      every CAUV parcel (0-data/0-county-soils.R). On how many acres is it the same?
#   4. ODT reports the CAUV and acres of enrolled farmland for every county. Is the
#      average value close to what the matched soils give?
#   5. Laying the CAUV parcels over NRCS's soil map gives the acres of each soil
#      in CAUV (0-data/0-cauv-parcels.R). Are they close to the auditors' acres?
#
# The script fails if any of the first three drops below 90 percent. The last
#  two are only for looking at. ODT's totals include homesites, which aren't
#  priced by their soils (see county-cauv.md), and parcels change from year to
#  year.

# ---- start --------------------------------------------------------------

library("tidyverse")

soil_match <- read_csv("1-tidy/soils/soil_match.csv", guess_max = Inf)
cauv       <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf)

# ---- auditors -----------------------------------------------------------

# Copied from the auditors' websites in December 2026:
#   Ashtabula "CAUV Soil Type Values Over the Years 2011-2026"
#   Seneca    "2017 CAUV and woodland values"
#   Williams  "Chart of CAUV Values by Soil Types" (2015)
#   Wyandot   "2025 Historical CAUV Rates"
#   Hancock   "Soil Values From 2007 Through 2022". It lists Blg1A1 twice. The
#             second has the values of Blg1B1, so it's saved as that.
#   Stark     "2024 Stark County Soils"
#   Crawford  A slide in the auditor's 2024 CAUV presentation, with ten soils.
#             That's too few to pass or fail, so it's only printed.
# Hancock's 2016 values are all about 2 percent below ODT's table. We don't know
#  why. Its 2019 and 2022 values match.
auditors <- read_csv("0-data/soils/offline/county_auditor_values.csv",
                     show_col_types = FALSE)

auditor_check <- auditors |>
  # Seneca and Stark write their symbols in capitals
  mutate(symbol = str_to_lower(musym)) |>
  inner_join(soil_match |>
               filter(farmable %in% c("cropland", "pasture or woodland")) |>
               mutate(symbol = str_to_lower(musym)) |>
               select(county, symbol, muname, match, id),
             by = c("county", "symbol"), relationship = "many-to-many") |>
  inner_join(cauv |> select(id, year, our_cropland = cropland),
             by = c("id", "year")) |>
  mutate(same = cropland == our_cropland)

auditor_summary <- auditor_check |>
  group_by(county, year) |>
  summarise(soils = n(), same = mean(same), .groups = "drop")
print(auditor_summary, n = 40)

cat("\nDifferences in each county's newest list:\n")
auditor_check |>
  group_by(county) |>
  filter(year == max(year), !same) |>
  ungroup() |>
  select(county, musym, muname, cauv_soil = id, auditor = cropland,
         ours = our_cropland) |>
  as.data.frame() |>
  print()

# ---- productivity-index -------------------------------------------------

index_check <- soil_match |>
  filter(farmable == "cropland", !is.na(nrcs_prod_index),
         !is.na(cauv_prod_index)) |>
  mutate(off_by = abs(nrcs_prod_index - cauv_prod_index)) |>
  group_by(match) |>
  summarise(map_units = n(), same = mean(off_by == 0),
            within_3 = mean(off_by <= 3), acres = sum(acres, na.rm = TRUE))
cat("\nNRCS's productivity index against the matched CAUV soil's:\n")
print(index_check)

# ---- parcel-records -----------------------------------------------------

county_soils <- read_csv("0-data/soils/county_soil_use.csv", guess_max = Inf)

record_check <- county_soils |>
  filter(use %in% c("cropland", "pasture", "woodland"), !is.na(rate)) |>
  left_join(soil_match |>
              transmute(county = str_to_lower(county),
                        symbol = str_to_upper(musym), muname, id, match,
                        farmable) |>
              distinct(county, symbol, .keep_all = TRUE),
            by = c("county", "symbol")) |>
  left_join(select(cauv, id, value_year = year, cropland, woodland),
            by = c("id", "value_year")) |>
  # ODT has valued pasture the same as woods since the 2026 table
  mutate(like_woods = use == "woodland" | (use == "pasture" & value_year >= 2026),
         ours = if_else(like_woods, woodland, cropland),
         # Farmed land that's too steep for the table gets the lowest value
         ours = if_else(farmable == "too steep" & !like_woods, 350, ours),
         # The rates are worked out from rounded values, so allow $10
         same = abs(rate - ours) <= 10)

record_summary <- record_check |>
  group_by(county, value_year, use) |>
  # Auditors still use some map symbols that NRCS has replaced
  summarise(acres_total = sum(acres),
            symbol_found = sum(acres[!is.na(same)]) / acres_total,
            same = sum(acres[same %in% TRUE]) / sum(acres[!is.na(same)]),
            .groups = "drop") |>
  mutate(across(c(symbol_found, same), function(x) round(x, 3)))
cat("\nShare of acres with the auditor's own value, from parcel records:\n")
print(as.data.frame(record_summary))
write_csv(record_summary, "tests/validate-soil-match-records.csv")

cropland_same <- record_check |>
  filter(use == "cropland", !is.na(same)) |>
  summarise(same = weighted.mean(same, acres), acres = sum(acres))
cat("\nAll cropland: the same on ", round(100 * cropland_same$same, 1),
    "% of ", format(round(cropland_same$acres), big.mark = ","), " acres\n",
    sep = "")

cat("\nThe biggest differences on cropland:\n")
record_check |>
  filter(use == "cropland", !same) |>
  arrange(desc(acres)) |>
  head(12) |>
  select(county, symbol, muname, cauv_soil = id, acres, auditor = rate, ours) |>
  as.data.frame() |>
  print()

# ---- counties -----------------------------------------------------------

pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE)

# Each county's values are from its last reappraisal or update
last_update <- pd32 |>
  filter(!is.na(appraisal)) |>
  group_by(county) |>
  summarise(value_year = max(year))

# The average value of farmed land, using the table each county used. Farmed land
#  that's too steep for the table gets the lowest value.
farmed <- soil_match |>
  filter(farmable %in% c("cropland", "pasture or woodland", "too steep")) |>
  mutate(county = str_to_lower(county),
         farmed = acres_cropped + acres_hay_pasture) |>
  select(county, farmable, id, farmed) |>
  inner_join(last_update, by = "county") |>
  inner_join(select(cauv, id, value_year = year, cropland, woodland),
             by = c("id", "value_year")) |>
  mutate(cropland = if_else(farmable == "too steep", 350, cropland)) |>
  group_by(county, value_year) |>
  summarise(farmed_acres  = sum(farmed),
            average_value = weighted.mean(cropland, farmed),
            wood_value    = weighted.mean(woodland, farmed), .groups = "drop")

# Farms also enroll their woods. Count any enrolled acres beyond the farmed ones
#  as woodland. Taxable value is 35 percent of CAUV.
county_check <- pd32 |>
  filter(year == max(year)) |>
  inner_join(farmed, by = "county") |>
  mutate(reported  = cauv / 0.35 / acres_cauv,
         farm_part = pmin(farmed_acres / acres_cauv, 1),
         ours      = farm_part * average_value + (1 - farm_part) * wood_value,
         ratio     = ours / reported) |>
  select(county, value_year, acres_cauv, farmed_acres, reported, ours, ratio)

cat("\nAverage CAUV per enrolled acre by county, tax year ", max(pd32$year),
    ":\n", sep = "")
county_check |>
  summarise(counties = n(), correlation = cor(reported, ours),
            middle_ratio = median(ratio),
            within_10_percent = mean(abs(ratio - 1) <= 0.1),
            within_20_percent = mean(abs(ratio - 1) <= 0.2),
            state_reported = weighted.mean(reported, acres_cauv),
            state_ours = weighted.mean(ours, acres_cauv)) |>
  as.data.frame() |>
  print()
write_csv(county_check |> mutate(across(where(is.numeric),
                                        function(x) round(x, 3))),
          "tests/validate-soil-match-counties.csv")

# ---- parcel-map ---------------------------------------------------------

# Only counties that mark nearly all of their CAUV parcels on the state's map
marked <- read_csv("0-data/soils/cauv_parcel_soils.csv", guess_max = Inf) |>
  mutate(mapped = acres_cropped + acres_hay_pasture + acres_other,
         mapped_farmed = acres_cropped + acres_hay_pasture) |>
  left_join(soil_match |>
              distinct(mukey, .keep_all = TRUE) |>
              transmute(mukey, symbol = str_to_upper(musym)), by = "mukey") |>
  summarise(across(c(mapped, mapped_farmed), sum), .by = c(county, symbol)) |>
  inner_join(pd32 |> filter(year == max(year)) |> select(county, acres_cauv),
             by = "county") |>
  filter(between(sum(mapped) / acres_cauv, 0.8, 1.2), .by = county)

map_check <- county_soils |>
  mutate(symbol = str_to_upper(symbol)) |>
  summarise(recorded = sum(acres),
            recorded_farmed = sum(acres[use %in% c("cropland", "pasture")]),
            .by = c(county, symbol)) |>
  # Soils that the auditor and NRCS have under the same symbol
  inner_join(marked, by = c("county", "symbol"))

cat("\nAcres of each soil in CAUV, map against parcel records, for soils with",
    "more\n than 1,000 acres:\n")
bind_rows(
  `all land`    = transmute(map_check, county, recorded, mapped),
  `farmed land` = transmute(map_check, county, recorded = recorded_farmed,
                            mapped = mapped_farmed),
  .id = "land") |>
  filter(recorded > 1000) |>
  summarise(counties = n_distinct(county), soils = n(),
            middle_difference = median(abs(mapped / recorded - 1)),
            within_10_percent = mean(abs(mapped / recorded - 1) <= 0.1),
            .by = land) |>
  as.data.frame() |>
  print(digits = 2)

# How much of the CAUV land is farmed, from satellites and from the auditors
farmed_share <- read_csv("0-data/soils/county_cauv_parts.csv") |>
  filter(!use %in% c("homesite", "other land")) |>
  summarise(auditor = sum(acres[use %in% c("cropland", "pasture", "farmed")]) /
              sum(acres), .by = county) |>
  inner_join(summarise(marked, satellite = sum(mapped_farmed) / sum(mapped),
                       .by = county), by = "county") |>
  mutate(difference = auditor - satellite) |>
  arrange(desc(difference))
cat("\nShare of CAUV land that's farmed. Middle difference: ",
    round(median(farmed_share$difference), 3), "\n", sep = "")
print(as.data.frame(farmed_share), digits = 2)

# ---- pass-or-fail -------------------------------------------------------

newest <- auditor_summary |>
  filter(soils >= 20) |>
  group_by(county) |>
  filter(year == max(year))
exact  <- filter(index_check, match == "exact")
stopifnot(min(newest$same) >= 0.9, exact$same >= 0.9,
          cropland_same$same >= 0.9)
cat("\nThe soil match passed.\n")
