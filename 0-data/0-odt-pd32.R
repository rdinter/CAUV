# Ohio Taxation statistics: CAUV parcels, acres and value by county (PD-32)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)

# ---- pd32 ---------------------------------------------------------------

pd32 <- folder_create("/pd32", data_source)

# ODT's names change between years: cy (calendar year) or ty (tax year), and
#  .xls or .xlsx. Trying every version means a new year is found on its own.
pd32_names <- paste0(data_series,
                     c("tangible_personal_property/pd32/pd32cyYY.xls",
                       "tangible_personal_property/pd32/pd32cyYY.xlsx",
                       "tangible_personal_property/pd32/pd32tyYY.xls",
                       "tangible_personal_property/pd32/pd32tyYY.xlsx"))

tax_files <- odt_download(1985:year(Sys.Date()), pd32_names, pd32) |> 
  filter(!is.na(file))

pd32_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  j5 <- read_county_table(x)
  
  # ODT left out the number of parcels starting in 2019
  if (ncol(j5) == 5) {
    names(j5) <- c("county", "parcels", "acres_cauv", "cauv", "market_value")
  } else {
    names(j5) <- c("county", "acres_cauv", "cauv", "market_value")
  }
  # "year" is the tax year, which is the year in the file name
  mutate(j5, year = y)
})

pd32_vals <- bind_rows(pd32_vals)

# ---- allco --------------------------------------------------------------

# ODT also has a file with CAUV by taxing district for 2017 on. It still has the
#  number of parcels, and comes out before the county table does.
allco_names <- c("real_property/cauvYY-allco.xlsx",
                 "real_property/cauvYY_allco.xlsx")

allco_files <- odt_download(2017:year(Sys.Date()), allco_names, pd32) |> 
  filter(!is.na(file), year > 2018)

allco_vals <- map2(allco_files$file, allco_files$year, function(x, y){
  j5 <- suppressMessages(read_excel(x, sheet = 1))
  # The county number is under CNTY, CNTY# or COUNTY, depending on the year
  number <- names(j5)[grepl("^(CNTY|COUNTY)#?$", names(j5))][1]
  
  j5 |> 
    # Some years have subtotal rows, such as "1 Total", which are left out
    filter(grepl("^[0-9]+$", .data[[number]])) |> 
    mutate(number = as.numeric(.data[[number]])) |> 
    group_by(number) |> 
    summarise(parcels = sum(PARCELS, na.rm = T),
              acres_cauv = sum(ACRES, na.rm = T),
              cauv = sum(`CAUV TAXVAL`, na.rm = T),
              market_value = sum(`MARKET TAXVAL`, na.rm = T)) |> 
    # ODT numbers the counties 1 to 88 in alphabetical order
    mutate(county = sort(ohio_counties)[number], year = y) |> 
    select(-number)
})

allco_vals <- bind_rows(allco_vals)

# Fill in the parcels, and use the district file for a year with no county table
cauv_vals <- pd32_vals |> 
  rows_patch(select(allco_vals, county, year, parcels),
             by = c("county", "year"), unmatched = "ignore") |> 
  bind_rows(anti_join(allco_vals, pd32_vals, by = "year")) |> 
  select(county, parcels, acres_cauv, cauv, market_value, year) |> 
  arrange(year, county)

# ---- reappraisals -------------------------------------------------------

# Each county is reappraised every six years, with an update three years later.
#  This repeats the 2012 to 2017 schedule forward and backward.
reap <- read_csv("0-data/odt/tax_reappraisals.csv") |> 
  pivot_longer(-county, names_to = "appraisal", values_to = "year")
reap <- map(-3:5, function(x) mutate(reap, year = year - 6*x)) |> 
  bind_rows()

cauv_vals <- cauv_vals |> 
  left_join(reap, by = c("county", "year"))

write_csv(cauv_vals, paste0(local_dir, "/pd32.csv"))
write_rds(cauv_vals, paste0(local_dir, "/pd32.rds"))
