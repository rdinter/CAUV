# Test the projections' ranges on past years
#
# ODT publishes a tax year's values around June of that year. Our projections
#  are made in December, about 6, 18 and 30 months before ODT publishes the next
#  three tax years. This does the same for each December since 2017: it uses
#  only the data through that year, and projects the next three tax years. About
#  half of ODT's averages should be inside the 50 percent range (mid_low to
#  mid_high), and about 95 percent inside the 95 percent range (low to high).
#
# This isn't part of automated.R. It takes about a minute. Rerun it when ODT
#  publishes a new tax year, or after changing R/cauv-simulate.R.
#
# Not quite the same as projecting for real:
#  - The data are today's, with USDA's later revisions.
#  - The harvest of that year counts as final, though USDA finalizes it in
#    January.
#  - The expected values use the latest budget, not OSU's early estimate.
#  - It's today's method, which was written after most of these years.
#  - How far off the projected tax additur could be comes from all the other
#    years, including later ones, because there are so few.
#
# Tax years 2018 and 2019 are left out. ODT was phasing in the 2017 reform, so
#  its values then don't follow from that year's inputs alone.
#
# The next tax year is an easy test. Only one price is missing, so the formula
#  itself keeps the average close (see price_limits() in R/cauv-simulate.R).
#
# Output: tests/test-range.csv, averages over ODT's soil types, dollars an acre

# ---- start --------------------------------------------------------------

source("R/cauv-formula.R")
source("R/cauv-simulate.R")

odt     <- odt_inputs()
history <- input_history()
additur <- additur_tests()
soils   <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf,
                    show_col_types = FALSE) |>
  filter(year == max(year), !is.na(cropland), !is.na(corn_base)) |>
  left_join(read_csv("3-proj/3-organic.csv", show_col_types = FALSE) |>
              select(id, org_soil), by = "id") |>
  mutate(org_soil = coalesce(org_soil, FALSE))
kinds <- soil_kinds(soils)
count_of <- soils |>
  left_join(kinds, by = c("corn_base", "soy_base", "wheat_base", "prod_index",
                          "org_soil")) |>
  count(kind)

actual <- simulated_values(kinds, mutate(odt, sim = 0) |> filter(year >= 2020)) |>
  select(kind, year, actual = value)

# ---- test ---------------------------------------------------------------

project_from <- function(newest) {
  # Prices for a crop year come out the February after
  late  <- of_crops("price")
  known <- history |>
    filter(year <= newest + 3) |>
    mutate(across(all_of(late),
                  ~ if_else(year > newest - 1, NA, .x)),
           across(-c(year, all_of(late)),
                  ~ if_else(year > newest, NA, .x)))
  # USDA's December forecast of that year's prices
  forecast <- price_forecast(known, as_of = make_date(newest, 12, 31))
  # ODT's newest inputs, plus the expected change
  base <- fill_expected(known, forecast = forecast) |>
    rows_update(additur |>
                  filter(known == newest, year <= newest + 3) |>
                  select(year, additur = projected), by = "year")
  yearly <- as.matrix(select(base, -year))
  rownames(yearly) <- base$year
  start <- formula_averages(yearly, newest)
  years <- (newest + 1:3)[newest + 1:3 <= max(odt$year)]
  expected <- map(years, function(y) {
    change <- formula_averages(yearly, y) - start
    out <- filter(odt, year == newest) |> mutate(year = y)
    for (column in names(change)) {
      out[[column]] <- out[[column]] + change[[column]]
    }
    for (column in of_crops("cost")) {
      add <- paste0(column, "_add")
      out[[add]] <- out[[add]] * out[[column]] /
        odt[[column]][odt$year == newest]
    }
    out
  }) |>
    list_rbind()

  values <- simulate_inputs(known, expected, n = 2000, forecast = forecast,
                            tests = filter(additur, known != newest)) |>
    simulated_values(kinds = kinds) |>
    left_join(count_of, by = "kind")
  average <- values |>
    group_by(year, sim) |>
    summarise(value = weighted.mean(value, n), .groups = "drop") |>
    value_ranges(by = "year")
  by_soil <- values |>
    value_ranges(by = c("year", "kind", "n")) |>
    left_join(actual, by = c("kind", "year")) |>
    group_by(year) |>
    summarise(published = weighted.mean(actual, n),
              soils_50 = weighted.mean(actual >= mid_low & actual <= mid_high, n),
              soils_95 = weighted.mean(actual >= low & actual <= high, n))
  left_join(average, by_soil, by = "year") |>
    mutate(newest = newest, ahead = year - newest, .before = 1)
}

results <- 2017:(max(odt$year) - 1) |>
  side_by_side(project_from) |>
  list_rbind() |>
  filter(year >= 2020) |>
  mutate(inside_50 = published >= mid_low & published <= mid_high,
         inside_95 = published >= low & published <= high,
         across(c(all_of(scenarios), published), round),
         across(c(soils_50, soils_95), ~ round(.x, 2))) |>
  select(ahead, newest, tax_year = year, all_of(scenarios), published,
         inside_50, inside_95, soils_50, soils_95) |>
  arrange(ahead, tax_year)

write_csv(results, "tests/test-range.csv")
print(results, n = Inf)
results |>
  group_by(ahead) |>
  summarise(projections = n(), inside_50 = sum(inside_50),
            inside_95 = sum(inside_95),
            typical_miss = mean(abs(expected / published - 1)),
            soils_50 = mean(soils_50), soils_95 = mean(soils_95)) |>
  print()
