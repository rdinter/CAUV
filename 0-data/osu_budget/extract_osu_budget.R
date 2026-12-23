# Read OSU Extension crop budget spreadsheets (2021 onward layout) into the
#  long format of "osu_budgets - R.csv". Rows are found by their labels, so
#  small layout changes between years are tolerated; check the output against
#  ODT's Exhibit D before adding a new year. See README.md.
#
# Run from the repository root:
#   Rscript 0-data/osu_budget/extract_osu_budget.R 2022 2023 2024 2025 2026
# It writes 0-data/osu_budget/osu_budgets_extracted.csv (ignored by git) and
#  does not modify "osu_budgets - R.csv".

# ---- start --------------------------------------------------------------

suppressMessages({library(readxl); library(dplyr)})

raw   <- "0-data/osu_budget/raw"
years <- as.integer(commandArgs(TRUE))
if (!length(years)) stop("give the budget years to extract")
files <- c(corn = "corn/consistent/corn-%d.xlsx",
           soy = "soybeans/consistent/soy-%d.xlsx",
           wheat = "wheat/consistent/wheat-%d.xlsx")

# ---- functions ----------------------------------------------------------

num <- function(v) suppressWarnings(as.numeric(v))

read_budget <- function(f) {
  x <- as.data.frame(suppressMessages(
    read_excel(f, sheet = 1, col_names = FALSE, .name_repair = "minimal")))
  lab <- apply(x, 1, function(r) {
    r <- as.character(r); r <- r[!is.na(r) & is.na(num(r))]
    paste(r, collapse = " | ")
  })
  vals <- apply(x, 2, num)
  list(lab = lab, vals = vals)
}

# Find the row whose label matches pattern (first match after `from`)
find_row <- function(b, pattern, from = 1, required = TRUE) {
  i <- grep(pattern, b$lab, ignore.case = TRUE, perl = TRUE)
  i <- i[i >= from]
  if (!length(i)) { if (required) stop("no row: ", pattern); return(NA) }
  i[1]
}

extract <- function(crop, year, f) {
  b <- read_budget(f)
  hdr <- find_row(b, "YIELD \\(bu")
  # yield row: first row after the header with 3+ numbers
  yr <- which(rowSums(!is.na(b$vals)) >= 3)
  yr <- yr[yr > hdr][1]
  ycols <- which(!is.na(b$vals[yr, ]))[1:3]
  L <- ycols[1]
  v3 <- function(i) unname(b$vals[i, ycols])
  left <- function(i) { c <- which(!is.na(b$vals[i, ])); c <- c[c < L]; unname(b$vals[i, c]) }
  # price = last number left of the results; quantities = the 3 before "your"
  pq <- function(i) {
    c <- which(!is.na(b$vals[i, ])); c <- c[c < L]
    price <- b$vals[i, max(c)]
    qc <- c[c <= max(c) - 2]
    q <- unname(b$vals[i, qc])
    if (length(q) == 1) q <- rep(q, 3)
    if (length(q) != 3) stop(crop, year, " qty parse row ", i, ": ", paste(q, collapse = ","))
    list(price = unname(price), q = q)
  }
  vc   <- find_row(b, "VARIABLE\\s+COSTS")
  fc   <- find_row(b, "FIXED COSTS")
  rows <- list()
  add  <- function(cat, item, level, val) rows[[length(rows) + 1]] <<-
    data.frame(year = year, category = cat, item = item, crop = crop,
               level = level, val = val)
  lv <- c("l1_low", "l2_med", "l3_high")

  add("production", "yield", lv, v3(yr))

  s <- pq(find_row(b, "^Seed", vc))
  add("production", "seed", lv, s$q / 1000)
  add("variable cost", "seed", "cost", s$price)

  nut_pat <- c(n = "(^|\\| )N \\(lbs", p2o5 = "P2O5", k2o = "K2O")
  for (k in names(nut_pat)) {
    i <- find_row(b, nut_pat[[k]], vc, required = FALSE)
    if (is.na(i) || i > fc) {
      add("variable cost", k, c("cost", lv), 0)
    } else {
      p <- pq(i)
      add("variable cost", k, "cost", p$price)
      add("variable cost", k, lv, p$q)
    }
  }
  i <- find_row(b, "Lime", vc); p <- pq(i)
  add("variable cost", "lime", "cost", p$price); add("variable cost", "lime", lv, p$q)

  # Chemicals: header row plus the following rows up to the next labelled item
  ch <- find_row(b, "Chemicals", vc)
  chem_rows <- ch:(ch + 2)
  stopifnot(all(grepl("Herbicide|Insecticide|Fungicide", b$lab[chem_rows])))
  add("variable cost", "chemicals", "cost", sum(sapply(chem_rows, function(i) v3(i)[1])))

  i <- find_row(b, "Drying", vc, required = FALSE)
  add("variable cost", "drying", "cost", if (is.na(i) || i > fc) 0 else {
    l <- left(i); l[l < 1][1] })

  i <- find_row(b, "Hauling", vc); add("variable cost", "trucking", "cost", left(i)[1])
  add("variable cost", "fuel_oil_grease", lv, v3(find_row(b, "Fuel, Oil", vc)))
  add("variable cost", "repairs", lv, v3(find_row(b, "^Repairs", vc)))
  add("variable cost", "crop_insurance", lv, v3(find_row(b, "Crop Insurance\\s*[0-9]*$|Crop Insurance[0-9]", vc)))
  add("variable cost", "variable_miscellaneous", lv, v3(find_row(b, "^Miscellaneous", vc)))
  hcw <- v3(find_row(b, "Hired Custom", vc))
  add("variable cost", "hired_custom_work", lv, hcw)

  i <- find_row(b, "Int\\. on Oper", vc); l <- left(i)
  add("finances", "months", "cost", l[l >= 1][1])
  add("finances", "interest", "cost", l[l < 1][1])

  add("fixed costs", "labor", "cost", mean(v3(find_row(b, "Labor Charge", fc))))
  mn <- mean(v3(find_row(b, "Mach\\.? [Aa]nd Equip", fc)))
  add("fixed costs", "machine_new", "cost", mn)
  add("fixed costs", "machine", "cost", mn + mean(hcw))
  add("fixed costs", "fixed_miscellaneous", lv, v3(find_row(b, "^Miscellaneous", fc)))

  bind_rows(rows)
}

# ---- extract ------------------------------------------------------------

specs <- expand.grid(crop = names(files), year = years, stringsAsFactors = FALSE)
res <- bind_rows(lapply(seq_len(nrow(specs)), function(k) {
  f <- file.path(raw, sprintf(files[[specs$crop[k]]], specs$year[k]))
  extract(specs$crop[k], specs$year[k], f)
}))

# machine = machine_new + hired_custom_work (the 2018 change, see README.md).
#  Values are rounded to 4 decimals.
res <- res |>
  mutate(val = round(val, 4), id = paste0(category, item, crop, level)) |>
  arrange(desc(year), category, item, crop, level)

write.csv(res, "0-data/osu_budget/osu_budgets_extracted.csv", row.names = FALSE)
print(table(res$year, res$crop))
