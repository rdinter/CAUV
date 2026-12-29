# Run the whole CAUV pipeline: from the raw data to projected CAUV values.
#
# How to run it (always from the repository root, for example by opening
#  CAUV.Rproj in RStudio):
#
#   source("automated.R")            # in R or RStudio
#   Rscript automated.R              # from a terminal
#   Rscript automated.R --download   # also download fresh NASS, ODT and
#                                    #  ERS data first (needs NASS_KEY;
#                                    #  the NASS part takes 5-10 minutes)
#
# ---- What happens when you run it ----
#
# This file only calls targets::tar_make(). The {targets} package reads
#  _targets.R, which lists every script in the pipeline, the files each one
#  reads and the files each one writes. It then runs the scripts in order,
#  but skips any script whose code and input files haven't changed since the
#  last run. So the first run does everything, and later runs redo only
#  what a change affects. If nothing changed, nothing runs.
#
# The scripts themselves are ordinary R scripts. You can still open any of
#  them and run it on its own, from the repository root.
#
# The steps, in order:
#
#  0. Downloads, only with --download: ODT soil tables and explainers
#     (0-data/0-ohio-cauv.R, 0-odt-explanations.R), NASS yields and prices
#     (0-ohio-nass.R), cap-rate data (0-cap-rate.R), ODT's tax rates
#     (0-odt-additur.R), home prices (0-home-prices.R) and USDA's price
#     forecasts (0-usda-forecasts.R). Without --download the
#     pipeline uses the files already saved in 0-data/.
#  1. Read the OSU crop budgets (0-data/0-osu-budgets.R), then organize all
#     the raw data (1-tidy/1-tidy-cauv.R).
#  2. Calculate each part of the CAUV formula and project it forward:
#     2-calc/2-calc-additur.R, -caprate.R, -nonland.R, -prices.R, -rot.R, -yields.R.
#  3. Work out which soils ODT values as organic (3-proj/3-organic.R), then
#     check that the formula reproduces ODT's published values
#     (tests/validate-odt.R for cropland, tests/validate-odt-woodland.R for
#     woodland). Either check stops the pipeline if it fails.
#  4. Project each soil's value for the next three tax years, with low,
#     expected and high cases, and draw the figure (3-proj/3-projection.R).
#  5. Re-render the website pages whose tables changed (nonland.md, prices.md,
#     rotation.md, yields.md, caprate.md, formula-history.md). This needs
#     Quarto, which comes with RStudio; without it this step is skipped. The
#     projections section of README.md is updated too (3-proj/3-readme.R).
#
# ---- Useful commands (in R, from the repository root) ----
#
#   targets::tar_outdated()             # what would rerun, without running
#   targets::tar_make(calc_nonland)     # rerun one step (and what it needs)
#   targets::tar_invalidate(projection) # force a step to rerun next time
#   targets::tar_destroy()              # forget everything; rerun it all
#
# If a step fails, tar_make() stops and prints the end of that script's
#  log. The full logs are in _targets/user/logs/, one per script. Fix the
#  problem and run this file again: finished steps are not repeated.
#
# ---- Inputs updated by hand (see AGENTS.md) ----
#
# - 0-data/odt/odt_values_by_hand.csv: only for the figures an explainer
#   prints two ways. 0-data/0-odt-values.R reads the rest from the PDFs.
# - 0-data/cap_rate/capitalization_rate.csv: the ODT columns
# - budget_files in 0-data/0-osu-budgets.R: each new year's OSU budget file
#   names; and 0-data/osu_budget/osu_budgets - odt adjustments.csv
# - 0-data/odt/odt_nonland_overrides.csv: values from ODT's budget sheets
#
# The projected years are the three tax years after the latest one ODT has
#  published (R/cauv-years.R). To choose them yourself, set the environment
#  variable CAUV_PROJ_YEARS first, for example
#  Sys.setenv(CAUV_PROJ_YEARS = "2027:2029").

if ("--download" %in% commandArgs(trailingOnly = TRUE)) {
  Sys.setenv(CAUV_DOWNLOAD = "true")
}

targets::tar_make()
