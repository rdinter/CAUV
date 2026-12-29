# How We Project CAUV


<!-- projections.md is generated from projections.qmd. Please edit projections.qmd for corrections -->

This page explains where the [projected values](README.md) come from, how sure we are of them, and how the method does on past years. The projections are ours, not ODT’s.

## The short version

1.  ODT’s CAUV value for a soil comes from [a formula](formula.md), and we use the same one. Given ODT’s own inputs, it gives ODT’s published values.
2.  The formula’s inputs are averages over 5 to 25 years. For the next few tax years, many of the numbers in those averages are already known.
3.  For the numbers that aren’t known yet, we use USDA’s price forecast for the next price and OSU’s estimate of the next budget. After that, we mostly assume that things stay as they are. That gives the **expected** value.
4.  Prices and costs won’t really stay as they are, so we also work out how far off the expected value could be. When only one year’s price is missing, the formula limits how far off we can be. Further ahead, we look at how much the inputs have changed in the past.

## What we expect

| Input | What we use for numbers that aren’t known yet |
|:---|:---|
| [Prices](prices.md) | [USDA’s forecast](prices.md#what-we-expect) for the next price, then no change |
| [Non-land costs](nonland.md) | OSU’s estimate of next year’s budget if there is one, then no change |
| [Yields](yields.md) | The 30-year trend |
| [Rotation](rotation.md) | The 30-year trend in acres of each crop |
| [Capitalization rate](caprate.md) | The latest interest rate and return on farm equity, unchanged, and a [projected tax additur](caprate.md#projecting-the-tax-additur) |

USDA’s forecast covers one marketing year, so we have no forecast of crop prices or of the economy after that. From there, it’s mostly a continuation of the status quo for the inputs we use. The tax additur is the exception, because the counties due for a reappraisal or update are known ahead of time and their tax rates usually fall.

## One price missing: the formula sets limits

The price of each crop is an “Olympic” average: take seven years, drop the highest and the lowest, and average the other five. For tax year 2027, six of the seven prices are already known. Only the 2026 price is missing.

That limits what the missing price can do. If it’s higher than the other six, it gets dropped. If it’s lower than the other six, it gets dropped too. So however extreme it turns out to be, the average has to land between a floor and a ceiling:

| Crop     |       Known prices |   Floor | Expected | Ceiling |
|:---------|-------------------:|--------:|---------:|--------:|
| Corn     |   \$4.28 to \$6.28 |  \$4.50 |   \$4.61 |  \$4.90 |
| Soybeans | \$10.30 to \$14.40 | \$11.14 |  \$11.63 | \$11.99 |
| Wheat    |   \$5.19 to \$7.85 |  \$5.46 |   \$5.66 |  \$5.94 |

The floor, expected and ceiling are averages, after ODT’s 5% deduction for management.

With everything else as expected, the 2026 prices can only put the average cropland value for 2027 between **\$1,140 and \$1,542** an acre. We expect \$1,313.

Non-land costs are averaged in the same way, so one missing budget has limits too. Interest and tax rates can still move the value a little further.

## When each input is settled

Every input has its own release date, and ODT waits for all of them. This is the schedule for tax year 2027:

| When | What comes out | What it settles |
|:---|:---|:---|
| May 2026 to January 2027 | USDA’s monthly forecasts of 2026 prices | Prices, roughly |
| August to November 2026 | USDA’s forecasts of the 2026 harvest | Yields and rotation, roughly |
| October to December 2026 | OSU’s first estimate of its 2027 budgets | Non-land costs, roughly |
| January 2027 | USDA’s final 2026 yields, acres and production | [Yields](yields.md), [rotation](rotation.md) and the weights on prices |
| February 2027 | USDA’s 2026 prices | [Prices](prices.md) |
| February 2027 | USDA’s update of the return on farm equity, used through 2025 | Part of the [capitalization rate](caprate.md) |
| January to May 2027 | Farm Credit’s loan rates, which ODT averages | Part of the capitalization rate |
| March to May 2027 | ODT’s tables of 2026 tax rates | [Tax additur](caprate.md#statewide-millage), in the capitalization rate |
| May 2027 | OSU’s final 2027 budgets, in most years | [Non-land costs](nonland.md) |
| June 2027 | ODT’s public hearing, with its proposed values, loan rate and tax rate | Everything |

ODT held that hearing in June in eight of the nine years from 2018 to 2026, and on July 12 in 2024. The final CAUV values come out the same day or in July. The hearing slides and ODT’s explainers name the USDA, OSU and Farm Credit releases behind each number.

So by the end of May, all that’s left to guess is the loan rate. The tax additur isn’t published until the hearing, but it can be calculated from ODT’s tables. Before January, even last year’s harvest isn’t final. USDA’s January figure for Ohio’s corn yield has differed from its November forecast by 2.5% on average since 2004. Until then we use the November forecast as if it were final, and our ranges don’t include that difference. It’s small, because yields are averaged over ten years.

The [years used for each input](README.md#years-used-in-cauv-calculation) are listed on the main page.

## Further ahead: how much things have changed before

After 2027, two or more prices are missing. Only one can be dropped at each end, so the formula no longer sets firm limits. Instead, we look at how much the inputs have changed in the past:

1.  For each year with missing numbers, pick a year since 2004 at random, and copy how much prices, costs, acres and interest rates changed in it. They come from the same past year because they often move together: prices and costs both rose in 2022.
2.  Yields depend on the weather, so they’re picked separately, from how far each of the last 30 harvests was from its trend.
3.  If USDA has a price forecast for a year, start from that forecast, and change it by about as much as its forecasts from the same month were off in past years.
4.  If OSU has published an early estimate of a budget, start from that estimate, and change it by about as much as its past estimates were off.
5.  Change the projected tax additur by about as much as the same method was off in past years.
6.  Put the results through the formula, including the dropped years.

We do that 2,000 times. The past is only used for how much things change, not for which way they’re headed.

- **The 50% range** holds the middle half of the results. By this method, the value is as likely to land inside it as outside.
- **The 95% range** holds nearly all of them. It shows how far a big swing could take the value, like the jump in prices in 2021 and 2022 or the drop in 2023.

This is the average over ODT’s soil types, in dollars per acre:

| Tax year | Expected |          50% range |          95% range |
|---------:|---------:|-------------------:|-------------------:|
|     2027 |  \$1,313 | \$1,295 to \$1,373 | \$1,226 to \$1,459 |
|     2028 |  \$1,215 | \$1,121 to \$1,376 |   \$945 to \$1,614 |
|     2029 |  \$1,000 |   \$823 to \$1,273 |   \$543 to \$1,777 |

**Why isn’t the expected value in the middle of the ranges?** Non-land costs are near the top of their seven years. If they rise further, the highest is dropped and the average hardly moves. If they fall, the average falls and CAUV goes up. The minimum of \$350 an acre also leaves more room to go up than down: a soil that is already there can’t fall further.

## Prices matter most

This is how wide the ranges would be if only one of the inputs were uncertain:

<div id="fig-inputs">

<img src="projections_files/figure-commonmark/fig-inputs-1.png" data-fig-alt="For each projected tax year, a dark bar for each input&#39;s 50% range inside a light bar for its 95% range. Prices have the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." alt="For each projected tax year, a dark bar for each input&#39;s 50% range inside a light bar for its 95% range. Prices have the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." />

Figure 1: Ranges of the average cropland value with one input uncertain at a time. The dark bar is the 50% range, the light bar the 95% range, and the line the expected value.

</div>

For 2029, prices alone give a 50% range of \$819 to \$1,209, and costs \$892 to \$1,165. The other three barely matter, because they are averaged over more years or change slowly. An input with no bar has nothing left to guess for that year, apart from USDA’s January update of the harvest. The parts don’t add up to the whole: when prices jump, costs tend to rise too, and that cancels some of it.

## How it did on past years

We make these projections in December, about 6, 18 and 30 months before ODT publishes CAUV values for the next three tax years. To see how well that works, we ran the same method for each December since 2017, using only the years of data that would have been out by then. ODT’s published averages for 2020 to 2026 give 21 comparisons:

| Before ODT publishes | Expected value was off by, on average | Inside the 50% range | Inside the 95% range |
|:---|---:|---:|---:|
| About 6 months | 3% | 4 of 7 | 7 of 7 |
| About 18 months | 7% | 5 of 7 | 7 of 7 |
| About 30 months | 21% | 3 of 7 | 7 of 7 |

- **The 50% range caught 12 of 21** (57%), and it’s meant to catch about half. **The 95% range caught 21** (100%).
- **Six months ahead is an easy test.** Only one price is missing, so the formula itself keeps the average close. The 18- and 30-month rows say more about our method, and the 50% range caught 8 of 14 there.
- **The biggest misses came from big price swings.** Prices peaked in 2022 and then dropped, and USDA’s forecast only covers the next price. After that we would have expected them to stay high: for 2025, the expected value from December 2022 is \$2,027, and ODT published \$1,448.
- **It’s a small test.** The projections overlap, so one surprise shows up in several of them. With only about 20 past years to copy, the ends of the 95% range are rough.
- **It isn’t a record of real projections.** Those are on [another page](projection-accuracy.md). This is today’s method, run on old years with today’s data. That includes USDA’s later corrections to Ohio’s prices and harvests, and each December’s harvest as if it were already final. The price forecasts are the ones USDA published that December. It doesn’t use OSU’s early estimates. How far off the tax additur could be also comes from later years, because there are so few.

Tax years 2018 and 2019 are left out, because ODT was still [phasing in](formula-history.md) the 2017 changes to the formula.

## What the ranges leave out

- **Changes to the formula or the law.** ODT has [changed its method](formula-history.md) before.
- **Mistakes in ODT’s inputs.** We [keep a list](errata.md) of those.
- **Anything that hasn’t happened since 2004**, such as a bigger price crash than those years had.
- **Your county’s timing.** A county only takes new values when it is reappraised or updated. The [soil lookup](soil-lookup.md) shows when.

The calculation is in [3-proj/3-projection.R](3-proj/3-projection.R) and [R/cauv-simulate.R](R/cauv-simulate.R), and the test in [tests/test-range.R](tests/test-range.R).
