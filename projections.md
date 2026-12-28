# How We Project CAUV


<!-- projections.md is generated from projections.qmd. Please edit projections.qmd for corrections -->

This page explains where the [projected values](.) come from, how sure we are of them, and how the method did on past years. The projections are ours, not ODT’s.

## The short version

1.  ODT’s CAUV value for a soil comes from [a formula](formula), and we use the same one. Given ODT’s own inputs, it gives ODT’s published values.
2.  The formula’s inputs are some sort of averages over 5 to 25 years. For future tax years, a lot of these input values are already known.
3.  For the input-years that haven’t happened yet, we fill in our best guess. That gives the **expected** value.
4.  Then we change those guesses 2,000 times by the way the real numbers have changed in the past. The middle half of these results make up the **50% range**, and nearly all of them are in the **95% range**. Think of these as confidence intervals.

## What we expect

The expected value is what you get if nothing surprising happens:

| Input | What we use for years nobody knows yet |
|:---|:---|
| [Prices](prices) | The latest full year’s price, unchanged |
| [Non-land costs](nonland) | OSU’s estimate of next year’s budget if there is one, then no change |
| [Yields](yields) | The 30-year trend |
| [Rotation](rotation) | The 30-year trend in acres of each crop |
| [Capitalization rate](caprate) | The latest interest rate, return on farm equity and tax rate, unchanged |

It isn’t a forecast of crop prices or of the economy. It’s just a continuation of the status quo for the inputs we use.

## How sure we are

For each projected year, we pick a past year at random and copy how much everything changed in it. Prices, costs, acres, interest rates and tax rates all come from this same past year, because they often move together: for instance, prices and costs both rose in 2022. Yields are drawn separately, from how far past harvests deviated from their trend. The past years go back to 2004, or 30 years for yields.

**For 2027, the formula itself limits how far off we can be on prices.** Six of the seven prices in the average are already known, and the highest and lowest of the seven are dropped. However high or low the 2026 price turns out to be, it can only move the average 2027 value to between \$1,131 and \$1,523.

**For 2028 and 2029, there’s no such limit.** Two or three prices are missing, and only one can be dropped at each end. For those years, we look at how much prices and costs have swung in the past.

This is the average over ODT’s soil types, in dollars per acre:

| Tax year | Expected |          50% range |          95% range |
|---------:|---------:|-------------------:|-------------------:|
|     2027 |  \$1,171 | \$1,160 to \$1,311 | \$1,135 to \$1,505 |
|     2028 |    \$973 |   \$909 to \$1,266 |   \$722 to \$1,705 |
|     2029 |    \$686 |   \$572 to \$1,115 |   \$404 to \$1,854 |

- **The 50% range is our best idea of where the value will land.** It’s as likely to be inside as outside.
- **The 95% range shows how far a big swing could take it**, such as the jump in prices in 2021 and 2022 or the drop in 2023.

Both start narrow and get wider each year, because more of the inputs are guesses.

**Why does the expected value sit low in the ranges?** The formula drops the highest and lowest of seven years of prices. Today’s prices are near the bottom of the years being averaged, so if they fell further, that year would mostly be dropped. If they rose, the average would go up. The minimum of \$350 an acre works the same way: a soil that is already there can’t fall further. So the value has more room to end up above our expected value than below it.

### Prices matter most

This is how wide the ranges would be if only one of the inputs were uncertain:

<div id="fig-inputs">

<img src="projections_files/figure-commonmark/fig-inputs-1.png" data-fig-alt="For each projected tax year, a dark bar for each input&#39;s 50% range inside a light bar for its 95% range. Prices have by far the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." alt="For each projected tax year, a dark bar for each input&#39;s 50% range inside a light bar for its 95% range. Prices have by far the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." />

Figure 1: Ranges of the average cropland value with one input uncertain at a time. The dark bar is the 50% range, the light bar the 95% range, and the line the expected value.

</div>

For 2029, prices alone give a 50% range of \$559 to \$1,048, and costs \$627 to \$843. The other three barely matter, because they are averaged over more years or change slowly. An input with no bar is already known for that year. The parts don’t add up to the whole: when prices jump, costs tend to rise too, and that cancels some of it.

## How it did on past years

We pretended it was December of an earlier year, threw away everything that wasn’t known yet, and projected the next three tables. Then we checked them against what ODT published. Of 24 projected averages, **13 landed inside the 50% range** (54%) and **24 inside the 95% range** (100%). That’s close to what each range is meant to do.

|  | Inside the 50% range | Inside the 95% range | Expected value was off by, on average |
|:---|---:|---:|---:|
| The next table | 6 of 9 | 9 of 9 | 6% |
| Two tables ahead | 3 of 8 | 8 of 8 | 15% |
| Three tables ahead | 4 of 7 | 7 of 7 | 26% |

- **The expected value is good for the next table, and poor after that.** Two or three tables ahead, look at the ranges instead.
- **The expected value missed most around big price swings.** Prices peaked in 2022 and then dropped. We would have expected them to stay high, so the one for 2026 made 3 years ahead was \$2,306, and ODT published \$1,353.
- **This is a small test.** The current formula only began in 2017, and the projections overlap, so one surprise shows up in several of them. The simulations also copy only about 20 past years, so the ends of the 95% range are rough.
- **It used today’s data**, including USDA’s later corrections, and no early OSU budgets.

## What the ranges leave out

- **Changes to the formula or the law.** ODT has [changed its method](formula-history) before.
- **Mistakes in ODT’s inputs.** We [keep a list](errata) of those.
- **Anything that hasn’t happened since 2004**, such as a bigger price crash than those years had.
- **Your county’s timing.** A county only takes new values when it is reappraised or updated. The [soil lookup](soil-lookup) shows when.

The calculation is in [3-proj/3-projection.R](3-proj/3-projection.R) and [R/cauv-simulate.R](R/cauv-simulate.R), and the test in [tests/test-range.R](tests/test-range.R).
