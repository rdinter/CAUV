# Gathering the raw data and the official ODT values for each component:
#  - prices
#  - yields
#  - rotation
#  - non-land costs
#  - capitalization rate

# ---- start --------------------------------------------------------------

library("tidyverse")

# Create a directory for the data
local_dir <- "1-tidy"
if (!file.exists(local_dir)) dir.create(local_dir, recursive = T)

odt     <- read_csv("0-data/odt/odt_values_used.csv")
cap_odt <- read_csv("0-data/cap_rate/capitalization_rate.csv") |> 
  rename(year = tax_year)

ohio <- c("0-data/ohio/ohio_prices_annual.csv",
          "0-data/ohio/ohio_state_crops.csv",
          "0-data/ohio/ohio_forecast_crops.csv") |> 
  map(read_csv) |> 
  reduce(full_join) |> 
  arrange(year)

# ---- prices -------------------------------------------------------------

prices    <- paste0(local_dir, "/prices")
if (!file.exists(prices)) dir.create(prices)

ohio_prices <- odt |> 
  mutate(year = tax_year) |> 
  right_join(ohio) |> 
  select(year, contains("price"), contains("prod_bu")) |> 
  arrange(year)

write_csv(ohio_prices, paste0(prices, "/ohio_prices.csv"))


# ---- yields -------------------------------------------------------------

yields    <- paste0(local_dir, "/yields")
if (!file.exists(yields)) dir.create(yields)

ohio_yields <- odt |> 
  mutate(year = tax_year) |> 
  right_join(ohio) |> 
  select(year, contains("yield")) |> 
  arrange(year)

write_csv(ohio_yields, paste0(yields, "/ohio_yields.csv"))


# ---- rotation -----------------------------------------------------------

rot       <- paste0(local_dir, "/rot")
if (!file.exists(rot)) dir.create(rot)

ohio_rot <- odt |> 
  mutate(year = tax_year) |> 
  right_join(ohio) |> 
  select(year, contains("rotate"), contains("harvest")) |> 
  arrange(year)

write_csv(ohio_rot, paste0(rot, "/ohio_rot.csv"))


# ---- nonland ------------------------------------------------------------

nonland   <- paste0(local_dir, "/nonland")
if (!file.exists(nonland)) dir.create(nonland)

osu_budget <- read_csv("0-data/osu_budget/osu_budgets - R.csv")

ohio_nonland <- odt |> 
  select(year = tax_year, contains("cost"), contains("base")) |> 
  right_join(osu_budget) |> 
  arrange(year)

write_csv(ohio_nonland, paste0(nonland, "/ohio_nonland.csv"))


# ---- cap ----------------------------------------------------------------

cap       <- paste0(local_dir, "/cap")
if (!file.exists(cap)) dir.create(cap)

# Not much to do here, just place the cap rate saved into the folder.
#  Still searching for a better way to download interest rate information.

write_csv(cap_odt, paste0(cap, "/ohio_caprate.csv"))


# ---- all ----------------------------------------------------------------

# Let's not grab the cost one because it is the most complex.

ohio_all <- cap_odt |> 
  full_join(ohio_prices) |> 
  full_join(ohio_yields) |> 
  full_join(ohio_rot) |> 
  arrange(year)

write_csv(ohio_all, paste0(local_dir, "/ohio_cauv_all.csv"))
