# Ohio Taxation statistics: average property tax rates by county (PR-6)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)

# ---- pr6 ----------------------------------------------------------------

pr6 <- folder_create("/pr6", data_source)

# ODT's names change between years: cy (calendar year) or ty (tax year), and
#  .xls or .xlsx. Trying every version means a new year is found on its own.
# ODT put the 2011, 2012 and 2014 files in a different folder, which is the
#  last name below.
pr6_names <- paste0(data_series,
                     c("all_property_taxes/pr6/pr6cyYY.xls",
                       "all_property_taxes/pr6/pr6cyYY.xlsx",
                       "all_property_taxes/pr6/pr6tyYY.xls",
                       "all_property_taxes/pr6/pr6tyYY.xlsx",
                       "real_estate_and_public_utility/rp/pr6cyYY.xls"))

tax_files <- odt_download(1988:year(Sys.Date()), pr6_names, pr6) |> 
  filter(!is.na(file))

pr6_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  j5 <- read_county_table(x)
  names(j5) <- c("county", "res_ag_gross_millage", "res_ag_net_millage",
                 "public_gross_millage", "public_net_millage",
                 "tangible_millage")
  # "year" is the tax year. ODT names this file for the year the taxes were
  #  paid, so the file for 2018 has the rates for tax year 2017.
  mutate(j5, year = y - 1, payment_year = y)
})

pr6_vals <- bind_rows(pr6_vals) |> 
  arrange(year, county)

write_csv(pr6_vals, paste0(local_dir, "/pr6.csv"))
write_rds(pr6_vals, paste0(local_dir, "/pr6.rds"))
