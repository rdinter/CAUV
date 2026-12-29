# How the CAUV Formula Has Changed


<!-- formula-history.md is generated from formula-history.qmd. Please edit formula-history.qmd for corrections -->

This page tracks changes to how the Ohio Department of Taxation (ODT) calculates CAUV, by tax year. [The formula page](formula.md) describes the current method, and the [README](README.md) lists which years of data each tax year used.

It covers tax years 2006 to 2026. The source is ODT’s yearly explanation of the calculation, unless noted. Those start with tax year 2009 and are in [0-data/odt/explainers/](0-data/odt/explainers). The one for 2009 and those after it repeat worked examples back to 2006. Pages are PDF pages. ODT rarely says that a rule has changed, so most of these come from comparing one year’s document with the next. Mistakes in ODT’s documents are on the [errata page](errata.md).

## Average value and the main changes

<div id="fig-average">

<img src="formula-history_files/figure-commonmark/fig-average-1.png" data-fig-alt="Line chart of the average cropland CAUV across soil types by tax year, with dotted lines at the years the formula changed. It rises from 2008 to a peak in 2014, falls until 2020, rises to a second peak in 2024 and then falls." alt="Line chart of the average cropland CAUV across soil types by tax year, with dotted lines at the years the formula changed. It rises from 2008 to a peak in 2014, falls until 2020, rises to a second peak in 2024 and then falls." />

Figure 1: Average cropland CAUV over ODT’s soil types, with the main changes to the formula. Every soil type counts the same, however many acres it has.

</div>

The line is the average soil type on ODT’s list, not the average acre of Ohio farmland. A rare soil counts as much as a common one.

The chart shows when the formula changed, not how much each change mattered. Values also move with prices, yields, costs and interest rates. The largest rise, from \$719 in 2012 to \$1,668 in 2014, came with no change in the method for cropland.

## Main changes

| Tax year | What changed | Source |
|----|----|----|
| 2006 | **Yields brought up to date.** Each soil’s 1984 yield is scaled by the average statewide yield of the last ten years, divided by the statewide yield in 1984. Before, the 1984 yields were used as they were. | TY2010 p.1 (“updated annually since 2006”) |
| 2009 | **Higher minimum.** The lowest cropland value goes from \$100 to \$170. It was \$180 to \$200 for soils on gentler slopes. | TY2009 pp.4, 19; ODT’s 2009 soil table |
| 2009 | **Management factor gone.** In 2006–2008, the capitalization rate of the best soils was multiplied by 0.95, which raised their values about 5%. | Examples in TY2009 pp.14–15, TY2010 p.14 and TY2011 p.14 |
| 2010 | **One rotation for the whole state, without hay.** The rotation is now each crop’s share of the corn, soybean and wheat acres harvested in Ohio over five years. Before, ODT set a fixed rotation by slope, including hay (below). | TY2009 pp.1–2, TY2010 p.1 |
| 2010–2012 | **Higher minimums.** Cropland: \$200 in 2010, \$300 in 2011, \$350 in 2012. It has been \$350 since. | TY2010 p.4, TY2011 p.4, TY2012 p.4 |
| 2011 | **Poor soils go straight to the minimum.** Soils with a productivity index of 55 or less all get the minimum value. ODT’s 2010 document says this too, but the 2010 values follow the formula. | TY2011 p.2; `tests/validate-odt.R` |
| 2012 | **Crop insurance** is added to the non-land costs. | TY2012 p.2 |
| 2015 | **Newer data.** Yields, prices, acres and property tax rates are one year old instead of two. OSU’s crop budgets are the current year’s instead of the year before’s. | TY2014 and TY2015 pp.1–3 |
| 2015 | **Loan terms.** The capitalization rate assumes an 80% loan over 25 years, instead of 60% over 15 years. | TY2014 p.3, TY2015 p.3 |
| 2015 | **Woodland clearing cost** goes from \$500 to \$1,000 an acre ([below](#woodland)). | TY2014 p.4, TY2015 p.4 |
| 2017 | **H.B. 49.** The equity rate becomes USDA’s 25-year average return on farm equity, instead of the prime rate plus 2%. Equity builds up over 25 years instead of 5. The deduction for land rising in value (5% over 5 years) ends. The capitalization rate goes from 6.3% to 8.0%. | TY2016 p.3, TY2017 pp.1, 4 |
| 2017–2019 | **Phase-in of H.B. 49.** Where a soil’s value fell, only half of the drop from the year before was taken. From 2020 the full formula applies. | TY2017–TY2020 p.1 |
| 2017 | **Conservation land** gets the lowest value of any soil. This covers land in federal conservation programs and land used for conservation practices. | TY2017 p.1 |
| 2022 | **Tax rate no longer rounded.** The property tax part of the capitalization rate was rounded to a tenth of a percent (1.6%). It is now used with more digits (1.5516% in 2022). | TY2021 p.4, TY2022 p.4 |
| 2022 | **Rotation averaged differently.** It is the average of the five yearly shares, instead of the shares of the five-year average acres. ODT doesn’t mention this. It moves a share by a tenth of a point at most. | Exhibit B; [errata](errata.md) |
| 2024 | **Woodland clearing cost** goes from \$1,000 to \$4,476 an acre. Every soil’s woodland value falls to the \$230 minimum ([below](#woodland)). | TY2024 pp.5–6 |
| 2025 | **Woodland clearing cost** goes to \$4,583 an acre. It’s the 2024 figure with one more year of inflation. Values stay at the minimum ([below](#woodland)). | TY2025 p.5 |
| 2026 | **Woodland clearing cost** goes down to \$3,738 an acre, from a new survey with no inflation added. Values still stay at the minimum ([below](#woodland)). | TY2026 p.5 |
| 2026 | **Permanent pasture** is valued like woodland, with a \$230 minimum. Before, it was valued as cropland. | TY2026 p.6 |

## By component

### Yields

| Tax years | Method |
|----|----|
| Before 2006 | 1984 yields |
| 2006–2014 | 1984 yields × (10-year statewide average ÷ 1984 statewide yield), with data ending two years before |
| 2015 on | The same, with data ending one year before |

The average has covered ten years throughout, and no year is dropped from it. The seven-year “Olympic” average, which drops the highest and lowest years, is for prices, non-land costs and the loan rate. Every explainer from 2009 to 2026 says ten years, and the yields used for 2006 to 2008 match ten-year averages too.

### Rotation

| Tax years | Method                                                        |
|-----------|---------------------------------------------------------------|
| 2006–2009 | Fixed by slope (table below)                                  |
| 2010–2014 | Five-year average of acres harvested, ending two years before |
| 2015 on   | Five-year average of acres harvested, ending one year before  |

The fixed rotations, as printed for 2009 (TY2009 p.2):

| Slope, for example | Corn | Soybeans | Wheat | Hay |
|--------------------|-----:|---------:|------:|----:|
| 0–2%               |  35% |      45% |   15% |  5% |
| 2–6%               |  35% |      37% |   15% | 13% |
| 6–12%              |  35% |      20% |   20% | 25% |
| 12–18%             |  20% |          |   10% | 70% |

The examples for 2006 to 2008 use the same shares for the first two groups. Soils with a productivity index of 55 or less were counted as all hay. Organic soils were, and still are, half corn and half soybeans.

### Prices

Prices have been a seven-year average, dropping the highest and lowest years, weighted by production and less 5% for management, since at least 2006. The only change is the age of the data: it ended two years before through 2014, and one year before from 2015. Through 2009, the price of mixed hay was reduced by another 15% for harvesting loss (TY2009 p.2).

### Non-land costs

Costs have been a seven-year average of OSU’s crop budgets, dropping the highest and lowest years, since at least 2009. The budgets ended one year before through 2014, and with the current year from 2015. Crop insurance was added in 2012.

### Capitalization rate

| Tax years | Loan | Equity rate | Equity buildup | Deduction for rising land value |
|----|----|----|----|----|
| 2009–2014 | 60%, 15 years | Prime rate plus 2%, seven years with the highest and lowest dropped | 5 years | 5% over 5 years |
| 2015–2016 | 80%, 25 years | The same | 5 years | 5% over 5 years |
| 2017 on | 80%, 25 years | USDA’s return on farm equity, 25-year average | 25 years | None |

Since at least 2009 the loan rate has been a seven-year average of Farm Credit Services rates, ending with the current year and dropping the highest and lowest. The property tax part comes from the statewide rate two years before through 2014, and one year before from 2015.

The 2006 to 2008 examples give the final rates (8.5%, 8.4% and 8.3%) but not the terms behind them. This repository’s [capitalization rate page](caprate.md) lists the 2009 terms for those years.

### Minimum values

| Tax years | Cropland | Woodland |
|:----------|---------:|---------:|
| 2006–2008 |    \$100 |          |
| 2009      |    \$170 |    \$100 |
| 2010      |    \$200 |    \$120 |
| 2011      |    \$300 |    \$200 |
| 2012 on   |    \$350 |    \$230 |

These are for slopes of 25% or less. ODT’s 2009 text gives \$170 for cropland, but the published values stop at \$200, \$190, \$180 or \$170, depending on slope.

### Woodland

Woodland is worth the cropland value less the cost of clearing it, and of draining it where the soil is wet.

| Tax years | Clearing | Tile drainage | Surface drainage |
|:----------|---------:|--------------:|-----------------:|
| 2009–2014 |    \$500 |         \$500 |            \$250 |
| 2015–2016 |  \$1,000 |         \$770 |            \$380 |
| 2017–2018 |  \$1,000 |         \$800 |            \$400 |
| 2019–2020 |  \$1,000 |         \$780 |            \$390 |
| 2021–2023 |  \$1,000 |         \$890 |            \$440 |
| 2024      |  \$4,476 |       \$1,030 |            \$520 |
| 2025      |  \$4,583 |       \$1,060 |            \$530 |
| 2026      |  \$3,738 |       \$1,060 |            \$530 |

The surface drainage cost applies to a list of soil series, cut from 37 to 28 in 2017. Each year’s source is in [tests/woodland_costs.csv](tests/woodland_costs.csv).

**The higher clearing cost since 2024 has put the woodland on every soil at the \$230 minimum.** Before that, woods on better soils were worth more: 47% of soil types were above the minimum in 2023, and the highest was \$2,890.

<div id="fig-woodland">

<img src="formula-history_files/figure-commonmark/fig-woodland-1.png" data-fig-alt="Line chart of the average woodland CAUV across soil types by tax year. It rises to a peak in 2014, falls until 2020, rises until 2023 and is flat at $230 from 2024. A dashed line shows that with a $1,000 clearing cost it would have risen in 2024 and then fallen, staying above $500." alt="Line chart of the average woodland CAUV across soil types by tax year. It rises to a peak in 2014, falls until 2020, rises until 2023 and is flat at $230 from 2024. A dashed line shows that with a $1,000 clearing cost it would have risen in 2024 and then fallen, staying above $500." />

Figure 2: Average woodland CAUV over ODT’s soil types, and what it would have been since 2024 if clearing had stayed at \$1,000 an acre.

</div>

| Tax year | Clearing cost | Average woodland value | With \$1,000 clearing | Soils above \$230 with \$1,000 clearing |
|:---|---:|---:|---:|---:|
| 2023 | \$1,000 | \$600 | \$600 | 47% |
| 2024 | \$4,476 | \$230 | \$714 | 53% |
| 2025 | \$4,583 | \$230 | \$587 | 47% |
| 2026 | \$3,738 | \$230 | \$525 | 42% |

The comparison keeps each year’s cropland values and drainage costs, and changes only the clearing cost. As in the chart at the top, every soil type counts the same, however many acres it has.

**Where the clearing cost comes from:**

| Tax years | ODT’s explanation | Source |
|----|----|----|
| 2009–2023 | None. The \$500 and \$1,000 have no source. |  |
| 2024 | The average cost of clearing ten jobs, \$3,659.65, from Ohio Forestry Association members. ODT reviewed it in 2017. It’s raised 22.3% for inflation since then (the GDP deflator). | TY2024 p.6 |
| 2025 | The same ten jobs, raised 25.23% for inflation. | TY2025 p.5 |
| 2026 | A new average of thirteen jobs, \$3,738.46, from Ohio Forestry Association and Ohio Farm Bureau members. It isn’t adjusted for inflation. | TY2026 p.5 |

- **The jump in 2024 is mostly a delayed update.** The cost had been \$1,000 since 2015, though ODT had the higher figure in 2017. It doesn’t say why it waited.
- **The drop in 2026 comes from the new survey.** It doesn’t show that clearing got cheaper. The averages are for ten and thirteen jobs, and ODT doesn’t publish the jobs, so a few unusual ones could account for the difference.
- **The 2026 drop didn’t change any value.** For any soil to be above the minimum in 2026, clearing would have to cost less than about \$3,550 an acre.
- **Permanent pasture** has used the woodland value since 2026, so it’s \$230 on every soil too.

### Pasture

| Tax years | Permanent pasture                                           |
|-----------|-------------------------------------------------------------|
| 2009–2012 | Cropland value, less any clearing or drainage it would need |
| 2013–2025 | Cropland value                                              |
| 2026      | Woodland value, with a \$230 minimum                        |

## What isn’t known

- ODT’s documents for tax years before 2009 aren’t in this repository, so changes before 2006 aren’t covered. For 2006 to 2008 there are only the worked examples and the comparison tables in later documents.
- ODT doesn’t say which soils got the management factor. The examples use 0.95 for a soil with a productivity index of 100 and 1 for a soil with an index of 76.
- Small changes in rounding, and in how single budget items are averaged, are on the [errata page](errata.md), section 2.
