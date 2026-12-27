# Rebuild the 2018-2020 talks and the projection files behind them
#
# The talks in 4-presentations/ read .rds files that were never saved to git,
#  so they can't be rerun from the current files. But git has the scripts that
#  made those files, and the data as it was. For each talk, this script copies
#  the repository as it was on that date into old-talks/, runs the scripts
#  there and renders the talk.
#
# Run from the repository root: Rscript 3-proj/archive/rebuild-old-talks.R
#  It takes a few minutes, uses about 1.2 GB in old-talks/ (ignored by git, and
#  safe to delete) and needs the full git history and pandoc.
#
# How close is it? The May 2019 projections for 2019 and the May 2020 ones for
#  2009-2022 (projections_tidy_*.csv) come out the same as the .csv files saved
#  then, for every soil.
#  Two files aren't exactly what the talks used:
#   - May 2019: the script behind the expected values for 2020 wasn't saved
#     until August. The August version gives an average of $628, not $581.
#   - October 2019: the script that made recreated_through_2020.rds wasn't
#     saved until May 2020, so that version is used.
#  The rest shows the same numbers as the original talks, except for a few
#  2019 averages in the June 2020 slides that differ by $1 to $5, and some
#  tables with their columns in another order.

# ---- start --------------------------------------------------------------

out <- "old-talks"
if (!dir.exists(".git") && !file.exists(".git")) stop("Run from the root")

# rmarkdown needs pandoc, which RStudio includes
if (!rmarkdown::pandoc_available()) stop("Install pandoc, or run in RStudio")

git <- function(...) {
  if (system2("git", c(...)) != 0) stop("git ", paste(...), " failed")
}

# Copy the repository, as it was at a commit, into a folder
check_out <- function(folder, commit) {
  cat("\n", folder, "\n", sep = "")
  path <- file.path(out, folder)
  unlink(path, recursive = TRUE)
  dir.create(path, recursive = TRUE)
  tar <- tempfile(fileext = ".tar")
  git("archive", "-o", tar, commit, "--",
      "0-data", "1-tidy", "2-calc", "3-proj", "4-presentations")
  untar(tar, exdir = path)
  unlink(tar)
  path
}

# Take one file from another commit
borrow <- function(path, commit, file) {
  to <- file.path(path, file)
  dir.create(dirname(to), showWarnings = FALSE, recursive = TRUE)
  # system2() writes straight to the file, so .rds files stay intact
  system2("git", c("show", paste0(commit, ":", file)), stdout = to)
  invisible(to)
}

# Run something inside a folder, in its own R session
run_in <- function(path, code, name) {
  old <- setwd(path)
  on.exit(setwd(old))
  log <- paste0(gsub("[^A-Za-z0-9-]", "_", name), ".log")
  status <- system2("Rscript", c("-e", shQuote(code)), stdout = log,
                    stderr = log)
  cat("  ", name, if (status == 0) ": done" else
    paste0(": FAILED, see ", file.path(path, log)), "\n", sep = "")
  status == 0
}
run <- function(path, script) {
  run_in(path, paste0("source('", script, "', echo = FALSE)"), script)
}
render <- function(path, talk) {
  run_in(file.path(path, "4-presentations"),
         paste0("rmarkdown::render('", talk, ".Rmd', 'html_document', ",
                "output_file = 'rebuilt-", talk, ".html', quiet = TRUE)"),
         talk)
}

# ---- may-2020 -----------------------------------------------------------

# First, because the October 2019 talk needs a file from it.
# 3-projection-tidy.R opens a table on the screen, and the line that saves
#  recreated_through_2020.rds is switched off. Change both.
fix_tidy <- function(path) {
  file  <- file.path(path, "3-proj/3-projection-tidy.R")
  lines <- readLines(file)
  lines <- sub("^  View\\(\\)", "  print()", lines)
  lines <- sub("^# (write_rds\\(ohio_exp, paste0\\(future, \"/recreated)",
               "\\1", lines)
  writeLines(lines, file)
}

may_2020 <- check_out("2020-05", "401063e")
fix_tidy(may_2020)
invisible(run(may_2020, "3-proj/3-projection-2019.R"))
invisible(run(may_2020, "3-proj/3-projection-2020.R"))
invisible(run(may_2020, "3-proj/3-projection-tidy.R"))
invisible(render(may_2020, "4-projection-may-2020"))

# ---- june-2020 ----------------------------------------------------------

june_2020 <- check_out("2020-06", "d8c5c80")
invisible(run(june_2020, "3-proj/3-projection-2019.R"))
invisible(render(june_2020, "4-projection-may-2020-presentation"))

# ---- january-2020 -------------------------------------------------------

january_2020 <- check_out("2020-01", "c10e4a9")
dir.create(file.path(january_2020, "3-proj/recommendations"))
# The talks look for this file in the folder it was in before
dir.create(file.path(january_2020, "0-data/offline"))
copied <- file.copy(
  file.path(january_2020, "0-data/soils/offline/cauv_index_avg.csv"),
  file.path(january_2020, "0-data/offline"))
invisible(run(january_2020, "3-proj/3-projection-2019.R"))
invisible(run(january_2020, "3-proj/3-recommendation-hypotheticals.R"))
invisible(render(january_2020, "4-recommendations"))
invisible(render(january_2020, "4-recommendations-writeup"))

# ---- october-2019 -------------------------------------------------------

october_2019 <- check_out("2019-10", "528cd3f")
copied <- file.copy(
  file.path(may_2020, "3-proj/future/recreated_through_2020.rds"),
  file.path(october_2019, "3-proj/future"))
invisible(render(october_2019, "4-ag-lenders-2019"))

# ---- may-2019 -----------------------------------------------------------

may_2019 <- check_out("2019-05", "600a4f7")
borrow(may_2019, "a79a6ed", "3-proj/3-projection-2020.R")
invisible(run(may_2019, "3-proj/3-projection-2019.R"))
invisible(run(may_2019, "3-proj/3-projection-2020.R"))
invisible(render(may_2019, "4-projections-2019-2020"))

# ---- september-2018 -----------------------------------------------------

# Its projection files were saved to git, but its CRP data came later
september_2018 <- check_out("2018-09", "59eb977")
for (file in c("crp_payments", "crp_expiring")) {
  borrow(september_2018, "162ebc1", paste0("0-data/fsa/crp/", file, ".rds"))
}
invisible(render(september_2018, "4-FSR-2018"))

cat("\nThe talks are in old-talks/<date>/4-presentations/rebuilt-*.html, and",
    "\n the projection files are in old-talks/<date>/3-proj/.\n")
