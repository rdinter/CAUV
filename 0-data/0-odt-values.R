# Read the figures ODT used each year out of its explainer PDFs:
#  0-data/odt/odt_values_used.csv      the value for each year
#  0-data/odt/odt_values_readings.csv  every place it is printed
#
# ODT prints most figures more than once: in the tables of Sections A to D,
#  in the exhibits, and in worked examples ("sample calculations") for two
#  soils. Each explainer also repeats the examples of an earlier year. This
#  script reads all of them and compares them:
#   - where they agree, that is the value
#   - where they don't, it stops and lists what each one says. Decide which
#     is right and add a row to 0-data/odt/odt_values_by_hand.csv, with the
#     reason. (tests/validate-odt.R shows whether a choice reproduces ODT's
#     published soil values.)
#
# To add a year: add its PDF to 0-odt-explanations.R, run that script (it
#  also saves the PDF's text), then this one.
#
# The 2009-2019 PDFs are scans. Their text comes from OCR (explainers/ocr/),
#  which misreads some digits, so there the value is what most of the
#  readings say. A few 2006-2008 figures could be read only once. Those were
#  checked against the PDF pages (December 2026).

# ---- start --------------------------------------------------------------

library("tidyverse")
source("R/cauv-formula.R")   # round_half_up()

local_dir  <- "0-data/odt"
explainers <- paste0(local_dir, "/explainers")

crops <- c("corn", "soy", "wheat", "hay")

# Statewide yields in 1984, which ODT's "% increased yield" is based on. The
#  hay figure isn't printed, so hay yields are left out.
base_1984 <- c(corn = 118, soy = 36.5, wheat = 44, hay = NA)

# ---- text ---------------------------------------------------------------

# 0-odt-explanations.R saves the text of each PDF it downloads. The scans
#  were read once with OCR (explainers/ocr/ocr.sh).
pdfs <- tibble(pdf = list.files(explainers, "^Explanation of .*pdf$")) |>
  mutate(pdf_year = parse_number(pdf),
         scanned  = pdf_year < 2020,
         text     = paste0(explainers, if_else(scanned, "/ocr/", "/text/"),
                           pdf_year, ".txt"))

no_text <- filter(pdfs, !file.exists(text))
if (nrow(no_text) > 0) {
  stop("Run 0-data/0-odt-explanations.R to save the text of: ",
       paste(no_text$pdf, collapse = ", "))
}

read_text <- function(text) {
  tibble(line = read_lines(text)) |>
    mutate(page = cumsum(str_detect(line, "^===== PAGE"))) |>
    filter(!str_detect(line, "^===== PAGE"))
}

explained <- pdfs |>
  mutate(lines = map(text, read_text)) |>
  unnest(lines) |>
  # OCR sometimes reads the dollar sign as a 9 ("9264.12" for "$264.12").
  #  No figure per acre comes near $9,000.
  mutate(line = if_else(scanned,
                        str_replace_all(line, "\\b9(?=\\d{3}\\.\\d{2}\\b)",
                                        "$"),
                        line))

# All the numbers in a line of text, with percentages as shares
numbers <- function(x) {
  found <- str_extract_all(x, "[0-9]+(?:[.,][0-9]+)*%?")[[1]]
  value <- parse_number(found)
  if_else(str_detect(found, "%"), value / 100, value)
}

# ---- sample-calculations ------------------------------------------------

# The rows of a sample calculation, and the column each one gives
sample_rows <- c(yield    = "% *increased yield",
                 price    = "x +(crop )?price ?/ ?unit",
                 base     = "^\\W*base yield(?! *cost)",
                 cost_add = "x added unit cost(?! */)",
                 cost     = "base yield cost",
                 rotate   = "x cropping pattern",
                 cap_rate = "base cap rate")

samples <- explained |>
  mutate(starts = str_extract(line,
                              regex("20\\d\\d(?= CAUV sample calculation)",
                                    ignore_case = TRUE)),
         sample = cumsum(!is.na(starts))) |>
  # A sample ends with its page
  group_by(pdf_year, page, sample) |>
  mutate(tax_year = as.numeric(first(starts)),
         miami    = any(str_detect(line, "Miami"))) |>
  ungroup() |>
  filter(!is.na(tax_year)) |>
  expand_grid(item = names(sample_rows)) |>
  filter(str_detect(line, regex(sample_rows[item], ignore_case = TRUE))) |>
  mutate(rest  = str_remove(line, regex(paste0(".*?(", sample_rows[item],
                                               ")"), ignore_case = TRUE)),
         value = map(rest, numbers),
         # Hay was in the rotation through tax year 2009
         n     = case_when(item == "cap_rate" ~ 1,
                           tax_year < 2010    ~ 4,
                           TRUE               ~ 3)) |>
  # Skip a row that lost a number or a decimal point to OCR. Prices and
  #  costs are always printed with cents.
  filter(lengths(value) == n,
         !(item %in% c("price", "cost", "cost_add") &
             str_count(rest, "\\d\\.\\d\\d") < n)) |>
  mutate(crop = map(n, \(n) crops[seq_len(n)])) |>
  unnest(c(value, crop)) |>
  # Through 2009 the rotation depended on the soil's slope. This file has
  #  the one for flat soils, which is the Millgrove sample's.
  filter(!(item == "rotate" & tax_year < 2010 & miami)) |>
  # Since 2022 the yield factor is printed with only two decimals, too few
  #  to work the yield out from
  filter(!(item == "yield" & (pdf_year >= 2022 | crop == "hay"))) |>
  mutate(value = if_else(item == "yield",
                         round_half_up(round(value * base_1984[crop], 2), 1),
                         value),
         where = "sample calculation")

# ---- tables -------------------------------------------------------------

# Sections A to D, Exhibit A and the budgets, for the PDFs that have real
#  text. The last column of each table is the PDF's own tax year. (The
#  earlier columns are left out: ODT sometimes restates them.)
crop_names <- c(corn = "Corn", soy = "Soybeans", wheat = "Wheat")

own <- explained |>
  filter(!scanned) |>
  mutate(crop = names(crop_names)[match(str_extract(line, "^ *([A-Z]\\w+)",
                                                    group = 1), crop_names)])

last_number <- function(x) map_dbl(x, \(x) last(numbers(x)))

table_rows <- own |>
  filter(!is.na(crop))

from_tables <- bind_rows(
  # Section A: "Corn  118.0 bu  174.1 bu ... 179.8 bu"
  table_rows |>
    filter(str_detect(line, "(118\\.0|36\\.5|44\\.0) bu .* bu")) |>
    mutate(item = "yield", value = last_number(line), where = "Section A"),
  # Section C: "Corn  Bushel  $4.21 ... $4.49"
  table_rows |>
    filter(str_detect(line, "Bushel .*\\$")) |>
    mutate(item = "price", value = last_number(line), where = "Section C"),
  # Section D: "Corn  145 bu  $509.17 ... $593.42", then the same with
  #  "1 bu" for the cost of an extra bushel
  table_rows |>
    filter(str_detect(line, "\\b\\d\\d+ bu .*\\$")) |>
    mutate(item = "cost", value = last_number(line), where = "Section D"),
  table_rows |>
    filter(str_detect(line, "\\b\\d\\d+ bu .*\\$")) |>
    mutate(item = "base", value = map_dbl(line, \(x) numbers(x)[1]),
           where = "Section D"),
  table_rows |>
    filter(str_detect(line, " 1 bu .*\\$")) |>
    mutate(item = "cost_add", value = last_number(line),
           where = "Section D"))

# One line with all three crops: the rotation in Section B, and the average
#  yields in Exhibit A
three_crops <- bind_rows(
  own |>
    filter(str_detect(line, "% corn, .*% beans, and .*% wheat")) |>
    mutate(value = str_match(line, paste0("([0-9.]+)% corn, ([0-9.]+)% ",
                                          "beans, and ([0-9.]+)% wheat")),
           value = map(asplit(value, 1), \(x) as.numeric(x[-1]) / 100),
           item = "rotate", where = "Section B"),
  own |>
    filter(str_detect(line, "^ *Average 20\\d\\d-20\\d\\d ")) |>
    mutate(value = map(str_remove(line, "20\\d\\d-20\\d\\d"), numbers),
           item = "yield", where = "Exhibit A")) |>
  filter(map_lgl(value, \(x) length(x) == 3 && !anyNA(x))) |>
  mutate(crop = list(names(crop_names))) |>
  unnest(c(value, crop))

# The budgets in Exhibit D: a heading such as "2026 Wheat Budget (Final)",
#  and a last line with the base cost and the cost of an extra bushel
budgets <- own |>
  mutate(heading = str_extract(line,
                               regex("20\\d\\d (corn|soybean|wheat) budget",
                                     ignore_case = TRUE), group = 1),
         crop = c(corn = "corn", soybean = "soy",
                  wheat = "wheat")[str_to_lower(heading)]) |>
  group_by(pdf_year, page) |>
  fill(crop) |>
  ungroup() |>
  filter(!is.na(crop),
         str_detect(line, regex("^ *total costs .*\\$.*\\$",
                                ignore_case = TRUE))) |>
  mutate(value = map(line, numbers), item = list(c("cost", "cost_add")),
         where = "budget in Exhibit D") |>
  unnest(c(value, item))

# Section E: "Capitalization Rate   0.0860 or 8.6%"
cap_rate <- own |>
  filter(str_detect(line, "Capitalization Rate .* or .*%")) |>
  mutate(item = "cap_rate", value = last_number(line), where = "Section E")

# ---- compare ------------------------------------------------------------

readings <- bind_rows(from_tables, three_crops, budgets, cap_rate) |>
  mutate(tax_year = pdf_year) |>
  bind_rows(samples) |>
  mutate(column = if_else(item == "cap_rate", "cap_rate_odt",
                          paste0(crop, "_", item, "_odt")),
         value  = round(value, 4)) |>
  select(tax_year, column, value, pdf, scanned, page, where)

by_hand <- read_csv(paste0(local_dir, "/odt_values_by_hand.csv"),
                    col_types = "dcdc")

counted <- readings |>
  # What one PDF says in one place counts once per page
  count(tax_year, column, value, scanned = tax_year < 2020,
        name = "times") |>
  mutate(share = times / sum(times), .by = c(tax_year, column))

# In the scans, take what most readings say. Elsewhere they must all agree.
agreed <- counted |>
  filter(share > 0.5, scanned | share == 1)

unsettled <- counted |>
  anti_join(agreed,  by = c("tax_year", "column")) |>
  anti_join(by_hand, by = c("tax_year", "column"))

if (nrow(unsettled) > 0) {
  readings |>
    semi_join(unsettled, by = c("tax_year", "column")) |>
    arrange(tax_year, column) |>
    select(tax_year, column, value, page, where, pdf) |>
    print(n = Inf, width = Inf)
  stop("ODT's figures above disagree (or OCR misread them). Look at the ",
       "PDF pages and add the right value to odt_values_by_hand.csv.")
}

values <- agreed |>
  anti_join(by_hand, by = c("tax_year", "column")) |>
  bind_rows(by_hand) |>
  select(tax_year, column, value)

# ---- write --------------------------------------------------------------

columns <- c("cap_rate_odt",
             paste0(crops[1:3], "_yield_odt"),
             paste0(rep(crops, 5), "_",
                    rep(c("price", "cost", "cost_add", "base", "rotate"),
                        each = 4), "_odt"))

# Every year from 2006 must have every figure, except hay's after 2009
missing <- expand_grid(tax_year = 2006:max(values$tax_year),
                       column   = columns) |>
  filter(tax_year < 2010 | !str_detect(column, "hay")) |>
  anti_join(values, by = c("tax_year", "column"))
if (nrow(missing) > 0) {
  print(missing, n = Inf)
  stop("No reading for the figures above. ODT may have changed the layout ",
       "of its explainer: fix the search above, or add them to ",
       "odt_values_by_hand.csv.")
}

readings |>
  arrange(desc(tax_year), column, pdf, page) |>
  select(tax_year, column, value, pdf, page, where) |>
  write.csv(paste0(local_dir, "/odt_values_readings.csv"),
            row.names = FALSE)

values |>
  pivot_wider(names_from = column, values_from = value) |>
  select(tax_year, all_of(columns)) |>
  arrange(desc(tax_year)) |>
  write.csv(paste0(local_dir, "/odt_values_used.csv"),
            row.names = FALSE, na = "")
