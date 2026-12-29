# USDA's forecasts of the U.S. corn, soybean and wheat prices, from its monthly
#  report, World Agricultural Supply and Demand Estimates (WASDE):
#  https://esmis.nal.usda.gov/publication/world-agricultural-supply-and-demand-estimates
#
# Ohio's price for a marketing year comes out in February, after the harvest.
#  Until then, 2-calc/2-calc-prices.R uses these forecasts to say what to expect.
#
# Each report has one forecast of the average price farmers get over the
#  marketing year. A new marketing year is added every May. Older reports give
#  a range, such as 3.20-3.50, and this keeps the middle of it. Each row is what
#  USDA said that month, so past forecasts can be compared with what happened.
#
# It only reads reports that aren't in the output yet. To read them all again:
#  Rscript 0-data/0-usda-forecasts.R --all (about 340 reports, a few minutes)
# automated.R --download runs this every week.
#
# Output: 0-data/usda_forecasts/wasde_prices.csv, dollars per bushel
#  report    first day of the month the report came out
#  year      marketing year, by the year of the harvest (2026 = 2026/27)
#  *_price   forecast U.S. price for that marketing year
#  *_last    U.S. price of the marketing year before, as that report had it

# ---- start --------------------------------------------------------------

library("httr")
library("tidyverse")

local_dir <- "0-data/usda_forecasts"
raw_dir   <- paste0(local_dir, "/raw")
output    <- paste0(local_dir, "/wasde_prices.csv")
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)

all_reports <- "--all" %in% commandArgs(trailingOnly = TRUE) ||
  !file.exists(output)

site <- "https://esmis.nal.usda.gov"
page <- paste0(site, "/publication/",
               "world-agricultural-supply-and-demand-estimates?page=")

get_page <- function(url) {
  resp <- RETRY("GET", url, timeout(60), times = 4, quiet = TRUE)
  stop_for_status(resp)
  Sys.sleep(0.3)
  resp
}

# ---- list ---------------------------------------------------------------

# Ten or so reports on each page of the list, newest first. The text versions
#  start in 1998, on about the 35th page. There are none from October 2010 to
#  September 2016, so those come from the PDFs, which need pdftotext (from
#  poppler-utils, as for ODT's explainers).
report_links <- function(number) {
  html <- content(get_page(paste0(page, number)), "text", encoding = "latin1")
  str_extract_all(html, "/sites/[^\"]+\\.(txt|pdf)")[[1]]
}
links <- unlist(map(if (all_reports) 0:34 else 0, report_links))
if (length(links) == 0) stop("No reports found. Has the website changed?")

reports <- tibble(link = unique(links)) |>
  # Not the notices about the reports, or versions that were replaced
  filter(!str_detect(link, "Announcement|SpecialReport|ORIG")) |>
  mutate(release = str_match(link, "release-files/(3t945q76s/[^/]+|[^/]+)")[, 2],
         pdf = str_detect(link, "pdf$"),
         # Some have the same file name, so save each under its whole address
         file = file.path(raw_dir, str_replace_all(
           str_remove(link, "^/sites/default/release-files/"), "/", "_"))) |>
  filter(!pdf | all(pdf), .by = release)

walk2(reports$link, reports$file, function(link, file) {
  if (!file.exists(file)) {
    writeBin(content(get_page(paste0(site, link)), "raw"), file)
  }
  if (str_detect(file, "pdf$") && !file.exists(paste0(file, ".txt"))) {
    status <- system2("pdftotext", c("-layout", shQuote(file),
                                     shQuote(paste0(file, ".txt"))))
    if (status != 0) stop("pdftotext couldn't read ", file)
  }
})
reports <- mutate(reports, file = if_else(pdf, paste0(file, ".txt"), file))

# ---- read ---------------------------------------------------------------

# The prices in a line of a table: "3.20- 3.50" counts as one, 3.35
read_prices <- function(line) {
  line <- str_remove(line, "^.*?/ ?bu\\.?\\) *([0-9]/)?")
  str_extract_all(line, "\\d+\\.\\d+( *- *\\d+\\.\\d+)?")[[1]] |>
    map_dbl(~ mean(as.numeric(str_split(.x, "-")[[1]])))
}

read_report <- function(file) {
  text  <- read_lines(file, progress = FALSE)
  # "WASDE - 678 - 11     December 2026" or "WASDE-417 December 10, 2004"
  title <- str_match(text, paste0("WASDE *- *\\d+.*?([A-Z][a-z]+) +",
                                  "(?:\\d+, *)?((?:19|20)\\d\\d)"))
  title <- title[!is.na(title[, 1]) & title[, 2] %in% month.name, , drop = FALSE]
  if (nrow(title) == 0) return(NULL)
  report <- make_date(as.numeric(title[1, 3]), match(title[1, 2], month.name))

  # The table each line is in, from the headings above it
  heading <- case_when(
    str_detect(text, "U\\.S\\. +Wheat +Supply") ~ "wheat",
    str_detect(text, "Wheat +by +Class|WHEAT +BY +CLASS") ~ "other",
    str_detect(text, "^ *:? *CORN\\b") ~ "corn",
    str_detect(text, "^ *:? *SOYBEANS\\b") ~ "soy",
    str_detect(text, "^ *:? *(FEED GRAINS|SORGHUM|BARLEY|OATS|SOYBEAN )") ~
      "other")
  tibble(crop = heading, text) |>
    fill(crop) |>
    filter(crop %in% c("corn", "soy", "wheat"),
           str_detect(text, regex("farm ?price ?\\(\\$/ ?bu", TRUE))) |>
    slice(1, .by = crop) |>
    mutate(prices = map(text, read_prices),
           price = map_dbl(prices, last),
           # May reports have no forecast from the month before
           last = map_dbl(prices, ~ .x[2]),
           report = report,
           # Every May report starts a new marketing year
           year = year(report) - (month(report) < 5)) |>
    select(report, year, crop, price, last)
}

prices <- map(reports$file, read_report) |>
  list_rbind(names_to = "order") |>
  # If a report was corrected, the list has the newest version first
  slice_min(order, by = c(report, crop)) |>
  select(-order) |>
  pivot_wider(names_from = crop, values_from = c(price, last),
              names_glue = "{crop}_{.value}")

if (!all_reports) {
  prices <- read_csv(output, show_col_types = FALSE) |>
    rows_upsert(prices, by = c("report", "year"))
}
prices <- arrange(prices, report)

# ---- check --------------------------------------------------------------

# A misread column would show up as a missing price or an odd jump
jump <- prices |>
  summarise(across(ends_with("_price"), ~ max(abs(log(.x / lag(.x))),
                                              na.rm = TRUE)), .by = year)
stopifnot(!anyNA(prices), !anyDuplicated(prices$report),
          all(select(jump, -year) < 0.5))

write_csv(mutate(prices, across(-c(report, year), ~ round(.x, 4))), output)
cat(nrow(prices), "reports, through", format(max(prices$report), "%B %Y"), "\n")
