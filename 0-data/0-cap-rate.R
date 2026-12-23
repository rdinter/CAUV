# Capitalization rate inputs. Updates the non-ODT columns of
#  0-data/cap_rate/capitalization_rate.csv:
#  - equity_rate_usda: USDA-ERS "Rate of return on farm equity, total"
#    (artificialKey RTAUSPRRE--P) from the Farm Income and Wealth Statistics
#    data files. ODT's equity rate is the 25-year average of this series.
#  - chicago_fed_re_q1, kansas_fed_re_q1, dallas_fed_re_q1: first-quarter
#    farm real estate loan rates, a cross-check on the Farm Credit Services
#    rates ODT uses.
#
# The ODT columns (*_odt) are entered by hand from the explainer PDFs; see
#  0-data/odt/odt_values_notes.md. This script never changes them.
#
# Keep in mind that the values used for capitalization rates may be jumbled!
#  For instance, the rollbacks used in the tax year 2019 formula would be based
#  on the value that ODT has for the tax year 2018! Please read the
#  documentation for the capitalization rate.
#
# 0-data/cap_rate/capitalization_rate_alt.csv (used by 4-presentations/) was
#  built from the Kansas City Fed Ag Finance Databook, whose download link no
#  longer works. It is now a static 2019 snapshot that this script does not
#  rebuild.

# ---- start --------------------------------------------------------------

library("httr")
library("readxl")
library("rvest")
library("tidyverse")

local_dir    <- "0-data/cap_rate"
data_source  <- paste0(local_dir, "/raw")
if (!file.exists(local_dir)) dir.create(local_dir, recursive = T)
if (!file.exists(data_source)) dir.create(data_source, recursive = T)

cap_rate <- read_csv("0-data/cap_rate/capitalization_rate.csv",
                     na = "NA", show_col_types = FALSE)

# Some sites refuse requests without a browser-like user agent.
ua <- user_agent("Mozilla/5.0 (X11; Linux x86_64) CAUV-research")
fetch <- function(url, file) {
  res <- GET(url, ua, write_disk(file, overwrite = TRUE), timeout(300))
  if (http_error(res)) {
    unlink(file)
    stop("download failed (HTTP ", status_code(res), "): ", url)
  }
  invisible(file)
}

# ---- ers ----------------------------------------------------------------

# The data-files page links one zip per release, newest first, e.g.
#  /media/30472/december-2-2026-release.zip, each holding a single CSV.
#  (Older pages linked files whose names contained "wealthstatisticsdata".)
ers_page <- paste0("https://www.ers.usda.gov/data-products/",
                   "farm-income-and-wealth-statistics/",
                   "data-files-us-and-state-level-farm-income-",
                   "and-wealth-statistics/")

ers_links <- GET(ers_page, ua) |>
  content(as = "text", encoding = "UTF-8") |>
  read_html() |>
  html_elements("a") |>
  html_attr("href") |>
  str_subset("release\\.zip$") |>
  unique()
if (length(ers_links) == 0) stop("no release zips found on ", ers_page)

release_date <- function(x) {
  as.Date(str_extract(basename(x), "^[a-z]+-\\d+-\\d{4}"), format = "%B-%d-%Y")
}
latest <- ers_links[which.max(release_date(ers_links))]
latest <- if (startsWith(latest, "http")) latest else
  paste0("https://www.ers.usda.gov", latest)

zip_file <- file.path(data_source, basename(latest))
if (!file.exists(zip_file)) fetch(latest, zip_file)
csv_name <- unzip(zip_file, list = TRUE)$Name[1]
unzip(zip_file, files = csv_name, exdir = data_source, overwrite = TRUE)

ers <- read_csv(file.path(data_source, csv_name), show_col_types = FALSE,
                locale = locale(encoding = "latin1"))

ers_equity <- ers |>
  filter(artificialKey == "RTAUSPRRE--P", State == "US") |>
  distinct(Year, Amount) |>
  transmute(tax_year = Year, equity_rate_usda = round(Amount / 100, 6))
stopifnot(!anyDuplicated(ers_equity$tax_year))

# Every year in the ERS series gets a row; existing rows keep their ODT columns.
cap_rate <- cap_rate |>
  select(-equity_rate_usda) |>
  full_join(ers_equity, by = "tax_year") |>
  relocate(equity_rate_usda, .after = cap_rate_odt) |>
  arrange(tax_year)

cat("ERS release:", basename(latest), "- equity rate through",
    max(ers_equity$tax_year), "\n")

# ---- fed-rates ----------------------------------------------------------

# First-quarter real estate loan rates. Each source is optional: if a
#  download fails, the column keeps its existing values.
update_fed <- function(cap_rate, col, getter) {
  new <- tryCatch(getter(), error = function(e) {
    message(col, " not updated: ", conditionMessage(e))
    NULL
  })
  if (is.null(new)) return(cap_rate)
  q1 <- new |>
    filter(lubridate::month(date) == 3) |>
    transmute(tax_year = lubridate::year(date), new_value = round(value / 100, 6))
  cap_rate |>
    left_join(q1, by = "tax_year") |>
    mutate(!!col := coalesce(new_value, .data[[col]])) |>
    select(-new_value)
}

# Chicago Fed AgLetter, interest rates on new farm loans:
#  https://www.chicagofed.org/research/data/ag-conditions/index
get_chicago <- function() {
  url <- paste0("https://www.chicagofed.org/~/media/others/research/data/",
                "agconditions/interest-rates-csv.csv")
  f <- fetch(url, file.path(data_source, basename(url)))
  read_csv(f, col_names = c("YYYYQ", "operating", "feeder", "value"),
           skip = 2, show_col_types = FALSE, col_types = cols(.default = "c")) |>
    mutate(date = as.Date(paste0(YYYYQ, "/01"), format = "%Y/%m/%d") - 1,
           value = suppressWarnings(as.numeric(value))) |>
    filter(!is.na(date), !is.na(value))
}

# Kansas City Fed agricultural credit survey, fixed real estate rates. This
#  2021 link no longer works; update it when a stable one is found.
get_kc <- function() {
  url <- paste0("https://www.kansascityfed.org/~/media/files/publicat/",
                "research/indicatorsdata/agcredit/data/2021/",
                "fixedinterestrates_kc.xls")
  f <- fetch(url, file.path(data_source, basename(url)))
  read_excel(f, sheet = "Real Estate", skip = 5) |>
    fill(Year) |>
    mutate(date = as.Date(paste0(Year, c("-03-31", "-06-30", "-09-30",
                                         "-12-31")[Qtr.])),
           value = as.numeric(District)) |>
    filter(!is.na(date), !is.na(value))
}

# Dallas Fed agricultural survey: https://www.dallasfed.org/research/surveys/agsurvey
#  The agrates.xlsx link returned 404 in December 2026.
get_dallas <- function() {
  url <- paste0("https://www.dallasfed.org/-/media/Documents/research/",
                "AgSurvey/data/agrates.xlsx")
  f <- fetch(url, file.path(data_source, basename(url)))
  quarter_end <- c(Q1 = "-03-31", Q2 = "-06-30", Q3 = "-09-30", Q4 = "-12-31")
  read_excel(f, "fixed", skip = 3) |>
    mutate(date = as.Date(paste0(str_sub(Date, 1, 4),
                                 quarter_end[str_sub(Date, -2)])),
           value = as.numeric(`Long-term farm real estate`)) |>
    filter(!is.na(date), !is.na(value))
}

cap_rate <- cap_rate |>
  update_fed("chicago_fed_re_q1", get_chicago) |>
  update_fed("kansas_fed_re_q1", get_kc) |>
  update_fed("dallas_fed_re_q1", get_dallas)

# ---- save ---------------------------------------------------------------

# Same layout as the hand-edited file: quoted header, missing values as "NA".
out <- format_csv(cap_rate, na = '"NA"')
out <- sub("^[^\n]*", paste0('"', names(cap_rate), '"', collapse = ","), out)
writeLines(out, "0-data/cap_rate/capitalization_rate.csv", sep = "")
