# Running the Code

The whole calculation, from raw data to projected values, runs with one command. Open `CAUV.Rproj` in RStudio (or set R's working directory to the repository root) and run:

``` r
source("automated.R")   # or, from a terminal: Rscript automated.R
```

The first run takes a few minutes. Later runs are usually much faster, because only the steps affected by a change are redone.

## What `{targets}` does here

The repository uses the [`{targets}`](https://docs.ropensci.org/targets/) package to run its scripts in the right order. You don't need to know `{targets}` to use the repository: the numbered scripts are ordinary R scripts, and each one can still be opened and run on its own from the repository root.

What `{targets}` adds is bookkeeping. [`_targets.R`](_targets.R) lists every script, the files it reads and the files it writes. Each piece of that list is called a *target*. After a run, `{targets}` remembers the state of every file. On the next run it compares them and reruns a script only if the script itself or one of the files it reads has changed. Everything downstream of that script reruns too, but only if the script's output actually changed. For example:

- Editing `0-data/odt/odt_values_by_hand.csv` rereads ODT's explainers. If that changes a value in `odt_values_used.csv`, it also reruns the tidy step, the organic-soil step, the validation and every calculation downstream of them, up to the projections.
- Editing `2-calc/2-calc-prices.R` reruns the price projections and then the soil projections, and nothing else.
- If nothing changed, nothing runs.

The pipeline also re-renders the website pages for each component (`nonland.md`, `prices.md`, `rotation.md`, `yields.md` and `caprate.md`) when their numbers change. To change the text of a page, edit its `.qmd` file, not the `.md`. The formula history page works the same way, from [`formula-history.qmd`](formula-history.qmd). This step needs [Quarto](https://quarto.org), which comes with RStudio, and is skipped if Quarto isn't found. The projections in the [README](README.md) and the [notes on them](projection-notes.md) are filled in the same way, by [`3-proj/3-readme.R`](3-proj/3-readme.R).

## Automatic updates

Once a week, a job on GitHub downloads new data and reruns the pipeline. If any numbers change, it opens a pull request that shows the projections before and after, and nothing changes until somebody reviews and merges it. A few files have to be added by hand, because ODT and OSU change their names every year. When one of those comes out, the job opens an issue to say so. The job is defined in [`.github/workflows/update-data.yml`](.github/workflows/update-data.yml).

## Everyday commands

Run these in R from the repository root.

| To... | Run |
|---|---|
| Run everything that is out of date | `targets::tar_make()` (this is all `automated.R` does) |
| See what would rerun, without running it | `targets::tar_outdated()` |
| Draw the pipeline as a graph | `targets::tar_visnetwork()` (needs the `visNetwork` package) |
| Rerun one step and whatever it depends on | `targets::tar_make(calc_nonland)` |
| Force a step to rerun even though nothing changed | `targets::tar_invalidate(calc_nonland)`, then `targets::tar_make()` |
| Start over and rerun everything | `targets::tar_destroy()`, then `targets::tar_make()` |

Step names such as `calc_nonland`, `validation` or `projection` are listed in `_targets.R`, or with `targets::tar_manifest()$name`.

## When something fails

Each script runs in a separate R session, and its printed output goes to a log file in `_targets/user/logs/`, named after the script (for example `2-calc-nonland.log`). When a script fails, `tar_make()` stops and shows the last lines of that log. Fix the problem and run `tar_make()` again: the steps that already finished are not repeated.

Two steps are checks rather than calculations. `validation` (`tests/validate-odt.R`) stops the pipeline if the formula, given ODT's own inputs, reproduces fewer than 99% of ODT's published cropland values in any year since 2010. `validation_woodland` does the same for woodland values. If either one fails, something in the formula or its inputs has changed and should be looked at before trusting the projections.

## Downloading new data

By default the pipeline uses the data already saved in the repository and does not go online. To refresh the data from NASS, ODT, ERS, FHFA (home prices) and USDA's price forecasts as well, run `Rscript automated.R --download` (or, in R, `Sys.setenv(CAUV_DOWNLOAD = "true")` and then `targets::tar_make()`). The NASS download needs an API key (below) and takes 5–10 minutes.

Some inputs are updated by hand, such as the list of OSU budget files and ODT's capitalization rate details. [`AGENTS.md`](AGENTS.md) lists them, along with known issues.

Package versions are pinned in [`renv.lock`](renv.lock); `renv::restore()` installs them. The [usdarnass package](https://github.com/rdinter/usdarnass), which downloads USDA-NASS data, can also be installed with:

``` r
devtools::install_github("rdinter/usdarnass")
```

It needs a free [NASS Quick Stats API key](https://quickstats.nass.usda.gov/api), stored in `~/.Renviron` as `NASS_KEY='your-key'`.

## How we know the formula is right

Applied to ODT's own inputs, the formula code here reproduces ODT's published cropland value exactly for every soil checked in every tax year from 2010 to 2026 ([tests/validate-odt.R](tests/validate-odt.R)). ODT doesn't publish which soils it treats as organic, so that list (128 soils) is [inferred from the same published values](3-proj/3-organic.R), and for those soils the match is partly built in.
