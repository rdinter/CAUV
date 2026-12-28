# Work out whether an update really changed any numbers, and describe it.
#
# Files made on another computer can differ in ways that don't matter, such
#  as the last digit of a long decimal or the way a figure's text is drawn.
#  This script compares the .csv files instead. It puts back every file whose
#  numbers didn't change, so that only real changes are left to commit, and
#  then writes the text of the pull request.
#
#   Rscript automation/summarize-changes.R origin/main summary.md
#
# The first argument is what the text compares the numbers with. If nothing
#  changed since the last commit, no summary is written. Careful: this undoes
#  uncommitted changes. It is meant for .github/workflows/update-data.yml.

# ---- start --------------------------------------------------------------

library("tidyverse")

args   <- commandArgs(trailingOnly = TRUE)
base   <- args[1]
output <- args[2]
stopifnot(!is.na(base), !is.na(output))

git <- function(...) {
  out <- system2("git", c("-c", "core.quotePath=false", ...), stdout = TRUE)
  if (!is.null(attr(out, "status"))) stop("git ", paste(...), " failed")
  out
}

# A .csv file as it is now, or as it was in a commit; everything as text
read_text <- function(file) {
  read_csv(file, col_types = cols(.default = "c"), na = character(),
           name_repair = "minimal", progress = FALSE)
}
read_old <- function(file, commit) {
  old <- tempfile(fileext = ".csv")
  status <- system2("git", c("show", shQuote(paste0(commit, ":", file))),
                    stdout = old, stderr = FALSE)
  if (status != 0) return(NULL)
  read_text(old)
}

# TRUE where two columns differ, ignoring differences in the last digits
differs <- function(a, b) {
  x <- suppressWarnings(as.numeric(a))
  y <- suppressWarnings(as.numeric(b))
  close <- !is.na(x) & !is.na(y) &
    abs(x - y) <= 1e-9 * pmax(1, abs(x), abs(y))
  a != b & !close
}

same_numbers <- function(old, new) {
  if (is.null(old)) return(FALSE)
  if (!identical(dim(old), dim(new)) || !identical(names(old), names(new))) {
    return(FALSE)
  }
  !any(map2_lgl(old, new, ~ any(differs(.x, .y))))
}

# ---- compare ------------------------------------------------------------

touched <- git("diff", "--name-only", "HEAD")
csv     <- str_subset(touched, "\\.csv$")
gone    <- csv[!file.exists(csv)]
if (length(gone) > 0) stop("Deleted: ", paste(gone, collapse = ", "))

real <- csv[!map_lgl(csv, ~ same_numbers(read_old(.x, "HEAD"),
                                        read_text(.x)))]
new_files <- git("ls-files", "--others", "--exclude-standard")

# Keep the real changes, and the .rds copy of each. The figures and pages are
#  made from those numbers, so keep them if there is any real change at all.
rds  <- str_replace(real, "\\.csv$", ".rds")
keep <- c(real, rds)
if (length(real) > 0) {
  keep <- c(keep, str_subset(touched, "\\.(md|png|json)$"))
}
# The chart on the history page only uses the soil values
if (!"0-data/soils/cauv_soils.csv" %in% real) {
  keep <- str_subset(keep, "^formula-history_files/", negate = TRUE)
}
put_back <- setdiff(touched, keep)
if (length(put_back) > 0) {
  git("checkout", "HEAD", "--", shQuote(put_back))
  cat("No real change, so put back:\n", paste0("  ", put_back, "\n"), sep = "")
}

if (length(real) == 0) {
  cat("No numbers changed.\n")
  if (length(new_files) > 0) {
    cat("New files, not committed:\n", paste0("  ", new_files, "\n"), sep = "")
  }
  quit(save = "no")
}

# ---- describe -----------------------------------------------------------

dollars <- function(x) paste0("\\", scales::dollar(x, accuracy = 1))

# The average projected values, before and after
summary_file <- "3-proj/future/projections_summary.csv"
averages <- function(x, name) {
  x |>
    filter(indx == "avg_cauv", scenario != "published") |>
    transmute(year, scenario, "{name}" := as.numeric(val))
}
old_summary <- read_old(summary_file, base)
projections <- averages(old_summary, "old") |>
  full_join(averages(read_text(summary_file), "new"),
            by = c("year", "scenario")) |>
  mutate(scenario = factor(scenario, c("low", "mid_low", "expected",
                                       "mid_high", "high")),
         cell = case_when(is.na(old) ~ paste(dollars(new), "(new)"),
                          is.na(new) ~ "no longer projected",
                          old == new ~ dollars(new),
                          TRUE ~ paste0(dollars(old), " → **", dollars(new),
                                        "**"))) |>
  arrange(year, scenario)
projections_changed <- !isTRUE(all.equal(projections$old, projections$new))

table <- projections |>
  select(year, scenario, cell) |>
  pivot_wider(names_from = scenario, values_from = cell) |>
  mutate(row = paste0("| ", year, " | ", expected, " | ", mid_low, " to ",
                      mid_high, " | ", low, " to ", high, " |")) |>
  pull(row)

# Every changed number in the statewide inputs, which have one row per year
inputs <- c("Prices"              = "0-data/ohio/ohio_prices_annual.csv",
            "Yields and acres"    = "0-data/ohio/ohio_state_crops.csv",
            "Capitalization rate" = "0-data/cap_rate/capitalization_rate.csv",
            "Tax additur"         = "0-data/odt/additur_mills.csv")
changed_cells <- function(file, label) {
  long <- function(x, name) {
    if (is.null(x)) return(tibble(year = character(), column = character(),
                                  "{name}" := character()))
    x |>
      rename(year = 1) |>
      pivot_longer(-year, names_to = "column", values_to = name)
  }
  # Shown to six decimals, and "none" for a missing value
  tidy <- function(x) {
    number <- suppressWarnings(as.numeric(x))
    case_when(is.na(x) | x %in% c("NA", "") ~ "none",
              !is.na(number) ~ format(round(number, 6), trim = TRUE,
                                      digits = 15, drop0trailing = TRUE,
                                      scientific = FALSE),
              TRUE ~ x)
  }
  full_join(long(read_old(file, base), "old"), long(read_text(file), "new"),
            by = c("year", "column")) |>
    mutate(across(c(old, new), tidy)) |>
    filter(old != new) |>
    arrange(desc(year), column) |>
    mutate(row = paste0("| ", label, " | ", year, " | `", column, "` | ",
                        old, " | ", new, " |")) |>
    pull(row)
}
cells <- unlist(imap(inputs, changed_cells), use.names = FALSE)
most  <- 40

all_changed <- git("diff", "--name-only", base) |>
  str_subset("\\.csv$")

text <- c(
  "The weekly check found new or revised data, and reran the pipeline with it.",
  "Both validations pass: the job stops before this step if they don't.",
  "",
  "## Projected averages",
  "",
  if (projections_changed) {
    "Average cropland value across soil types, in dollars per acre:"
  } else {
    "The average projections don't change:"
  },
  "",
  "| Tax year | Expected | 50% range | 95% range |",
  "|---:|---:|---:|---:|",
  table,
  "",
  if (length(cells) > 0) c(
    "## Changed statewide inputs",
    "",
    "| Data | Year | Column | Before | Now |",
    "|---|---:|---|---:|---:|",
    head(cells, most),
    if (length(cells) > most) c("", paste0("And ", length(cells) - most,
                                           " more.")),
    ""),
  "## Files with changed numbers",
  "",
  paste0("- `", all_changed, "`"),
  "",
  "## Before merging",
  "",
  "- Check that the changes above look reasonable.",
  if (projections_changed) paste(
    "- The dated notes below the projections in `README.md` are typed by",
    "hand. Update them if they no longer fit."),
  "- Update the status table in `AGENTS.md` if there is a new year of data.",
  "",
  paste("If this stays open, next week's check adds any newer data to it. It",
        "never merges anything itself."))

write_lines(text, output)
cat(text, sep = "\n")
