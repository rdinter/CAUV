# Ohio State University Extension crop enterprise budgets, used for the
#  non-land costs in the CAUV formula. This script downloads OSU's corn,
#  soybean and wheat budget spreadsheets, reads them, and writes
#  0-data/osu_budget/osu_budgets - R.csv. See 0-data/osu_budget/README.md.
#
# OSU revises each year's budgets: a first estimate in the fall before the
#  crop year, updates in the spring, then a final version (usually May). ODT
#  uses the final version, so budget_files lists the final file for each year.
#  The earlier versions are in estimate_files and go to a separate CSV,
#  0-data/osu_budget/osu_budgets - estimates.csv.
#
# Every budget OSU has posted since 2003 is still on the Farm Office's server:
#  https://farmoffice.osu.edu/farm-management/enterprise-budgets
#  (older years are linked from its archive page). To add a new year, add a
#  row to budget_files with the file names of OSU's final budgets.

# ---- start --------------------------------------------------------------

library("readxl")
library("tidyverse")

local_dir   <- "0-data/osu_budget"
data_source <- paste0(local_dir, "/raw")
if (!file.exists(local_dir)) dir.create(local_dir, recursive = T)
if (!file.exists(data_source)) dir.create(data_source, recursive = T)

# ---- files --------------------------------------------------------------

budget_url <- paste0("https://farmoffice.osu.edu/sites/aglaw/files/",
                     "site-library/farmmgtpdf/enterprisebudgets/")

# OSU's final budget for each year: conservation tillage corn and wheat,
#  no-till Roundup Ready soybeans, as ODT uses. The exceptions match what
#  ODT's explainers show it used: 2003 corn is conventional tillage, 2003 and
#  2005 soybeans are conservation tillage, and 2026 soybeans are conservation
#  tillage because OSU published no no-till budget that year. OSU published
#  no budgets for 2004 (ODT reused 2003's, see the odt section below).
budget_files <- tribble(
  ~year, ~corn,                         ~soy,                          ~wheat,
  2003, "corn-conv.xls",                "soy-con(1).xls",              "wheat(1).xls",
  2005, "corn-con.xls",                 "soy-con.xls",                 "wheat.xls",
  2006, "corn-con-06Final.xls",         "soy-rr-no-06Final.xls",       "wheat-06Final.xls",
  2007, "corn-con-07.xls",              "soy-rr-no-07.xls",            "wheat-07.xls",
  2008, "corn-con08-NH3.xls",           "soy-rr-no08.xls",             "wheat08.xls",
  2009, "corn-con2009.xls",             "soy-rr-no2009.xls",           "wheat-con2009.xls",
  2010, "corn-con2010 May7.xls",        "soy-rr-no2010 May7.xls",      "wheat-con2010 Mar1.xls",
  2011, "corn-con2011.xls",             "soy-rr-no2011 May24.xls",     "wheat-con2011 1024.xls",
  2012, "corn-con2012 April26.xls",     "soy-rr-no2012 April26.xls",   "wheat-con2012 April26.xls",
  2013, "cornproduction2013.xlsx",      "soyrr2013.xlsx",              "wheatproduction2013.xlsx",
  2014, "cornproduction2014.xlsx",      "soyrr2014.xlsx",              "wheatproduction2014.xlsx",
  2015, "cornproduction2015.xlsx",      "soyrr2015.xlsx",              "wheatproduction2015.xlsx",
  2016, "cornproduction2016.xlsx",      "soyrr2016.xlsx",              "wheatproduction2016.xlsx",
  2017, "cornproductionMay2017.xlsx",   "soyrrMay2017.xlsx",           "wheatproductionMay2017.xlsx",
  2018, "Corn-con2018 May1.xlsx",       "Soy-rr-no2018 May1.xlsx",     "wheat-con 2018 May1A.xlsx",
  2019, "corn-con2019 May2.xlsx",       "soy-rr-no2019 May2.xlsx",     "wheat-con 2019 May2.xlsx",
  2020, "corn-con2020 May10.xlsx",      "soy-rr-no2020 May10.xlsx",    "wheat-con 2020 May10.xlsx",
  2021, "corn-con2021 May19.xlsx",      "soy-rr-no2021 May19.xlsx",    "wheat-con 2021 May19.xlsx",
  2022, "corn-con2022 May16.xlsx",      "soy-rr-no2022 May16.xlsx",    "wheat-con 2022 Oct31 May16.xlsx",
  2023, "corn-con2023 Final.xlsx",      "soy-rr-no2023 Final.xlsx",    "wheat-con 2023 Final.xlsx",
  2024, "corn-con2024 May8_0.xlsx",     "soy-rr-no2024 May8.xlsx",     "wheat-con 2024 Oct31 May8.xlsx",
  2025, "corn-con2025 May14_0.xlsx",    "soy-no2025 May14_0.xlsx",     "wheat-con 2025 May14_1.xlsx",
  2026, "corn-con2026 May27.xlsx",      "soy-con2026 May27.xlsx",      "wheat-con 2026 May27.xlsx"
)

# OSU's earlier versions of a year's budgets. ODT doesn't use them, but the
#  newest one is the best guide to a final budget OSU hasn't published yet,
#  so 2-calc/2-calc-nonland.R uses it for the projections. Add a row when OSU
#  posts a new version (released is the date in OSU's file name). The
#  2018-2021 first estimates were downloaded before this script existed;
#  where their file names on OSU's server aren't known, they are NA and the
#  copies in raw/ are read.
# The 2022-2026 file names come from old copies of OSU's budget page in the
#  Internet Archive (web.archive.org). Not every version covers all three
#  crops (NA). Two are missing: OSU's server refuses the first 2022 budgets
#  ("corn-con2022 Sept24.xlsx" and so on), and no early 2024 version was
#  found. The 2026 soybean estimates are no-till; the final is conservation
#  tillage.
estimate_files <- tribble(
  ~year, ~version, ~released,    ~corn,                     ~soy,                          ~wheat,
  2018,  "first",  "2017-09-15", NA,                        "Soy-rr-no2018 Sept15.xlsx",   NA,
  2019,  "first",  NA,           "corn-con2019.xlsx",       "soy-rr-no2019.xlsx",          NA,
  2020,  "first",  NA,           NA,                        NA,                            NA,
  2021,  "first",  NA,           NA,                        NA,                            NA,
  2022,  "nov",    "2021-11-10", "corn-con2022 Nov10.xlsx", "soy-rr-no2022 Nov10.xlsx",    NA,
  2022,  "dec",    "2021-12-09", "corn-con2022 Dec9.xlsx",  "soy-rr-no2022 Dec9.xlsx",     "wheat-con 2022 Dec9.xlsx",
  2022,  "mar",    "2022-03-04", "corn-con2022 Mar4.xlsx",  "soy-rr-no2022 Mar4.xlsx",     NA,
  2023,  "first",  "2022-10-21", "corn-con2023 Oct21.xlsx", "soy-rr-no2023 Oct21.xlsx",    "wheat-con 2023 Oct21.xlsx",
  2025,  "first",  "2024-10-27", "corn-con2025 Oct27.xlsx", "soy-no2025 Oct27.xlsx",       "wheat-con 2025 Oct27.xlsx",
  2026,  "first",  "2025-09-19", "corn-con2026 Sept19.xlsx", "soy-no2026 Sept19.xlsx",     "wheat-con 2026 Sept19.xlsx",
  2026,  "oct",    "2025-10-27", "corn-con2026 Oct27A.xlsx", "soy-no2026 Oct27A.xlsx",     "wheat-con 2026 Oct27_0.xlsx",
  2027,  "first",  "2026-12-10", "corn-con2027 Dec10.xlsx", "soy-con2027 Dec10.xlsx",      "wheat-con 2027 Dec10.xlsx"
)

# One row per spreadsheet, saved as raw/<crop folder>/consistent/<crop>-<year>
#  (finals) or <crop>-<year>-<version> (estimates)
crop_folder <- c(corn = "corn", soy = "soybeans", wheat = "wheat")

budget_files <- budget_files |>
  gather(crop, file, -year) |>
  mutate(url   = paste0(budget_url, map_chr(file, URLencode, reserved = T)),
         local = paste0(data_source, "/", crop_folder[crop], "/consistent/",
                        crop, "-", year, ".", tools::file_ext(file))) |>
  arrange(year, crop)

estimate_files <- estimate_files |>
  gather(crop, file, corn, soy, wheat) |>
  mutate(url   = ifelse(is.na(file), NA,
                        paste0(budget_url,
                               map_chr(file, URLencode, reserved = T))),
         local = paste0(data_source, "/", crop_folder[crop], "/consistent/",
                        crop, "-", year, "-", version, ".",
                        ifelse(is.na(file), "xlsx", tools::file_ext(file)))) |>
  arrange(year, crop)

# ---- download -----------------------------------------------------------

downloads <- bind_rows(budget_files, estimate_files) |>
  filter(!is.na(url))

walk(unique(dirname(downloads$local)), dir.create, showWarnings = F,
     recursive = T)

# The copies in raw/ are named by crop and year, so "osu_budgets -
#  downloads.csv" records which of OSU's files each one is. If the name in
#  budget_files changes (OSU posted a corrected budget), the new file is
#  downloaded over the old copy. If a download fails, the old copy stays and
#  the script warns.
record_file <- paste0(local_dir, "/osu_budgets - downloads.csv")
record <- if (file.exists(record_file)) {
  read_csv(record_file, show_col_types = F)
} else {
  tibble(local = character(), osu_file = character())
}

downloads <- downloads |>
  select(local, osu_file = file, url) |>
  left_join(rename(record, saved_file = osu_file), by = "local") |>
  mutate(have = file.exists(local) &
           (is.na(saved_file) | saved_file == osu_file))

get_budget <- function(url, local) {
  Sys.sleep(1)
  temp <- tempfile()
  tryCatch({
    download.file(url, temp, mode = "wb", quiet = T)
    file.copy(temp, local, overwrite = T)
  }, error = function(e) {
    warning("Could not download ", url, ": ", conditionMessage(e),
            call. = F)
    FALSE
  })
}
to_get <- which(!downloads$have)
downloads$have[to_get] <- map2_lgl(downloads$url[to_get],
                                   downloads$local[to_get], get_budget)

# Record what is now in raw/ (a failed update keeps its old entry)
downloads |>
  mutate(osu_file = ifelse(have, osu_file, saved_file)) |>
  filter(!is.na(osu_file)) |>
  select(local, osu_file) |>
  arrange(local) |>
  write_csv(record_file)

# ---- functions ----------------------------------------------------------

# Every budget, from 2003 to now, has the same basic layout:
#  - a header row starting with "ITEM" that has a "PRICE PER" column and,
#    from 2006, a "YOUR PROD. NUMBERS" column just before it;
#  - a row with the low, medium and high yields (and, from 2006, a fourth
#    "your budget" yield), under the "YIELD (bu/A)" heading;
#  - one row per cost item, labelled in the first columns, with any
#    quantities, then the price, then the cost per acre at each yield.
#  Items move up and down between years, so rows are found by their labels.

# The sheet as numbers (vals) and as text (txt), with the text of each row
#  pasted together into one label (lab)
read_sheet <- function(file) {
  # (suppressWarnings: a few sheets have a date in a number column)
  x    <- suppressWarnings(suppressMessages(
    read_excel(file, sheet = 1, col_names = F, .name_repair = "minimal")))
  vals <- suppressWarnings(apply(x, 2, as.numeric))
  txt  <- apply(x, 2, as.character)
  txt[!is.na(vals)] <- NA
  lab  <- apply(txt, 1, function(r) paste(r[!is.na(r)], collapse = " | "))
  list(vals = vals, txt = txt, lab = lab)
}

# The first row between rows `from` and `to` whose label matches pattern
find_row <- function(sheet, pattern, from = 1, to = length(sheet$lab)) {
  rows <- grep(pattern, sheet$lab, ignore.case = T, perl = T)
  rows <- rows[rows >= from & rows <= to]
  if (length(rows) == 0) return(NA)
  rows[1]
}

read_budget <- function(file, crop, year) {
  sheet <- read_sheet(file)
  vals  <- sheet$vals

  # Columns: price, "your numbers" (to skip), and the low/medium/high results
  header    <- find_row(sheet, "^ITEM")
  price_col <- grep("PRICE", sheet$txt[header, ])[1]
  your_col  <- grep("YOUR", sheet$txt[header, ])
  your_col  <- your_col[your_col < price_col]
  yield_row <- which(rowSums(!is.na(vals)) >= 3)
  yield_row <- yield_row[yield_row > header][1]
  low_med_high <- which(!is.na(vals[yield_row, ]))[1:3]

  # The variable and fixed cost sections
  variable <- find_row(sheet, "VARIABLE\\s+COSTS")
  fixed    <- find_row(sheet, "FIXED COSTS")
  fixed_to <- find_row(sheet, "TOTAL FIXED")
  variable_row <- function(pattern) find_row(sheet, pattern, variable, fixed)
  fixed_row    <- function(pattern) find_row(sheet, pattern, fixed, fixed_to)

  # Values in a row: cost per acre at each yield, the price, the quantities
  #  (one quantity is used for all three yields), and every number before
  #  the results
  results  <- function(i) {
    if (is.na(i)) return(rep(NA, 3))
    unname(vals[i, low_med_high])
  }
  price    <- function(i) unname(vals[i, price_col])
  quantity <- function(i) {
    cols <- which(!is.na(vals[i, ]))
    cols <- setdiff(cols[cols < price_col], your_col)
    q    <- unname(vals[i, cols])
    if (length(q) == 1) q <- rep(q, 3)
    q[1:3]
  }
  before_results <- function(i) {
    cols <- which(!is.na(vals[i, ]))
    unname(vals[i, cols[cols < low_med_high[1]]])
  }

  levels <- c("l1_low", "l2_med", "l3_high")
  budget <- list()
  add <- function(category, item, level, val) {
    budget[[length(budget) + 1]] <<- tibble(year, category, item, crop,
                                            level, val)
  }

  yields <- results(yield_row)
  add("production", "yield", levels, yields)

  # Seed: price per 1,000 seeds (kernels for corn) and thousands of seeds
  seed <- variable_row("^Seed")
  add("variable cost", "seed", "cost", price(seed))
  add("production", "seed", levels, quantity(seed) / 1000)

  # Fertilizer and lime: price per pound (ton) and pounds (tons) per acre.
  #  Soybeans get no nitrogen.
  fertilizer <- c(n = "(^|\\| )N \\(lbs|^N\\b", p2o5 = "P2O5", k2o = "K2O",
                  lime = "Lime")
  for (item in names(fertilizer)) {
    i <- variable_row(fertilizer[[item]])
    if (is.na(i)) {
      add("variable cost", item, c("cost", levels), 0)
    } else {
      add("variable cost", item, "cost", price(i))
      add("variable cost", item, levels, quantity(i))
    }
  }

  # Chemicals: one line until 2007, then herbicide, fungicide and
  #  insecticide lines, which are added together
  i <- variable_row("^Chemicals")
  j <- i
  while (grepl("Herbicide|Insecticide|Fungicide", sheet$lab[j + 1])) j <- j + 1
  add("variable cost", "chemicals", "cost", sum(vals[i:j, low_med_high[1]],
                                                 na.rm = T))

  # Drying (corn only): the last number before the results, which is the
  #  cost per bushel (per bushel per point of moisture from 2018)
  i <- variable_row("^Drying")
  add("variable cost", "drying", "cost",
      if (is.na(i)) 0 else tail(before_results(i), 1))

  # Trucking ("Hauling" from 2018): cost per bushel at the low yield. Some
  #  years give a price per bushel and others a price per mile, so divide.
  i <- variable_row("^Trucking|^Hauling")
  add("variable cost", "trucking", "cost", results(i)[1] / yields[1])

  add("variable cost", "fuel_oil_grease", levels,
      results(variable_row("^Fuel, Oil")))
  add("variable cost", "repairs", levels, results(variable_row("^Repairs")))
  add("variable cost", "crop_insurance", levels,
      results(variable_row("^Crop Insurance")))
  add("variable cost", "variable_miscellaneous", levels,
      results(variable_row("^Miscellaneous")))

  # Hired custom work: a separate line from 2018, which ODT adds back to the
  #  machinery charge (see README.md)
  custom <- results(variable_row("^Hired Custom"))
  if (!all(is.na(custom))) add("variable cost", "hired_custom_work", levels,
                               custom)

  # Interest on operating capital: months and the annual rate
  i <- before_results(variable_row("^Int\\. on Oper"))
  add("finances", "months", "cost", i[i >= 1][1])
  add("finances", "interest", "cost", i[i < 1][1])

  add("fixed costs", "labor", "cost",
      mean(results(fixed_row("^Labor Charge"))))
  machine <- mean(results(fixed_row("^Mach\\.? [Aa]nd Equip")))
  if (all(is.na(custom))) {
    add("fixed costs", "machine", "cost", machine)
  } else {
    add("fixed costs", "machine_new", "cost", machine)
    add("fixed costs", "machine", "cost", machine + mean(custom))
  }

  # Fixed miscellaneous: from 2015
  misc <- results(fixed_row("^Miscellaneous"))
  if (!all(is.na(misc))) add("fixed costs", "fixed_miscellaneous", levels,
                             misc)

  bind_rows(budget)
}

# ---- read ---------------------------------------------------------------

osu_budgets <- pmap(list(budget_files$local, budget_files$crop,
                         budget_files$year), read_budget) |>
  bind_rows()

# Estimates, with the version and release date of each
estimate_files <- filter(estimate_files, file.exists(local))
osu_estimates <- pmap(list(estimate_files$local, estimate_files$crop,
                           estimate_files$year), read_budget) |>
  imap(function(x, i) {
    mutate(x, version  = estimate_files$version[i],
              released = estimate_files$released[i])
  }) |>
  bind_rows()

# ---- odt ----------------------------------------------------------------

# Where ODT's explainers show it used something other than OSU's final
#  budget, follow ODT, since the goal is to reproduce ODT's calculation.

# 1. OSU published no budgets for 2004. ODT's exhibits give 2004 the same
#    values as 2003, apart from the drying cost (see the adjustments file).
osu_budgets <- osu_budgets |>
  filter(year == 2003) |>
  mutate(year = 2004) |>
  bind_rows(osu_budgets)

# 2. For 2003-2005, ODT rounded the per-acre costs (but not labor) to whole
#    dollars: corn fuel, oil and grease in 2005 is $9.00 in ODT's exhibits
#    and $8.71 in OSU's budget. Halves round up ($4.50 to $5.00), so this
#    uses floor(x + 0.5) rather than round(), which rounds halves to even.
whole_dollars <- c("chemicals", "crop_insurance", "fuel_oil_grease",
                   "machine", "repairs")
osu_budgets <- osu_budgets |>
  mutate(val = if_else(year <= 2005 & item %in% whole_dollars,
                       floor(val + 0.5), val))

# 3. Individual values from ODT's exhibits, each with its source
odt_adjustments <- read_csv(paste0(local_dir,
                                   "/osu_budgets - odt adjustments.csv"),
                            show_col_types = F)

osu_budgets <- osu_budgets |>
  left_join(select(odt_adjustments, year:level, odt = val),
            by = c("year", "category", "item", "crop", "level")) |>
  mutate(val = coalesce(odt, val)) |>
  select(-odt)

# ---- write --------------------------------------------------------------

osu_budgets <- osu_budgets |>
  mutate(val = round(val, 4),
         id  = paste0(category, item, crop, level)) |>
  arrange(desc(year), category, item, crop, level)

write_csv(osu_budgets, paste0(local_dir, "/osu_budgets - R.csv"))

# The estimates as OSU published them (none of the odt changes above apply)
osu_estimates <- osu_estimates |>
  mutate(val = round(val, 4),
         id  = paste0(category, item, crop, level)) |>
  select(year, version, released, everything()) |>
  arrange(desc(year), version, category, item, crop, level)

write_csv(osu_estimates, paste0(local_dir, "/osu_budgets - estimates.csv"))
