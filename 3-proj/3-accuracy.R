# Compare past projections with the values ODT later published
#
# The projection files in 3-proj/future/ were saved to git each time they were
#  updated, so git has a dated copy of every version. This script reads each
#  one as it was on that date. Projections made in July or later of their own
#  tax year are left out, because ODT publishes its values around then.
#
# It needs the full git history (not a shallow clone). It isn't part of
#  automated.R: rerun it when ODT publishes a new tax year.
#
# Output: 3-proj/past_projections.csv, one row per projection date and tax
#  year. Values are averages over ODT's soil types, in dollars per acre.

# ---- start --------------------------------------------------------------

library("tidyverse")

git <- function(...) system2("git", c(...), stdout = TRUE)

actual <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  select(id, year, cropland) |>
  filter(!is.na(cropland))

# ---- read-old-versions --------------------------------------------------

files <- str_subset(
  unique(git("log", "--format=", "--name-only", "--", "3-proj/future")),
  "future/projections_(tidy_)?\\d{4}(-\\d{4})?\\.csv$")

versions <- map(files, function(file) {
  git("log", "--format=%h,%as", "--diff-filter=AM", "--", file) |>
    as_tibble_col("line") |>
    separate_wider_delim(line, ",", names = c("commit", "made")) |>
    mutate(file = file, made = as.Date(made))
}) |>
  list_rbind()

# The layout has changed over the years. In all of them, the column names say
#  low, expected (or "Expected") and high, and either the column or the file
#  name says the tax year.
read_version <- function(commit, file) {
  git("show", paste0(commit, ":", file)) |>
    I() |>
    read_csv(guess_max = Inf, show_col_types = FALSE) |>
    select(id, matches("low|expected|high")) |>
    pivot_longer(-id, values_to = "value") |>
    mutate(scenario = str_extract(str_to_lower(name), "low|expected|high"),
           tax_year = as.numeric(coalesce(
             str_extract(name, "\\d{4}"),
             str_extract(file, "(\\d{4})\\.csv", group = 1)))) |>
    select(-name) |>
    pivot_wider(names_from = scenario, values_from = value)
}

projections <- versions |>
  mutate(data = map2(commit, file, read_version)) |>
  unnest(data) |>
  filter(made < make_date(tax_year, 7, 1)) |>
  # The last version of each day
  distinct(made, tax_year, id, .keep_all = TRUE)

# ---- compare ------------------------------------------------------------

# last_value is ODT's newest value on the day of the projection: what you
#  would have guessed if you assumed that nothing changes
compared <- projections |>
  mutate(last_year = year(made) - if_else(month(made) >= 7, 0, 1)) |>
  inner_join(rename(actual, actual = cropland),
             by = c("id", "tax_year" = "year")) |>
  inner_join(rename(actual, last_value = cropland),
             by = c("id", "last_year" = "year"))

past <- compared |>
  summarise(soils = n(),
            mean_low = mean(low),
            mean_expected = mean(expected),
            mean_high = mean(high),
            mean_actual = mean(actual),
            mean_last_value = mean(last_value),
            # How far off a typical soil was, whether too high or too low
            mean_miss = mean(abs(expected - actual)),
            mean_miss_no_change = mean(abs(last_value - actual)),
            share_in_range = mean(actual >= low & actual <= high),
            share_above_high = mean(actual > high),
            .by = c(tax_year, made)) |>
  mutate(across(starts_with("mean"), function(x) round(x, 1)),
         across(starts_with("share"), function(x) round(x, 4))) |>
  arrange(tax_year, made)

print(as.data.frame(past))
write_csv(past, "3-proj/past_projections.csv")
