# Errors and Inconsistencies in ODT's CAUV Explainers

Each year the Ohio Department of Taxation (ODT) publishes an "Explanation of the Calculation of Values" alongside the CAUV soil tables. That document is the only public record of the inputs behind the values. This page lists the places where it contradicts itself, contains miscalculations or typos, restates earlier years' figures without saying so, or applies rounding it does not describe. Each item cites the PDF in [0-data/odt/explainers/](0-data/odt/explainers) and the PDF page number (the page as counted in the file, not the printed footer).

The review covers the explainers for tax years 2009–2026 and ODT's hearing presentations (section 5). Those for 2009–2019 are scanned images; their text was read with OCR (see [0-data/odt/explainers/ocr/](0-data/odt/explainers/ocr)), and every figure cited from them was checked against the page image. Every figure on this page was checked against ODT's own numbers in the same documents. Recomputations are noted where used.

## How serious each item is

Every item carries one of four impact levels. Only the first means ODT's published values are wrong.

| Impact | Meaning | Example |
|---|---|---|
| **Value error** | ODT's published values differ from what its own stated method and printed figures give: it applied a stale, mistyped or miscomputed input, or rounded a result its explainer computes. | TY2026 corn base yield of 145 bu, where ODT's rule gives 147.5 bu; a cap rate computed as 0.0776 but applied as 0.078 |
| Unstated method | The values follow a rule (usually rounding) that the explainer doesn't describe, but that is consistent with its printed figures. A reader can't reproduce the values from the text alone. | Soil yields use the yield factor as printed to six decimals, not the exact ratio |
| Printed error | A printed figure is wrong or contradicts another figure, but the published values don't depend on it: the figure actually applied is clear, or rounding absorbs the difference. | TY2024 summary table base yields (43 / 59 bu) against the 44 / 60 bu the budgets use |
| Typo | A misspelling, wrong year label or slipped digit, where the intended figure is obvious and nothing was computed from the mistake. | "Pauling" for Paulding |

### Errors that change published values

| Tax year | Item | Effect |
|---|---|---|
| 2026 | Corn base yield 145 bu (sec. 1) | 2,447 soils above the minimum are $10–$20 too low (mean $14.90) |
| 2010, 2012, 2020–2026 | Cap rate rounded before it is applied (sec. 2) | 877–2,219 soils a year are off by $10–$30, mostly too low; 2010 and 2012 values are about 1.3% too low |
| 2026 | Wheat additional cost $1.62, where Sec. D and the sample use $1.59 (sec. 1) | 72 soils differ by $10 (71 are lower than $1.59 gives) |
| 2019–2021 | Wheat base yield of 58 bu, from 2016 yields carried into 2017 (sec. 1) | Under $1 an acre before rounding to $10 |
| 2013–2018 | Corn seeding rate of 27.6 thousand (sec. 1) | Corn base cost $0.91–$1.36 too low |
| 2011–2014 | Soybean K2O from an early 2008 budget (sec. 1) | Soybean base cost $1.08–$1.75 too high |
| 2011 | Soybean labor $22.76 (sec. 1) | Soybean base cost $0.72 too low |
| 2011, 2015–2018 | Fertilizer averages, interest rate and months, other budget cells (sec. 1) | Base costs off by $0.06–$0.40 |
| 2009–2023 | Drainage cost by soil (sec. 1) | Woodland values of 1–29 soils a year, by up to $450 |
| 2009 | Woodland values (sec. 1) | 39 woodland values |

The cost errors move a soil's value by a few dollars at most, so they change a published value only when it lies near a $10 rounding boundary.

## 1. Inconsistencies in inputs that enter the formula

| Tax year | Item | Impact | What the explainer says | Why it matters |
|---|---|---|---|---|
| 2024 | Soybean and wheat base yields | Printed error | The Sec. D cost table (p.4) prints base yields of **43 bu** soybeans and **59 bu** wheat. The soybean and wheat budgets (pp.16–17) and the sample calculation (p.19) use **44 bu** and **60 bu**. | The base yield sets the yield above which the additional cost per bushel applies. The sample value reproduces only with 44 and 60, so the summary table is wrong. |
| 2026 | Wheat additional cost per bushel | **Value error** | The Sec. D table (p.4) prints **$1.59**. The wheat budget (p.18) and the comparison of inputs (p.27) print **$1.62**. The sample calculation (p.20) uses $84.40 for 53 bushels, which is **$1.5925**. | ODT's own summary of inputs and its sample calculation say $1.59, but the published soil values use $1.62: with ODT's other inputs, $1.62 reproduces all 3,514 soils and $1.59 reproduces 72 fewer. The difference is the $0.03/bu for repairs that the 2026 budgets add per bushel for the first time. Under $1.59, 71 of those soils would be $10 higher and one $10 lower. |
| 2022–2024 | Crop rotation shares | Unstated method | Exhibit B prints five-year average acres beside the rotation shares, but the shares are not those acres' shares of the total. In TY2022, 3,132,000 corn acres out of 8,428,000 is **37.2%**; ODT prints **37.1%**. TY2023 is the same (37.2% computed, 37.1% printed). In TY2024 the acres give 37.5/56.7/5.8 and ODT prints 37.4/56.8/5.8. | The explainer says the rotation is "the most recent five-year average of crop acres harvested". From TY2022 the printed shares instead match an average of the five yearly percentages. TY2020 used the share of total acres. The method changed without notice. In TY2022 and TY2023, averaging the yearly percentages gives 5.4% wheat, but ODT prints 5.5%, apparently so the shares sum to 100%. |
| 2020 | Effective tax rate after the rollback | Printed error | The TY2020 explainer (p.4) says 49.97 mills reduced by a 9.0% rollback gives **45.44 mills**. The next line uses **(.35 x 45.54)/1000**. Applying 9.0% to 49.97 gives **45.47**. | Three figures for one quantity. The tax additur rounds to 1.6% with any of them, so the 2020 values are unaffected. A fourth figure, 45.55, sits in this repository's `capitalization_rate.csv` for 2019; it came from another ODT table before the explainers were used. |
| 2026 | Corn base yield | **Value error** | Sec. D (p.3) says the budgets are computed "at a base yield equal to the lowest yield reported". The corn budget (p.16) uses **145 bu**. In practice ODT's base yields are the Olympic average of the low yields in the seven OSU budgets, rounded half up to a whole bushel (see [formula.md](formula.md)). Taking each year's low yield as ODT recorded it (OSU's decimals for corn; whole bushels for soybeans and wheat through 2021, as Exhibit D lists them; and the 2017 wheat yield below), that rule reproduces every base yield for every crop from 2011 to 2026 except 2026 corn. For 2026 it gives **147.5 bu** (the seven low yields run from 140 to 154 bu). The printed 145 bu is the 2025 base yield, unchanged. The N amount at the base, **159.9 lb**, likewise matches none of these (the Olympic average of OSU's low-yield N is 167.2 lb). | Sets the corn base cost and the yield above which the additional cost applies. ODT's published 2026 soil values do use 145 bu: with ODT's other inputs, 145 reproduces all 3,514 soils with 1984 yields, while 147 or 148 reproduces none of the 2,447 soils above the $350 minimum. Under the rule's 147.5 bu, each of those soils would be $10–$20 higher (mean $14.90; about $10 on the average across all soils). This repository's calculation comes out $5.72 high on 2026 corn base cost and can't reproduce ODT's figure from the budgets. |
| 2017 | Wheat budget yields | **Value error** | Exhibit D (p.9) lists the 2017 wheat budget at **58 / 73 / 88 bu**. OSU's 2017 wheat budget has **59 / 73.7 / 88.4 bu**; 58 / 73 / 88 are OSU's 2016 yields (58.4 / 73 / 87.6), rounded. | ODT carried the 2016 wheat yields into 2017. The 2017 low yield stays in the base-yield average through TY2023. With 59, the wheat base yield for TY2019, TY2020 and TY2021 would be 59 bu, not the 58 bu used; the published soil values for those years reproduce only with 58. Wheat is 5–6% of the rotation, so the effect is under $1 per acre before rounding to $10. |
| 2013–2018 | Corn seeding rate | **Value error** | The corn budgets price seed at **27.6** thousand kernels an acre at the base yield: TY2013 $62.93 = 27.6 × $2.28 (p.10), TY2014 $73.69 (p.10), TY2015 $85.84 (p.10), TY2016 $89.15 (p.10), TY2017 $92.46 (p.11), TY2018 $94.12 = 27.6 × $3.41 (p.11). The sheets print the rate as "28". | 27.6 is TY2012's Olympic average of OSU's low-yield seeding rate (26 thousand in the 2005–2006 budgets, 28 after). From TY2013 every budget year in the average has 28, so the cell was not updated. TY2019 uses 28. Corn base cost is $0.91–$1.36 lower than the budgets give in each of these years. |
| 2011–2014 | Soybean K2O at the base yield | **Value error** | TY2011 63 lb (p.10), TY2012 61.56 lb ($21.55 at $0.35, p.11), TY2013 57.84 lb ($23.71 at $0.41, p.11), TY2014 54.48 lb ($25.61 at $0.47, p.11). | These are the Olympic averages only if the 2008 soybean budget has **69 lb**, the 2007 amount. OSU's final 2008 budget has 50.4 lb, so ODT apparently used an earlier version of the 2008 budget, as it did for 2008 crop insurance. Soybean base cost is $1.08–$1.75 higher than the final budgets give. |
| 2011, 2018 | Fertilizer price averages | **Value error** | TY2011 Exhibit D (p.8) prints the K2O average as **$0.29** and the budgets use it; the Olympic average of the printed yearly prices ($0.18, $0.21, $0.20, $0.48, $0.35) is **$0.284**. TY2018 Exhibit D (p.9) prints the corn and soybean P2O5 average as **$0.54**; its printed prices give **$0.546**. | The printed average doesn't follow from the printed prices. Rounding OSU's unrounded prices fixes the K2O figure but breaks the 2011 P2O5 figure ($0.43 against $0.42 printed). |
| 2015–2017 | Interest rate and months | **Value error** | The soybean budgets use **5 months** in TY2015 and TY2016 (pp.11) although OSU's budgets have used 6 since 2011; TY2017 uses 6. The wheat budgets use **5.2%** in TY2015 and TY2016 and **4.8%** in TY2017 (pp.12–13), while the corn budgets use 5.4%, 5.1% and 4.9%. | TY2015's 5.2% is the Olympic average of the wheat budgets' own rates; TY2016 repeats it, and TY2017's 4.8% matches neither crop's average (4.7% wheat, 4.9% corn). Before TY2015 and from TY2018 all three crops use the corn rate. Effects are under $0.40 an acre. |
| 2011–2012, 2015 | Other budget cells | **Value error** | Wheat trucking is **$3.12** at 51 bu in TY2011 and TY2012 (pp.11–12), though the average prints as $0.06 (which gives $3.06). The TY2015 soybean budget (p.11) uses **28.8 lb** of P2O5 ($18.14 at $0.63; the Olympic average is 29.2 lb, and 28.8 is TY2014's amount) and **52 lb** of K2O ($23.92 at $0.46; average 51.1 lb). | Each changes a base cost by $0.06–$0.40. |
| 2011 | Soybean labor | **Value error** | The soybean budget (p.10) prints labor as $23.48 in the cost column, but **$22.76** in the base column and the total ($204.60). Exhibit D (p.8) gives the Olympic average as $23.48. | The base column carries a stale figure, so the soybean base cost used is $0.72 too low. |
| 2009 | Woodland values | **Value error** | 39 of the 3,511 woodland values in the TY2009 table don't follow from the same table's cropland values under the method in Sec. G (p.4). Ten very poorly drained Colwood, Millgrove, Rensselaer and Westland soils are at the $100 minimum where cropland less clearing and tile drainage leaves $500–$620, and one Medway soil is $1,000 low. Well-drained soils, which carry no drainage cost, are off by −$120 to +$80. | Woodland values only. No pattern in costs or drainage class explains them. TY2009 also used the older cropland formula, so `tests/validate-odt-woodland.R` reports 2009 but doesn't hold it to its 99% threshold. |
| 2015 | Data windows | Unstated method | TY2014 averaged yields for 2003–2012 and prices for 2006–2012 (TY2014 pp.1–2). TY2015 averaged yields for 2005–2014 and prices for 2008–2014 (TY2015 pp.1–2). Every other year moves forward by one year. | The 2004–2013 yields and 2007–2013 prices were never used: TY2015 dropped a year of lag, as the OSU budgets did (no lag from 2015). The explainer does not mention the change. |
| 2022 | Surface drainage conversion cost | Printed error | TY2022 (p.5) prints **$445**. TY2021 and TY2023 use **$440**, and TY2023 says the 2020 Ohio Farm Custom Rates figure "has been retained". | Woodland values only. The published woodland column uses $440: of the 21 surface-drainage soils whose 2022 woodland value is above the $230 minimum, $440 reproduces 18 and $445 reproduces none. The printed figure is wrong. |
| 2009–2023 | Drainage cost by soil | **Value error** | Sec. G lists the series that get the surface-drainage cost and says other somewhat poorly to very poorly drained soils get the tile cost. | Woodland values only. The published woodland values don't always follow the list. In 2021–2023 some poorly and very poorly drained phases of listed series (Bono, Latty, Lorain, Miner, Montgomery, Peoga, Toledo, Wabasha, Warners) were charged the tile cost ($890) instead of the surface cost ($440): 2 soils in 2021, 7 in 2022 and 17 in 2023, plus one Warners soil in 2020. Where the $230 minimum binds, the gap is less than $450. Two very poorly drained Willette soils, a series dropped from the list in TY2017 (p.5), were still charged the surface cost in 2017 and again in 2022–2023 (the tile cost in 2018–2021). From 2024 every soil follows the list. The same happens in every earlier year with a woodland column: surface-list soils that reproduce only with the tile cost number 3 in 2009, 7 in 2010, 12 in 2011 and 2012, 25 in 2013, 29 in 2014, 18 in 2015, 17 in 2016, 10 in 2017, 5 in 2018 and 3 in 2019 (Sec. G, p.4 through TY2016 and p.5 after). About a third are organic (muck or ponded) phases, which is why the misses cluster among organic soils; organic status itself doesn't change the rule. Found by `tests/validate-odt-woodland.R`. |

## 2. Rounding and precision the explainers do not describe

Items in this section are *Unstated method* unless marked otherwise. The two cap-rate items are value errors: the explainer computes a rate and then applies a different, rounded one.

**The capitalization rate is rounded before it is applied.** *(Value error.)* Since TY2021, the cap-rate block prints the rounded rate as though it were the computed result. In TY2021 the block's own lines sum to 0.0776 (0.0616 subtotal + 0.0160 additur), yet the result is printed as "0.0780 or 7.8%". TY2018–2020 printed the unrounded result (0.0798, 0.0802, 0.0794) and then also applied the rate rounded to one decimal place. Rounding raises or lowers every cropland value above the minimum. The last column counts the soils, out of 3,514, whose published value the rounding moved away from what the computed rate gives:

| Tax year | Cap rate computed from ODT's inputs | Rate used | Effect on cropland values | Soils changed |
|---|---|---|---|---|
| 2020 | 0.0794 | 0.079 | +0.6% | 877 raised $10–$20 |
| 2021 | 0.0776 | 0.078 | −0.6% | 1,087 lowered $10–$20 |
| 2022 | 0.0776 | 0.078 | −0.5% | 1,470 lowered $10–$20 |
| 2023 | 0.0795 | 0.080 | −0.6% | 2,219 lowered $10–$30 |
| 2024 | 0.0822 | 0.082 | +0.2% | 1,340 raised $10–$20 |
| 2025 | 0.0838 | 0.084 | −0.2% | 1,104 lowered $10–$20 |
| 2026 | 0.0858 (0.0856 with the exact additur) | 0.086 | −0.2% (−0.4%) | 979 lowered $10 |

**TY2012 cap rate: rounded parts are added.** *(Value error.)* The TY2012 block (p.3) rounds the rate before taxes to 6.0% (0.0597) and the tax additur to 1.5% ((0.35 × 41.46)/1000 = 0.0145), then adds them: **7.5%**. The unrounded sum is 0.0742, or **7.4%**. A 7.5% rate makes every formula value about 1.3% lower than 7.4% would: 1,725 of 3,514 soils are $10–$30 lower. TY2010–2016 all add the two rounded parts this way. It also changes TY2010 (p.3), barely: 6.4% + 1.4% = **7.8%**, while the unrounded sum is 7.7497%, or **7.7%** (values about 1.3% lower than at 7.7%; 1,010 soils are $10 lower). In TY2011 and TY2013–2016 it makes no difference.

**ODT rounds; it does not truncate.** Every rounded input was checked against what truncation would give. Yields, prices, rotation shares, base yields and soil values are all rounded half up, and truncation fits none of them. The one exception is the cent truncation of each crop's share of the net return, described below. Some steps are not described in the explainers:

- **Yield factor.** Each soil's 1984 yield is multiplied by the factor Exhibit A prints to six decimals (TY2026 p.8: 1.523729 for corn), not by the unrounded ratio. This only matters when a soil's yield lands exactly on a half bushel: 55 × 69.2 / 44 = 86.5, which rounds to 87, but 55 × 1.572727 = 86.499985, which rounds to 86. It decides 34 published values: 20 soils in TY2012, 8 in TY2018 and 6 in TY2021, each $10–20 lower than the unrounded ratio gives.
- **Shares of the net return.** Each crop's share (rotation share × net return) is truncated to whole cents before the shares are added. This is the only truncation found.
- **Prices.** The weighted average uses production × price at full precision, not the rounded "Value (1,000 dollars)" column Exhibit C prints. In TY2026 (p.10) the wheat price is $5.5249995 from exact products, which rounds to the $5.52 used, but $5.5250008 from the printed values, which would round to $5.53.
- **Rotation shares.** From TY2022 the shares are the average of the yearly percentages as printed in Exhibit B (one decimal), rounded to one decimal. When the three then sum to 99.9%, the crop that lost the most in rounding gets another 0.1: wheat in TY2022 and TY2023 (5.44% to 5.5%; tied with soybeans and with corn), soybeans in TY2026 (56.64% to 56.7%). This also explains the TY2023 corn share of 37.1%: the printed yearly percentages average 37.14%.
- **Statewide yields.** The 10-year averages are rounded half up to a tenth. Six soybean averages from ODT's own Exhibit A figures fall exactly on a half (TY2018, 2019, 2022, 2023, 2025, 2026), and each is rounded up. NASS has since revised some of the yields, so averages recomputed from current NASS data can disagree.

**Precision changes from year to year.**

- **Mortgage constant.** TY2020 and TY2022 compute it from the interest rate rounded to two decimals (5.69%, 5.55%). TY2023–2026 use the unrounded seven-year average (5.756%, 6.198%, 6.804%). In TY2025 the two coincide.
- **Sinking fund factor.** TY2021–2026 compute it from the unrounded 25-year equity average. TY2020's printed factor, 0.015001, matches neither the printed 7.36% (0.015012) nor the unrounded average 7.3552% (0.015022).
- **Tax additur.** Through TY2021 it is rounded to 1.6%. TY2022–2025 use six significant decimals (0.015516, 0.015323, 0.014261, 0.013943). TY2026 prints **0.0140** although its own formula, (0.35 × 39.42)/1000, gives **0.0138**. *(Printed error: the cap rate rounds to 8.6% either way.)*
- **Interest on operating capital.** Exhibit D (TY2026 p.14) shows only the corn budget's interest rate, and the crop budgets apply it to soybeans and wheat as well (6.02% in TY2025, 6.32% in TY2026), although OSU's soybean and wheat budgets carry their own rates. The explainer doesn't say so. The averaged rate is kept to hundredths of a percent.
- **Interest base.** Through TY2017 the budgets charge interest at the averaged rate × months/12, unrounded, on the whole variable-cost subtotal: TY2013 corn (p.10) prints "4.4%" but charges 7.5%/12 × 7 = 0.04375 × $269.29 = **$11.78**, and the subtotal includes crop insurance, drying and trucking. From TY2018 the rate is rounded to a tenth of a percent and charged on variable costs "except drying, hauling and crop insurance" (TY2018 p.11). The change is noted only in that footnote.
- **Crop insurance level.** Through TY2015 the budgets use the premium at the low (base) yield (TY2013 corn $15.70, the 122 bu row of Exhibit D). From TY2016 they use the middle yield's premium (TY2016 corn $20.20 against $20.06 at the low yield), labeled "(Middle yield)" only from TY2022.
- **Fertilizer amounts.** The averaged amounts are rounded before they are priced: corn to tenths of a pound (TY2013 K2O 35.5 lb, where the Olympic average is 35.54), wheat to whole pounds through TY2019 (TY2014 N 44 lb for 43.5), and soybeans to whole pounds in TY2016–2019 (TY2016 P2O5 30 lb for 29.55). Soybeans before 2016 and wheat from 2020 keep the decimals.
- **Seed prices.** Through TY2024 the wheat and soybean seed prices per 1,000 seeds are rounded to cents before multiplying (wheat: 1,400 × $0.03 = $42.00 in every year 2021–2024). From TY2025 they carry a tenth of a cent (1,400 × $0.032 = $44.80 in TY2025 p.15, × $0.034 = $47.60 in TY2026), while Exhibit D still prints them to the cent. Soybeans are not consistent even before 2025: TY2021 uses $0.414 (170 × = $70.38) and TY2024 $0.418, but TY2022–2023 use $0.41.
- **Prices and costs.** Through TY2025, the sample calculation uses the rounded prices and costs printed in the tables. In TY2026 it uses unrounded figures: corn at $4.4873 rather than the printed $4.49, and wheat additional cost at $1.5925. A reader working from the published tables cannot reproduce ODT's 2026 sample value exactly. *(Printed error: the published soil values use the rounded figures.)*

## 3. Earlier years restated without explanation

These are *Printed errors*: the values for each year follow the figures first published for that year, and this repository keeps those (see below).

- **Non-land costs.** The TY2022 cost table (p.3) restates earlier years without comment:
  - TY2020 base costs as $504.73 / $331.32 / $307.93 (corn, soybeans, wheat). The TY2020 values used $503.44 / $331.48 / $303.88.
  - TY2020 corn and soybean additional costs as $1.40 and $0.88, against $1.38 and $0.89 used.
  - TY2021 soybean and wheat base costs as $323.11 and $284.98, against $322.85 and $284.91 used.
- **TY2021 soybean base cost in later tables.** The TY2022–2024 comparison tables give it as **$323.17**, yet the TY2024 Sec. D table still prints **$322.85**. The year-over-year differences in those comparison tables are computed from $323.17.
- **Farm Credit Services rates.** The 2021 rate is **4.42%** in TY2021 Exhibit E (p.14) and **4.27%** from TY2022 on. The 2024 rate is **8.36%** in TY2024 Exhibit E (p.18) and **8.55%** from TY2025 on. Neither revision is noted. Both enter later years' Olympic averages.
- **TY2018 Farm Credit rate.** TY2018 used **5.52%** (TY2018 p.4; its mortgage constant 0.074695 implies 5.52%). The TY2019 comparison of inputs (p.22) gives TY2018 as **5.55%**, the TY2017 rate.
- **USDA equity rates.** Exhibit E's equity series changes every year. For example, the 2019 rate is 2.68 (TY2021), 2.53 (TY2022), 2.54 (TY2023), 2.59 (TY2024), then 1.95 (TY2025). These probably reflect USDA data revisions, but the explainers do not say so or give a data vintage beyond a release date.

## 4. Typographical errors

| Tax year | Page | Impact | Printed | Should be |
|---|---|---|---|---|
| 2009 | 3 | Printed error | ".05 x 0.17165 = -0.00858" | 0.172165, the sinking fund factor on the line above (0.00861). The rate still rounds to 6.5% |
| 2011 | 3 | Typo | "@ equity yield rate of .0743" | .073, as two lines above; the block's figures all use .073 |
| 2009–2016 | 4 | Typo | Surface-drainage series list: "Pauling" | Paulding, as spelled from TY2017 |
| 2017 | 22 | Printed error | Comparison of inputs, TY2017 column: interest rate 7.73, equity rate 5.55 | Rows swapped: interest 5.55, equity 7.73 |
| 2018 | 22 | Printed error | Comparison of inputs, TY2017 and TY2018 columns: interest rate 7.73 / 7.73, equity rate 5.55 / 5.55 | Interest 5.55 / 5.52, equity 7.73 / 7.73 |
| 2020 | 4 | Typo | "annual debt service of 0.75937" | 0.075937 (the line's own result, 0.0607, implies it) |
| 2021 | 4 | Typo | "annual debt service of 0.74259" | 0.074259 |
| 2021 | 4 | Typo | "equity yield rate of 0.721" | 0.0721 |
| 2025 | 4 | Typo | "reduces this rate further to 39.83 mills … (0.35 x 39.84)/1000" | One figure; the additur used (0.013943) implies 39.84 |
| 2024 | 6 | Typo | "updated from $1,000 to $,4,476" | $4,476 |
| 2025 | 5 | Typo | "updated from $4,476 to $,4,583" | $4,583 |
| 2022 | 25 | Printed error | Comparison of inputs: cap-rate difference 2019–2022 "(0.02)" | (0.20): 7.8% − 8.0% |
| 2026 | 27 | Printed error | Comparison of inputs: wheat additional-cost difference 2025–2026 "$0.10" | $0.11 using the $1.62 in the same table ($0.08 using the $1.59 in Sec. D) |
| 2026 | 19 | Typo | Exhibit E footnote on the interest rate: "To calculate the weighted average price…" | Wording copied from the crop-price section; the interest rate is not a weighted average price |
| 2020 | 3 | Typo | "in 2019, a minimum value of $350 is used" | 2020 |
| 2020 | 6 | Typo | Exhibit A: "for use in TY 2019 CAUV land values" | TY 2020 |
| 2026 | 2 | Typo | "in 2025, a minimum value of $350 is used" | 2026 |

## 5. The hearing presentations

Each year ODT presents the proposed values at a public hearing, which is also the meeting of the Agricultural Advisory Committee. The decks for 2009–2011, 2013–2016 and 2018–2026 are in [0-data/odt/presentations/](0-data/odt/presentations); see its README for sources and dates. Their inputs (yields, prices, costs, rotation, cap rate) match the explainers and this repository's data, apart from the items below. Year-to-year differences in the NASS price tables are NASS revisions, not errors. None of the decks explains how the base yields are set. Slide numbers are as printed; the 2020 and 2021 decks print several slides per PDF page.

| Year | Slide | Impact | Printed | Should be |
|---|---|---|---|---|
| 2018 | 7 | Printed error | Soybean price variance 2017–2018 "($0.04)" | ($0.40): $10.43 − $10.83. The deck's own −3.7% fits $0.40 |
| 2021 | 7 | Printed error | Price variances 2018–2021: corn "($0.55)", soybeans "($1.31)", wheat "($0.68)" | ($0.59), ($1.33), ($0.76) from the printed prices. The printed percentages (14.2%, 12.8%, 13.7%) fit the corrected figures |
| 2021 | 8 | Printed error | Corn base cost for 2020 "$503.55", and the 2018–2021 variance "($39.96)" | $503.44, as in the 2020 deck and explainers, and ($37.93): $491.35 − $529.28. The 2020–2021 variance ($12.20) was computed from the wrong $503.55 and should be ($12.09) |
| 2022 | 11 | Printed error | Miami sample, wheat added unit cost per acre "$26.75" for 23 bu at $1.27 | $29.21. The explainer's sample (p.19) prints the same figure. The wheat net return and the soil's value follow from $26.75; with $29.21 the value still rounds to $1,660 |
| 2025 | 19 | Printed error | Average woodland value, slope 25% or less: 2021 "$250", 2022 "$268", 2023 "$341" | $268, $341 and $600, as in the 2023 deck (slide 14). The row is shifted one year; $250 is the 2020 figure. The maximum and soil-count rows are not shifted |
| 2026 | 21 | Printed error | Average woodland value: 2022 "$268", 2023 "$341" | $341 and $600; the same shifted row as the 2025 deck |
| 2026 | 8 | Printed error | Cropping pattern: "Corn: 37.7%" with soybeans 56.7% and wheat 5.9% | 37.4%, as in the explainer (p.2) and the sample calculation (slide 15). 37.7% is the 2025 share (2025 deck, slide 6), and with it the shares sum to 100.3% |
| 2026 | 12 | Typo | Five-year average FCS rate of 6.8% labeled "2019-2025" | 2020–2026: the explainer's Exhibit E (p.19) says "Used In 2020-2026", and the average includes the 2026 rate of 7.67% |
| 2026 | 12 | Typo | Title "Farm Credit Services, February – May 2026" | The table lists five rates through June 1, 2026, and the 7.67% average is the mean of all five |
| 2026 | 13 | Typo | Title "Capitalization Rate, Tax Year 2023 and 2025" | 2023 and 2026, as in the table's columns |
| 2026 | 13 | Printed error | Interest-rate variance 2023–2026 "1.05%" | 1.04% from the printed 5.76% and 6.80%. The tax additur variance "(-0.15%)" beside 1.5% and 1.4% likewise comes from unrounded figures |

**The 2021 woodland figures were restated.** The 2021 deck (slide 15) gives the 2021 woodland values for slopes of 25% or less as a $1,520 maximum, a $266 average and 3,138 soils at the minimum. ODT's published 2021 soil table gives $1,520 and $266. From the 2022 deck on (2022 slide 15, 2023 slide 14, 2024 slide 17, 2025 slide 19), ODT prints $1,540, $268 and 3,125 for 2021 without explanation.

## How this repository handles them

[0-data/odt/odt_values_used.csv](0-data/odt/odt_values_used.csv) and [0-data/cap_rate/capitalization_rate.csv](0-data/cap_rate/capitalization_rate.csv) record the value ODT actually applied in each year's calculation, and the sample calculation is used to decide where tables disagree. Earlier years keep the values as first published, not ODT's later restatements. Revised FCS rates are the exception: they use the latest published figure, because ODT's later averages are built from it. [0-data/odt/odt_values_sources.csv](0-data/odt/odt_values_sources.csv) gives the PDF page for every value (for 2009–2019, the sample calculation; for 2021 on, the tables; and the 2020 mills and tax additur), and [0-data/odt/odt_values_notes.md](0-data/odt/odt_values_notes.md) explains each judgment call.

Please add to this page when a new explainer is published.

## Review of the scanned explainers (2009–2019)

The 2009–2019 explainers were read with Tesseract OCR (December 2026). The text is in [0-data/odt/explainers/ocr/](0-data/odt/explainers/ocr), one file a year with page markers; the README there says how it was made. OCR misreads digits, especially struck-through high and low years in Exhibit C, so every figure cited above was checked against the page image. The checks:

- **Sample calculations.** Every input (yield factor, price, base yield, base and added cost, rotation, cap rate) matches the 2009–2019 rows of `odt_values_used.csv`, and each block's arithmetic is consistent. The final values differ from the rounded rotational returns by a few cents only because ODT carries unrounded sums. `odt_values_sources.csv` now cites the page for each of these values.
- **Cap-rate blocks, TY2010–2019.** Mortgage constants, annuity factors and sinking fund factors all reproduce to six decimals from the printed rates, and each printed rate follows from its parts (TY2012's rounding is noted above). TY2009 used the same Akerson method with a 60% loan for 15 years. The 25-year equity averages for TY2017 and TY2018 are both 7.73% (7.735 and 7.726).
- **Exhibits A–C.** The yield averages and factors, the rotation shares and the weighted prices were recomputed where the OCR kept the table layout (mainly 2015–2019). Every difference found traced to an OCR misread. The 2009–2014 tables did not keep their layout and were checked only through the summary tables and sample calculations.

Not yet done: a cell-by-cell check of the 2009–2014 exhibits against the page images, and a comparison of each year's "previous years" columns with what those years first published.
