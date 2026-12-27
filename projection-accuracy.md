# How Accurate Were Past Projections?


<!-- projection-accuracy.md is generated from projection-accuracy.qmd. Please edit projection-accuracy.qmd for corrections -->

This page compares the [projections](.) made from 2018 to 2020 with the values the Ohio Department of Taxation (ODT) later published. Each version was saved with its date, so these are the numbers as they stood at the time.

In short:

- **Less than a year ahead**, the average was close: \$888 for 2019, projected in September 2018, against a published \$877.
- **A little over a year ahead**, results were mixed. The 2021 average, projected in May 2020, was right to the dollar (\$759). The 2020 average, projected in April 2019, was \$83 too low.
- **Two years ahead**, there is only one case: 2022, projected in May 2020. It was \$117 too low, and 21% of soils came in above the high case. For every other tax year, nearly all soils landed in the low-to-high range.

The [current projections](.) reach up to three years ahead, and nothing here tests that far. Going by 2022, their range for the later years is probably too narrow.

## Projected and published averages

<div id="fig-past">

<img src="projection-accuracy_files/figure-commonmark/fig-past-1.png" data-fig-alt="Four panels, one for each tax year from 2019 to 2022. Points show the expected average by the date it was projected, with bars from low to high, and a dashed line shows the published average. For 2019 the points sit on the line. For 2020 they start below it and reach it by April 2020. For 2021 the point is on the line. For 2022 the point is below the line, which is just under the top of the bar." alt="Four panels, one for each tax year from 2019 to 2022. Points show the expected average by the date it was projected, with bars from low to high, and a dashed line shows the published average. For 2019 the points sit on the line. For 2020 they start below it and reach it by April 2020. For 2021 the point is on the line. For 2022 the point is below the line, which is just under the top of the bar." />

Figure 1: Average cropland CAUV over ODT’s soil types. Each point is the expected value on the date shown, with its low-to-high range. The dashed line is what ODT published.

</div>

The first and last projection of each tax year, in dollars per acre:

| Tax year | Projected in | Low | Expected | High | Published | Typical miss | Miss if nothing changed | Soils in range |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|
| 2019 | September 2018 | \$788 | \$888 | \$1,257 | \$877 | \$12 | \$138 | 100% |
| 2019 | May 2019 | \$788 | \$873 | \$1,292 | \$877 | \$4 | \$138 | 100% |
| 2020 | April 2019 | \$503 | \$585 | \$928 | \$668 | \$83 | \$346 | 100% |
| 2020 | May 2020 | \$497 | \$666 | \$922 | \$668 | \$2 | \$208 | 100% |
| 2021 | May 2020 | \$561 | \$759 | \$900 | \$759 | \$11 | \$118 | 100% |
| 2022 | May 2020 | \$666 | \$882 | \$1,008 | \$999 | \$117 | \$123 | 79% |

- **Low, Expected, High and Published** are simple averages over ODT’s soil types, so they don’t count how many acres each soil has.
- **Typical miss** is how far off the expected value was for a single soil, on average, whether too high or too low. It can be larger than the gap between the averages.
- **Miss if nothing changed** is the same, for someone who had simply used ODT’s newest value at the time. A projection is only useful if it does better than that.
- **Soils in range** is the share of soils whose published value was between the low and high case.

## What made the difference

**2022.** The projection was made in May 2020, before crop prices jumped. It had soybeans at \$8.80 a bushel, and ODT used \$9.32. Corn was \$3.70 against \$3.77. Costs came in higher than projected too, which hid part of the miss. The capitalization rate was right (7.8%). Typical soils were \$117 off, hardly better than assuming no change (\$123).

**2020.** The April and May 2019 versions had soybeans at \$9.00 and corn at \$3.53, and ODT used \$9.12 and \$3.63.

**2019.** This was the easiest year to project. From 2017 to 2019 the new formula was phased in, so only half of any drop counted. The other half came from the 2018 value, which was already known. In three versions from April 2019 the low-to-high range was much narrower, and about 5% of soils fell outside it.

**Prices matter most, and they were too low both times.** The expected case repeats the newest price for the years that aren’t known yet. That works when prices are steady, and misses when they jump. The current projections do the same.

## What this can’t tell us

- It covers only four tax years, with no sharp fall in prices. ODT’s average then went up to its 2024 peak, and no projections were made for 2023 to 2026.
- The scripts have been largely rewritten since 2020. The approach is the same, but the current ones follow ODT’s method more closely and use OSU’s early budget estimates.
- Projections made in July or later of their own tax year are left out, because ODT publishes its values around then.

The numbers behind this page are in [3-proj/past_projections.csv](3-proj/past_projections.csv), made by [3-proj/3-accuracy.R](3-proj/3-accuracy.R).
