# Which soils ODT values as organic (50% corn, 50% soybeans) rather than
#  with the statewide rotation. ODT does not publish the list, so infer it
#  from ODT's published values: for every tax year that can be checked
#  (2010-2016 and 2020 on; 2009 used an older formula and 2017-2019 were
#  phased in), compute each soil's value both ways from ODT's own inputs
#  and count which one reproduces the published value.
#
# Writes 3-proj/3-organic.csv: id, org_soil, and the evidence (years
#  checked, years each rotation matches). A soil is organic when the
#  organic rotation matches in more years than the statewide rotation.
#  Where the two never differ (low-value soils at the minimum, for
#  example) the soil is not organic, since the choice cannot matter.
#
# tests/validate-odt.R checks the formula against many of these same values,
#  so for the organic soils its match is partly built in. 2017-2019 are the
#  exception: they aren't used here, and they match too.
#
# This replaces flags inferred in 3-projection-2019.R from 2017-2018
#  alone, which flagged 24 mineral soils (such as Fox and Xenia) and
#  missed 17 flooded or pothole phases. Run from the repository root.

library("tidyverse")
source("R/cauv-formula.R")

odt <- odt_inputs() |>
  filter(year >= 2010, !(year %in% 2017:2019))

soils <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  filter(!is.na(cropland), !is.na(corn_base), year %in% odt$year)

value_as <- function(organic) {
  cauv_values(mutate(soils, org_soil = organic), odt) |>
    select(id, year, cropland, value)
}

organic <- value_as(FALSE) |>
  rename(v_rotation = value) |>
  left_join(rename(value_as(TRUE), v_organic = value),
            by = c("id", "year", "cropland")) |>
  group_by(id) |>
  summarise(years          = n(),
            rotation_match = sum(v_rotation == cropland),
            organic_match  = sum(v_organic == cropland),
            .groups = "drop") |>
  mutate(org_soil = organic_match > rotation_match) |>
  select(id, org_soil, years, rotation_match, organic_match) |>
  arrange(id)

# Soils without 1984 yields cannot be checked; they are not organic
all_ids <- read_csv("0-data/soils/cauv_soils.csv", guess_max = Inf) |>
  distinct(id)
organic <- all_ids |>
  left_join(organic, by = "id") |>
  mutate(org_soil = coalesce(org_soil, FALSE)) |>
  arrange(id)

write_csv(organic, "3-proj/3-organic.csv")

cat("Organic soils:", sum(organic$org_soil), "of", nrow(organic), "\n")
