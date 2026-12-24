# AGENTS.md

Guidance for anyone, human or AI agent, working on this repository. It describes how the pipeline works, where it is fragile, and the planned order for bringing it up to date. Keep it current when the workflow changes.

## What this repository is

An open-source reproduction of the calculation behind Ohio's **Current Agricultural Use Value (CAUV)**. CAUV is the value the Ohio Department of Taxation (ODT) assigns to each farmland soil type for property tax purposes. The repository also projects CAUV values for future tax years.

In short, a soil's CAUV is the expected net return from a corn–soybean–wheat rotation on an acre of that soil, divided by a capitalization rate. The repository uses the 2017 formula (after the CAUV reform). See [formula.md](formula.md) and the component pages: [rotation](rotation.md), [yields](yields.md), [prices](prices.md), [non-land costs](nonland.md), [capitalization rate](caprate.md).

The root `.md`/`.Rmd` files, together with `_config.yml`, `_layouts/` and `_includes/`, make up a GitHub Pages site.

## Pipeline

The pipeline runs as numbered stages. [automated.R](automated.R) runs them in order with `source()`, from the repository root (open `CAUV.Rproj`, or set the working directory to the root; every path is relative to it).

| Stage | Folder | What it does |
|---|---|---|
| 0 | [0-data/](0-data/) | Downloads or reads the raw inputs and writes uniform `.csv` and `.rds` files. One script per source. |
| 1 | [1-tidy/](1-tidy/) | `1-tidy-cauv.R` joins ODT's official figures with the raw data for each component. |
| 2 | [2-calc/](2-calc/) | Projects each component forward using the formula's Olympic averaging, with low, expected and high cases. `*-alt.R` scripts are alternative methods. |
| 3 | [3-proj/](3-proj/) | Combines the components into projected CAUV values per soil type, and makes the figures. |
| 4 | [4-presentations/](4-presentations/) | R Markdown talks and write-ups built from the outputs. |

### Data sources (stage 0)

| Input | Script | Source | How it updates |
|---|---|---|---|
| Prices, yields, acreage, sales | `0-ohio-nass.R` | USDA NASS Quick Stats API, through `usdarnass` | Automatic |
| CAUV value per soil type | `0-ohio-cauv.R` | ODT soil tables (Excel), one per tax year | Semi-automatic: each file's URL is listed in the script |
| Official values ODT used | `0-data/odt/odt_values_used.csv` | ODT "Explanation of YYYY calculations" PDFs in `0-data/odt/explainers/` | Manual. Page-level sources for 2021 on are in `odt_values_sources.csv`, and conventions and caveats in `odt_values_notes.md` |
| Property tax tables | `0-odt-pd30.R`, `-rpuabs`, `-pd31`, `-pd32`, `-pr6`, `-td1`, `-dte27`, `-dte93` | ODT tax data series (Excel), one file per year | Automatic. Not part of `automated.R`. Shared steps are in `0-odt-functions.R` |
| Capitalization rate | `0-cap-rate.R` and `0-data/cap_rate/capitalization_rate.csv` | ERS farm income and wealth statistics (scraped), Fed loan rates, ODT explainers | Partly automatic |
| Non-land costs | `0-data/osu_budget/osu_budgets - R.csv` | OSU Extension crop budgets (Excel) | Manual. See `0-data/osu_budget/README.md` |
| Soil database | `0-soil-db.R` | NRCS, through `soilDB` | Automatic |

## Setup

```r
devtools::install_github("rdinter/usdarnass")   # not on CRAN
install.packages(c("tidyverse", "httr", "readxl", "rvest", "zoo", "scales",
                   "ggrepel", "viridis", "lubridate", "broom", "knitr",
                   "kableExtra", "gganimate", "maps", "car", "soilDB",
                   "plyr", "gdata", "bookdown", "revealjs"))
```

`usdarnass` needs a NASS Quick Stats API key (free from https://quickstats.nass.usda.gov/api) in the `NASS_KEY` environment variable. Put it in `~/.Renviron` as `NASS_KEY='...'`, and never commit it. Avoid `usdarnass::nass_set_key(key, overwrite = TRUE)`: when `~/.Renviron` exists but has no `NASS_KEY` line, it overwrites the whole file.

Quick Stats sits behind a gateway that blocks bursts of requests with HTTP 403, which `usdarnass` reports as "Parameter entered is not valid". A block can last up to about 20 minutes. `0-ohio-nass.R` therefore wraps `nass_data()` so it pauses between calls and retries after 1, 2, 4 and 8 minutes. A full run takes about 5–10 minutes.

## Known issues

1. **ODT files live on the state asset server.** The old `tax.ohio.gov/static/...` URLs return 404. Files are now served from `https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/<folder>/<file>` for spreadsheets and from `.../image/upload/...` for PDFs. `0-ohio-cauv.R` and `0-odt-explanations.R` use these addresses. The 2016–2019 soil tables are no longer hosted, so the copies in `0-data/soils/raw/` are the only source. The CAUV page (https://tax.ohio.gov/government/real-state/cauv) blocks scripted requests, so find each new year's filename in a browser and add it to the scripts. The scripts skip files that already exist.
   - ODT also removed the "Tax Data Series" web pages that listed the property tax tables. The files are still on the asset server under `tax_analysis/tax_data_series/`, where upper and lower case do not matter. The `0-odt-*.R` scripts try each name ODT has used (`cy` or `ty`, `.xls` or `.xlsx`), so new years are found without editing them. If a script says a recent year is missing, ODT has either not published it or used a new name.
   - Starting with the 2024 tables, ODT writes blank cells as "No Value" and adds a "Total" row. The 2024 table also drops the spaces inside some soil names. `0-ohio-cauv.R` corrects all three, so each soil keeps one `id` across years. After adding a year, check that the new year has the same number of soils (3,517 as of 2026) and no new `id`s.
   - Three soils added in 2021 (`HENNEPIN-ALEXANDRIA` SIL 18-25, `MINSTER` SICL 0-1, and `MINSTER,T-SUBST` SICL 0-1) have no productivity index in any year.
2. **Years are hard-coded.** Examples: `next_year = 2020` in `3-proj/3-projection-2020.R`, separate scripts for each projection year (`3-projection-2019.R`, `3-projection-2020.R`), and the unadjusted values in `0-ohio-cauv.R` built only for 2017–2019. These should become a single script that takes the year as an input.
3. **OSU budgets can't be parsed automatically.** The row layout of the budget spreadsheets changes every year, so `osu_budgets - R.csv` is maintained by hand. The OSU site also refuses scripted requests.
4. **Cap-rate years are offset.** ODT's tax year does not line up with the year of the source data. For example, the tax-year-2019 rollbacks come from ODT's 2018 values. See the notes at the top of `0-cap-rate.R` and [caprate.md](caprate.md).
5. **The formula has changed in small ways since 2017.** The core cropland formula is unchanged through 2026. Since 2022 the tax additur is no longer rounded to 1.6%. The 2026 sample calculation uses unrounded prices, but the published 2026 values do not. Woodland conversion costs and the treatment of permanent pasture also changed in 2024–2026. See `0-data/odt/odt_values_notes.md`, and check each new explainer.
6. **Nothing checks the results.** Nothing tests whether the pipeline reproduces ODT's published values, although ODT's actual figures for 2009–2026 are already in the repository.
7. **Large outputs are committed.** The repository is about 230 MB, mostly generated `.csv`/`.rds` files, Excel files, PDFs and rendered HTML. Every rerun adds to the history.
8. **The 2022 Census of Agriculture added new breakdowns.** Owned and rented acres now come with an all-farm total and a female-principal-producer breakdown. `0-ohio-nass.R` keeps the part-owner series used in earlier years. Other Census items may need the same kind of filter.
9. **The R code mixes old and new styles** (`%>%`/`spread`/`gather`/`mutate_at` alongside the native pipe `|>`). Expect deprecation warnings.

## Status (December 2026)

| Input | Latest year in the repository |
|---|---|
| NASS yields and prices | State yields 2026; annual prices and county yields 2025 (2026 county figures come out in February) |
| ODT soil values (`0-data/soils/cauv_soils.*`) | Tax year 2026 |
| ODT explainer PDFs (`0-data/odt/explainers/`) | Tax year 2026 |
| ODT official figures (`odt_values_used.csv`) | Tax year 2026 |
| Capitalization rate (`capitalization_rate.csv`) | ODT columns: tax year 2026 (mills: 2025). ERS/Fed columns: 2021 |
| OSU budgets | 2021 |
| Projections | 2020–2022 (made May 2020) |

The latest published tax year is 2026, so the next projections cover 2027–2029.

## Plan for bringing it up to date

1. **Environment.** Install the missing packages (done, December 2026). Pin versions with `{renv}`.
2. **Data sources.** ODT links fixed, the 2024–2026 soil values and explainers downloaded, and NASS data refreshed through 2026 (done).
3. **ODT official figures.** Extract tax years 2021–2026 from the explainer PDFs into `odt_values_used.csv` and `capitalization_rate.csv` (done).
4. **Validation.** Add a check that the pipeline reproduces ODT's published values for past years. This is the most valuable test the repository can have.
5. **Year as an input.** Replace the year-specific projection scripts with one script that takes the target year. Consider `{targets}` in place of `automated.R`, so only the stages whose inputs changed get rerun.
6. **OSU budgets.** Add 2022–2026 to `osu_budgets - R.csv`, following `0-data/osu_budget/README.md`.
7. **Projections.** Build the 2027–2029 projections and update the README, the site and the figures.

Work on new data happens on the `data-update-2026` branch.

## Conventions

- Run every script from the repository root.
- Raw downloads go in `*/raw/`. Data that can't be downloaded lives in `*/offline/`.
- Each script writes both `.csv` (readable, easy to diff) and `.rds` (keeps R types) for each output.
- Code sections use RStudio `# ---- name ----` headers.
