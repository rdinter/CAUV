# How Accurate Were Past Projections?


<!-- projection-accuracy.md is generated from projection-accuracy.qmd. Please edit projection-accuracy.qmd for corrections -->

This page compares the [projections](README.md) made from 2018 to 2020 with the values the Ohio Department of Taxation (ODT) later published. Each version was saved with its date, so these are the numbers as they stood at the time.

**We were spot on for the next tax year, and missed when we looked further ahead.**

- **The next tax year: spot on.** Our last projection before ODT published its CAUV values was within 1% of the published average: \$873 against \$877 for 2019, and \$666 against \$668 for 2020. A typical soil was off by \$4 and \$2.
- **Two or three tax years ahead: we missed two out of three.** The average for 2020, projected in spring 2019, was \$83 (12%) too low. The average for 2022, projected in May 2020, was \$117 (12%) too low. The third, 2021, was right to the dollar, but one hit in three isn’t something to count on.
- **The 2022 miss was a bad one.** 21% of soils came in above our high case, so the range was wrong too. For a typical soil, we did hardly better than assuming nothing would change.

**For the [current projections](README.md), trust 2027 the most, but not fully until spring.** It was made in December, and our versions for 2020 from October 2019 and January 2020 were still 11% and 8% too low. 2028 and 2029 are two and three tax years ahead, where we missed before. The current projections now come with a 50% range and a much wider 95% range, instead of the low and high cases on this page. [How we project CAUV](projections.md) explains them, and tests today’s method on tax years 2020 to 2026.

## Projected and published averages

<div id="fig-past">

<img src="projection-accuracy_files/figure-commonmark/fig-past-1.png" data-fig-alt="Four panels, one for each tax year from 2019 to 2022. Points show the expected average by the date it was projected, with bars from low to high, and a dashed line shows the published average. For 2019 the points sit on the line. For 2020 they start well below it, when it was two tax years ahead, and reach it by April 2020. For 2021 the point is on the line. For 2022 the point is below the line, which is just under the top of the bar." alt="Four panels, one for each tax year from 2019 to 2022. Points show the expected average by the date it was projected, with bars from low to high, and a dashed line shows the published average. For 2019 the points sit on the line. For 2020 they start well below it, when it was two tax years ahead, and reach it by April 2020. For 2021 the point is on the line. For 2022 the point is below the line, which is just under the top of the bar." />

Figure 1: Average cropland CAUV over ODT’s soil types. Each point is the expected value on the date shown, with its low-to-high range. The dashed line is what ODT published.

</div>

The last projection of each kind, in dollars per acre:

| Tax years ahead | Tax year | Projected in | Low | Expected | High | Published | Off by | Typical miss | Miss if nothing changed | Soils in range |
|---:|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 2019 | May 2019 | \$788 | \$873 | \$1,292 | \$877 | 0% | \$4 | \$138 | 100% |
| 1 | 2020 | May 2020 | \$497 | \$666 | \$922 | \$668 | 0% | \$2 | \$208 | 100% |
| 2 | 2020 | May 2019 | \$504 | \$585 | \$940 | \$668 | -12% | \$83 | \$346 | 100% |
| 2 | 2021 | May 2020 | \$561 | \$759 | \$900 | \$759 | 0% | \$11 | \$118 | 100% |
| 3 | 2022 | May 2020 | \$666 | \$882 | \$1,008 | \$999 | -12% | \$117 | \$123 | 79% |

- **Tax years ahead** counts from the newest tax year ODT had published at the time: 1 is the next tax year.
- **Low, Expected, High and Published** are simple averages over ODT’s soil types, so they don’t count how many acres each soil has.
- **Typical miss** is how far off the expected value was for a single soil, on average, whether too high or too low. It can be larger than the gap between the averages.
- **Miss if nothing changed** is the same, for someone who had simply used ODT’s newest value at the time. A projection is only useful if it does better than that.
- **Soils in range** is the share of soils whose published value was between the low and high case.

The next tax year was harder to project early on. For 2020, the versions from August 2019 to January 2020 were still \$40 to \$72 too low, and only the ones from April 2020 on were right.

## Why we missed

**2022.** The projection was made in May 2020, before crop prices jumped. It had soybeans at \$8.80 a bushel, and ODT used \$9.32. Corn was \$3.70 against \$3.77. Costs came in higher than projected too, which hid part of the miss. The capitalization rate was right (7.8%). Typical soils were \$117 off, hardly better than assuming no change (\$123).

**2020.** The spring 2019 versions had soybeans at \$9.00 and corn at \$3.53, and ODT used \$9.12 and \$3.63.

**Why 2019 was easy.** This was the easiest year to project. From 2017 to 2019 the new formula was phased in, so only half of any drop counted. The other half came from the 2018 value, which was already known. In three versions from April 2019 the low-to-high range was much narrower, and about 5% of soils fell outside it.

**The cause was the same both times: we expected prices to stay where they were, and they went up.** The expected case repeated the newest price for the years that weren’t known yet. By the spring before ODT publishes a tax year’s values, nearly every price is known, so it hardly matters. Further ahead, it’s a guess. The current projections use [USDA’s forecast](prices.md#what-we-expect) for the next price, but still repeat it for the years after that. So they can miss for the same reason, in either direction.

## What this can’t tell us

- It covers only four tax years, with no sharp fall in prices. ODT’s average then went up to its 2024 peak, and no projections were made for 2023 to 2026.
- The scripts have been largely rewritten since 2020. The approach is the same, but the current ones follow ODT’s method more closely and use OSU’s early budget estimates.
- Projections made in July or later of their own tax year are left out, because ODT publishes its values around then.

The numbers behind this page are in [3-proj/past_projections.csv](3-proj/past_projections.csv), made by [3-proj/3-accuracy.R](3-proj/3-accuracy.R).
