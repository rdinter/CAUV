# Look for new ODT and OSU files that somebody has to add by hand.
#
# ODT and OSU change their file names from year to year, so the download
#  scripts have a list of names that needs a new entry each year. This script
#  looks for files that aren't on those lists yet. It changes nothing in the
#  repository. If it finds something, it writes a to-do list to the file named
#  on the command line, and .github/workflows/update-data.yml opens an issue
#  with it.
#
#   Rscript automation/check-new-files.R new-files.md

# ---- start --------------------------------------------------------------

library("httr")
library("rvest")
library("tidyverse")

output <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(output)) output <- "new-files.md"

agent <- user_agent("Mozilla/5.0 (compatible; research script)")
today <- Sys.Date()
todo  <- character()

# The latest year among the files in a folder, from the first four digits of
#  each name
latest_year <- function(folder, pattern) {
  names <- dir(folder, pattern = pattern)
  max(as.numeric(str_extract(names, "\\d{4}")))
}

# ---- odt ----------------------------------------------------------------

# ODT's web page blocks scripts, but the server with its files doesn't. Try
#  the names that ODT has used in recent years, spelling mistakes included.
odt_server <- "https://dam.assets.ohio.gov/"
folders    <- c("real_property/", "personal_property/")

on_server <- function(url) {
  answer <- tryCatch(HEAD(url, agent, timeout(60)), error = function(e) NULL)
  Sys.sleep(1)
  if (is.null(answer)) {
    message("No answer from ", url)
    return(FALSE)
  }
  status_code(answer) == 200
}

look_for <- function(type, year, names) {
  urls <- paste0(odt_server, type, "/upload/tax.ohio.gov/",
                 rep(folders, each = length(names)), year, names)
  urls[map_lgl(urls, on_server)]
}

odt_page <- "https://tax.ohio.gov/government/real-state/cauv"

next_table <- latest_year("0-data/soils/raw", "^cauv_\\d{4}\\.") + 1
tables     <- look_for("raw", next_table,
                       c("cauvtable.xlsx", "cauvtable2.xlsx",
                         "_cauv_table.xlsx"))

next_explainer <- latest_year("0-data/odt/explainers",
                              "^Explanation of \\d{4}.*pdf$") + 1
explainers     <- look_for("image", next_explainer,
                           c("explanationwithexhibts.pdf",
                             "explanationwithexhibits.pdf",
                             "Explanationwithexhibts.pdf",
                             "Explanationwithexhibits.pdf"))

if (length(tables) > 0) {
  todo <- c(todo, paste0(
    "- [ ] **ODT's soil table for tax year ", next_table, " is out**: ",
    tables[1], ". Add it to `cauv_files` in `0-data/0-ohio-cauv.R`."))
}
if (length(explainers) > 0) {
  todo <- c(todo, paste0(
    "- [ ] **ODT's explanation for tax year ", next_explainer, " is out**: ",
    explainers[1], ". Add it to `expl_files` in ",
    "`0-data/0-odt-explanations.R`. Then add the year to the ODT columns of ",
    "`0-data/cap_rate/capitalization_rate.csv` and to ",
    "`tests/woodland_costs.csv`, and settle any figures that the script ",
    "says are printed two ways in `0-data/odt/odt_values_by_hand.csv`."))
}

# ODT may use a name that isn't tried above. It usually publishes in July or
#  August, so ask somebody to look from September on.
overdue <- function(year) today >= as.Date(paste0(year, "-09-01"))
if (length(tables) == 0 && overdue(next_table)) {
  todo <- c(todo, paste0(
    "- [ ] **ODT's soil table for tax year ", next_table, " wasn't found** ",
    "under the usual names. ODT usually publishes it in July or August. ",
    "Look for it on [ODT's page](", odt_page, ")."))
}
if (length(explainers) == 0 && overdue(next_explainer)) {
  todo <- c(todo, paste0(
    "- [ ] **ODT's explanation for tax year ", next_explainer,
    " wasn't found** under the usual names. ODT usually publishes it in ",
    "July or August. Look for it on [ODT's page](", odt_page, ")."))
}

# ---- osu ----------------------------------------------------------------

# OSU's page links its budgets. Keep the corn, soybean and wheat budgets that
#  could be the ones ODT uses, for the latest year in budget_files or later,
#  and drop the names that 0-osu-budgets.R already has.
osu_page   <- "https://farmoffice.osu.edu/farm-management/enterprise-budgets"
osu_script <- "0-data/0-osu-budgets.R"
osu_year   <- read_csv("0-data/osu_budget/osu_budgets - R.csv",
                       show_col_types = FALSE)$year |>
  max()

osu_links <- tryCatch({
  answer <- GET(osu_page, agent, timeout(60))
  stop_for_status(answer)
  answer |>
    content(as = "text", encoding = "UTF-8") |>
    read_html() |>
    html_elements("a") |>
    html_attr("href")
}, error = function(e) {
  message("Could not read OSU's page: ", conditionMessage(e))
  character()
})

budgets <- osu_links |>
  str_subset("/enterprisebudgets/.*\\.xlsx?$") |>
  basename() |>
  map_chr(URLdecode) |>
  unique()
if (length(osu_links) > 0 && length(budgets) == 0) {
  message("OSU's page has no links to budgets: has it changed?")
}

listed      <- paste(read_lines(osu_script), collapse = "\n")
new_budgets <- tibble(file = budgets) |>
  mutate(year = as.numeric(str_extract(file, "20\\d{2}"))) |>
  filter(str_detect(file, regex("^(corn|soy|wheat)", ignore_case = TRUE)),
         !str_detect(file, regex("organic|silage|non-?gmo",
                                 ignore_case = TRUE)),
         year >= osu_year,
         !str_detect(listed, fixed(file))) |>
  arrange(year, file)

if (nrow(new_budgets) > 0) {
  todo <- c(todo, paste0(
    "- [ ] **OSU has posted new crop budgets**: ",
    paste0("`", new_budgets$file, "`", collapse = ", "), ". Add them in `",
    osu_script, "`: OSU's final budgets (usually posted in May) go in ",
    "`budget_files`, and earlier versions in `estimate_files`. They are on ",
    "[OSU's page](", osu_page, ")."))
}

# ---- write --------------------------------------------------------------

if (length(todo) == 0) {
  cat("No new files to add by hand.\n")
} else {
  # No dates here: the workflow compares this text with the last issue, so
  #  that it doesn't open the same one every week
  text <- c("The weekly check found files that the scripts can't add by ",
            "themselves:\n\n", paste0(todo, "\n"),
            "\nAfterwards, run `Rscript automated.R --download` and commit ",
            "the results. `AGENTS.md` has the details.\n")
  cat(text, sep = "", file = output)
  cat(text, sep = "")
}
