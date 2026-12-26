# Ohio Taxation statistics: property values by district (DTE-93)
# The files come from the State of Ohio's file server. See 0-odt-functions.R for
#  how they are found. They are for the tax year in the file name.
# Together they take up about 310 MB, and the first download takes a few minutes.
#
# This only downloads the files. 3-proj/3-cauv-land-check.R reads the ones by
#  taxing district.

# ---- start --------------------------------------------------------------

library("tidyverse")
source("0-data/0-odt-functions.R")

# Create a directory for the data
local_dir    <- folder_create("0-data/odt")
data_source  <- folder_create("/raw", local_dir)
abstracts    <- paste0(data_series, "abstracts/")

# ---- dte93 --------------------------------------------------------------

dte93 <- folder_create("/dte93", data_source)

# Trying every version of a name means a new year is found on its own. ODT only
#  has 1999 to 2001 as .zip files with a Windows program (.exe) inside.

# Real Property Abstract by Taxing District
td_files <- odt_download(1994:year(Sys.Date()),
                         paste0(abstracts, c("absYYtd.xlsx", "absYYtd.xls",
                                             "absYYtd current.xls",
                                             "absYYtd.zip")),
                         dte93)

# Real Property Abstract by School District
sd_files <- odt_download(1994:year(Sys.Date()),
                         paste0(abstracts, c("absYYsd.xlsx", "absYYsd.xls",
                                             "absYYsd version 3.0.xls",
                                             "absYYsd.zip")),
                         dte93)

# Taxable Property Values by Joint Vocational School District
jvs_files <- odt_download(2009:year(Sys.Date()),
                          paste0(abstracts, "jvs_values_tyYY.xlsx"),
                          dte93)
