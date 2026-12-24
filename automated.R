# Run the whole CAUV pipeline, from the repository root.
#
#   Rscript automated.R              # rerun the stages whose inputs changed
#   Rscript automated.R --download   # also refresh the downloaded data
#
# The pipeline is defined in _targets.R ({targets}). Only stages whose
#  scripts, helpers (R/) or input files changed are rerun; everything else
#  is skipped. Each stage script runs in its own R process, in this order:
#
#  0. Downloads (only with --download, or CAUV_DOWNLOAD=true): ODT soil
#     tables and explainers, NASS data and cap-rate data. The NASS script
#     needs a Quick Stats key in NASS_KEY and takes 5-10 minutes, because
#     Quick Stats blocks bursts of requests.
#     0-data/0-ohio-cauv.R, 0-odt-explanations.R, 0-ohio-nass.R,
#     0-cap-rate.R
#  1. 0-data/0-osu-budgets.R: reads OSU's crop budgets (downloading any
#     missing from 0-data/osu_budget/raw/) into osu_budgets - R.csv
#     1-tidy/1-tidy-cauv.R: organizes the raw data
#  2. 2-calc/2-calc-{caprate,nonland,prices,rot,yields}.R: calculates each
#     component of CAUV and projects it forward
#  3. 3-proj/3-organic.R and tests/validate-odt.R: which soils ODT values
#     as organic, then a check that the formula reproduces ODT's published
#     values (stops the pipeline if it doesn't); tests/validate-odt-woodland.R
#     does the same for woodland values
#  4. 3-proj/3-projection.R: low, expected and high projections for each
#     soil, and the figure
#
# Manually updated inputs (see AGENTS.md):
# - 0-data/odt/odt_values_used.csv (from the ODT explainer PDFs)
# - 0-data/cap_rate/capitalization_rate.csv (ODT columns)
# - budget_files in 0-data/0-osu-budgets.R (add each new year's OSU final
#   budget file names) and 0-data/osu_budget/osu_budgets - odt adjustments.csv
# - 0-data/odt/odt_nonland_overrides.csv (ODT budget-sheet values)
#
# Projects the three tax years after the latest one ODT has published
#  (R/cauv-years.R; set the environment variable CAUV_PROJ_YEARS, for
#  example "2027:2029", to override).

if ("--download" %in% commandArgs(trailingOnly = TRUE)) {
  Sys.setenv(CAUV_DOWNLOAD = "true")
}

targets::tar_make()
