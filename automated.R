# Run the whole CAUV pipeline, from the repository root.
#
# Projects the three tax years after the latest one ODT has published
#  (R/cauv-years.R; set the environment variable CAUV_PROJ_YEARS, for
#  example "2027:2029", to override).

# ---- data ---------------------------------------------------------------

# Manually updated files (see AGENTS.md):
# - 0-data/odt/odt_values_used.csv (from the ODT explainer PDFs)
# - 0-data/cap_rate/capitalization_rate.csv (ODT columns)
# - budget_files in 0-data/0-osu-budgets.R (add each new year's
#   OSU final budget file names) and "osu_budgets - odt adjustments.csv"

# Downloads ODT soil tables and explainers, NASS data and cap-rate data.
#  The NASS script needs a Quick Stats key in NASS_KEY and takes 5-10
#  minutes, because Quick Stats blocks bursts of requests.
source("0-data/0-ohio-cauv.R")
source("0-data/0-odt-explanations.R")
source("0-data/0-ohio-nass.R")
source("0-data/0-cap-rate.R")
source("0-data/0-osu-budgets.R")
# Taxation Information is no longer a single file
# source("0-data/0-ohio-taxation.R")

# ---- tidy ---------------------------------------------------------------

# Organizes the raw data into a consistent format
source("1-tidy/1-tidy-cauv.R")

# ---- calc ---------------------------------------------------------------

# Calculates each component of CAUV and projects it forward
source("2-calc/2-calc-caprate.R")
source("2-calc/2-calc-nonland.R")
source("2-calc/2-calc-prices.R")
source("2-calc/2-calc-rot.R")
source("2-calc/2-calc-yields.R")

# ---- check --------------------------------------------------------------

# Which soils ODT values as organic, then check that the formula
#  reproduces ODT's published values (stops if it doesn't)
source("3-proj/3-organic.R")
source("tests/validate-odt.R")

# ---- proj ---------------------------------------------------------------

# Low, expected and high projections for each soil, and the figure
source("3-proj/3-projection.R")
