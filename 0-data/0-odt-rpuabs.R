# Ohio Taxation statistics: value and taxes from the Abstract of the Tax
#  Duplicate of Real and Public Utility Property (RPUAbs)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found.
#
# ODT discontinued the PD-30 table (0-odt-pd30.R) after tax year 2018. This
#  abstract has the same information for every taxing district, so adding the
#  districts up by county continues PD-30. For tax year 2018, which both have,
#  the results are the same.
#
# ODT does not add up real property tax the same way in every county and year (see
#  errata-tax-data.md), so there are two columns for it:
#   real_property_tax           what ODT published: taxes levied minus credits
#   real_property_tax_adjusted  worked out from the tax rates and taxable value,
#                                so that counties and years can be compared
#
# agricultural_recoupment is the tax charged when land leaves CAUV: the owner
#  pays back the tax savings from the last three years. PD-30 does not have it.
#  Some counties have zeros that are probably missing numbers (see
#  errata-tax-data.md).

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
                  "Agricultural recoupment taxes"                = "recoupment",
                  "Credit from reduction factors"                = "credit",
                  "Total tax rate levied for all purposes"       = "rate",
                  "Composite reduction factor"                   = "factor")

rpuabs_vals <- map2(tax_files$file, tax_files$year, function(x, y){
  # Some years have a second sheet that describes the lines
  sheet <- setdiff(excel_sheets(x), "Field Description")[1]
  # The headings are in the fourth row. Extra blank columns get a made-up name.
  j5 <- suppressMessages(read_excel(x, sheet = sheet, skip = 3,
                                    col_types = "text"))
  
  j5 <- j5 |> 
    mutate(line = rpuabs_lines[str_squish(`Field Name`)],
           county = tolower(str_squish(`County Name`))) |> 
    filter(!is.na(line))
  
  # Adjusted real property tax, worked out for each taxing district and class:
  #  value x tax rate x (1 - reduction factor). The rate is in mills, which are
  #  dollars of tax per $1,000 of value.
  adjusted <- j5 |> 
    select(county, district = `Taxing District Number`, line,
           class_1 = `Total Class 1`, class_2 = `Total Class 2`) |> 
    pivot_longer(c(class_1, class_2), names_to = "class",
                 values_to = "amount") |> 
    # A few districts with no property are left blank, which counts as zero
    mutate(amount = coalesce(as.numeric(amount), 0)) |> 
    pivot_wider(names_from = line, values_from = amount) |> 
    mutate(tax = value * rate / 1000,
           # Where ODT left out the reduction factor but does list a credit,
           #  use that credit (mostly Fayette County, 2018-2020)
           reduction = if_else(factor == 0, credit, tax * factor))
  
  # Stop if a district has property but no tax rate
  if (any(adjusted$value > 0 & adjusted$rate == 0)) {
    stop("A taxing district has no tax rate in ", x)
  }
  
  adjusted <- adjusted |> 
    group_by(county) |> 
    summarise(real_property_tax_adjusted = sum(tax - reduction)) |> 
    # ODT repeated Pickaway County's 2022 values in 2023, so there is no correct
    #  value to work from
    mutate(real_property_tax_adjusted =
             if_else(county == "pickaway" & y == 2023, NA,
                     real_property_tax_adjusted))
  
  j5 <- j5 |> 
    filter(!line %in% c("rate", "factor")) |> 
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
  
  # The same columns as pd30, plus the last two. Real property tax is after the
  #  reduction factors, and before the rollbacks and homestead exemption, as it
  #  is there.
  j5 |> 
    left_join(adjusted, by = "county") |> 
    mutate(real_property_tax = real_levied - real_credit,
           total_property_tax = real_property_tax + utility_levied) |> 
    select(county,
           real_property_value           = real_value,
           public_utility_property_value = utility_value,
           total_property_value          = total_value,
           real_property_tax,
           public_utility_property_tax   = utility_levied,
           total_property_tax,
           special_assessments           = total_special,
           real_property_tax_adjusted,
           agricultural_recoupment       = total_recoupment) |> 
    # "year" is the tax year, which is the year in the file name. The taxes are
    #  paid the year after.
    mutate(year = y, payment_year = y + 1)
})

rpuabs_vals <- bind_rows(rpuabs_vals) |> 
  arrange(year, county)

write_csv(rpuabs_vals, paste0(local_dir, "/rpuabs.csv"))
write_rds(rpuabs_vals, paste0(local_dir, "/rpuabs.rds"))
