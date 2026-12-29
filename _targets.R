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
# Downloads (stage 0) hit NASS, ODT, ERS and FHFA and are left out by default; the
#  files they write are then plain inputs. To include them, set
#  CAUV_DOWNLOAD=true:
#
#   Sys.setenv(CAUV_DOWNLOAD = "true"); targets::tar_make()
#
#  With downloads on, the seven download stages run on every tar_make(), and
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

# ---- downloads (opt in) ------------------------------------------------

downloads <- if (download) list(
  tar_target(download_cauv,
             run_script("0-data/0-ohio-cauv.R",
                        c("0-data/soils/cauv_soils.csv",
                          "0-data/soils/ohio_cauv_soils_wide.csv",
                          "0-data/soils/cauv_unadj.csv")),
             format = "file", cue = tar_cue("always")),
  tar_target(download_explainers,
             run_script("0-data/0-odt-explanations.R",
                        "0-data/odt/explainers"),
             format = "file", cue = tar_cue("always")),
  tar_target(download_nass,
             run_script("0-data/0-ohio-nass.R",
                        c("0-data/ohio/ohio_prices_annual.csv",
                          "0-data/ohio/ohio_prices_monthly.csv",
                          "0-data/ohio/ohio_state_crops.csv",
                          "0-data/ohio/ohio_forecast_crops.csv",
                          "0-data/ohio/ohio_county_crops.csv",
                          "0-data/ohio/ohio_econ_county.csv")),
             format = "file", cue = tar_cue("always")),
  tar_target(download_caprate,
             run_script("0-data/0-cap-rate.R",
                        "0-data/cap_rate/capitalization_rate.csv"),
             format = "file", cue = tar_cue("always")),
  tar_target(download_additur,
             run_script("0-data/0-odt-additur.R",
                        c("0-data/odt/additur_mills.csv",
                          "0-data/odt/additur_counties.csv"),
                        cap_rate),
             format = "file", cue = tar_cue("always")),
  tar_target(download_home_prices,
             run_script("0-data/0-home-prices.R",
                        c("0-data/home_prices/ohio_home_prices.csv",
                          "0-data/home_prices/ohio_home_prices_county.csv")),
             format = "file", cue = tar_cue("always")),
  tar_target(download_forecasts,
             run_script("0-data/0-usda-forecasts.R",
                        "0-data/usda_forecasts/wasde_prices.csv"),
             format = "file", cue = tar_cue("always"))
)

# ---- inputs -------------------------------------------------------------

inputs <- list(
  # ODT's explainer PDFs and their text (the folder is hashed as a whole)
  input_file("odt_explainers", "0-data/odt/explainers",
             "download_explainers"),
  # Manually maintained (see AGENTS.md)
  input_file("odt_by_hand", "0-data/odt/odt_values_by_hand.csv"),
  # The tax additur, from 0-odt-additur.R and 0-home-prices.R
  input_file("additur_mills", "0-data/odt/additur_mills.csv",
             "download_additur"),
  input_file("additur_counties", "0-data/odt/additur_counties.csv",
             "download_additur"),
  input_file("home_prices", "0-data/home_prices/ohio_home_prices.csv",
             "download_home_prices"),
  input_file("home_prices_county",
             "0-data/home_prices/ohio_home_prices_county.csv",
             "download_home_prices"),
  input_file("reappraisal_schedule", "0-data/odt/tax_reappraisals.csv"),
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
  input_file("nass_prices_annual", "0-data/ohio/ohio_prices_annual.csv",
             "download_nass"),
  input_file("nass_prices_monthly", "0-data/ohio/ohio_prices_monthly.csv",
             "download_nass"),
  input_file("nass_state_crops", "0-data/ohio/ohio_state_crops.csv",
             "download_nass"),
  input_file("nass_forecast_crops", "0-data/ohio/ohio_forecast_crops.csv",
             "download_nass"),
  # USDA's price forecasts, from 0-usda-forecasts.R
  input_file("usda_forecasts", "0-data/usda_forecasts/wasde_prices.csv",
             "download_forecasts"),
  input_file("cauv_soils", "0-data/soils/cauv_soils.csv", "download_cauv"),
  # Scripts and helpers
  tar_target(cauv_years_r, "R/cauv-years.R", format = "file"),
  tar_target(cauv_formula_r, "R/cauv-formula.R", format = "file"),
  tar_target(cauv_simulate_r, "R/cauv-simulate.R", format = "file"),
  tar_target(cauv_woodland_r, "R/cauv-woodland.R", format = "file"),
  tar_target(odt_values_script, "0-data/0-odt-values.R", format = "file"),
  tar_target(budgets_script, "0-data/0-osu-budgets.R", format = "file"),
  tar_target(tidy_script, "1-tidy/1-tidy-cauv.R", format = "file"),
  tar_target(additur_script, "2-calc/2-calc-additur.R", format = "file"),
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
  tar_target(readme_script, "3-proj/3-readme.R", format = "file"),
  # The projected years: R/cauv-years.R reads odt_values_used.csv, and
  #  CAUV_PROJ_YEARS overrides it
  tar_target_raw("proj_years", substitute({
    odt_values
    source(cauv_years_r)
    Sys.setenv(CAUV_PROJ_YEARS = override)
    cauv_proj_years()
  }, list(override = Sys.getenv("CAUV_PROJ_YEARS"))))
)

# ---- odt ----------------------------------------------------------------

# The figures ODT used each year, read from its explainers. The script stops
#  if an explainer disagrees with itself and odt_values_by_hand.csv doesn't
#  settle it.
odt <- list(
  tar_target(odt_read,
             run_script(odt_values_script,
                        c("0-data/odt/odt_values_used.csv",
                          "0-data/odt/odt_values_readings.csv"),
                        odt_explainers, odt_by_hand, cauv_formula_r),
             format = "file"),
  stage_output("odt_values", "odt_read", "0-data/odt/odt_values_used.csv")
)

# ---- budgets ------------------------------------------------------------

# OSU's crop budgets, read from the spreadsheets into one CSV
budgets <- list(
  # Writes OSU's final budgets (with ODT's adjustments) and, separately,
  #  OSU's interim estimates for years that have no final yet
  tar_target(osu_budgets,
             run_script(budgets_script,
                        c("0-data/osu_budget/osu_budgets - R.csv",
                          "0-data/osu_budget/osu_budgets - estimates.csv",
                          "0-data/osu_budget/osu_budgets - downloads.csv"),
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
                        c("1-tidy/prices/ohio_prices.csv",
                          "1-tidy/yields/ohio_yields.csv",
                          "1-tidy/rot/ohio_rot.csv",
                          "1-tidy/nonland/ohio_nonland.csv",
                          "1-tidy/cap/ohio_caprate.csv",
                          "1-tidy/ohio_cauv_all.csv"),
                        odt_values, cap_rate, osu_finals, nass_prices_annual,
                        nass_state_crops, nass_forecast_crops),
             format = "file"),
  # One target per output, so each calc stage reruns only if its own
  #  input changed
  stage_output("tidy_prices", "tidy", "1-tidy/prices/ohio_prices.csv"),
  stage_output("tidy_yields", "tidy", "1-tidy/yields/ohio_yields.csv"),
  stage_output("tidy_rot", "tidy", "1-tidy/rot/ohio_rot.csv"),
  stage_output("tidy_nonland", "tidy", "1-tidy/nonland/ohio_nonland.csv"),
  stage_output("tidy_caprate", "tidy", "1-tidy/cap/ohio_caprate.csv")
)

# ---- calc ---------------------------------------------------------------

calc <- list(
  tar_target(calc_additur,
             run_script(additur_script,
                        c("2-calc/cap/additur_projected.csv",
                          "2-calc/cap/additur_test.csv",
                          "2-calc/cap/additur_fit.csv"),
                        additur_mills, additur_counties, home_prices,
                        home_prices_county, reappraisal_schedule, cauv_soils),
             format = "file"),
  tar_target(calc_caprate,
             run_script(caprate_script,
                        c("2-calc/cap/ohio_forecast_caprate.csv",
                          "2-calc/cap/caprate_check.csv"),
                        tidy_caprate, calc_additur, additur_mills, cauv_years_r,
                        proj_years),
             format = "file"),
  tar_target(calc_nonland,
             run_script(nonland_script,
                        c("2-calc/nonland/ohio_forecast_nonland.csv",
                          "2-calc/nonland/ohio_budget_costs.csv"),
                        tidy_nonland, osu_estimates, nonland_overrides,
                        cauv_years_r, cauv_formula_r, proj_years),
             format = "file"),
  tar_target(calc_prices,
             run_script(prices_script,
                        c("2-calc/prices/ohio_forecast_prices.csv",
                          "2-calc/prices/ohio_price_forecasts.csv"),
                        tidy_prices, nass_prices_monthly, usda_forecasts, cauv_years_r,
                        proj_years),
             format = "file"),
  tar_target(calc_rot,
             run_script(rot_script,
                        "2-calc/rot/ohio_forecast_rotate.csv",
                        tidy_rot, cauv_years_r, cauv_formula_r, proj_years),
             format = "file"),
  tar_target(calc_yields,
             run_script(yields_script,
                        "2-calc/yields/ohio_forecast_crops.csv",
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
                        validation, cauv_soils, woodland_costs,
                        cauv_woodland_r),
             format = "file")
)

# ---- proj ---------------------------------------------------------------

proj <- list(
  tar_target_raw("projection", substitute(
    run_script(projection_script, outputs,
               calc_additur, additur_mills, calc_caprate, calc_nonland, calc_prices, calc_rot, calc_yields,
               organic, validation, cauv_soils, cauv_index_history,
               cauv_formula_r, cauv_simulate_r, cauv_years_r, proj_years),
    list(outputs = c(
      file.path("3-proj/future", paste0("projections_inputs_", span, ".csv")),
      file.path("3-proj/future", paste0("projections_", span, ".csv")),
      "3-proj/future/projections_summary.csv",
      "3-proj/future/projections_range_by_input.csv",
      "3-proj/future/projections_price_limits.csv",
      "3-proj/figures/cauv_expected_projections_currently.png",
      file.path("3-proj/figures",
                paste0("cauv_expected_projections_", span, ".png"))))),
    format = "file"),
  # The data file for the soil lookup page (soil-lookup.md)
  tar_target(lookup_script, "3-proj/3-lookup.R", format = "file"),
  input_file("soil_match", "1-tidy/soils/soil_match.csv"),
  tar_target(lookup,
             run_script(lookup_script, "assets/data/soil-lookup.json",
                        projection, cauv_soils, soil_match,
                        reappraisal_schedule, cauv_years_r, proj_years),
             format = "file"),
  # Fills in the projections in README.md and projection-notes.md
  tar_target(readme,
             run_script(readme_script, c("README.md", "projection-notes.md"),
                        projection,
                        odt_values, cauv_years_r, cauv_formula_r, proj_years),
             format = "file")
)

# ---- pages --------------------------------------------------------------

# The website's pages with tables and charts are Quarto pages. The website is
#  built from the .md files that Quarto writes here (website/build.sh, which
#  isn't part of the pipeline). The component pages
#  borrow code from their 2-calc/ scripts to make their tables, so a page is
#  re-rendered when its text, that script or the script's results change.
#
# Rendering needs quarto (RStudio includes it); without it the pages are left
#  as they are. Set QUARTO_PATH if quarto isn't on the PATH.
find_quarto <- function() {
  unname(Sys.getenv("QUARTO_PATH", unset = Sys.which("quarto")))
}

render_quarto <- function(qmd, outputs, ...) {
  log_dir <- "_targets/user/logs"
  dir.create(log_dir, recursive = TRUE, showWarnings = FALSE)
  log <- file.path(log_dir, sub("\\.qmd$", "-page.log", qmd))
  status <- system2(find_quarto(), c("render", qmd), stdout = log,
                    stderr = log)
  if (status != 0) stop(qmd, " failed to render; see ", log, call. = FALSE)
  outputs
}

pages <- if (nzchar(find_quarto())) list(
  tar_target(caprate_qmd, "caprate.qmd", format = "file"),
  tar_target(accuracy_qmd, "projection-accuracy.qmd", format = "file"),
  # From 3-proj/3-accuracy.R, which reads the git history and is run by hand
  input_file("past_projections", "3-proj/past_projections.csv"),
  tar_target(history_qmd, "formula-history.qmd", format = "file"),
  tar_target(nonland_qmd, "nonland.qmd", format = "file"),
  tar_target(prices_qmd, "prices.qmd", format = "file"),
  tar_target(projections_qmd, "projections.qmd", format = "file"),
  input_file("range_test", "tests/test-range.csv"),
  tar_target(rotation_qmd, "rotation.qmd", format = "file"),
  tar_target(yields_qmd, "yields.qmd", format = "file"),
  tar_target(page_accuracy,
             render_quarto(accuracy_qmd,
                           c("projection-accuracy.md",
                             "projection-accuracy_files"),
                           past_projections),
             format = "file"),
  tar_target(page_caprate,
             render_quarto(caprate_qmd, "caprate.md",
                           caprate_script, calc_caprate, additur_mills,
                           calc_additur),
             format = "file"),
  tar_target(page_history,
             render_quarto(history_qmd,
                           c("formula-history.md", "formula-history_files"),
                           cauv_soils, cauv_index_history, woodland_costs,
                           cauv_woodland_r),
             format = "file"),
  tar_target(page_nonland,
             render_quarto(nonland_qmd, "nonland.md",
                           nonland_script, calc_nonland),
             format = "file"),
  tar_target(page_prices,
             render_quarto(prices_qmd, "prices.md",
                           prices_script, calc_prices),
             format = "file"),
  # How we project, with the size of the range and how it did on past years
  tar_target(page_projections,
             render_quarto(projections_qmd,
                           c("projections.md", "projections_files"),
                           projection, range_test, cauv_years_r,
                           nass_state_crops, nass_forecast_crops),
             format = "file"),
  tar_target(page_rotation,
             render_quarto(rotation_qmd, "rotation.md",
                           rot_script, calc_rot),
             format = "file"),
  tar_target(page_yields,
             render_quarto(yields_qmd, "yields.md",
                           yields_script, calc_yields),
             format = "file")
) else {
  message("quarto not found: the website pages won't be re-rendered")
  NULL
}

c(downloads, inputs, odt, budgets, tidy_stage, calc, check, proj, pages)
