# The CAUV of every parcel in each year, from county auditors' records
#
# Fourteen of the auditors in 0-county-soils.R publish each parcel's value for
#  every past year, not just the current one. 3-proj/3-parcel-check.R uses them
#  to see when and how a county's values changed.
#
# This script saves a small file for each county, with only the parcel's
#  internal number, the year and the CAUV:
#  0-data/soils/raw/counties/<county>/values.csv.gz. These files are about single
#  parcels, so they stay out of the repository. The downloads also have owners'
#  names, so each one is deleted as soon as the values have been read.
#
# The downloads add up to a few GB and are only made once. To get newer values,
#  delete values.csv.gz, "Parcel Soil.xml" and "Parcel Land.xml" from the county's
#  folder, and run this script and 0-county-soils.R. All three should come from
#  about the same date.

# ---- start --------------------------------------------------------------

library("tidyverse")
library("httr")

county_dir <- "0-data/soils/raw/counties"

# The same links as in 0-county-soils.R
sources <- tribble(
  ~county, ~url,
  "belmont",    "https://belmontcountyauditor.org/api/Document/PublicRecordsRequest.zip",
  "brown",      "https://realestate.browncountyauditor.org/api/Document/ExtractXML.zip",
  "carroll",    "https://carrollcountyauditor.us/api/Document/PublicRecords.zip",
  "clinton",    "https://clintoncountyauditor.org/api/Document/PublicRecordsXML.zip",
  "erie",       "https://auditor.eriecounty.oh.gov/api/Document/PublicRecordsRequest.zip",
  "fayette",    "https://www.fayettecountyauditor.org/api/Document/PublicRecordsRequest.zip",
  "holmes",     "https://www.holmescountyauditor.org/api/Document/PublicRecordsXml.zip",
  "huron",      "https://huron-auditor-public.issg.io/api/Document/PublicRecords.zip",
  "knox",       "https://auditor.knoxcounty.oh.gov/api/Media?p=Documents/PublicRecords.zip",
  "logan",      "https://realestate.logancountyohio.gov/api/Document/PublicRecordsXML.zip",
  "lorain",     "https://loraincountyauditor.gov/api/Document/PublicRecordsXML.zip",
  "morgan",     "https://www.morgancountyauditor.org/api/Document/XMLExtract.zip",
  "seneca",     "https://senecacountyauditoroh.gov/api/Media?p=Documents/PublicRecords.zip",
  "tuscarawas", "https://auditor.co.tuscarawas.oh.us/media/Documents/PublicRecordsXML.zip")

# ---- read ---------------------------------------------------------------

# "Parcel Value.xml" can be larger than 600 MB, so read it in pieces, straight
#  from the zip file. Each parcel and year is one tag, <Parcel_Value ... />.
read_values <- function(zipped) {
  value_of <- function(tags, name) {
    str_match(tags, paste0(" ", name, "=\"([^\"]*)\""))[, 2]
  }
  xml <- unz(zipped, "Parcel Value.xml", open = "rb")
  on.exit(close(xml))
  left_over <- ""
  pieces <- list()
  repeat {
    bytes <- readBin(xml, "raw", 2e7)
    if (length(bytes) == 0) break
    text <- paste0(left_over, iconv(rawToChar(bytes[bytes != 0]), "latin1",
                                    "UTF-8"))
    # Keep the unfinished tag at the end for the next piece
    last <- max(gregexpr(">", text, fixed = TRUE)[[1]])
    left_over <- substr(text, last + 1, nchar(text))
    tags <- str_extract_all(substr(text, 1, last), "<Parcel_Value [^>]*>")[[1]]
    # "Starting Value" is the value for the year. Other rows are later changes.
    pieces[[length(pieces) + 1]] <-
      tibble(parcel = value_of(tags, "Property_ID"),
             year   = as.numeric(value_of(tags, "Tax_Year")),
             style  = value_of(tags, "Style"),
             cauv   = as.numeric(value_of(tags, "CAUV_Land_100"))) |>
      filter(style == "Starting Value", cauv > 0, year >= 2009) |>
      select(-style)
  }
  bind_rows(pieces) |> arrange(parcel, year)
}

# ---- download -----------------------------------------------------------

pwalk(sources, function(county, url) {
  values_file <- paste0(county_dir, "/", county, "/values.csv.gz")
  if (file.exists(values_file)) return(invisible())
  dir.create(dirname(values_file), showWarnings = FALSE, recursive = TRUE)
  zipped <- tempfile(fileext = ".zip")
  on.exit(unlink(zipped))
  message("Downloading ", county)
  RETRY("GET", url, write_disk(zipped, overwrite = TRUE), times = 3,
        pause_base = 10, timeout(1200)) |>
    stop_for_status()
  values <- read_values(zipped)
  stopifnot(nrow(values) > 10000)
  write_csv(values, values_file)
})
