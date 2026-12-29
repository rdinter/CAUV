# CAUV

The purpose of this repository is to have open source documentation of the calculation for Ohio's Current Agricultural Use Value (CAUV) Program. Secondarily, this repository produces projections for future CAUV values for soil types in Ohio. Likely of most interest is the [soil lookup](soil-lookup.md), which shows the CAUV of any soil in your county and its projected value. Previous versions of the projections are available for [2020, 2021, and 2022](https://www.robertdinterman.com/CAUV/4-presentations/4-projection-may-2020) ([PDF](4-presentations/4-projection-may-2020.pdf), [slideshow](https://www.robertdinterman.com/CAUV/4-presentations/4-projection-may-2020-presentation)) and for [2019 and 2020](https://www.robertdinterman.com/CAUV/4-presentations/4-projections-2019-2020) ([PDF](4-presentations/4-projections-2019-2020.pdf)).

The calculations and projections for each soil type in Ohio are based on the [2017 formulation](https://ofbf.org/2017/08/24/cauv-reform-passed/) which substantially changed the methodology for CAUV values from previous years. The Ohio Department of Taxation (ODT) provides an [overview of the calculation for CAUV values](https://tax.ohio.gov/government/real-state/cauv) which are used within this repository.

<!-- projections: start -->

## Current projections: tax years 2027 to 2029

Average cropland value across Ohio's soil types, in dollars per acre:

| Tax year | Expected | 50% range | 95% range |
|---------:|---------:|----------:|----------:|
| 2026 (published) | \$1,354 | | |
| 2027 | \$1,313 | \$1,295 to \$1,373 | \$1,226 to \$1,459 |
| 2028 | \$1,215 | \$1,121 to \$1,376 | \$945 to \$1,614 |
| 2029 | \$1,000 | \$823 to \$1,273 | \$543 to \$1,777 |

The value has even odds of landing in the 50% range. The 95% range also covers big swings in prices and costs. [How we project](projections.md) explains both, and there are more [notes on these projections](projection-notes.md). Values for every soil are in [3-proj/future/projections_2027-2029.csv](3-proj/future/projections_2027-2029.csv).

<!-- projections: end -->

[How accurate past projections were](projection-accuracy.md) compares the ones we made from 2018 to 2020 with ODT's values.

[![](3-proj/figures/cauv_expected_projections_currently.png)](3-proj/figures/cauv_expected_projections_currently.png)

Recommendations for altering the calculation procedure for CAUV calculations presented on 2020-01-08:

- [Presentation](https://www.robertdinterman.com/CAUV/4-presentations/4-recommendations) (and in [PDF format](4-presentations/4-recommendations.pdf))
- [Write-up](https://www.robertdinterman.com/CAUV/4-presentations/4-recommendations-writeup) (and in [PDF format](4-presentations/4-recommendations-writeup.pdf))


# Components:

An oversimplified description of how to calculate the CAUV value for a particular soil type is that it is the expected net returns from farming corn, soybeans, and wheat on an acre of land divided by capitalization rate to give a present value for owning a piece of land for commercial agricultural production. Please read the [CAUV formula description](formula.md) for a more in-depth understanding of the program. The following pages provide description of the data involved with each component:

1. [Rotation](rotation.md)
2. [Yields](yields.md)
3. [Prices](prices.md)
4. [Non-Land Costs](nonland.md)
5. [Capitalization Rate](caprate.md)

More about CAUV values and where they come from:

- [How we project](projections.md): the method, the ranges, and when each input is settled
- [Notes on the current projections](projection-notes.md)
- [Soil map](soil-map.md): CAUV across the state, and how ODT's soils match the ones on NRCS's maps
- [What's in a county's CAUV total](county-cauv.md): why ODT's county totals are higher than the value of the soils, [how we estimate the soils alone](county-cauv-estimates.md), and [whether counties used ODT's soil values](county-soil-values.md)
- [Formula history](formula-history.md): how ODT's method has changed since 2006
- Errors found in [ODT's yearly explainers](errata.md) and in [its property tax tables](errata-tax-data.md)

The [usdarnass package](https://github.com/rdinter/usdarnass) is used for updating official USDA data and is not on CRAN. To install, a user must run the following command in R:

``` r
devtools::install_github("rdinter/usdarnass")
```

Afterwards, the user must register a [NASS API Key](https://quickstats.nass.usda.gov/api) through USDA and add it to the `~/.Renviron` file on their local machine as `NASS_KEY='YOUR_KEY'`. The key is only needed to download new data. [Running the code](running.md) explains how to run everything, and what to do when something fails.

# Organization:

The structure of the repository is as follows:

- [0-data/](0-data/) - one script per source (`0-ohio-cauv.R` for ODT's soil tables, `0-odt-explanations.R` for ODT's explainer PDFs, `0-odt-values.R` to read the figures in them, `0-ohio-nass.R` for USDA-NASS, `0-cap-rate.R` for ERS and Federal Reserve rates) and their outputs. Raw downloads go in `raw/` folders; data that cannot be downloaded lives in `offline/` folders. ODT's official formula inputs are in `odt/odt_values_used.csv`, and every page they are printed on is in `odt/odt_values_readings.csv`; OSU Extension budgets are in `osu_budget/`.
- [1-tidy/](1-tidy/) - `1-tidy-cauv.R` joins ODT's official values with the raw data for each component (prices, yields, rotation, non-land costs, capitalization rate).
- [2-calc/](2-calc/) - one script per component that reproduces ODT's calculation and projects it forward. Its low and high cases show how far one unknown year can move an average.
- [3-proj/](3-proj/) - `3-projection.R` projects each soil's value from the component projections, and simulates the range around it; `3-organic.R` infers which soils ODT values as organic. Outputs are in `future/` and `figures/`. The scripts behind the 2018–2020 projections are in [archive/](3-proj/archive/), kept for reference.
- [R/](R/) - code shared by the scripts: the per-soil formula (`cauv-formula.R`), the simulation behind the range (`cauv-simulate.R`) and the projection years (`cauv-years.R`).
- [tests/](tests/) - `validate-odt.R` checks that the formula, applied to ODT's own inputs, reproduces ODT's published cropland value for each soil (every one matches exactly in every tax year 2010-2026).
- [4-presentations/](4-presentations/)
    - [Recommendations](https://www.robertdinterman.com/CAUV/4-presentations/4-recommendations)
    - [Farm Science Review](https://www.robertdinterman.com/CAUV/4-presentations/4-FSR-2018)
    - [Ohio CAUV Value Projections for 2019 and 2020](https://www.robertdinterman.com/CAUV/4-presentations/4-projections-2019-2020)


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
