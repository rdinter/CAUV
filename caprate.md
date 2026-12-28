# Capitalization Rate


<!-- caprate.md is generated from caprate.qmd. Please edit caprate.qmd for corrections -->

The capitalization rate for CAUV values uses a combination of interest rates and equity rates along with a specified term of years for the lean and split between equity appreciation and interest costs.

## Update Dates

Data source for the interest is from Farm Credit Services for a 25-year term on a loan \$75,000 and over while the equity rate comes from [USDA-ERS](https://www.ers.usda.gov/data-products/farm-income-and-wealth-statistics/) which has updates each year in February (should be considered “official”), August, and November. It is not clear if the Farm Credit Services produces their historical values of interest rates on a 25-year term loan or when this value is selected by the ODT.

## Calculations

The calculation procedure of the capitalization rate has had a few changes since 2005, which can be summarized for each year as follows:

| Tax Year | Interest Rate       | Equity Rate       | Loan Pct. | Term    | Sinking |
|---------:|:--------------------|:------------------|:----------|:--------|:--------|
|     2005 | 1999-2005           | 1999-2005         | 60%       | 15 year | 5 year  |
|     2006 | 2000-2006           | 2000-2006         | 60%       | 15 year | 5 year  |
|     2007 | 2001-2007           | 2001-2007         | 60%       | 15 year | 5 year  |
|     2008 | 2002-2008           | 2002-2008         | 60%       | 15 year | 5 year  |
|     2009 | 2003-2009           | 2003-2009         | 60%       | 15 year | 5 year  |
|     2010 | 2004-2010           | 2004-2010         | 60%       | 15 year | 5 year  |
|     2011 | 2005-2011           | 2005-2011         | 60%       | 15 year | 5 year  |
|     2012 | 2006-2012           | 2006-2012         | 60%       | 15 year | 5 year  |
|     2013 | 2007-2013           | 2007-2013         | 60%       | 15 year | 5 year  |
|     2014 | 2008-2014           | 2008-2014         | 60%       | 15 year | 5 year  |
|     2015 | 2009-2015           | 2009-2015         | 80%       | 25 year | 5 year  |
|     2016 | 2010-2016           | 2010-2016         | 80%       | 25 year | 5 year  |
|     2017 | 2011-2017           | 1991-2015         | 80%       | 25 year | 25 year |
|     2018 | 2012-2018           | 1992-2016         | 80%       | 25 year | 25 year |
|     2019 | 2013-2019           | 1993-2017         | 80%       | 25 year | 25 year |
|     2020 | 2014-2020           | 1994-2018         | 80%       | 25 year | 25 year |
|   Future | current-6 years ago | 2lag-26 years ago | 80%       | 25 year | 25 year |
|    Years | 7 Olympic           | 25 Average        |           |         |         |

The capitalization rate requires the knowledge of an interest rate on a loan and an equity rate as well as the term and debt percentage for determining from the [Mortgage-Equity Method](http://www.commercialappraisalsoftware.dcfsoftware.com/mtgequity.htm). But it can be defined as:

$$\begin{aligned}
{CAP_t} &= {Loan \%}_t \times {Annual Debt Service}_t + \\
& {Equity \%}_t \times {Equity Yield}_t - \nonumber \\
& {Buildup}_t + \nonumber \\
& {Tax Additur Adjustment}_t \nonumber
\end{aligned}$$

The $${Loan \%}_t$$ plus $${Equity \%}_t$$ must equal one and is currently an 80% to 20% ratio respectively. Prior to 2015, the values were based on 60% loan and 40% equity appreciation.

$${Annual Debt Service}_t$$ is a debt servicing factor based on a 25-year term mortgage with an associated interest rate. The interest rate used for a particular year is based on a 7-year Olympic average where the value for the loan interest rate came from a 25-year mortgage from Farm Credit Services (FCS). Prior to 2015, a 15-year term was used instead of 25 and there were no lags in this formula. For example, the 2017 interest rate used comes from FCS values between 2011 and 2017. The formula for calculating the debt servicing factor with $$r$$ as the interest rate (from FCS) and $$n$$ the term length (currently 25) is:

$$ {Annual Debt Service} = \frac{r \times (1 + r)^n}{(1 + r)^n - 1} $$

Next, the $${Equity Yield}_t$$ needs to be calculated – which is simply the interest rate associated with equity that a farmer may hold. Prior to 2017, the equity yield was a 7-year Olympic average of the prime rate plus 2% from the Wall Street Journal’s bank survey – with no lag for the values. In 2017, the ODT switched the equity yield to be a two year lagged 25-year average of the “Total rate of return on farm equity” from the [Economic Research Services](https://data.ers.usda.gov/reports.aspx?ID=17838) of the USDA. For example, the 2017 value used the ERS’s values from 1991 to 2015. By law ([R.C. 5715.01](https://codes.ohio.gov/ohio-revised-code/section-5715.01)), the equity yield also can’t be lower than the loan interest rate used that year: if the 25-year average is lower, the loan rate is used instead. That has not happened through 2026.

Then, the equity buildup associated with a set time frame needs to be calculated. The equity buildup formula involves an associated interest rate (the $${Equity Yield}_t$$ is used here as $$r$$) and a time-frame $$n$$, which is set at 25 years currently (prior to 2017, this was set at 5 years of equity buildup):

$$ {Buildup}_t = {Equity \%}_t \times {Mortgage Paid \%}_t \times \frac{r}{(1 + r)^n - 1} $$

For 2017 and beyond, the $${Mortgage Paid \%}_t$$ is assumed to be 100%. However, prior to 2017 this value needed to be calculated as the percentage of mortgage paid after 5 years. The mortgage term was needed to determine what the mortgage paid after 5 years would be. For 2015 and beyond the mortgage terms have been for 25 years while prior to 2015 the mortgage term was for 15 years. The formula for calculating the percentage of the mortgage paid off after 5 years is:

$$ {Mortgage Paid \%}_t = \frac{ \frac{1}{ (1 + r)^{n-5} } - \frac{1}{ (1 + r)^n} }{ 1 - \frac{1}{(1 + r)^n} } $$

Where $$r$$ is the interest rate and $$n$$ is the term of the loan.

<!--- in addition, --->

And finally, the $${Tax Additur Adjustment}_t$$ needs to be calculated. The tax additur is added onto the capitalization rate as a way to proxy for property taxes as a ratio to market value. The statewide average effective tax rate on agricultural land, as determined through table [DTE27](https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/tax_analysis/tax_data_series/abstracts/tdrates25.xlsx), from the previous tax year is used in calculation for the tax additur in question. The statewide average effective tax rate is expressed in terms of mills and the tax additur is then expressed as:

$$ {Tax Additur Adjustment}_t = \frac{0.35 \times {Statewide Millage}_{t-1} }{1000} $$

<!--- The ODT does not release table DTE27 until around the same time that --->

The statewide millage is after the non-business credit rollback, which was 8.5% for tax year 2025. Prior to 2015, the millage came from two tax years before instead of one.

### Statewide Millage

The ODT prints the statewide millage in its yearly explanation of the calculations but does not say how the districts in DTE27 are averaged. The calculation that gives the ODT’s values is a simple average over the $$N$$ taxing districts with any agricultural property, about 3,790 of them:

$$ {Statewide Millage}_t = \left( \frac{1}{N} \sum_{i=1}^{N} {Effective Rate}_{i,t} \right) \times (1 - {Rollback}_t) $$

The effective rate is DTE27’s rate for residential and agricultural property (Class I), after the reductions required by [R.C. 319.301](https://codes.ohio.gov/ohio-revised-code/section-319.301). Every district counts the same, no matter how much farmland it has. The rollback is averaged over districts in the same way. DTE27 does not show which districts have agricultural property or their rollback, so those come from the [abstract of the tax duplicate](https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/tax_analysis/tax_data_series/abstracts/rpuabs25.xlsx).

| Tax Year | ODT Millage | Calculated Millage | ODT Tax Additur | Calculated Tax Additur |
|---:|---:|---:|---:|---:|
| 2019 | 49.94 | 49.94 | 0.0160 | 0.0159 |
| 2020 | 49.97 | 49.97 | 0.0160 | 0.0159 |
| 2021 | 49.11 | 49.11 | 0.0160 | 0.0157 |
| 2022 | 48.54 | 48.55 | 0.0155 | 0.0155 |
| 2023 | 47.90 | 47.90 | 0.0153 | 0.0153 |
| 2024 | 44.58 | 44.58 | 0.0143 | 0.0143 |
| 2025 | 43.55 | 43.54 | 0.0139 | 0.0139 |
| 2026 | 43.07 | 43.07 | 0.0140 | 0.0138 |

The millage is before the rollback, for the tax year before. Through 2021 the ODT rounded the tax additur to 1.6%, and in 2026 to 1.4%.

This calculation comes from matching the ODT’s values, not from anything the ODT has published. It matches the statewide millage for tax years 2014 to 2025 to within 0.04 mills, but it does not match the years before. The [administrative rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-33) for CAUV calls for a five year average of the state tax rate, while the ODT’s explanations use a single year.

The ODT releases these tables between March and May, so the tax additur can be calculated before the June hearing.

### Projecting the Tax Additur

Beyond the next hearing, the tax additur depends on property values. When a county goes through a reappraisal or update and values rise, R.C. 319.301 reduces the voted levies so that they collect about the same amount. Effective rates fall in those counties and change little in the others. The [schedule](0-data/odt/tax_reappraisals.csv) of which counties are next is known in advance, and the new values follow what home prices and CAUV values did since the last reappraisal or update. This can be projected in two steps, both fitted to every county’s reappraisals and updates since 2012:

$$ {Value Growth}_c = 0.02 + 0.89 \times {Residential Share}_c \times {Home Price Growth}_c + 0.38 \times {Agricultural Share}_c \times {CAUV Growth} $$

$$ {Rate Change}_c = 0.01 - 0.47 \times \frac{ {Value Growth}_c }{1 + {Value Growth}_c} $$

The first explains 82% of the differences in value growth among counties, and the second 77% of the differences in rate changes. Home prices are the [Federal Housing Finance Agency’s indexes](https://www.fhfa.gov/data/hpi/datasets), and most of the home price growth behind the next two years of reappraisals has already happened. The changed rates are then averaged as above.

| Tax Year | Projected Tax Additur | Repeating the Latest |
|---------:|----------------------:|---------------------:|
|     2027 |                0.0134 |               0.0138 |
|     2028 |                0.0133 |               0.0138 |
|     2029 |                0.0132 |               0.0138 |

As a test, the same steps were run from the end of each year since 2015 with only the years of data available then, though the home prices include later revisions. This is the average miss in the tax additur, compared with repeating the latest value:

| Projected From | Years Ahead | Tests | Projected | Repeating the Latest |
|:---------------|------------:|------:|----------:|---------------------:|
| 2015 to 2020   |           1 |     6 |    0.0001 |               0.0001 |
| 2015 to 2020   |           2 |     6 |    0.0001 |               0.0002 |
| 2015 to 2020   |           3 |     6 |    0.0002 |               0.0003 |
| 2021 on        |           1 |     5 |    0.0001 |               0.0004 |
| 2021 on        |           2 |     4 |    0.0003 |               0.0009 |
| 2021 on        |           3 |     3 |    0.0005 |               0.0015 |

There are few tests and they overlap. The projection does not account for the property tax laws passed in 2025, which should lower effective rates further by [counting more school levies toward the 20 mill floor](https://codes.ohio.gov/ohio-revised-code/section-319.301) and [limiting unvoted levies to inflation](https://codes.ohio.gov/ohio-revised-code/section-5705.316). The rollback is held at its latest value because [farm property keeps it](https://codes.ohio.gov/ohio-revised-code/section-319.302) while it is phased out for homes.

The projections were too high more often than too low, by 0.0003 on average three years ahead. The capitalization rates projected below use these values.

## Current Projections

| Year | ODT Value | Expected | Low  | High |
|-----:|:----------|:---------|:-----|:-----|
| 2010 | 7.8%      | 7.9%     | 7.9% | 7.9% |
| 2011 | 7.6%      | 7.7%     | 7.7% | 7.7% |
| 2012 | 7.5%      | 7.7%     | 7.7% | 7.7% |
| 2013 | 6.7%      | 7.0%     | 7.0% | 7.0% |
| 2014 | 6.2%      | 6.5%     | 6.5% | 6.5% |
| 2015 | 6.6%      | 6.6%     | 6.6% | 6.6% |
| 2016 | 6.3%      | 6.3%     | 6.3% | 6.3% |
| 2017 | 8.0%      | 8.0%     | 8.0% | 8.0% |
| 2018 | 8.0%      | 8.0%     | 8.0% | 8.0% |
| 2019 | 8.0%      | 8.0%     | 8.0% | 8.0% |
| 2020 | 7.9%      | 7.9%     | 7.9% | 7.9% |
| 2021 | 7.8%      | 7.7%     | 7.7% | 7.7% |
| 2022 | 7.8%      | 7.7%     | 7.7% | 7.7% |
| 2023 | 8.0%      | 7.9%     | 7.9% | 7.9% |
| 2024 | 8.2%      | 8.2%     | 8.2% | 8.2% |
| 2025 | 8.4%      | 8.4%     | 8.4% | 8.4% |
| 2026 | 8.6%      | 8.6%     | 8.6% | 8.6% |
| 2027 | \-        | 8.8%     | 9.0% | 8.6% |
| 2028 | \-        | 9.0%     | 9.5% | 8.6% |
| 2029 | \-        | 9.1%     | 9.7% | 8.6% |
