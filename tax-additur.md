# The Tax Additur

The tax additur is the property tax part of the CAUV [capitalization rate](caprate). For tax year 2026 it was 1.4 of the 8.6 percentage points. A higher additur means a lower CAUV.

The Ohio Department of Taxation (ODT) works it out from the "statewide average effective tax rate" on agricultural property. Its yearly explainer prints that rate, but doesn't say which table it comes from or how the average is taken. This page shows how to get the same number from tables ODT publishes, usually before it sets the year's CAUV.

## How ODT gets it

1. Take every taxing district in Ohio that has some agricultural property. There are about 3,750.
2. Take each district's effective tax rate for Class I property (residential and agricultural), in mills. A mill is \$1 of tax per \$1,000 of taxable value. "Effective" means after the reduction factors that lower voted levies when property values rise ([R.C. 319.301](https://codes.ohio.gov/ohio-revised-code/section-319.301)).
3. Take the **plain average** of those rates. Every district counts the same, whether it has ten acres of farmland or ten thousand.
4. Average the districts' rollback (the "non-business credit", at most 10%) the same way, and take it off.
5. Multiply by 0.35, because property is taxed on 35% of its value, and divide by 1,000.

$$ {Tax Additur}_t = \frac{0.35 \times {Mills}_{t-1} \times (1 - {Rollback}_{t-1})}{1000} $$

The rate is from the tax year before. For tax year 2026, ODT used the rates of tax year 2025.

The plain average is why this number was hard to find. The obvious calculation, all the tax on farmland divided by all its taxable value, gives 41.3 mills for tax year 2025. ODT printed 43.07.

## How well it matches

| Tax year of the rates | Calculated mills | ODT's mills | Calculated, after rollback | ODT's, after rollback | Used in tax year |
|---:|---:|---:|---:|---:|---:|
| 2014 | 49.59 | 49.58 | | 44.77 | 2015 |
| 2015 | 49.58 | 49.56 | | 44.86 | 2016 |
| 2016 | 49.81 | 49.77 | | 45.11 | 2017 |
| 2017 | 49.92 | 49.89 | | 45.31 | 2018 |
| 2018 | 49.93 | 49.94 | 45.43 | 45.44 | 2019 |
| 2019 | 49.98 | 49.97 | 45.54 | 45.44 or 45.54 | 2020 |
| 2020 | 49.11 | 49.11 | 44.80 | 44.80 | 2021 |
| 2021 | 48.55 | 48.54 | 44.34 | 44.33 | 2022 |
| 2022 | 47.88 | 47.90 | 43.76 | 43.78 | 2023 |
| 2023 | 44.63 | 44.58 | 40.78 | 40.75 | 2024 |
| 2024 | 43.55 | 43.55 | 39.84 | 39.83 or 39.84 | 2025 |
| 2025 | 43.09 | 43.07 | 39.44 | 39.42 | 2026 |

- All 12 years are within 0.05 mill, which is a difference of less than 0.00002 in the additur. The small gaps are probably corrections ODT made to its tables after it used them.
- We found the rule using 2018 to 2025. The four earlier years were a separate check.
- ODT hasn't confirmed this. It is the calculation that matches.
- ODT's TY2020 explainer prints two figures for tax year 2019 after the rollback. The calculation supports 45.54, the one in its formula ([errata](errata)).
- **It doesn't work for the years before 2014.** Through tax year 2014, ODT used rates from two years earlier, and averaged them some other way. The plain average is 2 to 5 mills higher than what ODT printed. We tried weighting by value, by county and using the median, and none matches.

## When it can be known

ODT sets CAUV in June. The rates are out by then:

| ODT table | What it gives | When |
|---|---|---|
| District tax rates ([DTE-27](https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/tax_analysis/tax_data_series/abstracts/tdrates25.xlsx)) | The average within 0.03 mill, using the year before's list of farm districts. No rollback. | On ODT's server by March 25 in 2026. We don't know about earlier years. |
| Abstract of the tax duplicate ([rpuabs](https://dam.assets.ohio.gov/raw/upload/tax.ohio.gov/tax_analysis/tax_data_series/abstracts/rpuabs25.xlsx)) | Everything above | April 28 in 2026, May 13 in 2025, May 14 in 2024. In 2023 the file was last saved on June 27, after the hearing. |

So the additur for tax year 2027 should be known by about May 2027.

## Why it has been falling

The rate fell from 49.98 mills in tax year 2019 to 43.09 in 2025. Almost all of that happened in counties that had a reappraisal or update that year. When property values rise, the reduction factors lower the rate of most voted levies, so that they raise about the same amount of money. In other years the rates barely move.

Average change in districts with agricultural property:

| Tax year | Reappraised | Updated | Neither |
|---:|---:|---:|---:|
| 2019 | −1.3% | −1.6% | 0.5% |
| 2020 | −4.2% | −2.9% | 0.2% |
| 2021 | −1.9% | −5.8% | 0.3% |
| 2022 | −5.4% | −7.4% | 0.1% |
| 2023 | −12.2% | −12.6% | −0.5% |
| 2024 | −9.8% | −6.5% | 0.1% |
| 2025 | −7.9% | −5.6% | 0.7% |

2023 fell the most because about half of the districts were reappraised or updated that year. **2026 is another year like that.**

## Projection

The [projections](.) hold the rate at its latest level, 39.42 mills after the rollback. A better guess uses [each county's schedule](0-data/odt/tax_reappraisals.csv): move every district forward by the average change of the last three years for districts in the same position.

| Tax year | Rate, before rollback | Additur now in the projections | Additur from the schedule |
|---:|---:|---:|---:|
| 2027 | 40.9 | 0.0138 | 0.0131 |
| 2028 | 39.9 | 0.0138 | 0.0128 |
| 2029 | 38.9 | 0.0138 | 0.0125 |

This would lower the capitalization rate by 0.07 points in 2027 and 0.13 points in 2029, and raise the CAUV of soils above the minimum by about 1% to 1.5%. ODT rounds the capitalization rate to a tenth of a point, so the actual step would be 1% or 2%. The projections don't use this yet.

**How it did on past years.** Projecting from each past year, the average miss in mills was:

| Projected from | Years ahead | Tests | Rate held flat | From the schedule |
|---|---:|---:|---:|---:|
| 2014 to 2019 | 1 | 6 | 0.2 | 0.3 |
| | 2 | 6 | 0.5 | 0.6 |
| | 3 | 6 | 0.9 | 1.0 |
| 2020 on | 1 | 5 | 1.2 | 0.7 |
| | 2 | 4 | 2.8 | 1.8 |
| | 3 | 3 | 4.8 | 3.5 |

It is better when property values are rising quickly, and slightly worse when they aren't. There are few tests, and they overlap. If reappraisals bring smaller increases than in 2023 to 2025, the rate will fall less than this.

## New tax laws

Ohio changed its property tax laws in 2025 and 2026. We haven't tried to put a number on these:

- **The rollback stays for farms.** House Bill 186 phases out the 10% credit for homes, but keeps it for farming ([R.C. 319.302](https://codes.ohio.gov/ohio-revised-code/section-319.302)). The average has slipped from 9.0% to 8.5% since 2018 because newer levies don't get it.
- **More school levies count toward the 20-mill floor.** School rates can't be reduced below 20 mills. From 2026, as each county is reappraised or updated, some fixed-sum school levies that used to be left out are counted ([R.C. 319.301](https://codes.ohio.gov/ohio-revised-code/section-319.301)). That should let rates fall further.
- **Unvoted levies are limited to inflation** when a county is reappraised or updated ([R.C. 5705.316](https://codes.ohio.gov/ohio-revised-code/section-5705.316)). That should also lower rates.
- **A new credit for school districts at the floor** ([R.C. 319.303](https://codes.ohio.gov/ohio-revised-code/section-319.303)) comes after the reduction factors. ODT's explainer only describes the reduction factors and the rollback, so this credit may lower farmers' taxes without lowering the additur. The TY2027 explainer should show how ODT treats it.

## Data

[0-data/0-odt-additur.R](0-data/0-odt-additur.R) downloads ODT's tables and makes everything here. It isn't part of the main pipeline.

- [additur_mills.csv](0-data/odt/additur_mills.csv): calculated and printed rates by year
- [additur_changes.csv](0-data/odt/additur_changes.csv): changes by reappraisal status
- [additur_test.csv](0-data/odt/additur_test.csv): the test on past years
- [additur_projected.csv](0-data/odt/additur_projected.csv): the projection
