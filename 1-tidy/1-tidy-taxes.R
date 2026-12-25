# Gathering tax related data
# Run 0-odt-pd30.R, -rpuabs, -pd31, -pd32, -pr6 and -td1 in 0-data first. This
#  reads the .rds files they write, which are not in the repository.

# ---- start --------------------------------------------------------------

library("tidyverse")

# Create a directory for the data
local_dir <- "1-tidy"
taxes     <- paste0(local_dir, "/taxes")
if (!file.exists(local_dir)) dir.create(local_dir, recursive = T)
if (!file.exists(taxes)) dir.create(taxes, recursive = T)

# odt <- dir(path = "0-data/odt", pattern = "*.rds", full.names = T)
odt <- paste0("0-data/odt/", c("pd31.rds", "pd32.rds", "pr6.rds", "td1.rds"))

# ODT discontinued pd30 after tax year 2018, and rpuabs has the same columns for
#  the years since
pd30   <- read_rds("0-data/odt/pd30.rds")
rpuabs <- read_rds("0-data/odt/rpuabs.rds") |> 
  filter(year > max(pd30$year)) |> 
  # pd30 can't be adjusted the same way, so this only uses ODT's published taxes.
  #  It doesn't have recoupment either.
  select(-real_property_tax_adjusted, -agricultural_recoupment)

# "year" is the tax year in every file. Some also have payment_year, which is
#  left out here because the files are matched up by tax year.
j5 <- c(list(bind_rows(pd30, rpuabs)), map(odt, read_rds)) |> 
  map(function(x) select(x, -any_of("payment_year"))) |> 
  reduce(full_join, by = c("year", "county")) |> 
  filter(!is.na(county)) |> 
  rename(cauv_taxable = cauv, market_value_taxable = market_value) |> 
  mutate(county = str_to_upper(county)) |> 
  select(year, county, everything()) |> 
  arrange(year, county)

glimpse(j5)

# For the missing years at the beginning, I'm going to impute the millage rate
#  from the most recent value. Since millage rates tend to increase over time
#  this will result in a higher tax paid than what was likely paid.

j5_filled <- j5 %>% 
  group_by(county) %>% 
  fill(contains("millage"), .direction = "up") %>% 
  # fill(-one_of("appraisal"), .direction = "down") %>% 
  mutate(update_year = max(year[!is.na(appraisal)]))

# ---- noncauv ------------------------------------------------------------

j5_taxes <- 
  j5_filled %>% 
  mutate(noncauv_taxable = agricultural_taxable_value - cauv_taxable,
         cauv_tax = (res_ag_net_millage/1000)*cauv_taxable,
         market_tax = (res_ag_net_millage/1000)*market_value_taxable,
         cauv_tax_acre = cauv_tax / acres_cauv,
         market_tax_acre = market_tax / acres_cauv,
         noncauv_tax = (res_ag_net_millage/1000)*noncauv_taxable,
         noncauv_tax_acre = noncauv_tax / acres_cauv)

# View() only works when running this by hand in RStudio
if (interactive()) {
  j5_taxes |> 
    select(year, appraisal, county, contains("cauv")) |> 
    View()
}

# Save the county taxes
write_csv(j5_taxes, paste0(taxes, "/county_taxes.csv"))

# ---- graphs -------------------------------------------------------------

j5_taxes %>% 
  group_by(year, update_year) %>% 
  summarise(cauv_tax_total = sum(cauv_tax),
            cauv_tax_acre = sum(cauv_tax) / sum(acres_cauv),
            noncauv_tax_total = sum(noncauv_tax),
            noncauv_tax_acre = sum(noncauv_tax) / sum(acres_cauv)) %>%
  select(year, update_year, cauv_tax_acre, noncauv_tax_acre) %>% 
  gather(var, val, -year, -update_year) %>% 
  ggplot(aes(year, val, color = as.factor(update_year),
             group = as.factor(update_year))) +
  geom_line() +
  facet_wrap(~var) +
  theme_minimal() + 
  labs(color = "Update Year:", x = "", y = "") +
  theme(legend.position = "bottom")


j5_taxes %>% 
  group_by(year, update_year) %>% 
  summarise(cauv_tax_total = sum(cauv_tax),
            cauv_tax_acre = sum(cauv_tax) / sum(acres_cauv),
            market_tax_total = sum(market_tax),
            market_tax_acre = sum(market_tax) / sum(acres_cauv),
            noncauv_tax_total = sum(noncauv_tax),
            noncauv_tax_acre = sum(noncauv_tax) / sum(acres_cauv)) %>%
  select(year, update_year, cauv_tax_acre,
         market_tax_acre, noncauv_tax_acre) %>% 
  gather(var, val, -year, -update_year) %>% 
  ggplot(aes(year, val, color = var, linetype = var, group = var)) +
  geom_line() +
  facet_wrap(~update_year, nrow = 2) +
  theme_minimal() + 
  labs(color = "", linetype = "", x = "", y = "") +
  theme(legend.position = "bottom")

if (interactive()) {
  j5_taxes |> 
    group_by(year, update_year) |> 
    summarise(cauv_tax_total = sum(cauv_tax),
              cauv_tax_acre = sum(cauv_tax) / sum(acres_cauv),
              noncauv_tax_total = sum(noncauv_tax),
              noncauv_tax_acre = sum(noncauv_tax) / sum(acres_cauv)) |>
    ungroup() |>
    arrange(update_year) |>
    mutate(pct_cauv = (cauv_tax_acre - lag(cauv_tax_acre)) / lag(cauv_tax_acre),
           pct_noncauv = (noncauv_tax_acre - lag(noncauv_tax_acre)) /
             lag(noncauv_tax_acre)) |>
    View()
}

j5_taxes %>% 
  group_by(year, update_year) %>% 
  summarise(cauv_taxable_total = sum(cauv_taxable),
            cauv_taxable_acre = sum(cauv_taxable) / sum(acres_cauv),
            noncauv_taxable_total = sum(noncauv_taxable),
            noncauv_taxable_acre = sum(noncauv_taxable) / sum(acres_cauv)) %>%
  select(year, update_year, cauv_taxable_acre, noncauv_taxable_acre) %>% 
  gather(var, val, -year, -update_year) %>% 
  ggplot(aes(year, val, color = as.factor(update_year),
             group = as.factor(update_year))) +
  geom_line() +
  facet_wrap(~var) +
  theme_minimal() + 
  labs(color = "Update Year:", x = "", y = "") +
  theme(legend.position = "bottom")




j5_filled %>% 
  group_by(year) %>% 
  summarise(cauv_tax_per_acre = sum(cauv_taxable*(res_ag_net_millage/1000)) /
              sum(acres_cauv)) %>%
  write_csv("ohio_property_tax.csv")


j5_filled %>% 
  mutate(update_year = as.character(update_year)) %>% 
  bind_rows(mutate(., update_year = "All")) %>% 
  group_by(update_year, year) %>% 
  summarise(cauv_tax_per_acre = sum(cauv_taxable*(res_ag_net_millage/1000)) /
              sum(acres_cauv)) %>% 
  spread(update_year, cauv_tax_per_acre) %>% 
  write_csv("reassessment_cycle_property_tax.csv")


j5_filled %>% 
  group_by(county) %>% 
  fill(contains("millage"), .direction = "down") %>% 
  ungroup() %>% 
  mutate(update_year = as.character(update_year)) %>% 
  bind_rows(mutate(., update_year = "All")) %>% 
  group_by(update_year, year) %>% 
  summarise(cauv_tax_per_acre = sum(cauv_taxable*(res_ag_net_millage/1000)) /
              sum(acres_cauv)) %>% 
  spread(update_year, cauv_tax_per_acre) %>% 
  write_csv("reassessment_cycle_property_tax_fill_est.csv")

j5_filled %>% 
  mutate(cauv_tax_per_acre = cauv_taxable*(res_ag_net_millage/1000) /
           acres_cauv) %>% 
  select(year, county, appraisal, cauv_tax_per_acre,
         cauv_taxable, acres_cauv, res_ag_net_millage) %>% 
  write_csv("ohio_county_property_tax.csv")
