# Ohio Taxation statistics: value and taxes from the Abstract of the Tax
#  Duplicate of Real and Public Utility Property (RPUAbs)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.
#
# ODT discontinued the PD-30 table (0-odt-pd30.R) after tax year 2018. This
#  abstract has the same information for every taxing district, so adding the
#  districts up by county continues PD-30. For tax year 2018, which both have,
#  the results are the same.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)

# ---- rpuabs -------------------------------------------------------------

rpuabs <- folder_create("/rpuabs", data_source)

# ODT has earlier years too, but they are laid out differently and PD-30 already
#  covers them
tax_files <- odt_download(2018:year(Sys.Date()),
                          paste0(data_series, "abstracts/rpuabsYY.xlsx"),
                          rpuabs) |> 
  filter(!is.na(file))

# Each taxing district has a row for each of these lines (and others)
rpuabs_lines <- c("Taxable property value"                       = "value",
                  "Current real and public utility taxes levied" = "levied",
                  "Current special assessments"                  = "special",
                  "Credit from reduction factors"                = "credit")

rpuabs_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  # Some years have a second sheet that describes the lines
  sheet <- setdiff(excel_sheets(x), "Field Description")[1]
  # The headings are in the fourth row. Extra blank columns get a made-up name.
  j5 <- suppressMessages(read_excel(x, sheet = sheet, skip = 3,
                                    col_types = "text"))
  
  j5 <- j5 |> 
    mutate(line = rpuabs_lines[str_squish(`Field Name`)],
           county = tolower(str_squish(`County Name`))) |> 
    filter(!is.na(line)) |> 
    # Class 1 is residential and agricultural property. Class 2 is all other
    #  real property.
    mutate(real = as.numeric(`Total Class 1`) + as.numeric(`Total Class 2`),
           utility = as.numeric(`Public Utility Personal Property`),
           total = as.numeric(`Total All Property`)) |> 
    group_by(county, line) |> 
    summarise(across(c(real, utility, total), sum), .groups = "drop") |> 
    pivot_wider(names_from = line, values_from = c(real, utility, total))
  
  # Stop if a county is missing or a number was not read
  if (!setequal(j5$county, ohio_counties) || anyNA(j5)) {
    stop("Check the counties and lines in ", x)
  }
  
  # The same columns as pd30. Real property tax is after the reduction factors,
  #  and before the rollbacks and homestead exemption, as it is there.
  j5 |> 
    mutate(real_property_tax = real_levied - real_credit,
           total_property_tax = real_property_tax + utility_levied) |> 
    select(county,
           real_property_value           = real_value,
           public_utility_property_value = utility_value,
           total_property_value          = total_value,
           real_property_tax,
           public_utility_property_tax   = utility_levied,
           total_property_tax,
           special_assessments           = total_special) |> 
    # "year" is the tax year, which is the year in the file name. The taxes are
    #  paid the year after.
    mutate(year = y, payment_year = y + 1)
})

rpuabs_vals <- bind_rows(rpuabs_vals) |> 
  arrange(year, county)

write_csv(rpuabs_vals, paste0(local_dir, "/rpuabs.csv"))
write_rds(rpuabs_vals, paste0(local_dir, "/rpuabs.rds"))
