# How We Project CAUV


<!-- projections.md is generated from projections.qmd. Please edit projections.qmd for corrections -->

This page explains where the [projected values](.) come from, how sure we are of them, and how the method does on past years. The projections are ours, not ODT’s.

## The short version

1.  ODT’s CAUV value for a soil comes from [a formula](formula), and we use the same one. Given ODT’s own inputs, it gives ODT’s published values.
2.  The formula’s inputs are averages over 5 to 25 years. For the next few tax years, many of the numbers in those averages are already known.
3.  For the numbers that aren’t known yet, we assume that things stay as they are. That gives the **expected** value.
4.  Prices and costs won’t really stay as they are, so we also work out how far off the expected value could be. When only one year’s price is missing, the formula limits how far off we can be. Further ahead, we look at how much the inputs have changed in the past.

## What we expect

| Input | What we use for numbers that aren’t known yet |
|:---|:---|
| [Prices](prices) | The latest full year’s price, unchanged |
| [Non-land costs](nonland) | OSU’s estimate of next year’s budget if there is one, then no change |
| [Yields](yields) | The 30-year trend |
| [Rotation](rotation) | The 30-year trend in acres of each crop |
| [Capitalization rate](caprate) | The latest interest rate, return on farm equity and tax rate, unchanged |

It isn’t a forecast of crop prices or of the economy. It’s just a continuation of the status quo for the inputs we use.

## One price missing: the formula sets limits

The price of each crop is an “Olympic” average: take seven years, drop the highest and the lowest, and average the other five. For tax year 2027, six of the seven prices are already known. Only the 2026 price is missing.

That limits what the missing price can do. If it’s higher than the other six, it gets dropped. If it’s lower than the other six, it gets dropped too. So however extreme it turns out to be, the average has to land between a floor and a ceiling:

| Crop     |       Known prices |   Floor | Expected | Ceiling |
|:---------|-------------------:|--------:|---------:|--------:|
| Corn     |   \$4.28 to \$6.28 |  \$4.50 |   \$4.52 |  \$4.90 |
| Soybeans | \$10.30 to \$14.40 | \$11.14 |  \$11.28 | \$11.99 |
| Wheat    |   \$5.19 to \$7.85 |  \$5.46 |   \$5.46 |  \$5.94 |

The floor, expected and ceiling are averages, after ODT’s 5% deduction for management.

With everything else as expected, the 2026 prices can only put the average cropland value for 2027 between **\$1,128 and \$1,525** an acre. We expect \$1,171.

Non-land costs are averaged in the same way, so one missing budget has limits too. Interest and tax rates can still move the value a little further.

### What we learn before ODT publishes

ODT publishes its values in early summer, and much of what’s missing comes out before then:

| When         | What comes out                                    |
|:-------------|:--------------------------------------------------|
| February     | USDA’s prices for the year before, which ODT uses |
| May          | OSU’s final budgets, in most years                |
| June or July | ODT’s values for the tax year                     |

A projection of the next table made in December still has to guess at a price and a budget. By late May it usually doesn’t, and only the interest and tax rates are left.

## Further ahead: how much things have changed before

After 2027, two or more prices are missing. Only one can be dropped at each end, so the formula no longer sets firm limits. Instead, we look at how much the inputs have changed in the past:

1.  For each year with missing numbers, pick a year since 2004 at random, and copy how much prices, costs, acres, interest rates and tax rates changed in it. They come from the same past year because they often move together: prices and costs both rose in 2022.
2.  Yields depend on the weather, so they’re picked separately, from how far each of the last 30 harvests was from its trend.
3.  If OSU has published an early estimate of a budget, start from that estimate, and change it by about as much as its past estimates were off.
4.  Put the results through the formula, including the dropped years.

We do that 2,000 times. The past is only used for how much things change, not for which way they’re headed.

- **The 50% range** holds the middle half of the results. By this method, the value is as likely to land inside it as outside.
- **The 95% range** holds nearly all of them. It shows how far a big swing could take the value, like the jump in prices in 2021 and 2022 or the drop in 2023.

This is the average over ODT’s soil types, in dollars per acre:

| Tax year | Expected |          50% range |          95% range |
|---------:|---------:|-------------------:|-------------------:|
|     2027 |  \$1,171 | \$1,160 to \$1,311 | \$1,135 to \$1,505 |
|     2028 |    \$973 |   \$909 to \$1,266 |   \$722 to \$1,705 |
|     2029 |    \$686 |   \$572 to \$1,115 |   \$404 to \$1,854 |

**Why does the expected value sit low in the ranges?** Prices have come down since 2022, and the latest ones are near the bottom of the seven years. If they fall further, the lowest is dropped and the average hardly moves. If they rise, it goes up. The minimum of \$350 an acre works the same way: a soil that is already there can’t fall further.

## Prices matter most

This is how wide the ranges would be if only one of the inputs were uncertain:

<div id="fig-inputs">

<img src="projections_files/figure-commonmark/fig-inputs-1.png" data-fig-alt="For each projected tax year, a dark bar for each input&#39;s 50% range inside a light bar for its 95% range. Prices have by far the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." alt="For each projected tax year, a dark bar for each input&#39;s 50% range inside a light bar for its 95% range. Prices have by far the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." />

Figure 1: Ranges of the average cropland value with one input uncertain at a time. The dark bar is the 50% range, the light bar the 95% range, and the line the expected value.

</div>

For 2029, prices alone give a 50% range of \$559 to \$1,048, and costs \$627 to \$843. The other three barely matter, because they are averaged over more years or change slowly. An input with no bar is already known for that year. The parts don’t add up to the whole: when prices jump, costs tend to rise too, and that cancels some of it.

## How it did on past years

We make these projections in December, about 6, 18 and 30 months before ODT publishes the next three tables. To see how well that works, we ran the same method for each December since 2017, using only the years of data that would have been out by then. ODT’s published averages for 2020 to 2026 give 21 comparisons:

| Before ODT publishes | Expected value was off by, on average | Inside the 50% range | Inside the 95% range |
|:---|---:|---:|---:|
| About 6 months | 6% | 3 of 7 | 7 of 7 |
| About 18 months | 14% | 2 of 7 | 7 of 7 |
| About 30 months | 26% | 4 of 7 | 7 of 7 |

- **The 50% range caught 9 of 21** (43%), and it’s meant to catch about half. **The 95% range caught 21** (100%).
- **Six months ahead is an easy test.** Only one price is missing, so the formula itself keeps the average close. The 18- and 30-month rows say more about our method, and the 50% range caught 6 of 14 there.
- **The biggest misses came from big price swings.** Prices peaked in 2022 and then dropped. We would have expected them to stay high: for 2026, the expected value from December 2023 is \$2,306, and ODT published \$1,353.
- **It’s a small test.** The projections overlap, so one surprise shows up in several of them. With only about 20 past years to copy, the ends of the 95% range are rough.
- **It isn’t a record of real projections.** This is today’s method, run on old years with today’s data, including USDA’s later corrections. It doesn’t use OSU’s early estimates.

Tax years 2018 and 2019 are left out, because ODT was still [phasing in](formula-history) the 2017 changes to the formula.

## What the ranges leave out

- **Changes to the formula or the law.** ODT has [changed its method](formula-history) before.
- **Mistakes in ODT’s inputs.** We [keep a list](errata) of those.
- **Anything that hasn’t happened since 2004**, such as a bigger price crash than those years had.
- **Your county’s timing.** A county only takes new values when it is reappraised or updated. The [soil lookup](soil-lookup) shows when.

The calculation is in [3-proj/3-projection.R](3-proj/3-projection.R) and [R/cauv-simulate.R](R/cauv-simulate.R), and the test in [tests/test-range.R](tests/test-range.R).
