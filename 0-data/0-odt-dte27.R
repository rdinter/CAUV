# Ohio Taxation statistics: property tax rates by district (DTE-27)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found. They are for the tax year in the file name.
# Together they take up about 270 MB, and the first download takes a few minutes.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)
abstracts    <- paste0(data_series, "abstracts/")

# ---- dte27 --------------------------------------------------------------

dte27 <- folder_create("/dte27", data_source)

# In 2026 ODT saved these files again as .xlsx with one plain table in each.
#  Trying every version of a name means a new year is found on its own.

# Millage Rates by School District
sd_files <- odt_download(1994:year(Sys.Date()),
                         paste0(abstracts, c("YYYY_sd_rates.xlsx",
                                             "YYYY-sd-rates.xlsx")),
                         dte27) |> 
  filter(!is.na(file))

# Millage Rates by Joint Vocational School District
jvs_files <- odt_download(2009:year(Sys.Date()),
                          paste0(abstracts, "jvs_rates_YYYY.xlsx"),
                          dte27)

# Aggregate Property Tax Rate Abstract by Taxing District
td_files <- odt_download(1996:year(Sys.Date()),
                         paste0(abstracts, c("tdratesYY.xlsx",
                                             "tdrateYY.xlsx")),
                         dte27)

# Property Tax Rate Abstract, with every levy in each taxing district
levy_files <- odt_download(1996:year(Sys.Date()),
                           paste0(abstracts, "ratesYY.xlsx"),
                           dte27)

# ---- school-districts ---------------------------------------------------

# ODT adds, drops and reorders columns between years, so this works out each
#  column's name from ODT's own heading rather than from its position.
sd_column <- function(heading) {
  x <- tolower(heading)
  
  id <- case_when(grepl("county name|^county$", x)         ~ "county",
                  grepl("political unit", x)               ~ "political_unit",
                  grepl("retrieval", x)                    ~ "info_number",
                  grepl("sd number|district number", x)    ~ "sd_number",
                  grepl("^school district( name)?$", x)    ~ "school_district")
  
  # A "Library Rate" with no class 1 and 2 rates beside it is inside millage,
  #  which is the same for every class
  lone_library <- grepl("library rate$", x) & !grepl("gross|class|sandusky", x) &
    !any(grepl("class i library", x))
  
  # What the levy pays for
  levy <- case_when(grepl("qualifying", x)      ~ "qualifying_nonbusiness",
                    grepl("mill floor", x)      ~ "mill_floor_rate",
                    grepl("^total|total ", x)   ~ "total_rate",
                    grepl("emergency", x)       ~ "emergency_rate",
                    grepl("substitute", x)      ~ "sub_levy_rate",
                    grepl("general fund", x)    ~ "general_fund_millage",
                    lone_library                ~ "library_millage",
                    grepl("expense", x)         ~ "current_expense_rate",
                    grepl("bond", x)            ~ "bond_rate",
                    grepl("recreation", x)      ~ "recreation_rate",
                    grepl("improvement", x)     ~ "improvement_rate",
                    grepl("library", x)         ~ "library_rate",
                    grepl("safety", x)          ~ "safety_rate",
                    grepl("acquisition", x)     ~ "acquisition_rate")
  
  # Class 1 is residential and agricultural property, class 2 is the rest. The
  #  gross rate is before the tax reduction factors, which differ by class.
  class <- case_when(grepl("class (ii|2)\\b", x) ~ "_class2",
                     grepl("class (i|1)\\b", x)  ~ "_class1",
                     levy %in% c("total_rate", "current_expense_rate",
                                 "recreation_rate", "improvement_rate",
                                 "library_rate", "safety_rate") ~ "_gross",
                     T ~ "")
  
  coalesce(id, paste0(levy, class))
}

sd_vals <- map2(sd_files$file, sd_files$year, function(x, y){
  cells <- suppressMessages(read_excel(x, col_names = F, col_types = "text"))
  # The headings are in the first row that has a "School District" column
  top   <- which(apply(cells, 1, function(row) {
    any(grepl("^school district( name)?$", tolower(trimws(row))))
  }))[1]
  
  j5 <- cells[-(1:top),]
  names(j5) <- sd_column(str_squish(unlist(cells[top,])))
  
  # Stop if ODT has a heading that sd_column() does not know
  if (any(grepl("^NA", names(j5))) || anyDuplicated(names(j5))) {
    stop("Check the headings in ", x)
  }
  
  j5 |> 
    filter(!is.na(county), !is.na(school_district)) |> 
    mutate(across(c(county, school_district), ~str_squish(tolower(.x))),
           across(-c(county, school_district), as.numeric),
           county = case_when(county == "putnum"    ~ "putnam",
                              county == "guernesey" ~ "guernsey",
                              T ~ county),
           year = y)
}) |> 
  bind_rows() |> 
  select(year, county, school_district, sd_number,
         political_unit, info_number, everything()) |> 
  arrange(year, county, school_district)

write_csv(sd_vals, paste0(local_dir, "/dte27_sd.csv"))
write_rds(sd_vals, paste0(local_dir, "/dte27_sd.rds"))

# The other three sets of files are downloaded but not read in yet
