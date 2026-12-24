# The CAUV pipeline as a {targets} pipeline. Run from the repository root:
#
#   targets::tar_make()            # rerun only the stages whose inputs changed
#   targets::tar_outdated()        # list what would rerun
#   targets::tar_visnetwork()      # draw the graph (needs visNetwork)
#
# Each stage script runs unchanged in its own R process (callr), so stages
#  can't affect each other through the session. Every input and output file
#  is a file target (format = "file"): a stage reruns when its script, a
#  helper in R/ or one of its input files changes, and its dependents rerun
#  only if its output files changed. Logs go to _targets/user/logs/.
#
# Downloads (stage 0) hit NASS, ODT and ERS and are left out by default; the
#  files they write are then plain inputs. To include them, set
#  CAUV_DOWNLOAD=true:
#
#   Sys.setenv(CAUV_DOWNLOAD = "true"); targets::tar_make()
#
#  With downloads on, the four download stages run on every tar_make(), and
#  later stages rerun only if the downloaded files changed. The NASS stage
#  needs a Quick Stats key in NASS_KEY and takes 5-10 minutes.
#
# The projected tax years come from R/cauv-years.R (or CAUV_PROJ_YEARS).

library(targets)

download <- tolower(Sys.getenv("CAUV_DOWNLOAD")) %in% c("true", "1", "yes")

# Run a stage script in a fresh R process and return its output files
run_script <- function(script, outputs, ...) {
  log_dir <- "_targets/user/logs"
  dir.create(log_dir, recursive = TRUE, showWarnings = FALSE)
  log <- file.path(log_dir, sub("\\.R$", ".log", basename(script)))
  res <- callr::rscript(script, stdout = log, stderr = "2>&1", show = FALSE,
                        fail_on_status = FALSE)
  if (res$status != 0) {
    stop(script, " failed (exit ", res$status, "); last lines of ", log, ":\n",
         paste(utils::tail(readLines(log), 20), collapse = "\n"), call. = FALSE)
  }
  missing <- outputs[!file.exists(outputs)]
  if (length(missing)) stop(script, " did not write: ",
                            paste(missing, collapse = ", "), call. = FALSE)
  outputs
}

# A file target for a raw input. With downloads on, it waits for the
#  download stage that writes it.
input_file <- function(name, path, stage = NULL) {
  command <- if (download && !is.null(stage)) {
    substitute({stage; path}, list(stage = as.symbol(stage), path = path))
  } else path
  tar_target_raw(name, command, format = "file")
}

# A file target for one output of a stage
stage_output <- function(name, stage, path) {
  tar_target_raw(name, substitute({stage; path},
                                  list(stage = as.symbol(stage), path = path)),
                 format = "file")
}

# The span of projected years names the projection's output files
source("R/cauv-years.R")
years <- cauv_proj_years()
span  <- paste0(min(years), "-", max(years))

both <- function(stem) paste0(stem, c(".csv", ".rds"))

# ---- downloads (opt in) ------------------------------------------------

downloads <- if (download) list(
  tar_target(download_cauv,
             run_script("0-data/0-ohio-cauv.R",
                        c(both("0-data/soils/cauv_soils"),
                          "0-data/soils/ohio_cauv_soils_wide.csv",
                          both("0-data/soils/cauv_unadj"))),
             format = "file", cue = tar_cue("always")),
  tar_target(download_explainers,
             run_script("0-data/0-odt-explanations.R",
                        "0-data/odt/explainers"),
             format = "file", cue = tar_cue("always")),
  tar_target(download_nass,
             run_script("0-data/0-ohio-nass.R",
                        c(both("0-data/ohio/ohio_prices_annual"),
                          both("0-data/ohio/ohio_prices_monthly"),
                          both("0-data/ohio/ohio_state_crops"),
                          both("0-data/ohio/ohio_forecast_crops"),
                          both("0-data/ohio/ohio_county_crops"),
                          both("0-data/ohio/ohio_econ_county"))),
             format = "file", cue = tar_cue("always")),
  tar_target(download_caprate,
             run_script("0-data/0-cap-rate.R",
                        "0-data/cap_rate/capitalization_rate.csv"),
             format = "file", cue = tar_cue("always"))
)

# ---- inputs -------------------------------------------------------------

inputs <- list(
  # Manually maintained (see AGENTS.md)
  input_file("odt_values", "0-data/odt/odt_values_used.csv"),
  input_file("osu_adjustments",
             "0-data/osu_budget/osu_budgets - odt adjustments.csv"),
  input_file("nonland_overrides", "0-data/odt/odt_nonland_overrides.csv"),
  # OSU's budget spreadsheets (0-osu-budgets.R downloads any that are
  #  missing; the folder is hashed as a whole)
  input_file("osu_raw", "0-data/osu_budget/raw"),
  input_file("cap_rate", "0-data/cap_rate/capitalization_rate.csv",
             "download_caprate"),
  input_file("cauv_index_history", "0-data/soils/offline/cauv_index_avg.csv"),
  input_file("woodland_costs", "tests/woodland_costs.csv"),
  # Written by the download stages
  input_file("nass_prices_annual", "0-data/ohio/ohio_prices_annual.rds",
             "download_nass"),
  input_file("nass_prices_monthly", "0-data/ohio/ohio_prices_monthly.rds",
             "download_nass"),
  input_file("nass_state_crops", "0-data/ohio/ohio_state_crops.rds",
             "download_nass"),
  input_file("nass_forecast_crops", "0-data/ohio/ohio_forecast_crops.rds",
             "download_nass"),
  input_file("cauv_soils", "0-data/soils/cauv_soils.rds", "download_cauv"),
  # Scripts and helpers
  tar_target(cauv_years_r, "R/cauv-years.R", format = "file"),
  tar_target(cauv_formula_r, "R/cauv-formula.R", format = "file"),
  tar_target(budgets_script, "0-data/0-osu-budgets.R", format = "file"),
  tar_target(tidy_script, "1-tidy/1-tidy-cauv.R", format = "file"),
  tar_target(caprate_script, "2-calc/2-calc-caprate.R", format = "file"),
  tar_target(nonland_script, "2-calc/2-calc-nonland.R", format = "file"),
  tar_target(prices_script, "2-calc/2-calc-prices.R", format = "file"),
  tar_target(rot_script, "2-calc/2-calc-rot.R", format = "file"),
  tar_target(yields_script, "2-calc/2-calc-yields.R", format = "file"),
  tar_target(organic_script, "3-proj/3-organic.R", format = "file"),
  tar_target(validate_script, "tests/validate-odt.R", format = "file"),
  tar_target(woodland_script, "tests/validate-odt-woodland.R",
             format = "file"),
  tar_target(projection_script, "3-proj/3-projection.R", format = "file"),
  # The projected years: R/cauv-years.R reads odt_values_used.csv, and
  #  CAUV_PROJ_YEARS overrides it
  tar_target_raw("proj_years", substitute({
    odt_values
    source(cauv_years_r)
    Sys.setenv(CAUV_PROJ_YEARS = override)
    cauv_proj_years()
  }, list(override = Sys.getenv("CAUV_PROJ_YEARS"))))
)

# ---- budgets ------------------------------------------------------------

# OSU's crop budgets, read from the spreadsheets into one CSV
budgets <- list(
  # Writes OSU's final budgets (with ODT's adjustments) and, separately,
  #  OSU's interim estimates for years that have no final yet
  tar_target(osu_budgets,
             run_script(budgets_script,
                        c("0-data/osu_budget/osu_budgets - R.csv",
                          "0-data/osu_budget/osu_budgets - estimates.csv"),
                        osu_raw, osu_adjustments),
             format = "file"),
  stage_output("osu_finals", "osu_budgets",
               "0-data/osu_budget/osu_budgets - R.csv"),
  stage_output("osu_estimates", "osu_budgets",
               "0-data/osu_budget/osu_budgets - estimates.csv")
)

# ---- tidy ---------------------------------------------------------------

tidy_stage <- list(
  tar_target(tidy,
             run_script(tidy_script,
                        c(both("1-tidy/prices/ohio_prices"),
                          both("1-tidy/yields/ohio_yields"),
                          both("1-tidy/rot/ohio_rot"),
                          both("1-tidy/nonland/ohio_nonland"),
                          both("1-tidy/cap/ohio_caprate"),
                          both("1-tidy/ohio_cauv_all")),
                        odt_values, cap_rate, osu_finals, nass_prices_annual,
                        nass_state_crops, nass_forecast_crops),
             format = "file"),
  # One target per output, so each calc stage reruns only if its own
  #  input changed
  stage_output("tidy_prices", "tidy", "1-tidy/prices/ohio_prices.rds"),
  stage_output("tidy_yields", "tidy", "1-tidy/yields/ohio_yields.rds"),
  stage_output("tidy_rot", "tidy", "1-tidy/rot/ohio_rot.rds"),
  stage_output("tidy_nonland", "tidy", "1-tidy/nonland/ohio_nonland.rds"),
  stage_output("tidy_caprate", "tidy", "1-tidy/cap/ohio_caprate.rds")
)

# ---- calc ---------------------------------------------------------------

calc <- list(
  tar_target(calc_caprate,
             run_script(caprate_script,
                        c(both("2-calc/cap/ohio_forecast_caprate"),
                          "2-calc/cap/caprate_check.csv"),
                        tidy_caprate),
             format = "file"),
  tar_target(calc_nonland,
             run_script(nonland_script,
                        both("2-calc/nonland/ohio_forecast_nonland"),
                        tidy_nonland, osu_estimates, nonland_overrides,
                        cauv_years_r, cauv_formula_r, proj_years),
             format = "file"),
  tar_target(calc_prices,
             run_script(prices_script,
                        both("2-calc/prices/ohio_forecast_prices"),
                        tidy_prices, nass_prices_monthly, cauv_years_r,
                        proj_years),
             format = "file"),
  tar_target(calc_rot,
             run_script(rot_script,
                        both("2-calc/rot/ohio_forecast_rotate"),
                        tidy_rot, cauv_years_r, cauv_formula_r, proj_years),
             format = "file"),
  tar_target(calc_yields,
             run_script(yields_script,
                        both("2-calc/yields/ohio_forecast_crops"),
                        tidy_yields, cauv_years_r, proj_years),
             format = "file")
)

# ---- check --------------------------------------------------------------

check <- list(
  tar_target(organic,
             run_script(organic_script, "3-proj/3-organic.csv",
                        cauv_soils, cauv_formula_r, odt_values),
             format = "file"),
  # Stops the pipeline if the formula no longer reproduces ODT's values
  tar_target(validation,
             run_script(validate_script,
                        c("tests/validate-odt-summary.csv",
                          "tests/validate-odt-soils.csv"),
                        organic, cauv_soils, cauv_formula_r, odt_values),
             format = "file"),
  # Woodland values: reads the per-soil formula values the cropland check
  #  writes, and stops the pipeline if a year from 2010 falls below 99%
  tar_target(validation_woodland,
             run_script(woodland_script,
                        "tests/validate-odt-woodland-summary.csv",
                        validation, cauv_soils, woodland_costs),
             format = "file")
)

# ---- proj ---------------------------------------------------------------

proj <- list(
  tar_target_raw("projection", substitute(
    run_script(projection_script, outputs,
               calc_caprate, calc_nonland, calc_prices, calc_rot, calc_yields,
               organic, validation, cauv_soils, cauv_index_history,
               cauv_formula_r, cauv_years_r, proj_years),
    list(outputs = c(
      file.path("3-proj/future", paste0("projections_inputs_", span, ".csv")),
      file.path("3-proj/future", paste0("projections_", span, ".csv")),
      "3-proj/future/projections_summary.csv",
      "3-proj/figures/cauv_expected_projections_currently.png",
      file.path("3-proj/figures",
                paste0("cauv_expected_projections_", span, ".png"))))),
    format = "file")
)

c(downloads, inputs, budgets, tidy_stage, calc, check, proj)
