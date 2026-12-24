# Ohio Taxation statistics: taxable value by class of property and county (PD-31)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)

# ---- pd31 ---------------------------------------------------------------

pd31 <- folder_create("/pd31", data_source)

# ODT's names change between years: cy (calendar year) or ty (tax year), and
#  .xls or .xlsx. Trying every version means a new year is found on its own.
# ODT put the 2011 file in a different folder, which is the last name below.
pd31_names <- paste0(data_series,
                     c("tangible_personal_property/pd31/pd31cyYY.xls",
                       "tangible_personal_property/pd31/pd31cyYY.xlsx",
                       "tangible_personal_property/pd31/pd31tyYY.xls",
                       "tangible_personal_property/pd31/pd31tyYY.xlsx",
                       "real_property/pd31cyYY.xls"))

tax_files <- odt_download(1985:year(Sys.Date()), pd31_names, pd31) |> 
  filter(!is.na(file))

pd31_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  j5 <- read_county_table(x)
  
  # Most years have each class's share of the total after its value. Skip those.
  #  The 1997 file also has extra columns after the total.
  if (ncol(j5) >= 12) j5 <- j5[,c(1,2,4,6,8,10,12)]
  names(j5) <- c("county", "residential_taxable_value",
                 "agricultural_taxable_value", "industrial_taxable_value",
                 "commercial_taxable_value", "mineral_taxable_value",
                 "total_taxable_value")
  # "year" is the tax year, which is the year in the file name
  mutate(j5, year = y)
})

pd31_vals <- bind_rows(pd31_vals) |> 
  arrange(year, county)

write_csv(pd31_vals, paste0(local_dir, "/pd31.csv"))
write_rds(pd31_vals, paste0(local_dir, "/pd31.rds"))
