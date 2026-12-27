# Shared helpers for the 0-odt-*.R scripts that download property tax data from
#  the Ohio Department of Taxation (ODT). Those scripts source() this file, so
#  there is no need to run it on its own.
#
# ODT used to list these files on "Tax Data Series" web pages, which the scripts
#  read to find each link. ODT has removed those pages. The files themselves are
#  still on the State of Ohio's file server, in folders that match the old
#  website, so the scripts now ask that server for each file by name.

library("httr")
library("readxl")
library("tidyverse")

odt_server <- "https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/"

# Folder on that server with most of the property tax tables
data_series <- "tax_analysis/tax_data_series/"

# ---- folders ------------------------------------------------------------

# Create a folder if it does not exist yet, and return its name
folder_create <- function(x, y = "") {
  temp <- paste0(y, x)
  if (!file.exists(temp)) dir.create(temp, recursive = T)
  return(temp)
}

# ---- years --------------------------------------------------------------

# 1999 -> "99" and 2005 -> "05", the way ODT writes years in file names
two_digits <- function(year) sprintf("%02d", year %% 100)

# "99" -> 1999 and "05" -> 2005
four_digits <- function(yy) {
  yy <- as.numeric(yy)
  ifelse(yy < 70, 2000 + yy, 1900 + yy)
}

# ---- download -----------------------------------------------------------

# Download one file from ODT's server. Returns TRUE if the file is there.
#  odt_path is the folder and file name after "tax.ohio.gov/". The server does
#  not mind whether letters are upper or lower case.
odt_get <- function(odt_path, save_as) {
  Sys.sleep(0.25) # a short pause so we do not flood the server
  temp <- tempfile()
  on.exit(unlink(temp))
  
  resp <- RETRY("GET", paste0(odt_server, URLencode(odt_path)),
                write_disk(temp, overwrite = T), timeout(120),
                times = 4, terminate_on = c(200, 404), quiet = T)
  
  # 404 means the server has no file with that name
  if (status_code(resp) == 404) return(FALSE)
  stop_for_status(resp, paste("download", odt_path))
  # An error page is not a data file, even if the server calls it a success
  if (grepl("html", http_type(resp))) {
    stop("ODT sent a web page instead of the file ", odt_path)
  }
  
  file.copy(temp, save_as, overwrite = T)
}

# Download one file per year. ODT is not consistent about names, so "names" is a
#  list of patterns to try in order, where YY stands for the two-digit year and
#  YYYY for the four-digit year. Years that are already downloaded are skipped.
# Returns a table of each year and its local file (NA if ODT has no such file).
odt_download <- function(years, names, folder) {
  files <- map_chr(years, function(year) {
    options <- names |> 
      str_replace_all("YYYY", as.character(year)) |> 
      str_replace_all("YY", two_digits(year))
    local   <- paste0(folder, "/", tolower(basename(options)))
    
    # Already have it
    if (any(file.exists(local))) return(local[file.exists(local)][1])
    
    for (i in seq_along(options)) {
      if (odt_get(options[i], local[i])) return(local[i])
    }
    return(NA_character_)
  })
  
  missing <- years[is.na(files)]
  if (length(missing) > 0) {
    message(basename(folder), ": ODT has no file for ",
            paste(missing, collapse = ", "))
  }
  
  tibble(year = years, file = files)
}

# ---- read ---------------------------------------------------------------

# The 88 Ohio counties, in lower case
ohio_counties <- read_csv("0-data/odt/tax_reappraisals.csv",
                          show_col_types = F)$county |> 
  unique()

# Read a table with one row per county. The title, notes and blank rows change
#  from year to year, so this looks for the cell that says "Adams" (the first
#  county) and keeps the 88 county rows from there to Wyandot (the last one).
# Columns that are empty for Adams, or only hold a "%" sign, are dropped.
# The first column comes back as "county" and the rest as V2, V3 and so on.
read_county_table <- function(file, sheet = 1) {
  cells <- read_excel(file, sheet = sheet, col_names = F, col_types = "text",
                      .name_repair = "minimal") |> 
    as.matrix()
  cells[is.na(cells)] <- ""
  cells <- trimws(cells)
  
  adams      <- which(tolower(cells) == "adams", arr.ind = T)[1, ]
  county_col <- adams["col"]
  wyandot    <- which(tolower(cells[, county_col]) == "wyandot")[1]
  
  cells <- cells[adams["row"]:wyandot, county_col:ncol(cells)]
  cells <- cells[, !(cells[1, ] %in% c("", "%"))]
  colnames(cells) <- c("county", paste0("V", 2:ncol(cells)))
  
  counties <- as_tibble(cells) |> 
    mutate(county = tolower(county),
           # ODT misspells these two in some years
           county = case_when(county == "putnum"    ~ "putnam",
                              county == "guernesey" ~ "guernsey",
                              T ~ county)) |> 
    # Leaves out blank rows and page breaks between counties
    filter(county %in% ohio_counties) |> 
    # ODT writes N.A. when a county did not report. Any other text gives a
    #  warning, because it would mean a number was not read.
    mutate(across(-county, ~as.numeric(na_if(na_if(.x, "N.A."), "NA"))))
  
  # Stop if ODT's layout changed in a way this does not handle
  if (!setequal(counties$county, ohio_counties) || nrow(counties) != 88) {
    stop("Did not find all 88 counties in ", file)
  }
  counties
}
