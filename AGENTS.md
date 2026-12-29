# AGENTS.md

Guidance for anyone, human or AI agent, working on this repository. It describes how the pipeline works, where it is fragile, and the planned order for bringing it up to date. Keep it current when the workflow changes.

## What this repository is

An open-source reproduction of the calculation behind Ohio's **Current Agricultural Use Value (CAUV)**. CAUV is the value the Ohio Department of Taxation (ODT) assigns to each farmland soil type for property tax purposes. The repository also projects CAUV values for future tax years.

In short, a soil's CAUV is the expected net return from a corn–soybean–wheat rotation on an acre of that soil, divided by a capitalization rate. The repository uses the 2017 formula (after the CAUV reform). See [formula.md](formula.md) and the component pages: [rotation](rotation.md), [yields](yields.md), [prices](prices.md), [non-land costs](nonland.md), [capitalization rate](caprate.md).

The root `.md` files are also the pages of the website, https://www.robertdinterman.com/CAUV. See [The website](#the-website).

## Pipeline

The pipeline runs as numbered stages, defined as a [`{targets}`](https://docs.ropensci.org/targets/) pipeline in [_targets.R](_targets.R). Run it from the repository root (open `CAUV.Rproj`, or set the working directory to the root; every path is relative to it):

```r
targets::tar_make()       # or: Rscript automated.R
targets::tar_outdated()   # what would rerun, without running it
```

- Each stage script runs unchanged in its own R process.
- Every script, helper in `R/` and input or output file is a file target. A stage reruns only when one of these changes, and its dependents rerun only if its output files changed. For example, a change to `osu_budgets - R.csv` reruns `1-tidy`, then `2-calc-nonland.R`, then the projection, and skips everything else. A second `tar_make()` with nothing changed skips every stage.
- Files are compared by content, so a timestamp-only change (`touch`) reruns nothing.
- The download scripts (stage 0) call NASS, ODT, ERS, FHFA and the National Agricultural Library (USDA's price forecasts), so they are left out unless you opt in with `Rscript automated.R --download` or `Sys.setenv(CAUV_DOWNLOAD = "true")`. With downloads on, they run on every `tar_make()`.
- `tests/validate-odt.R` must pass before the projection runs.
- The `page_*` targets re-render the component pages (`nonland.md`, `prices.md`, `rotation.md`, `yields.md`, `caprate.md`) when the page's `.qmd`, its `2-calc/` script or that script's outputs change. `page_history` does the same for `formula-history.md`, and `page_projections` for `projections.md`. Edit the `.qmd`, never the `.md`. They need [Quarto](https://quarto.org) (on the PATH, or its location in `QUARTO_PATH`) and are left out without it. The `readme` target (`3-proj/3-readme.R`) fills in the projections table in `README.md` and the details in `projection-notes.md` (cap rates, soils at the minimum and file links). The dated notes in `projection-notes.md` are typed by hand, so rewrite them when the projections change. Keep `README.md` close to the owner's original: put new detail on its own page and link to it.
- **The soil lookup page** ([soil-lookup.md](soil-lookup.md)) runs in the reader's browser: `assets/js/soil-lookup.js` reads `assets/data/soil-lookup.json`, which `3-proj/3-lookup.R` makes. The pipeline remakes that file when the soil values, projections, soil match or reappraisal schedule change. The page can't be tried from the Markdown preview on GitHub. It works on the website, or on your own computer after building the site (see [The website](#the-website)). Its colors, for light and dark mode, are at the top of `assets/css/soil-lookup.css`.
- The `{targets}` store and the stage logs are in `_targets/` (ignored by git; logs in `_targets/user/logs/`).

| Stage | Folder | What it does |
|---|---|---|
| 0 | [0-data/](0-data/) | Downloads or reads the raw inputs and writes uniform `.csv` files. One script per source. |
| 1 | [1-tidy/](1-tidy/) | `1-tidy-cauv.R` joins ODT's official figures with the raw data for each component. |
| 2 | [2-calc/](2-calc/) | Projects each component forward using the formula's Olympic averaging, with an expected value and one-year low and high cases. `*-alt.R` scripts are alternative methods. |
| 3 | [3-proj/](3-proj/) | Combines the components into projected CAUV values per soil type, and makes the figures. |
| 4 | [4-presentations/](4-presentations/) | R Markdown talks and write-ups built from the outputs. |

### Automatic updates

[.github/workflows/update-data.yml](.github/workflows/update-data.yml) runs on GitHub's servers every Tuesday, or from the Actions tab (Update data, then Run workflow). It never merges anything.

1. `automation/check-new-files.R` looks for ODT and OSU files that have to be added by hand, because their names change every year. If it finds any, the job opens an issue with a to-do list.
2. `Rscript automated.R --download` fetches new NASS, ERS, Chicago Fed, FHFA (home prices) and ODT tax rate data, and USDA's price forecasts, and reruns the pipeline. If a validation fails, the job stops and GitHub emails the owner.
3. `automation/summarize-changes.R` compares the `.csv` files with the committed ones, ignoring differences in the last digits, and puts back every file whose numbers didn't change.
4. If any numbers did change, the job opens a pull request from an `automatic-update-` branch, with the projections before and after. If the last one is still open, it adds to that one.

- The job needs the NASS key as a repository secret named `NASS_KEY`.
- It installs the packages in `renv.lock`, except the ones for the soil maps. If a new package needs a system library, add it to the workflow's list. The R version is also set in the workflow, so change it there when `renv.lock` moves to a new one.
- GitHub turns off scheduled jobs in public repositories after 60 days without any activity in the repository, and sends an email first. They can be turned back on in the Actions tab.

### The website

[.github/workflows/website.yml](.github/workflows/website.yml) builds the website with Quarto and publishes it each time something is merged into `main`. Settings > Pages > Source has to be "GitHub Actions". To build it on your own computer (about 15 seconds; it needs Quarto but not R):

```sh
bash website/build.sh
python3 -m http.server --directory website/_site   # then open localhost:8000
```

- The menu, theme (Cosmo) and page settings are in `website/_quarto.yml`, and the dark mode colors in `website/dark.scss`. Add a new page to the menu there.
- `build.sh` copies the `.md` pages to a temporary folder and builds them there. Don't put a `_quarto.yml` at the top of the repository: it would change how the pipeline turns the `.qmd` pages into `.md`.
- Only the pages, `assets/`, the figures and the talks (`.html` and `.pdf`) are on the website. `website/website.lua` points links to any other file, such as data and scripts, to GitHub.
- The build stops at a link to a file that doesn't exist.

### Checks on pull requests

[.github/workflows/check-pull-request.yml](.github/workflows/check-pull-request.yml) runs the three validation scripts (see [Validation](#validation)) on every pull request and every push to one. A failed check shows as a red X on the pull request; it doesn't block merging. It uses only the files in the repository, so it needs no key.

GitHub doesn't start checks by itself on the pull requests that the weekly update opens. That job already runs the cropland and woodland checks before it opens one.

### Data sources (stage 0)

| Input | Script | Source | How it updates |
|---|---|---|---|
| Prices, yields, acreage, sales | `0-ohio-nass.R` | USDA NASS Quick Stats API, through `usdarnass` | Automatic |
| CAUV value per soil type | `0-ohio-cauv.R` | ODT soil tables (Excel), one per tax year | Semi-automatic: each file's URL is listed in the script |
| Official values ODT used | `0-data/odt/odt_values_used.csv` | ODT "Explanation of YYYY calculations" PDFs in `0-data/odt/explainers/` | `0-data/0-odt-values.R` reads them from the PDFs' text and compares every place each figure is printed (`odt_values_readings.csv`). It stops if they disagree; settle that in `odt_values_by_hand.csv`, with the reason. Don't edit `odt_values_used.csv`: the script overwrites it. Conventions and caveats are in `odt_values_notes.md` |
| Property tax tables | `0-odt-pd30.R`, `-rpuabs`, `-pd31`, `-pd32`, `-pr6`, `-td1`, `-dte27`, `-dte93` | ODT tax data series (Excel), one file per year | Automatic. Not part of `automated.R`. Shared steps are in `0-odt-functions.R` |
| Price forecasts | `0-usda-forecasts.R` | USDA's monthly WASDE reports, from the National Agricultural Library | Automatic |
| Capitalization rate | `0-cap-rate.R` and `0-data/cap_rate/capitalization_rate.csv` | ERS farm income and wealth statistics (scraped), Fed loan rates, ODT explainers | Partly automatic |
| Non-land costs | `0-data/osu_budget/osu_budgets - R.csv` | OSU Extension crop budgets (Excel) | `0-data/0-osu-budgets.R` (add each year's final file names). See `0-data/osu_budget/README.md` |
| Soil database | `0-soil-db.R` | NRCS, through `soilDB` | Automatic |
| Crops grown on each soil | `0-soil-grid.R` | NRCS soil map and USDA Cropland Data Layer | Automatic, but slow (about 10 minutes). Not part of `automated.R` |
| Which land is in CAUV | `0-cauv-parcels.R` | Ohio's statewide parcel map | Automatic, but slow (about 15 minutes). Run `0-soil-grid.R` first. Not part of `automated.R` |
| CAUV by township | `0-townships.R` | ODT's district files, already downloaded by `0-odt-pd32.R` and `0-odt-rpuabs.R`, and Ohio DNR's township map | Automatic (a few minutes). Run `0-cauv-parcels.R` first. Not part of `automated.R`. Update the years in the script when ODT adds one |
| County auditors' soil records | `0-county-soils.R` | Twenty-five auditors' public download pages | Automatic for 19. The other six are downloaded by hand (see the top of the script). Not part of `automated.R`. Adams' zip is damaged on the county's server, so the script takes out the one table it needs. The files change nightly, and `value_year` in the script must be updated when a county moves to a new table |
| Every parcel's CAUV by year | `0-parcel-values.R` | Fourteen of the same auditors' downloads | Automatic, but the downloads add up to a few GB. Not part of `automated.R`. The files stay in `0-data/soils/raw/`. Download them at the same time as the soil records |

## Setup

`renv.lock` pins the package versions the pipeline was last run with (R 4.6.2, 165 packages, `usdarnass` 0.1.2 from GitHub). To install exactly those versions:

```r
renv::restore()
```

The project doesn't activate a separate renv library, so scripts use your normal R library. After updating packages and checking that the pipeline still runs, refresh the lockfile with `renv::snapshot(library = .libPaths(), type = "implicit")`. Read the diff before committing: if `usdarnass` was installed from a local folder, the snapshot replaces its GitHub source, and `renv::restore()` then fails on other computers. It also drops packages that no script loads by name.

`terra` and `sf` (used for the soil maps) are in the lockfile too. On Linux they may need system libraries first (GDAL, GEOS, PROJ and udunits).

Or install the packages directly:

```r
devtools::install_github("rdinter/usdarnass")   # not on CRAN
install.packages(c("tidyverse", "httr", "readxl", "rvest", "zoo", "scales",
                   "ggrepel", "viridis", "lubridate", "broom", "knitr",
                   "kableExtra", "gganimate", "maps", "car", "soilDB",
                   "plyr", "gdata", "bookdown", "revealjs", "targets",
                   "tarchetypes", "terra", "sf"))
```

`usdarnass` needs a NASS Quick Stats API key (free from https://quickstats.nass.usda.gov/api) in the `NASS_KEY` environment variable. Put it in `~/.Renviron` as `NASS_KEY='...'`, and never commit it. Avoid `usdarnass::nass_set_key(key, overwrite = TRUE)`: when `~/.Renviron` exists but has no `NASS_KEY` line, it overwrites the whole file.

Quick Stats sits behind a gateway that blocks bursts of requests with HTTP 403, which `usdarnass` reports as "Parameter entered is not valid". A block can last up to about 20 minutes. `0-ohio-nass.R` therefore wraps `nass_data()` so it pauses between calls and retries after 1, 2, 4 and 8 minutes. A full run takes about 5–10 minutes.

## Known issues

1. **ODT files live on the state asset server.** The old `tax.ohio.gov/static/...` URLs return 404. Files are now served from `https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/<folder>/<file>` for spreadsheets and from `.../image/upload/...` for PDFs. `0-ohio-cauv.R` and `0-odt-explanations.R` use these addresses. The 2016–2019 soil tables are no longer hosted, so the copies in `0-data/soils/raw/` are the only source. The CAUV page (https://tax.ohio.gov/government/real-state/cauv) blocks scripted requests, so find each new year's filename in a browser and add it to the scripts. The scripts skip files that already exist.
   - ODT also removed the "Tax Data Series" web pages that listed the property tax tables. The files are still on the asset server under `tax_analysis/tax_data_series/`, where upper and lower case do not matter. The `0-odt-*.R` scripts try each name ODT has used (`cy` or `ty`, `.xls` or `.xlsx`), so new years are found without editing them. If a script says a recent year is missing, ODT has either not published it or used a new name.
   - Starting with the 2024 tables, ODT writes blank cells as "No Value" and adds a "Total" row. The 2024 table also drops the spaces inside some soil names. `0-ohio-cauv.R` corrects all three, so each soil keeps one `id` across years. After adding a year, check that the new year has the same number of soils (3,517 as of 2026) and no new `id`s.
   - Three soils added in 2021 (`HENNEPIN-ALEXANDRIA` SIL 18-25, `MINSTER` SICL 0-1, and `MINSTER,T-SUBST` SICL 0-1) have no productivity index in any year.
2. **Projection years (fixed).** `R/cauv-years.R` sets the projected tax years: the three after the latest ODT tax year in `odt_values_used.csv`, or the `CAUV_PROJ_YEARS` environment variable. The `2-calc/` scripts project through the last of them, and `3-proj/3-projection.R` builds the soil projections. The older `3-projection-2019.R`/`3-projection-2020.R` (in `3-proj/archive/`) and the unadjusted 2017–2019 values in `0-ohio-cauv.R` are kept for reference.
3. **OSU budgets need one hand step a year.** `0-data/0-osu-budgets.R` downloads and reads every OSU budget from 2003 on and writes `osu_budgets - R.csv`, but OSU's file names change every year, so each year's names must be added to `budget_files`. Use OSU's **final** budget (usually May), not the fall first estimate or the spring updates: ODT uses the final one. List the first estimate and spring updates in `estimate_files` instead; they go to `osu_budgets - estimates.csv`, and `2-calc-nonland.R` uses the newest one for a budget year with no final yet. Check the new year against the next ODT explainer's Exhibit D, and put any value ODT took from elsewhere in `0-data/osu_budget/osu_budgets - odt adjustments.csv`, with its source.
4. **Cap-rate years are offset.** ODT's tax year does not line up with the year of the source data. For example, the tax-year-2019 rollbacks come from ODT's 2018 values. See the notes at the top of `0-cap-rate.R` and [caprate.md](caprate.md).
5. **The formula has changed in small ways since 2017.** The core cropland formula is unchanged through 2026. Since 2022 the tax additur is no longer rounded to 1.6%, and the 2026 sample calculation uses unrounded prices and a $1.59 wheat add-on cost that the published soil values do not (they use the rounded prices and $1.62). Woodland conversion costs and the treatment of permanent pasture also changed in 2024–2026. See `0-data/odt/odt_values_notes.md`, and check each new explainer. [formula-history.qmd](formula-history.qmd) lists every change since 2006 by tax year: add any new one there, with its page.
6. **Organic soil flags (fixed).** ODT doesn't publish which soils it values as organic (50% corn, 50% soybeans). `3-proj/3-organic.R` infers the list from ODT's published values for 2010–2016 and 2020–2026, and finds 128 organic soils. The old flags came from 2017–2018 alone; they included 24 mineral soils (such as Fox and Xenia) and missed 17 flooded or pothole phases. Rerun `3-organic.R` when a new tax year is added.
7. **Large outputs are committed.** The repository is about 230 MB, mostly generated `.csv` files, Excel files, PDFs and rendered HTML. Every rerun that changes a number adds to the history.
8. **The 2022 Census of Agriculture added new breakdowns.** Owned and rented acres now come with an all-farm total and a female-principal-producer breakdown. `0-ohio-nass.R` keeps the part-owner series used in earlier years. Other Census items may need the same kind of filter.
9. **Some cap-rate sources are gone.** ERS now publishes its farm income and wealth data as dated release zips (`/media/NNNNN/<month>-<d>-<yyyy>-release.zip`), and `0-cap-rate.R` picks the newest one linked from the data page. The Dallas Fed `agrates.xlsx` and the Kansas City Fed databook files return 404, so those columns stop in 2019–2020, and `capitalization_rate_alt.csv` (used by `4-presentations/`) is a static 2019 snapshot. ERS revises its return-on-equity series, so the equity rate from the current release differs from ODT's published figure by up to about 0.0007. `2-calc-caprate.R` therefore reproduces ODT's cap rates from ODT's own inputs (`2-calc/cap/caprate_check.csv`), and it stops if any year 2017–2026 fails to match.
10. **Cap-rate projections assume flat interest and equity rates.** Projected years use the last observed FCS rate and equity rate, and the tax additur from `2-calc/2-calc-additur.R`, with low and high scenarios that shift them by ±1 point (FCS), ±5 points (equity) and ±0.1 point (additur). The real 2027 FCS rate and the 2026 ERS equity rate will replace these as they come out. R.C. 5715.01(A)(2)(a) sets the equity yield at the greater of the 25-year equity average and the loan rate, so the script takes the higher of the two. Through 2026 that has always been the equity average; in the 2028 and 2029 low case it is the loan rate.
    The mills behind the additur can be calculated before ODT's June hearing: they are the plain average of DTE-27's Class I effective rate over every taxing district with agricultural property. `0-data/0-odt-additur.R` does this and matches ODT within 0.04 mill for tax years 2014–2025. It is worked out from ODT's numbers, and ODT hasn't confirmed it. `2-calc/2-calc-additur.R` projects the additur from the reappraisal schedule, home prices (`0-data/0-home-prices.R`) and CAUV values ([caprate.md](caprate.md)). The pipeline runs that script, and the projected cap rates and `R/cauv-simulate.R` use it. The two `0-data` scripts are download stages, so the weekly job picks up ODT's new `tdratesYY.xlsx` (March) and `rpuabsYY.xlsx` (April or May), and FHFA's home prices, by itself. `0-odt-additur.R` only downloads years that aren't in its output yet; `--all` redoes every year.
    **Prices use USDA's forecast.** For a marketing year with no Ohio price yet, `2-calc/2-calc-prices.R` changes Ohio's last price by the percent that the newest WASDE report expects the national price to change ([prices.md](prices.md)). Later years repeat that price. `price_forecast()` in `R/cauv-simulate.R` works out how far off forecasts from the same month were since 2004, for the ranges. `0-data/0-usda-forecasts.R` gets the reports from the library, because usda.gov refuses scripts. It only reads the newest ones; `--all` redoes every report and needs `pdftotext`, because 2010–2016 are only there as PDFs. There were no reports in October 2013, January 2019 and October 2025 (government shutdowns), and April 2002 isn't in the library's list.
11. **The R code mixes old and new styles** (`%>%`/`spread`/`gather`/`mutate_at` alongside the native pipe `|>`). Expect deprecation warnings.
12. **There are two kinds of low and high.** The published ranges (README, `projections_YYYY-ZZZZ.csv`, the soil lookup) are simulated by `R/cauv-simulate.R`, called from `3-proj/3-projection.R`: years with no data yet change the way past years did (or by as much as USDA's and OSU's forecasts were off), and `mid_low` to `mid_high` holds the middle 50% of 2,000 results and `low` to `high` holds 95%. `projections.md` explains it. `projections_price_limits.csv` has the firm limits for the tax year with only one price missing, where the seven-year average drops any extreme. After changing it, or when ODT publishes a tax year, run `tests/test-range.R` (about a minute, not part of the pipeline), which tests it on past years. The older low and high cases in the `2-calc/` outputs and on the component pages only show how far one unknown year can move an average. They aren't used in the projected values. For prices and non-land costs, the low and high cases replace the newest year in the average. In the projected years, once that year is known (NASS has published the price, or OSU's final budget is in `budget_files`), low and high use the expected value. So after the February price release, expect the tax year 2027 price range to close, and after OSU's final budgets in May, the cost range. An OSU estimate doesn't count as final.
    **When inputs are settled.** Don't guess or shorten this list; the owner's timeline at the end of README.md and the source notes in ODT's hearing slides (`0-data/odt/presentations/text/`) are the reference. For tax year N: USDA's final N-1 yields, acres and production in January; USDA's N-1 prices and the return on farm equity in February; OSU's final N budgets around May; Farm Credit loan rates averaged over January to May; ODT's hearing with proposed values, loan rate and tax rate in June, and final tables the same day or in July. From August to January, the newest yields and acres in `ohio_state_crops.csv` are USDA forecasts, even though Quick Stats labels them "YEAR".
13. **ODT's explainers contain errors.** These include typos, internal contradictions, undocumented rounding and silently restated history. Record every one found on [errata.md](errata.md), a public site page, with the PDF and page. When tables disagree, use the value ODT's sample calculation actually applies. Errors in ODT's property tax tables (the `0-odt-*.R` data) go on a separate page, [errata-tax-data.md](errata-tax-data.md), with the tax year, county and table. Keep those numbers as ODT published them.

14. **The soil match is separate from the pipeline.** `1-tidy/1-tidy-soil-match.R` matches NRCS's map units to ODT's soils by name ([soil-map.md](soil-map.md)), and isn't part of `automated.R`. Rerun it when ODT publishes a new table, then run `tests/validate-soil-match.R` and `3-proj/3-county-cauv.R`. The crop maps come from a USDA server whose 2024 and 2025 layers were placeholders in December 2026. `0-soil-grid.R` stops if it gets one.
15. **Most of ODT's county CAUV totals include homesites at market price.** Don't treat `cauv / acres_cauv` from `pd32` as the value of farmland. `3-proj/county_cauv.csv` has the soils alone, from county records in 21 counties and estimated elsewhere. The estimates use the CAUV parcels marked on the state's parcel map (`0-data/0-cauv-parcels.R`), and are less certain in the counties that don't mark theirs (`source` is `estimate from other counties`). See [county-cauv.md](county-cauv.md), and [county-cauv-estimates.md](county-cauv-estimates.md) for the method. `3-proj/3-township-check.R` looks for soils that a county may have given a different value from ODT's, using ODT's totals by township (`0-data/0-townships.R`); the results are in [county-soil-values.md](county-soil-values.md). It also lists the updates whose totals are way off for any reason (`3-proj/township_gaps.csv`), which is usually homesites. Its flags are reasons to ask, not proof: check them against the auditor's own list, and add any new list to `0-data/soils/offline/county_auditor_values.csv`. County records have owners' names: never commit them, only totals by soil or county. `3-proj/3-parcel-check.R` is a stronger check for the 14 counties with parcel histories: it compares each parcel's CAUV with its soils at ODT's values, year by year. It uses today's acres, so a bad fit in an old year can also mean that the county has updated its land records since. Prefer it to the township check where both exist. `3-proj/3-stark-check.R` compares Stark's parcels with ODT's totals, which left out land at market price from 2010 to 2018. `3-proj/3-warren-check.R` shows that Warren's have left out homesites since 2020. `3-proj/3-cauv-land-check.R` looks for the same thing in all 88 counties, by comparing `pd32` with the taxed agricultural land in DTE-93. Hancock's and Union's leave homesites out too (parcels confirm it for recent years; other land at market price is unknown), and so does Pike's since 2020. Coshocton's 2024 total is about $20 million too high, because it counts Forest Tax Law parcels that aren't in CAUV (`3-proj/3-coshocton-check.R`). `3-proj/county_cauv_updates.csv` shows updates that didn't move a county's total as they should have (Trumbull, 2020).
16. **Counties aren't all on a three-year rotation.** ODT changed the reappraisal schedule of 16 counties in January 2026, so some gaps are four years long from 2027 on. Never work out a county's reappraisal or update by adding three or six years: read it from `0-data/odt/tax_reappraisals.csv` (one row per county and year, 2012–2031; sources in [0-data/README.md](0-data/README.md)). Update that file when ODT publishes a new list.
17. **Past projections are checked by hand.** `3-proj/3-accuracy.R` reads every dated version of the projection files from git and compares them with ODT's published values, for [projection-accuracy.qmd](projection-accuracy.qmd). It needs the full git history, so it isn't part of `automated.R`. Rerun it when ODT publishes a new tax year, and update the page's text, which describes particular years. It finds the files by name (`3-proj/future/projections_*.csv`), so keep that pattern, with low, expected and high and the tax year in the column names.

## Status (December 2026)

| Input | Latest year in the repository |
|---|---|
| NASS yields and prices | State yields 2026; annual prices and county yields 2025 (2026 county figures come out in February) |
| ODT soil values (`0-data/soils/cauv_soils.csv`) | Tax year 2026 |
| ODT explainer PDFs (`0-data/odt/explainers/`) | Tax year 2026 |
| ODT official figures (`odt_values_used.csv`) | Tax year 2026 |
| Capitalization rate (`capitalization_rate.csv`) | ODT columns: tax year 2026 (mills: 2025). ERS equity: 2025 (2026 is the ERS forecast, December 2026 release). Chicago Fed: 2026 Q1. Dallas/KC Fed: 2019–2020 |
| Cap-rate projection (`2-calc/cap/ohio_forecast_caprate.csv`) | Tax years 2027–2029 (made December 2026) |
| OSU budgets (`osu_budgets - R.csv`) | 2003–2026, OSU's final budgets (2004 is a copy of 2003, as in ODT's exhibits) |
| Projections (`3-proj/future/`) | Tax years 2027–2029 (made December 2026) |

The latest published tax year is 2026, so the next projections cover 2027–2029.

## Plan for bringing it up to date

1. **Environment (done).** All packages are installed, and the versions are pinned in `renv.lock`.
2. **Data sources.** ODT links fixed, the 2024–2026 soil values and explainers downloaded, and NASS data refreshed through 2026 (done).
3. **ODT official figures.** `0-data/0-odt-values.R` reads `odt_values_used.csv` from the explainer PDFs. The ODT columns of `capitalization_rate.csv` are still entered by hand (done through 2026).
4. **Validation (done).** `tests/validate-odt.R` applies the formula in `R/cauv-formula.R` to ODT's official inputs and compares the result with ODT's published soil values. Every published cropland value from 2010 to 2026 matches exactly. The script fails if any year drops below 99%. Rerun it after changing the formula code or `odt_values_used.csv`.
5. **Year as an input (done).** One projection script and a shared horizon (`R/cauv-years.R`) replace the per-year scripts. The pipeline now runs with `{targets}` (`_targets.R`), so only the stages whose inputs changed get rerun. `automated.R` is a thin wrapper around `tar_make()`.
6. **OSU budgets (done).** The whole CSV is now built by `0-data/0-osu-budgets.R` from OSU's final spreadsheets for 2003–2026. `2-calc/2-calc-nonland.R` reproduces ODT's 2011–2026 base costs within $0.80 for every crop and year. For 2026 corn, ODT kept the TY2025 base yield (145 bushels) and fertilizer amounts; these are overrides for 2026 only, so the projections use the correct averages (see `0-data/osu_budget/README.md`). `3-projection.R` therefore anchors projected costs to ODT's latest published values.
7. **Projections (done).** `3-proj/3-projection.R` projects 2027–2029, with an expected value and two simulated ranges (50% and 95%). The README shows the results, and the component pages (`prices.md`, `yields.md`, `rotation.md`, `nonland.md`, `caprate.md`) are re-rendered by the pipeline. When ODT publishes tax year 2027 (usually July–August), add its PDF to `0-data/0-odt-explanations.R` and its soil table to `0-ohio-cauv.R`, update the remaining manual inputs (such as the ODT columns of `capitalization_rate.csv`) and run `Rscript automated.R --download`. This needs `pdftotext` (poppler-utils) to read the new PDF.
8. **ODT errata, all years (done).** The 2009–2019 explainers are OCR'd into `0-data/odt/explainers/ocr/`. Their sample calculations confirm every 2009–2019 row of `odt_values_used.csv`, the cap-rate blocks reproduce, and the findings are on [errata.md](errata.md), each tagged with its impact (value error, unstated method, printed error or typo). The 2009–2014 exhibit tables were read from the page images and recomputed in December 2026.

Work on new data happened on the `data-update-2026` branch and the branches stacked on it; `projections-2027` contains all of it.

## To do later

Nothing is on the list right now.

## Validation

Run `Rscript tests/validate-odt.R` from the repository root. It uses the shared formula in `R/cauv-formula.R`, the same code the projections use, and writes `tests/validate-odt-summary.csv` (match rates by year) and `tests/validate-odt-soils.csv` (every soil and year; ignored by git). Getting the rules to match ODT required these details:

- Adjusted yield = the soil's 1984 yield × (10-year statewide average ÷ ODT's 1984 base of 118 / 36.5 / 44), rounded to whole bushels. The factor in parentheses is first rounded to six decimals, as Exhibit A prints it. This matters only when the unrounded yield is exactly a half bushel, and it accounted for the last 34 misses (20 soils in 2012, 8 in 2018, 6 in 2021).
- ODT rounds halves up. R's `round()` rounds halves to even, so `round_half_up()` uses `floor(x + 0.5)` with a small epsilon against floating-point noise.
- Each crop's share of the rotational net return (share × net return, and 0.5 × net return for organic soils) is truncated to whole cents before the shares are added. The explainers don't say this.
- Minimum value: $200 in 2010, $300 in 2011, $350 from 2012. From 2011, soils with a productivity index of 55 or less get the minimum. In 2010 all 987 such soils were valued by the formula.
- Organic soils use 50% corn and 50% soybeans. The list is inferred by `3-proj/3-organic.R`.
- Phase-in (2017–2019): published value = formula value + half of any decrease from the previous year's published value. The half is rounded to $10 in 2018–2019 but not in 2017.
- 2009 used an older formula, with hay in the rotation, and is not checked.

The calculated inputs follow ODT's rounding too (ODT rounds halves up and doesn't truncate, apart from the cent truncation above):

- Base yield (`2-calc/2-calc-nonland.R`): the 7-year Olympic average of OSU's low yields, rounded half up. Corn uses OSU's decimals; soybeans and wheat use whole bushels through tax year 2021, as Exhibit D prints them. This gives every base yield from 2011 to 2026 except 2026 corn (147, where ODT kept TY2025's 145).
- Non-land costs (`2-calc/2-calc-nonland.R`): one interest rate, lime price and P2O5/K2O price set from the corn budget (wheat keeps its own P2O5/K2O from budget year 2014); interest on the whole subtotal at the unrounded rate through tax year 2017; crop insurance at the low yield through 2015; yearly fertilizer and lime prices, and from tax year 2012 seed prices, rounded to cents before averaging; averaged fertilizer amounts rounded (corn to tenths, wheat and some soybean years to whole pounds); for the add-on cost, each year's seed and fertilizer per extra bushel worked out first and then averaged (repairs instead use the difference of the averages); averages rounded to cents, except soybeans and wheat from tax year 2025; no crop insurance before tax year 2012. Cells ODT didn't update are in `0-data/odt/odt_nonland_overrides.csv`. 2011–2017 base costs come within $0.02 of ODT's except 2016 wheat. See `0-data/osu_budget/README.md`.
- Rotation (`2-calc/2-calc-rot.R`): whole percent of the 5-year average acres in 2017–2019, a tenth of a percent in 2020–2021. From 2022, the mean of the yearly shares rounded to a tenth (as ODT's table prints them), rounded to a tenth; if the three sum to 99.9, the crop that lost most in rounding gets 0.1, with ties going to wheat. This gives every rotation from 2017 to 2026 except 2025, because NASS has since revised the 2024 acres.
- The 2026 wheat add-on cost is $1.62 (wheat budget and comparison table), not the $1.59 in the Sec. D table and sample calculation. See `0-data/odt/odt_values_notes.md`.

Woodland is checked separately by `Rscript tests/validate-odt-woodland.R` (the `validation_woodland` target in `_targets.R`), using the drainage rules in `R/cauv-woodland.R`. It writes `tests/validate-odt-woodland-summary.csv` and fails if any year from 2010 is below 99%. It reads `tests/validate-odt-soils.csv`, so run `tests/validate-odt.R` first. ODT's woodland value is the cropland value less clearing and drainage costs (`tests/woodland_costs.csv`, 2009–2026 from the explainers; 2009–2019 from the OCR text), with a minimum ($100 in 2009, $120 in 2010, $200 in 2011, $230 since 2012). Surface drainage applies to a list of heavy soil series (37 series through 2016, 28 from 2017), tile drainage to other SWP/P/VP soils, and no drainage cost otherwise. Only soils named by the series alone get the surface cost: phases, variants and complexes of a listed series get the tile cost. In 2017–2019 woodland was phased in on its own: the formula woodland value (from the unphased cropland value) plus half of any drop from the previous year's woodland value, the half rounded to $10 in 2018–2019. 2010–2026 match all but 0–4 soils a year; 2009, under the older formula, matches 99.0% (36 misses) and isn't held to the threshold:

- The 2022 surface drainage cost is $440, as in 2021 and 2023. The 2022 explainer prints $445, but the instructions in ODT's 2022 soil table say $440.
- The misses: two Willette soils charged surface drainage in 2017, 2022 and 2023, though ODT dropped the series from its list in 2017; two `MINSTER` soils added in 2021 (2021–2023), which have no drainage class in our data and which ODT gives the tile cost; and one Sloan soil in 2010 ($130 published, $120 calculated). 2009's are described in `errata.md`.

## Conventions

- Run every script from the repository root.
- Raw downloads go in `*/raw/`. Data that can't be downloaded lives in `*/offline/`.
- Save every output as `.csv` only. The scripts used to write an `.rds` copy too, but those can't be compared in a pull request, and each one held the same values as its `.csv`. When reading a large file, use `read_csv(..., guess_max = Inf)`, so that a column that starts with thousands of blanks still gets the right type. The 2018–2020 talks in `4-presentations/` still read `.rds` files, so they don't run from the current files. `3-proj/archive/rebuild-old-talks.R` rebuilds them, and the projection files behind them, from the git history.
- Scripts that nothing uses any more go in an `archive/` folder next to the others (`2-calc/archive/`, `3-proj/archive/`). They are kept for reference and, apart from `rebuild-old-talks.R`, won't run as they are.
- In Markdown pages, write dollar amounts as `\$10`, not `$10`, so `$10 to $30` isn't read as an equation. (Not needed inside code.)
- Write every equation with double dollar signs, also inside a sentence: `$$x_t$$`, not `$x_t$`. `website/website.lua` keeps the ones inside a sentence on the same line.
- Link to other pages with the `.md`, such as `[Prices](prices.md)`, and to the main page as `README.md`. These work on GitHub and on the website. `[Prices](prices)` gives a 404 on GitHub.
- Code sections use RStudio `# ---- name ----` headers.
