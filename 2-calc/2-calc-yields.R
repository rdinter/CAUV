# Providing a calculation/projection of the Yields in Ohio

# ---- start --------------------------------------------------------------

library("tidyverse")
source("R/cauv-years.R")
library("zoo")

# Create a directory for the data
local_dir <- "2-calc"
yields    <- paste0(local_dir, "/yields")
if (!file.exists(local_dir)) dir.create(local_dir, recursive = T)
if (!file.exists(yields)) dir.create(yields, recursive = T)

j5 <- read_rds("1-tidy/yields/ohio_yields.rds")

# Add future years through the last projected tax year (R/cauv-years.R)
yield_proj <- tibble(year = cauv_future_years(j5$year)) %>% 
  bind_rows(j5) %>% 
  arrange(year)

# For a tax year, Ohio will use state-wide yields for the previous 11 to 1 years
#  of official USDA data. For example, the 2019 tax year will use yield data 
#  from 2009 to 2018.

# Simple averages based on yields over a ten-year average with one year lag
#  since ODT adjusted in 2015 (it was a 2 year lag). Then, adjusted to base
#  rate in 1984.
yield_calc <- function(crop, year) {
  ifelse(year > 2014,
         rollapplyr(lag(crop), 10, mean, fill = NA),
         rollapplyr(lag(crop, 2), 10, mean, fill = NA))
}

# ---- calc ---------------------------------------------------------------

# Trend yields, give the 30-year trend yields for the most recent data we have
#  available on each component
yield_trends <-
  yield_proj %>% 
  select(year, corn_trend = corn_grain_yield,
         soy_trend = soy_yield, wheat_trend = wheat_yield) %>% 
  gather(var, val, -year) %>% 
  group_by(var) %>% 
  filter(year > max(year[!is.na(val)]) - 30) %>% 
  nest() %>% 
  mutate(model = data %>% map(~lm(val ~ year, data = .)),
         trend = map2(model, data, predict)) %>% 
  unnest(c(trend, data)) %>% 
  # filter(is.na(val)) %>% # Only keep the missing values
  select(-val, -model) %>% 
  spread(var, trend)


ohio_yield <- yield_proj %>% 
  arrange(year) %>% 
  left_join(yield_trends) %>% 
  mutate(corn_grain_yield = if_else(is.na(corn_grain_yield),
                                    corn_trend, corn_grain_yield),
         soy_yield = if_else(is.na(soy_yield),
                             soy_trend, soy_yield),
         wheat_yield = if_else(is.na(wheat_yield),
                               wheat_trend, wheat_yield)) %>% 
  mutate(corn_yield_cauv = yield_calc(corn_grain_yield, year),
         corn_yield_adj_cauv = corn_yield_cauv /
           corn_grain_yield[year == 1984],
         corn_yield_adj_odt = corn_yield_odt /
           corn_grain_yield[year == 1984],
         soy_yield_cauv = yield_calc(soy_yield, year),
         soy_yield_adj_cauv = soy_yield_cauv /
           soy_yield[year == 1984],
         soy_yield_adj_odt = soy_yield_odt /
           soy_yield[year == 1984],
         wheat_yield_cauv = yield_calc(wheat_yield, year),
         wheat_yield_adj_cauv = wheat_yield_cauv /
           wheat_yield[year == 1984],
         wheat_yield_adj_odt = wheat_yield_odt /
           wheat_yield[year == 1984]) %>% 
  select(year, corn_yield_cauv:wheat_yield_adj_odt,
         corn_trend, soy_trend, wheat_trend)

ohio <- left_join(yield_proj, ohio_yield)


write.csv(ohio, paste0(yields, "/ohio_forecast_crops.csv"),
          row.names = F)
write_rds(ohio, paste0(yields, "/ohio_forecast_crops.rds"))

# ---- corn ---------------------------------------------------------------

ohio %>% 
  filter(year > 2005) %>% 
  mutate(corn_yield_odt = replace(round(corn_yield_odt, digits = 1),
                                  is.na(corn_yield_odt), "-"),
         corn_yield_cauv = replace(round(corn_yield_cauv, digits = 1),
                                  is.na(corn_yield_cauv), "-"),
         corn_trend = replace(round(corn_trend, digits = 1),
                                   is.na(corn_trend), "-"),
         corn_grain_yield = replace(round(corn_grain_yield, digits = 1),
                                  is.na(corn_grain_yield), "-")) %>% 
  select("Year" = year, "ODT Yield" = corn_yield_odt,
         "USDA Yield" = corn_grain_yield,
         "Trend Yield" = corn_trend,
         "Projected Yield" = corn_yield_cauv) %>% 
  knitr::kable()

# ---- soy ----------------------------------------------------------------

ohio %>% 
  filter(year > 2005) %>% 
  mutate(soy_yield_odt = replace(round(soy_yield_odt, digits = 1),
                                  is.na(soy_yield_odt), "-"),
         soy_yield_cauv = replace(round(soy_yield_cauv, digits = 1),
                                   is.na(soy_yield_cauv), "-"),
         soy_trend = replace(round(soy_trend, digits = 1),
                              is.na(soy_trend), "-"),
         soy_yield = replace(round(soy_yield, digits = 1),
                                    is.na(soy_yield), "-")) %>% 
  select("Year" = year, "ODT Yield" = soy_yield_odt,
         "USDA Yield" = soy_yield,
         "Trend Yield" = soy_trend,
         "Projected Yield" = soy_yield_cauv) %>% 
  knitr::kable()

# ---- wheat --------------------------------------------------------------

ohio %>% 
  filter(year > 2005) %>% 
  mutate(wheat_yield_odt = replace(round(wheat_yield_odt, digits = 1),
                                 is.na(wheat_yield_odt), "-"),
         wheat_yield_cauv = replace(round(wheat_yield_cauv, digits = 1),
                                  is.na(wheat_yield_cauv), "-"),
         wheat_trend = replace(round(wheat_trend, digits = 1),
                              is.na(wheat_trend), "-"),
         wheat_yield = replace(round(wheat_yield, digits = 1),
                             is.na(wheat_yield), "-")) %>% 
  select("Year" = year, "ODT Yield" = wheat_yield_odt,
         "USDA Yield" = wheat_yield,
         "Trend Yield" = wheat_trend,
         "Projected Yield" = wheat_yield_cauv) %>% 
  knitr::kable()
