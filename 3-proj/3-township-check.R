# Did each county use ODT's CAUV for each soil?
# Run 0-data/0-townships.R and 1-tidy/1-tidy-soil-match.R first.
#
# County auditors enter ODT's soil values into their own systems. This script
#  looks for soils that may have been given a different value. It compares how
#  much each township's CAUV per acre rose when a county got a new soil table
#  with how much ODT's tables say it should have. Anything that's the same in
#  both years, such as homesites, mostly cancels out. If one soil has the wrong
#  value, townships with more of that soil fall short (or go over) by more.
#
# A flag is a reason to ask, not proof. A soil map that changed, homesites that
#  were reappraised, or a soil that's found alongside the real problem can all
#  look the same. So where an auditor's own value is available, it's shown too,
#  with its actual difference from ODT's (actual_off_by). The results are
#  explained in county-soil-values.md.
#
# It writes:
#  - 3-proj/township_check.csv, the soil that fits best in each county and year
#  - 3-proj/township_gaps.csv, how far each county's totals are from what the
#    soils say to expect, whatever the reason
#  - 3-proj/wyandot_townships.csv, the townships behind Wyandot's 2025 result

# ---- start --------------------------------------------------------------

library("tidyverse")

cauv <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  select(id, year, cropland, woodland)
soil_match <- read_csv("1-tidy/soils/soil_match.csv", guess_max = Inf)
reported <- read_csv("0-data/soils/township_cauv.csv", guess_max = Inf) |>
  mutate(per_acre = cauv / acres)
soils <- read_csv("0-data/soils/raw/parcels/township_soils.csv", guess_max = Inf) |>
  left_join(soil_match |>
              distinct(mukey, .keep_all = TRUE) |>
              select(mukey, musym, id),
            by = "mukey")

# Only use townships where the mapped parcels and ODT's acres roughly agree
usable <- soils |>
  count(county, township, wt = acres, name = "mapped") |>
  inner_join(filter(reported, year == 2025), by = c("county", "township")) |>
  filter(between(mapped / acres, 0.85, 1.18))
soils <- semi_join(soils, usable, by = c("county", "township"))

# Each reappraisal or update since 2018, with the one before it
updates <- read_csv("0-data/odt/pd32.csv", show_col_types = FALSE) |>
  filter(!is.na(appraisal), county %in% soils$county) |>
  arrange(county, year) |>
  mutate(before = lag(year), .by = county) |>
  filter(year >= 2018, !is.na(before)) |>
  select(county, year, before)

# ---- auditors -----------------------------------------------------------

# The auditors' own values, from lists they publish and from parcel records
auditors <- bind_rows(
  read_csv("0-data/soils/offline/county_auditor_values.csv",
           show_col_types = FALSE) |>
    transmute(county = str_to_lower(county), symbol = str_to_lower(musym),
              year, rate = cropland),
  read_csv("0-data/soils/county_soil_use.csv", guess_max = Inf) |>
    filter(use == "cropland") |>
    transmute(county, symbol = str_to_lower(symbol), year = value_year, rate)
) |>
  filter(!is.na(rate)) |>
  distinct(county, symbol, year, .keep_all = TRUE)

# ---- functions ----------------------------------------------------------

# The value of each piece of land in one of ODT's tables. Land use 3 is woods
#  and other land that isn't farmed. Soils that aren't in the table are 0.
odt_value <- function(land, table_year) {
  table <- filter(cauv, year == table_year)
  row   <- match(land$id, table$id)
  value <- if_else(land$use == 3, table$woodland[row], table$cropland[row])
  coalesce(value, 0)
}

# Each township's actual rise and the rise that the values say to expect.
#  `land` needs the columns value_before and value_after.
compare_townships <- function(land, county_wanted, year_wanted) {
  expected <- land |>
    group_by(township) |>
    summarise(expected_before = weighted.mean(value_before, acres),
              expected_after  = weighted.mean(value_after, acres),
              mapped = sum(acres))
  reported |>
    filter(county == county_wanted,
           year %in% c(year_wanted - 1, year_wanted)) |>
    mutate(when = if_else(year == year_wanted, "after", "before")) |>
    select(township, when, acres, per_acre) |>
    pivot_wider(names_from = when, values_from = c(acres, per_acre)) |>
    inner_join(expected, by = "township") |>
    # Leave out townships where a lot of land came or went
    filter(abs(acres_after / acres_before - 1) < 0.1) |>
    mutate(rise = per_acre_after - per_acre_before,
           expected_rise = expected_after - expected_before,
           difference = rise - expected_rise)
}

# Add each township's share of land that's farmed and has the chosen soil
add_share <- function(townships, land, chosen) {
  has_soil <- land |>
    filter(use < 3, id %in% chosen) |>
    count(township, wt = acres, name = "soil_acres")
  townships |>
    left_join(has_soil, by = "township") |>
    mutate(share = coalesce(soil_acres, 0) / mapped)
}

# How far off is a soil's value, in dollars an acre, if it alone explains the
#  differences between townships? `low` and `high` only allow for chance. They
#  don't cover the case where something else is part of the reason.
fit_soil <- function(townships, outcome = "difference") {
  line <- lm(reformulate("share", outcome), townships, weights = mapped)
  range <- confint(line)["share", ]
  tibble(off_by = coef(line)[["share"]], low = range[[1]], high = range[[2]],
         p = summary(line)$coefficients["share", 4],
         explained = summary(line)$r.squared)
}

# ---- check --------------------------------------------------------------

check_update <- function(county, year, before) {
  land <- soils[soils$county == county, ]
  land$value_before <- odt_value(land, before)
  land$value_after  <- odt_value(land, year)
  townships <- compare_townships(land, county, year)
  if (nrow(townships) < 9) return(NULL)
  
  # Try each soil that covers a fair amount of land in at least 3 townships
  candidates <- land |>
    filter(use < 3, !is.na(id)) |>
    summarise(acres = sum(acres), odt_before = first(value_before),
              odt_after = first(value_after), .by = id) |>
    filter(acres > 0.008 * sum(townships$mapped))
  
  map(candidates$id, function(chosen) {
    with_share <- add_share(townships, land, chosen)
    if (sum(with_share$share > 0.002) < 3) return(NULL)
    # Did the gap exist before the update, or only after it?
    levels <- mutate(with_share,
                     gap_before = per_acre_before - expected_before,
                     gap_after  = per_acre_after - expected_after)
    fit_soil(with_share) |>
      mutate(id = chosen, townships = nrow(with_share),
             gap_before = fit_soil(levels, "gap_before")$off_by,
             gap_after  = fit_soil(levels, "gap_after")$off_by)
  }) |>
    bind_rows() |>
    inner_join(candidates, by = "id") |>
    mutate(county = county, year = year, .before = 1)
}

tests <- pmap(updates, check_update) |>
  bind_rows()

# With this many tests, some look unusual by luck. Dividing the usual 5% by the
#  number of tests makes even one false flag from luck unlikely. It doesn't
#  protect against other causes, such as homesites: of the seven flags that
#  could be compared with the auditor's value, three were wrong.
best <- tests |>
  slice_min(p, by = c(county, year)) |>
  mutate(flagged = p < 0.05 / nrow(tests))

# The auditor's value, from the map symbol with the most of this soil that has
#  one
auditor_values <- soils |>
  filter(use < 3) |>
  count(county, id, symbol = str_to_lower(musym), wt = acres) |>
  inner_join(auditors, by = c("county", "symbol"),
             relationship = "many-to-many") |>
  slice_max(n, by = c(county, id, year), with_ties = FALSE) |>
  select(county, year, id, auditor = rate)

results <- best |>
  left_join(auditor_values, by = c("county", "year", "id")) |>
  arrange(p) |>
  mutate(across(c(off_by, low, high, gap_before, gap_after, acres), round),
         explained = round(explained, 2), p = signif(p, 2),
         # How far the auditor's value really is from ODT's. off_by is only
         #  what the township totals suggest, so the two can differ.
         actual_off_by = auditor - odt_after) |>
  select(county, year, id, townships, acres, odt_before, odt_after, auditor,
         actual_off_by, off_by, low, high, explained, p, gap_before, gap_after,
         flagged)
write_csv(results, "3-proj/township_check.csv")

cat(nrow(tests), "tests in", n_distinct(tests$county), "counties and",
    nrow(best), "updates. Flagged:\n")
results |>
  filter(flagged) |>
  select(-flagged, -townships) |>
  as.data.frame() |>
  print()

# ---- gaps ---------------------------------------------------------------

# Leave the soils aside: where are the totals furthest from what ODT's tables
#  say to expect, whatever the reason? For each update, compare the actual rise
#  with the expected one, and look for signs of the usual causes.
measure_gap <- function(county, year, before) {
  land <- soils[soils$county == county, ]
  land$value_before <- odt_value(land, before)
  land$value_after  <- odt_value(land, year)
  compared <- compare_townships(land, county, year) |>
    # What the total had before the update that the soils don't explain. Most of
    #  it is homesites and other land at market price.
    mutate(extra_before = per_acre_before - expected_before)
  if (nrow(compared) < 9) return(NULL)
  worst <- slice_max(compared, abs(difference), n = 1, with_ties = FALSE)
  # Homesites are reappraised too. If they're the reason, the townships that had
  #  the most of them before should have the biggest gaps.
  homesites <- cov.wt(select(compared, extra_before, difference),
                      compared$mapped, cor = TRUE)$cor[1, 2]
  # All of the county's townships, with the ones that lost or gained land
  all <- reported |>
    filter(.data$county == .env$county,
           .data$year %in% c(.env$year - 1, .env$year)) |>
    summarise(across(c(acres, cauv, market_value), sum), .by = year) |>
    arrange(year)
  tibble(county, year, townships = nrow(compared),
         expected_rise = weighted.mean(compared$expected_rise,
                                       compared$mapped),
         rise = weighted.mean(compared$rise, compared$mapped),
         gap = rise - expected_rise,
         furthest = worst$township, furthest_gap = worst$difference,
         extra_before = weighted.mean(compared$extra_before,
                                      compared$mapped),
         follows_extra = homesites,
         acres_change = all$acres[2] / all$acres[1] - 1,
         market_change = all$market_value[2] / all$market_value[1] - 1)
}

gaps <- pmap(updates, measure_gap) |>
  bind_rows() |>
  mutate(way_off = abs(gap) > 150 | abs(furthest_gap) > 300) |>
  arrange(desc(abs(gap))) |>
  mutate(across(c(expected_rise, rise, gap, furthest_gap, extra_before), round),
         across(c(follows_extra, acres_change, market_change),
                function(x) round(x, 3)))
write_csv(gaps, "3-proj/township_gaps.csv")
cat("\nUpdates where the totals are way off:", sum(gaps$way_off), "of",
    nrow(gaps), "\n")
gaps |>
  filter(way_off) |>
  select(-way_off) |>
  as.data.frame() |>
  print()

# ---- worth --------------------------------------------------------------

# Is a flag worth anything? The script tries many soils and keeps the one that
#  fits best, so some will fit for other reasons. Compare the flagged soils with
#  all the others where the auditor's value is known: how often is the auditor's
#  value really different from ODT's? (Differences of $10 are rounding.)
known <- tests |>
  inner_join(auditor_values, by = c("county", "year", "id")) |>
  left_join(select(best, county, year, id, flagged),
            by = c("county", "year", "id")) |>
  mutate(flagged = coalesce(flagged, FALSE),
         different = abs(auditor - odt_after) > 10)
cat("\nSoils where the auditor's value is known:\n")
known |>
  summarise(soils = n(), share_different = round(mean(different), 3),
            different = sum(different), .by = flagged) |>
  as.data.frame() |>
  print()
known |>
  filter(different) |>
  mutate(difference = auditor - odt_after) |>
  select(county, year, id, acres, difference, flagged) |>
  arrange(desc(abs(difference * acres))) |>
  as.data.frame() |>
  print()

# ---- wyandot ------------------------------------------------------------

# Wyandot's auditor publishes a value for every soil, so use those in place of
#  ODT's. If the shortfall on flat Blount soil were a different value on the
#  list, this would make it go away.
use_auditor <- function(land, table_year) {
  own <- filter(auditors, county == "wyandot", year == table_year)
  listed <- own$rate[match(str_to_lower(land$musym), own$symbol)]
  odt <- odt_value(land, table_year)
  if_else(land$use < 3, coalesce(listed, odt), odt)
}

wyandot_soils <- filter(soils, county == "wyandot")
wyandot <- function(year, before, chosen) {
  land <- wyandot_soils
  land$value_before <- use_auditor(land, before)
  land$value_after  <- use_auditor(land, year)
  compare_townships(land, "wyandot", year) |>
    add_share(land, chosen)
}
flat_blount <- "BLOUNTSIL0-2SSWP"
milford     <- "MILFORDSICL0-2SVP"

cat("\nWyandot with the auditor's own values. Milford in 2022:\n")
print(as.data.frame(fit_soil(wyandot(2022, 2019, milford))), digits = 3)
cat("Flat Blount in 2025:\n")
blount <- wyandot(2025, 2022, flat_blount)
stopifnot(nrow(blount) == 13)
print(as.data.frame(fit_soil(blount)), digits = 3)

# How well does each possible value for flat Blount fit? The list and ODT have
#  $2,710 for 2025, and the 2022 value was $1,950. Three farm parcels looked up
#  on the auditor's website in December 2026 have $1,820, which is the list's
#  value for another soil (Bennington silt loam, 2 to 6% slopes).
cat("\nLeftover error in dollars an acre, if flat Blount got this value:\n")
map(c(2710, 2100, 1950, 1820, 1710), function(value) {
  left <- blount$difference - (value - 2710) * blount$share
  left <- left - weighted.mean(left, blount$mapped)
  tibble(value, error = round(sqrt(weighted.mean(left^2, blount$mapped))))
}) |>
  bind_rows() |>
  as.data.frame() |>
  print()

blount_acres <- sum(blount$soil_acres, na.rm = TRUE)
cat("\nFarmed flat Blount in CAUV: ", round(blount_acres), " acres. ",
    "At $1,820 the total is $",
    round(blount_acres * (2710 - 1820) / 1e6), " million lower.\n", sep = "")

# One of those parcels also has sloped Blount soil, at $3,020. The list and ODT
#  have $2,420. Do the townships show that too? Fit both soils at once.
sloped <- wyandot(2025, 2022, "BLOUNTSIL2-4SSWP") |>
  select(township, sloped_share = share, sloped_acres = soil_acres)
both <- left_join(blount, sloped, by = "township")
both_fit <- lm(difference ~ share + sloped_share, both, weights = mapped)
cat("\nFlat (share) and sloped Blount together:\n")
print(cbind(off_by = coef(both_fit), confint(both_fit)), digits = 3)
cat("Farmed sloped Blount in CAUV: ",
    round(sum(both$sloped_acres, na.rm = TRUE)), " acres\n", sep = "")

blount |>
  arrange(share) |>
  transmute(township, acres = mapped, flat_blount = round(share, 3),
            per_acre_2024 = per_acre_before, per_acre_2025 = per_acre_after,
            rise, expected_rise, difference) |>
  mutate(across(c(acres, per_acre_2024:difference), round)) |>
  write_csv("3-proj/wyandot_townships.csv")
