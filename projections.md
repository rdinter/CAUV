# How We Project CAUV


<!-- projections.md is generated from projections.qmd. Please edit projections.qmd for corrections -->

This page explains where the [projected values](.) come from, how sure we are of them, and how the method did on past years. The projections are ours, not ODT’s.

## The short version

1.  ODT’s value for a soil comes from [a formula](formula), and we use the same one. Given ODT’s own inputs, it gives ODT’s published values.
2.  The formula’s inputs are averages over 5 to 25 years. For the next tax year, most of those years have already happened.
3.  For the years that haven’t, we fill in our best guess. That gives the **expected** value.
4.  Then we change those guesses 2,000 times, the way the real numbers have changed in the past. The **low to high** range holds 95% of the results.

## What we expect

The expected value is what you get if nothing surprising happens:

| Input | What we use for years nobody knows yet |
|:---|:---|
| [Prices](prices) | The latest full year’s price, unchanged |
| [Non-land costs](nonland) | OSU’s estimate of next year’s budget if there is one, then no change |
| [Yields](yields) | The 30-year trend |
| [Rotation](rotation) | The 30-year trend in acres of each crop |
| [Capitalization rate](caprate) | The latest interest rate, return on farm equity and tax rate, unchanged |

It isn’t a forecast of crop prices or of the economy.

## How sure we are

For each unknown year, we pick a past year at random and copy how much everything changed in it. Prices, costs, acres, interest rates and tax rates all come from the same past year, because they often move together: prices and costs both rose in 2022. Yields are drawn separately, from how far past harvests were from their trend. The past years go back to 2004, or 30 years for yields.

We take the average change out of the past years first, so the simulations don’t add a trend. OSU’s early estimate of a budget is changed by as much as past early estimates turned out to be off.

This is the average over ODT’s soil types, in dollars per acre:

| Tax year |     Low | Expected |    High |
|---------:|--------:|---------:|--------:|
|     2027 | \$1,135 |  \$1,171 | \$1,502 |
|     2028 |   \$722 |    \$973 | \$1,690 |
|     2029 |   \$401 |    \$686 | \$1,859 |

**Why isn’t the expected value in the middle?** The formula drops the highest and lowest of seven years of prices. Today’s prices are near the bottom of the years being averaged, so if they fell further, that year would mostly be dropped. If they rose, the average would go up. The minimum of \$350 an acre works the same way: a soil that is already there can’t fall further. So the value has more room to end up above our expected value than below it.

### Prices matter most

This is how wide the range would be if only one of the inputs were uncertain:

<div id="fig-inputs">

<img src="projections_files/figure-commonmark/fig-inputs-1.png" data-fig-alt="For each projected tax year, a bar for each input from its low to its high value. Prices have by far the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." alt="For each projected tax year, a bar for each input from its low to its high value. Prices have by far the widest bar, then non-land costs. Yields, the capitalization rate and rotation are narrow." />

Figure 1: Range of the average cropland value with one input uncertain at a time. The line is the expected value.

</div>

For 2029, prices alone give a range of \$422 to \$1,733, and costs \$521 to \$1,001. The other three barely matter, because they are averaged over more years or change slowly. An input with no bar is already known for that year. The parts don’t add up to the whole: when prices jump, costs tend to rise too, and that cancels some of it.

## How it did on past years

We pretended it was December of an earlier year, threw away everything that wasn’t known yet, and projected the next three tables. Then we checked them against what ODT published. Of 24 projected averages, **24 landed inside the range** (100%, and it’s meant to be about 95%).

|                    | Inside the range | Expected value was off by, on average |
|:-------------------|-----------------:|--------------------------------------:|
| The next table     |           9 of 9 |                                    6% |
| Two tables ahead   |           8 of 8 |                                   15% |
| Three tables ahead |           7 of 7 |                                   26% |

- **The expected value is good for the next table, and poor after that.** Two or three tables ahead, look at the range instead.
- **The expected value missed most around big price swings.** Prices peaked in 2022 and then dropped. We would have expected them to stay high, so the one for 2026 made 3 years ahead was \$2,306, and ODT published \$1,353.
- **This is a small test.** The current formula only began in 2017, and the projections overlap, so one surprise shows up in several of them. The simulations also copy only about 20 past years, so the far ends of the range are rough.
- **It used today’s data**, including USDA’s later corrections, and no early OSU budgets.

## What the range leaves out

- **Changes to the formula or the law.** ODT has [changed its method](formula-history) before.
- **Mistakes in ODT’s inputs.** We [keep a list](errata) of those.
- **Anything that hasn’t happened since 2004**, such as a bigger price crash than those years had.
- **Your county’s timing.** A county only takes new values when it is reappraised or updated. The [soil lookup](soil-lookup) shows when.

The calculation is in [3-proj/3-projection.R](3-proj/3-projection.R) and [R/cauv-simulate.R](R/cauv-simulate.R), and the test in [tests/test-range.R](tests/test-range.R).
