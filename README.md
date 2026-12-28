# CAUV

The purpose of this repository is to have open source documentation of the calculation for Ohio's Current Agricultural Use Value (CAUV) Program. Secondarily, this repository produces projections for future CAUV values for soil types in Ohio.

The calculations and projections for each soil type in Ohio are based on the [2017 formulation](https://ofbf.org/2017/08/24/cauv-reform-passed/) which substantially changed the methodology for CAUV values from previous years. The Ohio Department of Taxation (ODT) provides an [overview of the calculation for CAUV values](https://tax.ohio.gov/government/real-state/cauv) which are used within this repository. Applied to ODT's own inputs, the formula code here reproduces ODT's published cropland value exactly for every soil checked in every tax year from 2010 to 2026 ([tests/validate-odt.R](tests/validate-odt.R)). ODT doesn't publish which soils it treats as organic, so that list (128 soils) is [inferred from the same published values](3-proj/3-organic.R), and for those soils the match is partly built in.

<!-- projections: start -->

## Current projections: tax years 2027 to 2029

Based on data through tax year 2026. Simple average of cropland values across Ohio's soil types (not weighted by acres), in dollars per acre:

| Tax year | Expected | 50% range | 95% range |
|---------:|---------:|----------:|----------:|
| 2026 (published) | \$1,354 | | |
| 2027 | \$1,183 | \$1,170 to \$1,325 | \$1,146 to \$1,521 |
| 2028 | \$973 | \$907 to \$1,267 | \$718 to \$1,710 |
| 2029 | \$691 | \$575 to \$1,119 | \$404 to \$1,878 |

The value has even odds of landing in the 50% range. The 95% range also covers big swings in prices and costs.

These averages include soils at the minimum value of \$350 an acre: 30% of soil types in 2026, and in the expected scenario 33% in 2027, 39% in 2028, 55% in 2029. The more soils reach the minimum, the less the average says about the better soils.

The capitalization rate goes from 8.6% in 2026 to 9.1% in 2029 in the expected scenario. [How we project](projections) explains the method and the ranges.

- Projections for each soil: [3-proj/future/projections_2027-2029.csv](3-proj/future/projections_2027-2029.csv)
- Averages by soil productivity index, published and projected: [3-proj/future/projections_summary.csv](3-proj/future/projections_summary.csv)
- Inputs, with the ranges of each: [3-proj/future/projections_inputs_2027-2029.csv](3-proj/future/projections_inputs_2027-2029.csv)

<!-- projections: end -->

Notes on the 2027–2029 projections, made in December 2026:

- **Expected scenario:** values keep falling from their 2024 peak. Non-land costs rise as the high-cost 2022-2026 OSU budgets replace earlier years in the seven-year averages, prices fall as strong years such as 2022 drop out, and the capitalization rate rises.
- **Two ranges:** the 50% range holds the middle half of 2,000 simulations in which the inputs nobody knows yet change the way they did in past years. That covers prices, costs, yields, rotation and the capitalization rate. The 95% range holds nearly all of them. In a test on tax years 2020 to 2026, 10 of 21 projected averages landed inside the 50% range and all 21 inside the 95% range. Both leave out changes to the formula. [How we project](projections) has the details.
- **2027 has limits:** the 2026 price is the only one of the seven missing, and the formula drops the highest and lowest. Whatever that price turns out to be, it can only put the average 2027 value between \$1,140 and \$1,542, with everything else as expected. USDA's 2026 prices come out in February 2027, and ODT holds its hearing on the 2027 values in June. [How we project](projections) lists when each input is settled.
- **Why the expected value sits low in the ranges:** the formula drops the highest and lowest of seven years of prices. The expected case repeats 2025 prices for 2026, and those are already near the bottom of the seven years. A lower 2026 price would barely change the average, while a high one would raise it. The \$350 minimum also stops values from falling further.
- **Further ahead is much less certain:** prices matter most, and by 2029 three of the seven prices in the average are guesses.
- **OSU budgets:** budget year 2027 uses OSU's first estimate of its 2027 budgets (December 10, 2026), which raises fuel, repair and phosphorus costs; ODT will use OSU's final 2027 budget, usually posted in May. Using the estimate rather than repeating the 2026 budget lowers the expected values by \$9, \$41 and \$51 for 2027–2029.
- **Other inputs:** the expected scenario holds crop prices at their 2025 level, the latest full year. Later budgets, interest rates and equity returns also stay at their latest values. The tax additur has [its own projection](caprate#projecting-the-tax-additur), which falls from 0.0138 now to 0.0132 for 2029. Yields and harvested acres for years with no data yet follow their 30-year trends. The projections will move as new data come out, and prices matter most.
- **How far to trust them:** our projections from 2018 to 2020 were spot on for the next table ODT published (within 1% by the spring before, though up to 11% off in the fall and winter), but we missed two of the three times we looked further ahead, by 12% each time. So trust 2027 the most, and 2028 and 2029 much less. See [how accurate past projections were](projection-accuracy).

[![](3-proj/figures/cauv_expected_projections_currently.png)](3-proj/figures/cauv_expected_projections_currently.png)

Earlier projections: [Ohio CAUV Value projections for 2020, 2021, and 2022](4-presentations/4-projection-may-2020) ([PDF](4-presentations/4-projection-may-2020.pdf), [slides](4-presentations/4-projection-may-2020-presentation)) and [Ohio CAUV Value Projections for 2019 and 2020](4-presentations/4-projections-2019-2020) ([PDF](4-presentations/4-projections-2019-2020.pdf)).

Recommendations for altering the calculation procedure for CAUV calculations presented on 2020-01-08:

- [Presentation](4-presentations/4-recommendations) (and in [PDF format](4-presentations/4-recommendations.pdf))
- [Write-up](4-presentations/4-recommendations-writeup) (and in [PDF format](4-presentations/4-recommendations-writeup.pdf))


# Components:

An oversimplified description of how to calculate the CAUV value for a particular soil type is that it is the expected net returns from farming corn, soybeans, and wheat on an acre of land divided by capitalization rate to give a present value for owning a piece of land for commercial agricultural production. Please read the [CAUV formula description](formula) for a more in-depth understanding of the program. The following pages provide description of the data involved with each component:

1. [Rotation](rotation)
2. [Yields](yields)
3. [Prices](prices)
4. [Non-Land Costs](nonland)
5. [Capitalization Rate](caprate)

**[How we project](projections)** explains where the projected values come from, how sure we are of them, and how the method did on past years.

**[Look up a soil](soil-lookup)** to see the CAUV your county uses, when it changes next, and the projected value.

The [soil map page](soil-map) matches ODT's values to the soils on NRCS's maps, and shows CAUV across the state.

ODT's yearly explainers contain a number of typos, miscalculations and unannounced changes. They are documented on the [errata page](errata). Errors in ODT's county property tax tables have [their own page](errata-tax-data).

The [formula history](formula-history) lists how ODT's method has changed since 2006, with the source of each change.

# Running the pipeline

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

The pipeline also re-renders the website pages for each component (`nonland.md`, `prices.md`, `rotation.md`, `yields.md` and `caprate.md`) when their numbers change. To change the text of a page, edit its `.qmd` file, not the `.md`. The formula history page works the same way, from [`formula-history.qmd`](formula-history.qmd). This step needs [Quarto](https://quarto.org), which comes with RStudio, and is skipped if Quarto isn't found. The projections section at the top of this README (heading, table and file links) is filled in the same way, by [`3-proj/3-readme.R`](3-proj/3-readme.R).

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

By default the pipeline uses the data already saved in the repository and does not go online. To refresh the data from NASS, ODT and ERS as well, run `Rscript automated.R --download` (or, in R, `Sys.setenv(CAUV_DOWNLOAD = "true")` and then `targets::tar_make()`). The NASS download needs an API key (below) and takes 5–10 minutes.

Some inputs are updated by hand, such as the list of OSU budget files and ODT's capitalization rate details. [`AGENTS.md`](AGENTS.md) lists them, along with known issues.

Package versions are pinned in [`renv.lock`](renv.lock); `renv::restore()` installs them. The [usdarnass package](https://github.com/rdinter/usdarnass), which downloads USDA-NASS data, can also be installed with:

``` r
devtools::install_github("rdinter/usdarnass")
```

It needs a free [NASS Quick Stats API key](https://quickstats.nass.usda.gov/api), stored in `~/.Renviron` as `NASS_KEY='your-key'`.

# Organization:

- [0-data/](0-data/) - one script per source (`0-ohio-cauv.R` for ODT's soil tables, `0-odt-explanations.R` for ODT's explainer PDFs, `0-odt-values.R` to read the figures in them, `0-ohio-nass.R` for USDA-NASS, `0-cap-rate.R` for ERS and Federal Reserve rates) and their outputs. Raw downloads go in `raw/` folders; data that cannot be downloaded lives in `offline/` folders. ODT's official formula inputs are in `odt/odt_values_used.csv`, and every page they are printed on is in `odt/odt_values_readings.csv`; OSU Extension budgets are in `osu_budget/`.
- [1-tidy/](1-tidy/) - `1-tidy-cauv.R` joins ODT's official values with the raw data for each component (prices, yields, rotation, non-land costs, capitalization rate).
- [2-calc/](2-calc/) - one script per component that reproduces ODT's calculation and projects it forward. Its low and high cases show how far one unknown year can move an average.
- [3-proj/](3-proj/) - `3-projection.R` projects each soil's value from the component projections, and simulates the range around it; `3-organic.R` infers which soils ODT values as organic. Outputs are in `future/` and `figures/`. The older `3-projection-2019.R` and `3-projection-2020.R` are kept for reference.
- [R/](R/) - code shared by the scripts: the per-soil formula (`cauv-formula.R`), the simulation behind the range (`cauv-simulate.R`) and the projection years (`cauv-years.R`).
- [tests/](tests/) - `validate-odt.R` checks that the formula, applied to ODT's own inputs, reproduces ODT's published cropland value for each soil (every one matches exactly in every tax year 2010-2026).
- [4-presentations/](4-presentations/)
    - [Recommendations](4-presentations/4-recommendations)
    - [Farm Science Review](4-presentations/4-FSR-2018)
    - [Ohio CAUV Value Projections for 2019 and 2020](4-presentations/4-projections-2019-2020)


## Years Used in CAUV Calculation

Years in this repository's CAUV and property tax data are tax years, the year the property is valued for. Real property taxes for a tax year are paid the following year. The [0-data README](0-data/README.md) explains this for each property tax file.

All categories are Olympic averages with the exception of rotation and yields.

| Tax Year|Capitalization Rate |Yields    |Prices    |Non-Land Costs |Rotation  |
|--------:|:-------------------|:---------|:---------|:--------------|:---------|
|     2005|1999-2005           |1984      |1997-2003 |1998-2004      |ad hoc    |
|     2006|2000-2006           |1995-2004 |1998-2004 |1999-2005      |ad hoc    |
|     2007|2001-2007           |1996-2005 |1999-2005 |2000-2006      |ad hoc    |
|     2008|2002-2008           |1997-2006 |2000-2006 |2001-2007      |ad hoc    |
|     2009|2003-2009           |1998-2007 |2001-2007 |2002-2008      |ad hoc    |
|     2010|2004-2010           |1999-2008 |2002-2008 |2003-2009      |2004-2008 |
|     2011|2005-2011           |2000-2009 |2003-2009 |2004-2010      |2005-2009 |
|     2012|2006-2012           |2001-2010 |2004-2010 |2005-2011      |2006-2010 |
|     2013|2007-2013           |2002-2011 |2005-2011 |2006-2012      |2007-2011 |
|     2014|2008-2014           |2003-2012 |2006-2012 |2007-2013      |2008-2012 |
|     2015|2009-2015           |2005-2014 |2008-2014 |2009-2015      |2010-2014 |
|     2016|2010-2016           |2006-2015 |2009-2015 |2010-2016      |2011-2015 |
|     2017|2011-2017           |2007-2016 |2010-2016 |2011-2017      |2012-2016 |
|     2018|2012-2018           |2008-2017 |2011-2017 |2012-2018      |2013-2017 |
|     2019|2013-2019           |2009-2018 |2012-2018 |2013-2019      |2014-2018 |
|     2020|2014-2020           |2010-2019 |2013-2019 |2014-2020      |2015-2019 |
|     2021|2015-2021           |2011-2020 |2014-2020 |2015-2021      |2016-2020 |
|     2022|2016-2022           |2012-2021 |2015-2021 |2016-2022      |2017-2021 |
|     2023|2017-2023           |2013-2022 |2016-2022 |2017-2023      |2018-2022 |
|     2024|2018-2024           |2014-2023 |2017-2023 |2018-2024      |2019-2023 |
|     2025|2019-2025           |2015-2024 |2018-2024 |2019-2025      |2020-2024 |
|     2026|2020-2026           |2016-2025 |2019-2025 |2020-2026      |2021-2025 |
| Future Years|current to 6 years ago |previous to 11 years ago |previous to 7 years ago |current to 6 years ago |previous to 5 years ago |
| Averaging|7 Olympic |10 Average, lagged |7 Olympic, lagged |7 Olympic |5 Average, lagged |

Sources and timing of release:

1. Capitalization Rate - interest rates come from Ohio Department of Taxation while the equity rate comes from [USDA-ERS](https://www.ers.usda.gov/data-products/farm-income-and-wealth-statistics/) which has updates each year in February (should be considered "official"), August, and November.
    - [USDA data files](https://www.ers.usda.gov/data-products/farm-income-and-wealth-statistics/data-files-us-and-state-level-farm-income-and-wealth-statistics/), should select the Farm Income Statements and then returns to operators
2. [Crop Production Reports](https://usda.mannlib.cornell.edu/MannUsda/viewDocumentInfo.do?documentID=1046) affects yields and rotation. Typically there is an August, September, October, and November forecast. Then [finalized values](https://usda.mannlib.cornell.edu/MannUsda/viewDocumentInfo.do?documentID=1047) occur in January of the following year. The USDA Quick Stats API will incorrectly place the most recent forecast value for the current year in the "YEAR" reference period. This needs to be accounted for.
3. Prices are for the marketing year period which are published by the [USDA-NASS](http://usda.mannlib.cornell.edu/MannUsda/viewDocumentInfo.do?documentID=1002) and have monthly prices. However, the official values come out around March each year.
4. Non-Land Costs maintained at the [Ohio State Extension website](https://farmoffice.osu.edu/farm-management-tools/farm-budgets) and there will usually be an initial estimate for the budgets in October of that year with the final update usually around May.

Typical timeline, using Tax Year 2019 as example:

| Month          | Release | Notes |
|:--------------:|:-------:|:------|
| May 2018       | Crop    | Wheat acres/yield forecast for 2018 value (used in 2019 formula) |
| June 2018      | Crop    | Corn, soybeans, and wheat acreage report plus wheat yield update |
| July 2018      | Crop    | Wheat acres/yield forecast |
| August 2018    | Crop, ERS    | Corn, soybeans, and wheat acres/yield forecast |
| September 2018 | Crop   | Corn, soybeans, and wheat acres/yield forecast |
| October 2018   | Crop, Budgets   | Corn and soybeans acres/yield forecast; Ohio State Extension releases first budget report |
| November 2018  | Crop, ERS   | Corn and soybeans acres/yield forecast |
| December 2018  | Crop   | |
| January 2019   | Crop    | Finalized corn, soybeans, and wheat acres/yield |
| February 2019  | ERS | ERS finalizes the value for return to equity |
| March 2019     | Prices | First published marketing year price data on corn, soybeans, and wheat for 2018 |
| May 2019       | Budgets | unofficial, there is no hard date for this but usually the  |
| June 2019      | ODT Values; FCS Interest Rate for Cap Rate | Public hearing on June 27, 2019. It has been in June every year since 2018 except 2024 (July 12) |
| November 2019  | Prices | Official marketing year price data on corn, soybeans, and wheat for 2018 |
