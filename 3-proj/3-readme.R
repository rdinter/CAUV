# Keep the projections current in README.md (the heading and the table) and in
#  projection-notes.md (the cap rates, soils at the minimum and file links).
#  They come from the results that 3-projection.R saves, so nobody has to type
#  them. The rest of both pages is left alone.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("R/cauv-years.R")
source("R/cauv-formula.R") # cauv_minimum()

years  <- cauv_proj_years()
first  <- min(years)
last   <- max(years)

summary <- read_csv("3-proj/future/projections_summary.csv",
                    show_col_types = F) |>
  filter(indx == "avg_cauv")

inputs_file <- paste0("3-proj/future/projections_inputs_", first, "-", last,
                      ".csv")
soils_file  <- paste0("3-proj/future/projections_", first, "-", last, ".csv")
inputs      <- read_csv(inputs_file, show_col_types = F)

# Dollar amounts with the $ escaped, so Markdown doesn't read "$10 to $30" as
#  an equation
dollars <- function(x) paste0("\\", scales::dollar(x, accuracy = 1))

# ---- table --------------------------------------------------------------

# The latest year ODT has published, then the projected years
published <- summary |>
  filter(scenario == "published") |>
  slice_max(year, n = 1) |>
  mutate(row = paste0("| ", year, " (published) | ", dollars(val), " | | |"))

projected <- summary |>
  filter(scenario != "published") |>
  mutate(val = dollars(val)) |>
  pivot_wider(names_from = scenario, values_from = val) |>
  arrange(year) |>
  mutate(row = paste0("| ", year, " | ", expected, " | ", mid_low, " to ",
                      mid_high, " | ", low, " to ", high, " |"))

# ---- minimum ------------------------------------------------------------

# Share of soil types at the minimum value, published and expected
soils <- read_csv(soils_file, show_col_types = F)
at_minimum <- function(year, column) {
  scales::percent(mean(soils[[column]] == cauv_minimum(year)), accuracy = 1)
}
min_published <- at_minimum(published$year, paste0("published_", published$year))
min_expected  <- map_chr(years, ~ at_minimum(.x, paste0("expected_", .x)))

# ---- text ---------------------------------------------------------------

percent <- function(x) scales::percent(x, accuracy = 0.1)

cap_published <- read_csv("0-data/odt/odt_values_used.csv",
                          show_col_types = F) |>
  filter(tax_year == published$year) |>
  pull(cap_rate_odt)
cap_last <- inputs |>
  filter(scenario == "expected", year == last) |>
  pull(cap_rate)

link <- function(path) paste0("[", path, "](", path, ")")

# For README.md
table <- c(
  paste0("## Current projections: tax years ", first, " to ", last),
  "",
  paste0("Average cropland value across Ohio's soil types, in dollars per ",
         "acre:"),
  "",
  "| Tax year | Expected | 50% range | 95% range |",
  "|---------:|---------:|----------:|----------:|",
  published$row,
  projected$row,
  "",
  paste0("The value has even odds of landing in the 50% range. The 95% range ",
         "also covers big swings in prices and costs. [How we project]",
         "(projections.md) explains both, and there are more [notes on these ",
         "projections](projection-notes.md). Values for every soil are in ",
         link(soils_file), "."))

# For projection-notes.md
details <- c(
  paste0("The projections are for tax years ", first, " to ", last,
         ", based on data through tax year ", published$year, ". The table ",
         "on the main page is a simple average of cropland values across ",
         "Ohio's soil types (not weighted by acres), in dollars per acre."),
  "",
  paste0("These averages include soils at the minimum value of ",
         dollars(cauv_minimum(last)), " an acre: ", min_published,
         " of soil types in ", published$year, ", and in the expected ",
         "scenario ", paste0(min_expected, " in ", years, collapse = ", "),
         ". The more soils reach the minimum, the less the average says ",
         "about the better soils."),
  "",
  paste0("The capitalization rate goes from ", percent(cap_published),
         " in ", published$year, " to ", percent(cap_last), " in ", last,
         " in the expected scenario."),
  "",
  paste0("- Projections for each soil: ", link(soils_file)),
  paste0("- Averages by soil productivity index, published and projected: ",
         link("3-proj/future/projections_summary.csv")),
  paste0("- Inputs, with the ranges of each: ", link(inputs_file)))

# ---- write --------------------------------------------------------------

# Each section sits between two comments in its page, which don't show up on
#  the website. Replace whatever is between them.
replace_section <- function(page, section) {
  text  <- read_lines(page)
  start <- which(text == "<!-- projections: start -->")
  end   <- which(text == "<!-- projections: end -->")
  if (length(start) != 1 || length(end) != 1 || start > end) {
    stop(page, " needs one start and one end comment around its ",
         "projections section")
  }
  write_lines(c(text[1:start], "", section, "", text[end:length(text)]), page)
}

replace_section("README.md", table)
replace_section("projection-notes.md", details)
