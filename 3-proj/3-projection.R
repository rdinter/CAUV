# Project CAUV cropland values for each soil for the next three tax years
#  (R/cauv-years.R; set CAUV_PROJ_YEARS to override), with two ranges.
#
# Inputs: the component projections from 2-calc/ (prices, yields,
#  rotation, non-land costs, capitalization rate), the soils and ODT's
#  published values (0-data/soils/cauv_soils.csv), the organic flags
#  (3-proj/3-organic.csv) and the historical averages by productivity
#  index (0-data/soils/offline/cauv_index_avg.csv, for 1991-2008).
#
# The value for each soil comes from R/cauv-formula.R, the same code that
#  reproduces ODT's published values (tests/validate-odt.R). Inputs are
#  rounded to the precision ODT publishes them at before use.
#
# Expected: the inputs nobody knows yet follow the expected projections in
#  2-calc/ (USDA's forecast for the first missing price, for example, and no
#  change after that).
#
# Ranges: those unknown inputs are also changed the way they changed in past
#  years, 2,000 times (R/cauv-simulate.R), and each soil is valued each time.
#  mid_low to mid_high holds the middle half of the results (50 percent), and
#  low to high holds 95 percent. tests/test-range.R checks how often past
#  values landed inside such ranges. These aren't the "low" and
#  "high" cases in the 2-calc/ scripts and on the component pages, which show
#  how far a single unknown year can move one average.
#
# Outputs, in 3-proj/future/ (YYYY-ZZZZ = the projected tax years):
#  - projections_YYYY-ZZZZ.csv: each soil's latest published value and
#    its expected projection and both ranges
#  - projections_inputs_YYYY-ZZZZ.csv: the expected formula inputs, and the
#    ends of each one's own ranges. The low rows aren't a scenario:
#    a low price and a high cost both lower the value.
#  - projections_range_by_input.csv: the average value's ranges if only one of
#    the inputs were uncertain
#  - projections_price_limits.csv: how low and high the price averages, and the
#    average value, can go in the tax year with one price still missing
#  - projections_summary.csv: average value by productivity index,
#    published (1991 on) and projected
# and 3-proj/figures/cauv_expected_projections_currently.png.
#  Run from the repository root.

# ---- start --------------------------------------------------------------

library("ggrepel")
library("scales")
library("tidyverse")
library("viridis")
source("R/cauv-formula.R")
source("R/cauv-years.R")
source("R/cauv-simulate.R")

future  <- "3-proj/future"
figures <- "3-proj/figures"
dir.create(future, showWarnings = FALSE, recursive = TRUE)
dir.create(figures, showWarnings = FALSE, recursive = TRUE)

proj_years <- cauv_proj_years()
span       <- paste0(min(proj_years), "-", max(proj_years))

# Non-land costs: 2-calc-nonland.R reproduces ODT's base costs within $0.80
#  in every year, including the cells ODT didn't update (listed in
#  0-data/odt/odt_nonland_overrides.csv, which apply only to the tax year
#  they are listed for). Anchor the projections to ODT's latest published
#  costs: shift each projected cost by the small gap left between the
#  calculation and ODT in the last tax year.
#  The 2026 corn budget kept TY2025's base yield and fertilizer amounts.
#  That is an override, so the mistake isn't carried into the projections.
nonland <- read_csv("2-calc/nonland/ohio_forecast_nonland.csv")
odt_last <- odt_inputs() |>
  filter(year == max(year))
nonland_vars <- paste0(rep(c("corn", "soy", "wheat"), each = 3), "_",
                       c("cost", "cost_add", "base"))
nonland_gap <- map_dbl(set_names(nonland_vars), function(v) {
  nonland[[paste0(v, "_cauv")]][nonland$year == odt_last$year] -
    odt_last[[v]]
})
for (v in nonland_vars) {
  col <- paste0(v, "_cauv")
  nonland[[col]] <- if_else(nonland$year > odt_last$year,
                            nonland[[col]] - nonland_gap[[v]],
                            nonland[[col]])
}
cat("Non-land costs anchored to ODT's", odt_last$year,
    "values; calculated minus ODT:\n")
print(round(nonland_gap, 2))

ohio <- read_csv("2-calc/prices/ohio_forecast_prices.csv") |>
  select(year, contains("_price_cauv")) |>
  left_join(select(read_csv("2-calc/yields/ohio_forecast_crops.csv"),
                   year, corn_yield_cauv, soy_yield_cauv, wheat_yield_cauv),
            by = "year") |>
  left_join(select(read_csv("2-calc/rot/ohio_forecast_rotate.csv"),
                   year, ends_with("_rotate_cauv")),
            by = "year") |>
  left_join(select(nonland, year, contains("_cauv")), by = "year") |>
  left_join(select(read_csv("2-calc/cap/ohio_forecast_caprate.csv"),
                   year, starts_with("cap_rate_cauv")),
            by = "year") |>
  filter(year %in% proj_years)

# ---- inputs -------------------------------------------------------------

expected_inputs <- tibble(
  year           = ohio$year,
  corn_yield     = round_half_up(ohio$corn_yield_cauv, 1),
  soy_yield      = round_half_up(ohio$soy_yield_cauv, 1),
  wheat_yield    = round_half_up(ohio$wheat_yield_cauv, 1),
  corn_rotate    = round_half_up(ohio$corn_rotate_cauv, 3),
  soy_rotate     = round_half_up(ohio$soy_rotate_cauv, 3),
  wheat_rotate   = round_half_up(ohio$wheat_rotate_cauv, 3),
  corn_price     = round_half_up(ohio$corn_price_cauv_exp, 2),
  soy_price      = round_half_up(ohio$soy_price_cauv_exp, 2),
  wheat_price    = round_half_up(ohio$wheat_price_cauv_exp, 2),
  corn_cost      = round_half_up(ohio$corn_cost_cauv, 2),
  soy_cost       = round_half_up(ohio$soy_cost_cauv, 2),
  wheat_cost     = round_half_up(ohio$wheat_cost_cauv, 2),
  corn_cost_add  = round_half_up(ohio$corn_cost_add_cauv, 2),
  soy_cost_add   = round_half_up(ohio$soy_cost_add_cauv, 2),
  wheat_cost_add = round_half_up(ohio$wheat_cost_add_cauv, 2),
  corn_base      = round_half_up(ohio$corn_base_cauv),
  soy_base       = round_half_up(ohio$soy_base_cauv),
  wheat_base     = round_half_up(ohio$wheat_base_cauv),
  cap_rate       = round_half_up(ohio$cap_rate_cauv_exp, 3)
)

missing <- expected_inputs |>
  pivot_longer(-year) |>
  filter(is.na(value))
if (nrow(missing) > 0) {
  stop("Missing projected inputs: ",
       paste(unique(paste(missing$name, missing$year)), collapse = ", "),
       ". Check the 2-calc/ outputs reach ", max(proj_years), ".")
}

# OSU's estimated costs for a year without a final budget, if there are any
estimate <- read_csv("2-calc/nonland/ohio_budget_costs.csv",
                     show_col_types = FALSE) |>
  filter(!final, year <= max(proj_years)) |>
  select(year, crop, cost) |>
  pivot_wider(names_from = crop, values_from = cost, names_glue = "{crop}_cost")
if (nrow(estimate) == 0) estimate <- NULL

# USDA's forecast for the prices that aren't out yet, if there is one
forecast <- price_forecast(input_history())

# Simulation 0 is the expected one
simulate <- function(n, vary = names(components)) {
  simulate_inputs(input_history(), expected_inputs, n = n, vary = vary,
                  estimate = estimate, errors = estimate_errors(),
                  forecast = forecast)
}
simulated <- simulate(2000)

simulated |>
  filter(sim > 0) |>
  group_by(year) |>
  summarise(across(-sim, ranges, .names = "{.col}:{.fn}")) |>
  pivot_longer(-year, names_to = c(".value", "scenario"), names_sep = ":") |>
  # To the same number of decimals as the expected inputs
  mutate(across(ends_with(c("_price", "_cost", "_add")), ~ round_half_up(.x, 2)),
         across(ends_with("_yield"), ~ round_half_up(.x, 1)),
         across(c(ends_with("_rotate"), cap_rate), ~ round_half_up(.x, 3))) |>
  bind_rows(mutate(expected_inputs, scenario = "expected")) |>
  mutate(scenario = factor(scenario, scenarios)) |>
  arrange(scenario, year) |>
  select(year, scenario, all_of(names(expected_inputs))) |>
  write_csv(file.path(future, paste0("projections_inputs_", span, ".csv")))

# ---- soils --------------------------------------------------------------

soils_all <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf)
last_year <- max(soils_all$year[!is.na(soils_all$cropland)])

organic <- read_csv("3-proj/3-organic.csv", show_col_types = FALSE) |>
  select(id, org_soil)

# The soils in the latest published table, with their latest value
soils <- soils_all |>
  filter(year == last_year, !is.na(cropland), !is.na(corn_base)) |>
  select(id, soil_series, texture, slope, erosion, drainage, prod_index,
         indx, corn_base, soy_base, wheat_base, published = cropland) |>
  left_join(organic, by = "id") |>
  mutate(org_soil = coalesce(org_soil, FALSE))

kinds <- soil_kinds(soils)
soils <- left_join(soils, kinds, by = c("corn_base", "soy_base", "wheat_base",
                                        "prod_index", "org_soil"))

expected <- soils |>
  crossing(year = proj_years) |>
  cauv_values(expected_inputs, by = "year") |>
  mutate(scenario = "expected")

values <- simulated_values(kinds, simulated)

# With nothing changed, the simulation has to give the expected value
check <- left_join(select(expected, kind, year, expected = value),
                   filter(values, sim == 0), by = c("kind", "year"),
                   relationship = "many-to-many")
stopifnot(all(check$value == check$expected))

soil_ranges <- values |>
  value_ranges(by = c("kind", "year")) |>
  select(-expected) |>
  pivot_longer(all_of(names(ranges)), names_to = "scenario") |>
  # To $10, like ODT's values
  mutate(value = round_half_up(value, -1))

proj <- soils |>
  left_join(soil_ranges, by = "kind", relationship = "many-to-many") |>
  bind_rows(expected) |>
  mutate(scenario = factor(scenario, scenarios)) |>
  arrange(year, scenario)

# ---- soil-projections ---------------------------------------------------

proj |>
  select(id, soil_series:indx, published, year, scenario, value) |>
  mutate(name = paste(scenario, year, sep = "_")) |>
  select(-year, -scenario) |>
  pivot_wider(names_from = name, values_from = value) |>
  rename_with(~ paste0("published_", last_year), published) |>
  arrange(id) |>
  write_csv(file.path(future, paste0("projections_", span, ".csv")))

# ---- summary ------------------------------------------------------------

indx_avg <- function(d, value) {
  d |>
    filter(!is.na(indx), !is.na({{ value }})) |>
    group_by(year, indx) |>
    summarise(val = mean({{ value }}), .groups = "drop") |>
    bind_rows(d |>
                filter(!is.na({{ value }})) |>
                group_by(year) |>
                summarise(val = mean({{ value }}), .groups = "drop") |>
                mutate(indx = "avg_cauv"))
}

history <- read_csv("0-data/soils/offline/cauv_index_avg.csv",
                    show_col_types = FALSE) |>
  filter(year < min(soils_all$year)) |>
  select(-num_soils) |>
  pivot_longer(-year, names_to = "indx", values_to = "val") |>
  bind_rows(indx_avg(filter(soils_all, !is.na(cropland)), cropland)) |>
  mutate(scenario = "published")

# The range of an average isn't the average of the soils' ranges, so average
#  each simulation first
kind_counts <- count(soils, kind, indx)

average_range <- function(values) {
  each <- left_join(values, kind_counts, by = "kind",
                    relationship = "many-to-many")
  bind_rows(filter(each, !is.na(indx)), mutate(each, indx = "avg_cauv")) |>
    group_by(year, indx, sim) |>
    summarise(value = weighted.mean(value, n), .groups = "drop") |>
    value_ranges(by = c("year", "indx"))
}

average_all <- average_range(values)
projected <- average_all |>
  pivot_longer(all_of(scenarios), names_to = "scenario",
               values_to = "val")

summary <- bind_rows(history, projected) |>
  mutate(val = round(val)) |>
  arrange(scenario, indx, year)

write_csv(summary, file.path(future, "projections_summary.csv"))

summary |>
  filter(year >= last_year, indx == "avg_cauv") |>
  select(year, scenario, val) |>
  pivot_wider(names_from = scenario, values_from = val) |>
  print()

# ---- by-input -----------------------------------------------------------

# How much of the range comes from each input? Let only that one vary.
side_by_side(set_names(names(components)), function(input) {
  average_range(simulated_values(kinds, simulate(1000, input)))
}) |>
  list_rbind(names_to = "input") |>
  bind_rows(mutate(average_all, input = "all")) |>
  filter(indx == "avg_cauv") |>
  mutate(across(all_of(scenarios), round)) |>
  select(input, year, all_of(scenarios)) |>
  write_csv(file.path(future, "projections_range_by_input.csv"))

# ---- price-limits -------------------------------------------------------

# When one of the seven prices is missing, the formula limits how far it can
#  move the average. Value every soil at both limits, with all else as expected.
newest_price <- input_history() |>
  filter(!is.na(corn_price), !is.na(soy_price), !is.na(wheat_price)) |>
  pull(year) |>
  max()
missing_price <- newest_price + 1
limited_year  <- missing_price + 1

if (limited_year %in% proj_years) {
  filled <- fill_expected(input_history(), estimate, forecast)
  yearly <- as.matrix(select(filled, -year))
  rownames(yearly) <- filled$year
  limits <- price_limits(yearly, limited_year, missing_price)
  inputs <- filter(expected_inputs, year == limited_year)

  value_at <- function(limit) {
    for (crop in crops) {
      column <- paste0(crop, "_price")
      move   <- limits[[limit]] - limits$expected
      inputs[[column]] <- round_half_up(inputs[[column]] +
                                          move[limits$crop == crop], 2)
    }
    simulated_values(kinds, mutate(inputs, sim = 0)) |>
      left_join(count(soils, kind), by = "kind") |>
      summarise(value = weighted.mean(value, n)) |>
      pull(value)
  }
  limits |>
    mutate(across(-crop, ~ round_half_up(.x, 2))) |>
    rename(item = crop) |>
    add_row(item = "value", floor = round(value_at("floor")),
            expected = round(value_at("expected")),
            ceiling = round(value_at("ceiling"))) |>
    mutate(year = limited_year, missing_price = missing_price, .before = 1) |>
    write_csv(file.path(future, "projections_price_limits.csv"))
} else {
  # No projected year has exactly one price missing
  tibble(year = integer(), missing_price = integer(), item = character(),
         floor = double(), expected = double(), ceiling = double(),
         lowest_known = double(), highest_known = double()) |>
    write_csv(file.path(future, "projections_price_limits.csv"))
}

# ---- figure -------------------------------------------------------------

indxs     <- c("indx_100", "indx_99", "indx_89", "indx_79",
               "indx_69", "indx_59", "indx_49", "avg_cauv")
indx_name <- c("100", "90 to 99", "80 to 89", "70 to 79",
               "60 to 69", "50 to 59", "0 to 49", "Average")
indx_size <- setNames(c(rep(0.5, 7), 2), indx_name)

# The expected projection continues the published line from last_year
fig_data <- summary |>
  filter(scenario == "published" |
           (scenario == "expected" & year %in% proj_years)) |>
  bind_rows(filter(summary, scenario == "published",
                   year == last_year) |>
              mutate(scenario = "expected")) |>
  mutate(indx = factor(indx, levels = indxs, labels = indx_name),
         scenario = factor(scenario, c("published", "expected")))

fig <- ggplot(fig_data, aes(year, val, color = indx)) +
  geom_line(aes(linewidth = indx, linetype = scenario)) +
  geom_point(data = filter(fig_data, scenario == "published")) +
  geom_text_repel(data = filter(fig_data, year == max(proj_years)),
                  aes(label = dollar(val, accuracy = 1)),
                  nudge_x = 1.5, direction = "y", show.legend = FALSE,
                  # Fixed seed so the figure is the same on every run
                  segment.alpha = 0.5, seed = 1) +
  geom_vline(xintercept = last_year + 0.5, color = "grey40") +
  scale_x_continuous(breaks = seq(1990, max(proj_years) + 1, 5),
                     limits = c(1991, max(proj_years) + 2.5)) +
  scale_y_continuous(labels = dollar) +
  scale_color_viridis(option = "C", direction = -1, end = 0.9,
                      discrete = TRUE) +
  scale_linewidth_manual(values = indx_size) +
  scale_linetype_manual(values = c(published = "solid",
                                   expected = "dashed"),
                        labels = c(published = "Published by ODT",
                                   expected = "Projected (expected)")) +
  labs(x = "", y = "", linewidth = "Soil Productivity Index",
       color = "Soil Productivity Index", linetype = "",
       title = paste0("Projected CAUV values of cropland, ",
                      min(proj_years), " to ", max(proj_years)),
       subtitle = "Average value per acre by soil productivity index",
       caption = paste0("Source: projections based on ODT, NASS and ",
                        "OSU Extension data")) +
  theme_bw() +
  theme(legend.position = "inside",
        legend.position.inside = c(0.15, 0.6),
        legend.background = element_blank())

ggsave(file.path(figures, "cauv_expected_projections_currently.png"), fig,
       width = 10, height = 7)
ggsave(file.path(figures, paste0("cauv_expected_projections_", span,
                                 ".png")),
       fig, width = 10, height = 7)
