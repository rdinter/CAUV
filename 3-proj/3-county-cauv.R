# How much of each county's CAUV total comes from its soils?
# Run 0-data/0-county-soils.R and 1-tidy/1-tidy-soil-match.R first.
#
# ODT reports the total CAUV of every county (pd32), but the total includes
#  homesites, which are valued at market price. Nine counties publish records that
#  separate the two (0-data/0-county-soils.R). This script estimates the value of
#  the soils alone in the other 79, and tests the estimate on those nine.
#
# It writes 3-proj/county_cauv.csv, with one row for each county.

# ---- start --------------------------------------------------------------

library("tidyverse")

soil_match   <- read_rds("1-tidy/soils/soil_match.rds")
cauv         <- read_rds("0-data/soils/cauv_soils.rds")
county_parts <- read_rds("0-data/soils/county_cauv_parts.rds")
pd32         <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE)

latest <- max(pd32$year)

# The table each county uses is from its last reappraisal or update
last_update <- pd32 |>
  filter(!is.na(appraisal)) |>
  group_by(county) |>
  summarise(value_year = max(year))

enrolled <- pd32 |>
  filter(year == latest) |>
  # Taxable value is 35 percent of CAUV
  transmute(county, acres = acres_cauv, reported = cauv / 0.35)

# ---- recorded -----------------------------------------------------------

# What the nine counties' records say: the share of enrolled land that's farmed,
#  and the value of the soils per enrolled acre
recorded <- county_parts |>
  filter(!use %in% c("homesite", "other land")) |>
  group_by(county, value_year) |>
  summarise(soil_acres   = sum(acres),
            farmed_share = sum(acres[use %in% c("cropland", "pasture")]) /
              soil_acres,
            soil_value   = sum(value) / soil_acres, .groups = "drop")

# ---- soils --------------------------------------------------------------

# The average value of the land that satellites see as farmed, and its value as
#  woods, for each county and table
county_soils <- soil_match |>
  filter(farmable %in% c("cropland", "pasture or woodland", "too steep")) |>
  mutate(county = str_to_lower(county),
         farmed = acres_cropped + acres_hay_pasture) |>
  select(county, farmable, id, farmed) |>
  inner_join(select(cauv, id, value_year = year, cropland, woodland),
             by = "id", relationship = "many-to-many") |>
  mutate(cropland = if_else(farmable == "too steep", 350, cropland)) |>
  group_by(county, value_year) |>
  summarise(farmed_acres = sum(farmed),
            farmed_value = weighted.mean(cropland, farmed),
            wooded_value = weighted.mean(woodland, farmed), .groups = "drop") |>
  inner_join(enrolled, by = "county")

# Satellites see more farmed land than is enrolled, such as lawns, horse pasture
#  and small farms. So only part of it is counted. The share comes from
#  the counties with records.
estimate <- function(data, part) {
  data |>
    mutate(farmed_share = pmin(part * farmed_acres / acres, part),
           soil_value   = farmed_share * farmed_value +
             (1 - farmed_share) * wooded_value)
}

test_counties <- county_soils |>
  inner_join(select(recorded, county, value_year, actual_share = farmed_share,
                    actual = soil_value), by = c("county", "value_year"))

best_part <- function(data) {
  optimize(function(part) {
    sum((log(estimate(data, part)$soil_value) - log(data$actual))^2)
  }, c(0.5, 1.2))$minimum
}

# ---- test ---------------------------------------------------------------

# Leave each county out, work out the share from the other eight, and see how
#  close the estimate comes
county_test <- map(test_counties$county, function(x) {
  part <- best_part(filter(test_counties, county != x))
  estimate(filter(test_counties, county == x), part)
}) |>
  bind_rows() |>
  transmute(county, value_year, actual = round(actual),
            estimate = round(soil_value), error = estimate / actual - 1,
            actual_share = round(actual_share, 2),
            farmed_share = round(farmed_share, 2))
part <- best_part(test_counties)
cat("Share of farmed land counted:", round(part, 3), "\n")
cat("\nEstimates for the counties with records, each made without its own",
    "record:\n")
print(as.data.frame(mutate(county_test, error = round(error, 3))))
cat("Average error, either way:", round(100 * mean(abs(county_test$error))),
    "percent\n")

# ---- estimate -----------------------------------------------------------

county_cauv <- county_soils |>
  inner_join(last_update, by = c("county", "value_year")) |>
  estimate(part) |>
  # Use the record where there is one for the same table
  left_join(select(recorded, county, value_year, recorded_value = soil_value),
            by = c("county", "value_year")) |>
  mutate(source = if_else(is.na(recorded_value), "estimate", "county records"),
         soil_value = coalesce(recorded_value, soil_value),
         reported_value = reported / acres,
         other_value = reported_value - soil_value,
         soil_share = soil_value / reported_value) |>
  transmute(county, year = latest, value_year, acres = round(acres),
            reported_value = round(reported_value),
            soil_value = round(soil_value), other_value = round(other_value),
            soil_share = round(soil_share, 3), source) |>
  arrange(county)

stopifnot(nrow(county_cauv) == 88, !anyNA(county_cauv))
write_csv(county_cauv, "3-proj/county_cauv.csv")
write_csv(mutate(county_test, error = round(error, 3)),
          "3-proj/county_cauv_test.csv")

cat("\nState, dollars per enrolled acre:\n")
county_cauv |>
  summarise(reported = weighted.mean(reported_value, acres),
            soils = weighted.mean(soil_value, acres),
            soil_share = soils / reported,
            other_total_billions = sum(other_value * acres) / 1e9,
            below_soils = sum(other_value < 0)) |>
  as.data.frame() |>
  print()
