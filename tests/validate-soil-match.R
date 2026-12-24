# Check the match between NRCS's soil maps and ODT's CAUV table
# Run 1-tidy/1-tidy-soil-match.R first.
#
# There are three checks:
#   1. County auditors look up their own soils in ODT's table. Three publish the
#      values they use for each symbol on their soil map. How many are the same?
#   2. NRCS has its own productivity index for most map units, and it's the
#      same index ODT uses. Does it agree with the matched soil's?
#   3. ODT reports the CAUV and acres of enrolled farmland for every county. Is the
#      average value close to what the matched soils give?
#
# The script fails if the first two drop below 90 percent. The third is only for
#  looking at, because ODT's county totals don't say what they include.

# ---- start --------------------------------------------------------------

library("tidyverse")

soil_match <- read_rds("1-tidy/soils/soil_match.rds")
cauv       <- read_rds("0-data/soils/cauv_soils.rds")

# ---- auditors -----------------------------------------------------------

# Copied from the auditors' websites in December 2026:
#   Ashtabula "CAUV Soil Type Values Over the Years 2011-2026"
#   Seneca    "2017 CAUV and woodland values"
#   Williams  "Chart of CAUV Values by Soil Types" (2015)
auditors <- read_csv("0-data/soils/offline/county_auditor_values.csv",
                     show_col_types = FALSE)

auditor_check <- auditors |>
  # Seneca writes its symbols in capitals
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
print(auditor_summary, n = 20)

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

# ---- counties -----------------------------------------------------------

pd32 <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE)

# Each county's values are from its last reappraisal or update
last_update <- pd32 |>
  filter(!is.na(appraisal)) |>
  group_by(county) |>
  summarise(value_year = max(year))

# The average value of farmed land, using the table each county used. Land too
#  steep for the table gets the minimum for pasture and woodland.
farmed <- soil_match |>
  filter(farmable %in% c("cropland", "pasture or woodland", "too steep")) |>
  mutate(county = str_to_lower(county),
         farmed = acres_cropped + acres_hay_pasture) |>
  select(county, farmable, id, farmed) |>
  inner_join(last_update, by = "county") |>
  inner_join(select(cauv, id, value_year = year, cropland, woodland),
             by = c("id", "value_year")) |>
  mutate(cropland = if_else(farmable == "too steep", min(woodland, na.rm = TRUE),
                            cropland)) |>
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

# ---- pass-or-fail -------------------------------------------------------

newest <- auditor_summary |> group_by(county) |> filter(year == max(year))
exact  <- filter(index_check, match == "exact")
stopifnot(min(newest$same) >= 0.9, exact$same >= 0.9)
cat("\nThe soil match passed.\n")
