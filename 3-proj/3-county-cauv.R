# How much of each county's CAUV total comes from its soils?
# Run 0-data/0-county-soils.R, 0-data/0-cauv-parcels.R and
#  1-tidy/1-tidy-soil-match.R first.
#
# ODT reports the total CAUV of every county (pd32), but the total includes
#  homesites, which are valued at market price. Twenty-five counties publish
#  records that separate the two (0-data/0-county-soils.R). This script
#  estimates the value of the soils alone in the other 63, and tests the
#  estimate on those 25.
#
# It writes 3-proj/county_cauv.csv, with one row for each county, and
#  3-proj/county_cauv_history.csv, a second look at how much land is farmed. It
#  also writes 3-proj/county_cauv_updates.csv, which compares each county's
#  change in every reappraisal and update with the change in its soils.

# ---- start --------------------------------------------------------------

library("tidyverse")

soil_match   <- read_csv("1-tidy/soils/soil_match.csv", guess_max = Inf)
cauv         <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf)
county_parts <- read_csv("0-data/soils/county_cauv_parts.csv")
parcel_soils <- read_csv("0-data/soils/cauv_parcel_soils.csv", guess_max = Inf)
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

# What the 25 counties' records say: the share of enrolled land that's farmed,
#  and the value of the soils per enrolled acre
recorded <- county_parts |>
  filter(!use %in% c("homesite", "other land")) |>
  group_by(county, value_year) |>
  summarise(soil_acres   = sum(acres),
            farmed_share = sum(acres[use %in% c("cropland", "pasture", "farmed")]) /
              soil_acres,
            soil_value   = sum(value) / soil_acres, .groups = "drop")

# ---- soils --------------------------------------------------------------

land <- soil_match |>
  mutate(county = str_to_lower(county),
         farmed = acres_cropped + acres_hay_pasture,
         not_farmed = pmax(acres - farmed, 0)) |>
  select(county, mukey, farmable, id, farmed, not_farmed)

# The land inside CAUV parcels, for the counties that mark them on the state's
#  parcel map (0-data/0-cauv-parcels.R). Use a county only if its marked parcels
#  add up to about the acres that ODT reports.
parcel_land <- parcel_soils |>
  group_by(county) |>
  mutate(mapped = sum(acres_cropped + acres_hay_pasture + acres_other)) |>
  ungroup() |>
  inner_join(select(enrolled, county, acres), by = "county") |>
  filter(between(mapped / acres, 0.8, 1.2)) |>
  left_join(distinct(select(soil_match, mukey, farmable, id), mukey,
                     .keep_all = TRUE), by = "mukey") |>
  transmute(county, mukey, farmable, id, mapped,
            farmed = acres_cropped + acres_hay_pasture,
            not_farmed = acres_other)

# The average value of the land that satellites see as farmed, and of the rest as
#  woods, for each county and table. The two are averaged over different land:
#  in southern Ohio the farms are in the valleys and the woods are on the hills,
#  which are worth much less. (Tables from 2024 on have one value for all woods.)
average_value <- function(data) {
  data |>
    filter(farmable %in% c("cropland", "pasture or woodland", "too steep")) |>
    inner_join(select(cauv, id, value_year = year, cropland, woodland),
               by = "id", relationship = "many-to-many") |>
    # ODT's older tables have no value for a few soils
    filter(!is.na(cropland), !is.na(woodland)) |>
    mutate(cropland = if_else(farmable == "too steep", 350, cropland)) |>
    group_by(county, value_year) |>
    summarise(farmed_acres = sum(farmed),
              farmed_value = weighted.mean(cropland, farmed),
              wooded_value = weighted.mean(woodland, not_farmed),
              .groups = "drop")
}

county_soils <- average_value(land) |>
  inner_join(enrolled, by = "county") |>
  # How much of the county's land is in CAUV
  left_join(land |>
              filter(farmable != "not soil") |>
              group_by(county) |>
              summarise(enrolled_share = sum(farmed + not_farmed)),
            by = "county") |>
  mutate(enrolled_share = acres / enrolled_share)

parcel_values <- average_value(parcel_land) |>
  left_join(distinct(parcel_land, county, mapped), by = "county") |>
  transmute(county, value_year, parcel_share = farmed_acres / mapped,
            parcel_farmed_value = farmed_value,
            parcel_wooded_value = wooded_value)

county_soils <- left_join(county_soils, parcel_values,
                          by = c("county", "value_year"))

# ---- enrollment ---------------------------------------------------------

# Satellites also see farmed land that isn't in CAUV, such as small farms and
#  horse pasture. The fewer acres a county has in CAUV, the more of its farmed
#  land is left out. This line, from the counties with marked parcels, gives the
#  share of farmed land that's enrolled in the counties without them.
marked <- county_soils |>
  filter(!is.na(parcel_share)) |>
  group_by(county) |>
  slice_max(value_year) |>
  ungroup() |>
  mutate(farmed_enrolled = parcel_share * acres / farmed_acres)
enrollment_line <- lm(log(farmed_enrolled) ~ log(enrolled_share), marked)
cat("Counties with marked CAUV parcels:", nrow(marked), "\n")
cat("Farmed land enrolled, where 30, 50 and 80 percent of all land is:",
    round(exp(predict(enrollment_line,
                      tibble(enrolled_share = c(0.3, 0.5, 0.8)))), 2), "\n")

county_soils <- county_soils |>
  mutate(line_share = exp(predict(enrollment_line, county_soils)) *
           farmed_acres / acres,
         # Both are estimates. The first is from the county's own CAUV parcels,
         #  and the second from the pattern in the counties that mark theirs.
         basis = if_else(is.na(parcel_share), "estimate from other counties",
                         "estimate from parcel map"),
         seen_share   = coalesce(parcel_share, line_share),
         farmed_value = coalesce(parcel_farmed_value, farmed_value),
         wooded_value = coalesce(parcel_wooded_value, wooded_value))

# Auditors count a little more land as farmed than satellites see, so the share
#  is scaled up. The scale comes from the counties with records. No county is
#  given a higher share than the highest one in the records.
estimate <- function(data, scale, highest) {
  data |>
    mutate(farmed_share = pmin(scale * seen_share, highest),
           soil_value   = farmed_share * farmed_value +
             (1 - farmed_share) * wooded_value)
}

test_counties <- county_soils |>
  inner_join(select(recorded, county, value_year, actual_share = farmed_share,
                    actual = soil_value), by = c("county", "value_year"))

best_scale <- function(data) {
  optimize(function(scale) {
    fitted <- estimate(data, scale, max(data$actual_share))
    sum((log(fitted$soil_value) - log(data$actual))^2)
  }, c(0.7, 1.4))$minimum
}

# ---- test ---------------------------------------------------------------

# Leave each county out, work out the scale from the others, and see how
#  close the estimate comes
county_test <- map(test_counties$county, function(x) {
  others <- filter(test_counties, county != x)
  estimate(filter(test_counties, county == x), best_scale(others),
           max(others$actual_share))
}) |>
  bind_rows() |>
  transmute(county, value_year, basis, actual = round(actual),
            estimate = round(soil_value), error = estimate / actual - 1,
            actual_share = round(actual_share, 2),
            farmed_share = round(farmed_share, 2))
scale   <- best_scale(test_counties)
highest <- max(test_counties$actual_share)
cat("Scale:", round(scale, 3), " Highest farmed share:", round(highest, 2), "\n")
cat("\nEstimates for the counties with records, each made without its own",
    "record:\n")
print(as.data.frame(mutate(county_test, error = round(error, 3))))
cat("Average error, either way:",
    round(100 * mean(abs(county_test$error)), 1), "percent\n")

# ---- estimate -----------------------------------------------------------

county_cauv <- county_soils |>
  inner_join(last_update, by = c("county", "value_year")) |>
  estimate(scale, highest) |>
  # Use the record where there is one for the same table
  left_join(select(recorded, county, value_year, recorded_value = soil_value,
                   recorded_share = farmed_share),
            by = c("county", "value_year")) |>
  mutate(source = if_else(is.na(recorded_value), basis, "county records"),
         soil_value = coalesce(recorded_value, soil_value),
         farmed_share = coalesce(recorded_share, farmed_share),
         reported_value = reported / acres,
         other_value = reported_value - soil_value,
         soil_share = soil_value / reported_value) |>
  transmute(county, year = latest, value_year, acres = round(acres),
            farmed_share = round(farmed_share, 2),
            reported_value = round(reported_value),
            soil_value = round(soil_value), other_value = round(other_value),
            soil_share = round(soil_share, 3), source) |>
  arrange(county)

stopifnot(nrow(county_cauv) == 88, !anyNA(county_cauv))
write_csv(county_cauv, "3-proj/county_cauv.csv")
write_csv(mutate(county_test, error = round(error, 3)),
          "3-proj/county_cauv_test.csv")

# ---- history ------------------------------------------------------------

# A second way to find the share of enrolled land that's farmed. Each new ODT
#  table changes the value of farmed land and woods by different amounts, so the
#  way a county's total has moved shows how much of each it has. Fit a line across
#  the tables since 2010: its slope is the farmed share. This works only where
#  homesites are a small part of the total, because their value rises over time too.
history <- pd32 |>
  filter(year >= 2010) |>
  arrange(county, year) |>
  group_by(county) |>
  mutate(value_year = if_else(is.na(appraisal), NA, year)) |>
  fill(value_year) |>
  group_by(county, value_year) |>
  summarise(reported = sum(cauv) / 0.35 / sum(acres_cauv), .groups = "drop") |>
  inner_join(select(county_soils, county, value_year, farmed_value,
                    wooded_value), by = c("county", "value_year")) |>
  mutate(above_woods = reported - wooded_value,
         farmed_premium = farmed_value - wooded_value) |>
  group_by(county) |>
  summarise(tables = n(),
            history_share = coef(lm(above_woods ~ farmed_premium))[[2]],
            left_over = coef(lm(above_woods ~ farmed_premium))[[1]],
            r_squared = cor(above_woods, farmed_premium)^2) |>
  left_join(select(recorded, county, recorded_share = farmed_share),
            by = "county") |>
  mutate(across(c(history_share, r_squared, recorded_share), \(x) round(x, 2)),
         left_over = round(left_over))
write_csv(history, "3-proj/county_cauv_history.csv")

cat("\nFarmed share from ODT's totals over time, against the records:\n")
history |>
  filter(!is.na(recorded_share) | county %in% c("gallia", "meigs", "pike")) |>
  as.data.frame() |>
  print()

# ---- updates ------------------------------------------------------------

# Did every county's total move when it got a new ODT table? Compare the change
#  in its CAUV per acre with the change in the estimated value of its soils.
#  Homesites are reappraised in the same years and move the total too, so only
#  large gaps mean something. The soils' values start in 2009, so the first
#  change that can be checked is the second table after that.
updates <- pd32 |>
  arrange(county, year) |>
  group_by(county) |>
  mutate(reported = cauv / 0.35 / acres_cauv,
         change = reported - lag(reported),
         change_share = reported / lag(reported) - 1,
         market = market_value / acres_cauv,
         market_share = market / lag(market) - 1) |>
  ungroup() |>
  filter(!is.na(appraisal), year >= 2009) |>
  inner_join(county_soils |>
               estimate(scale, highest) |>
               select(county, value_year, soils = soil_value),
             by = c("county", "year" = "value_year")) |>
  group_by(county) |>
  mutate(expected_change = soils - lag(soils)) |>
  ungroup() |>
  filter(!is.na(expected_change)) |>
  transmute(county, year, appraisal, acres = round(acres_cauv),
            reported_value = round(reported), soil_value = round(soils),
            other_value = round(reported - soils),
            expected_change = round(expected_change), change = round(change),
            gap = round(change - expected_change),
            change_share = round(change_share, 3),
            market_share = round(market_share, 3)) |>
  arrange(county, year)
write_csv(updates, "3-proj/county_cauv_updates.csv")

cat("\nUpdates that should have moved the total by more than 25 percent, but",
    "moved it by less than 5:\n")
updates |>
  filter(abs(expected_change) / (reported_value - change) > 0.25,
         abs(change_share) < 0.05) |>
  as.data.frame() |>
  print()

# ---- state --------------------------------------------------------------

cat("\nState, dollars per enrolled acre:\n")
county_cauv |>
  summarise(reported = weighted.mean(reported_value, acres),
            soils = weighted.mean(soil_value, acres),
            soil_share = soils / reported,
            other_total_billions = sum(other_value * acres) / 1e9,
            below_soils = sum(other_value < 0)) |>
  as.data.frame() |>
  print()
