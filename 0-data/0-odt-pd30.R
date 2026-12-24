# Ohio Taxation statistics: assessed value and taxes levied by county (PD-30)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)

# ---- pd30 ---------------------------------------------------------------

pd30 <- folder_create("/pd30", data_source)

# ODT's names change between years: cy (calendar year) or ty (tax year), and
#  .xls or .xlsx. Trying every version means a new year is found on its own.
# ODT stopped at 2019, so expect a message that later years are missing.
pd30_names <- paste0(data_series,
                     c("tangible_personal_property/pd30/pd30cyYY.xls",
                       "tangible_personal_property/pd30/pd30cyYY.xlsx",
                       "tangible_personal_property/pd30/pd30tyYY.xls",
                       "tangible_personal_property/pd30/pd30tyYY.xlsx"))

tax_files <- odt_download(1987:year(Sys.Date()), pd30_names, pd30) |> 
  filter(!is.na(file)) |> 
  # The 2005 file is in a 1990 version of Excel that R cannot open. This is the
  #  same file, saved as .xlsx with LibreOffice.
  mutate(file = ifelse(year == 2005, "0-data/odt/offline/pd30cy05.xlsx", file))

pd30_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  j5 <- read_county_table(x)
  
  # Tangible property was phased out, and leaves the table in 2011
  if (ncol(j5) >= 10) {
    j5 <- j5[,1:10]
    names(j5) <- c("county", "real_property_value",
                   "public_utility_property_value", "tangible_property_value",
                   "total_property_value", "real_property_tax",
                   "public_utility_property_tax", "tangible_property_tax",
                   "total_property_tax", "special_assessments")
  } else {
    names(j5) <- c("county", "real_property_value",
                   "public_utility_property_value", "total_property_value",
                   "real_property_tax", "public_utility_property_tax",
                   "total_property_tax", "special_assessments")
  }
  # "year" is the tax year. ODT names this file for the year the taxes were
  #  paid, so the file for 2018 has the taxes for tax year 2017.
  # The exception is tangible property, which was taxed and paid in the same
  #  year. Its columns, and its part of the totals, are for the tax year that
  #  matches payment_year.
  mutate(j5, year = y - 1, payment_year = y)
})

# ODT gives some years in thousands of dollars. This puts them all in dollars.
pd30_vals <- bind_rows(pd30_vals) |> 
  mutate(across(real_property_value:total_property_tax,
                ~ifelse(payment_year %in% 1995:2012, 1000*.x, .x)),
         special_assessments = ifelse(payment_year %in% 1998:2012,
                                      1000*special_assessments,
                                      special_assessments)) |> 
  arrange(year, county)

write_csv(pd30_vals, paste0(local_dir, "/pd30.csv"))
write_rds(pd30_vals, paste0(local_dir, "/pd30.rds"))
