# Project CAUV cropland values for each soil for the next three tax years
#  (R/cauv-years.R; set CAUV_PROJ_YEARS to override), under low, expected
#  and high scenarios.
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
# Scenarios: in the 2-calc/ scripts, the low and high projections
#  replace the newest unknown value in each Olympic average with the one
#  that would be dropped as lowest or highest; "low" and "high" refer to
#  the resulting CAUV value. If the newest value is already known (a published
#  price or a final OSU budget), low and high use the expected value for that
#  input. Only the newest year changes: when a window has
#  several unknown years, the others stay at their expected values, and
#  yields and rotation have no low or high case. So the range is not a
#  limit on what could happen, especially two or three years ahead.
#
# Outputs, in 3-proj/future/ (YYYY-ZZZZ = the projected tax years):
#  - projections_YYYY-ZZZZ.csv: each soil's latest published value and
#    its low, expected and high projections
#  - projections_inputs_YYYY-ZZZZ.csv: the formula inputs by scenario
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
  for (sfx in c("_cauv", "_cauv_l", "_cauv_h")) {
    col <- paste0(v, sfx)
    nonland[[col]] <- if_else(nonland$year > odt_last$year,
                              nonland[[col]] - nonland_gap[[v]],
                              nonland[[col]])
  }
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

# Formula inputs for one scenario. suffix is the column suffix in the
#  2-calc/ outputs: prices use "_exp" for the expected scenario, while
#  non-land costs use no suffix.
scenario_inputs <- function(scenario, price_sfx, cost_sfx, cap_sfx) {
  pick <- function(stem, sfx) ohio[[paste0(stem, sfx)]]
  tibble(
    year          = ohio$year,
    scenario      = scenario,
    corn_yield    = round_half_up(ohio$corn_yield_cauv, 1),
    soy_yield     = round_half_up(ohio$soy_yield_cauv, 1),
    wheat_yield   = round_half_up(ohio$wheat_yield_cauv, 1),
    corn_rotate   = round_half_up(ohio$corn_rotate_cauv, 3),
    soy_rotate    = round_half_up(ohio$soy_rotate_cauv, 3),
    wheat_rotate  = round_half_up(ohio$wheat_rotate_cauv, 3),
    corn_price    = round_half_up(pick("corn_price_cauv", price_sfx), 2),
    soy_price     = round_half_up(pick("soy_price_cauv", price_sfx), 2),
    wheat_price   = round_half_up(pick("wheat_price_cauv", price_sfx), 2),
    corn_cost     = round_half_up(pick("corn_cost_cauv", cost_sfx), 2),
    soy_cost      = round_half_up(pick("soy_cost_cauv", cost_sfx), 2),
    wheat_cost    = round_half_up(pick("wheat_cost_cauv", cost_sfx), 2),
    corn_cost_add = round_half_up(pick("corn_cost_add_cauv", cost_sfx), 2),
    soy_cost_add  = round_half_up(pick("soy_cost_add_cauv", cost_sfx), 2),
    wheat_cost_add = round_half_up(pick("wheat_cost_add_cauv", cost_sfx), 2),
    corn_base     = round_half_up(pick("corn_base_cauv", cost_sfx)),
    soy_base      = round_half_up(pick("soy_base_cauv", cost_sfx)),
    wheat_base    = round_half_up(pick("wheat_base_cauv", cost_sfx)),
    cap_rate      = round_half_up(pick("cap_rate_cauv", cap_sfx), 3)
  )
}

inputs <- bind_rows(
  scenario_inputs("low",      "_l",   "_l", "_l"),
  scenario_inputs("expected", "_exp", "",   "_exp"),
  scenario_inputs("high",     "_h",   "_h", "_h")
) |>
  mutate(scenario = factor(scenario, c("low", "expected", "high")))

missing <- inputs |>
  pivot_longer(-c(year, scenario)) |>
  filter(is.na(value))
if (nrow(missing) > 0) {
  stop("Missing projected inputs: ",
       paste(unique(paste(missing$name, missing$year)), collapse = ", "),
       ". Check the 2-calc/ outputs reach ", max(proj_years), ".")
}

write_csv(inputs, file.path(future, paste0("projections_inputs_", span,
                                           ".csv")))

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
  mutate(org_soil = coalesce(org_soil, FALSE)) |>
  crossing(year = proj_years)

proj <- cauv_values(soils, inputs, by = "year")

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

projected <- proj |>
  group_by(scenario) |>
  group_modify(~ indx_avg(.x, value)) |>
  ungroup() |>
  mutate(scenario = as.character(scenario))

summary <- bind_rows(history, projected) |>
  mutate(val = round(val)) |>
  arrange(scenario, indx, year)

write_csv(summary, file.path(future, "projections_summary.csv"))

summary |>
  filter(year >= last_year, indx == "avg_cauv") |>
  select(year, scenario, val) |>
  pivot_wider(names_from = scenario, values_from = val) |>
  print()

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
