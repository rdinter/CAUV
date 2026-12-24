# Ohio Taxation statistics: delinquent property taxes by county (TD-1)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)

# ---- td1 ----------------------------------------------------------------

td1 <- folder_create("/td1", data_source)

# ODT's names change between years: cy (calendar year) or ty (tax year), and
#  .xls or .xlsx. Trying every version means a new year is found on its own.
td1_names <- paste0(data_series,
                     c("all_property_taxes/td1/td1cyYY.xls",
                       "all_property_taxes/td1/td1cyYY.xlsx",
                       "all_property_taxes/td1/td1tyYY.xls",
                       "all_property_taxes/td1/td1tyYY.xlsx"))

tax_files <- odt_download(1987:year(Sys.Date()), td1_names, td1) |> 
  filter(!is.na(file))

td1_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  j5 <- read_county_table(x)
  
  if (ncol(j5) == 5) {
    names(j5) <- c("county", "tangible_property_delinquent",
                   "real_property_delinquent",
                   "special_delinquent", "total_delinquent")
  } else if (ncol(j5) == 4) {
    names(j5) <- c("county", "real_property_delinquent",
                   "special_delinquent", "total_delinquent")
  } else {
    # From tax year 2018, interest and TIF payments (payments in lieu of taxes
    #  in tax increment financing areas) have their own columns
    names(j5) <- c("county", "real_property_delinquent",
                   "real_property_interest", "special_delinquent",
                   "special_interest", "tif_delinquent", "tif_interest",
                   "total_delinquent")
  }
  # "year" is the tax year. Through 2011, ODT named this file for the year the
  #  taxes were paid, which is one year later. From 2012 on it is named for the
  #  tax year itself. That leaves no file for tax year 2011.
  mutate(j5, year = ifelse(y < 2012, y - 1, y), payment_year = year + 1)
})

td1_vals <- bind_rows(td1_vals) |> 
  arrange(year, county)

write_csv(td1_vals, paste0(local_dir, "/td1.csv"))
write_rds(td1_vals, paste0(local_dir, "/td1.rds"))
