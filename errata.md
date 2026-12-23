# Errors and Inconsistencies in ODT's CAUV Explainers

Each year the Ohio Department of Taxation (ODT) publishes an "Explanation of the Calculation of Values" alongside the CAUV soil tables. That document is the only public record of the inputs behind the values. This page lists the places where it contradicts itself, contains miscalculations or typos, restates earlier years' figures without saying so, or applies rounding it does not describe. Each item cites the PDF in [0-data/odt/explainers/](0-data/odt/explainers) and the PDF page number (the page as counted in the file, not the printed footer).

The review covers the explainers for tax years 2018–2026, which have searchable text. Every figure on this page was checked against ODT's own numbers in the same documents. Recomputations are noted where used. The 2009–2017 explainers are scanned images and have not been reviewed yet (see the TODO below).

Items are grouped by whether they could change a CAUV value.

## 1. Inconsistencies in inputs that enter the formula

| Tax year | Item | What the explainer says | Why it matters |
|---|---|---|---|
| 2024 | Soybean and wheat base yields | The Sec. D cost table (p.4) prints base yields of **43 bu** soybeans and **59 bu** wheat. The soybean and wheat budgets (pp.16–17) and the sample calculation (p.19) use **44 bu** and **60 bu**. | The base yield sets the yield above which the additional cost per bushel applies. The sample value reproduces only with 44 and 60, so the summary table is wrong. |
| 2026 | Wheat additional cost per bushel | The Sec. D table (p.4) prints **$1.59**. The wheat budget (p.18) and the comparison of inputs (p.27) print **$1.62**. The sample calculation (p.20) uses $84.40 for 53 bushels, which is **$1.5925**. | Two published figures for one input. The budget's $1.62 includes $0.03/bu for repairs, which the calculation apparently does not use. |
| 2022–2024 | Crop rotation shares | Exhibit B prints five-year average acres beside the rotation shares, but the shares are not those acres' shares of the total. In TY2022, 3,132,000 corn acres out of 8,428,000 is **37.2%**; ODT prints **37.1%**. TY2023 is the same (37.2% computed, 37.1% printed). In TY2024 the acres give 37.5/56.7/5.8 and ODT prints 37.4/56.8/5.8. | The explainer says the rotation is "the most recent five-year average of crop acres harvested". From TY2022 the printed shares instead match an average of the five yearly percentages. TY2020 used the share of total acres. The method changed without notice. In TY2022 and TY2023, averaging the yearly percentages gives 5.4% wheat, but ODT prints 5.5%, apparently so the shares sum to 100%. |
| 2020 | Effective tax rate after the rollback | The TY2020 explainer (p.4) says 49.97 mills reduced by a 9.0% rollback gives **45.44 mills**. The next line uses **(.35 x 45.54)/1000**. Applying 9.0% to 49.97 gives **45.47**. | Three figures for one quantity. The tax additur rounds to 1.6% with any of them, so the 2020 values are unaffected. A fourth figure, 45.55, sits in this repository's `capitalization_rate.csv` for 2019; it came from another ODT table before the explainers were used. |
| 2026 | Corn base yield | Sec. D (p.3) says the budgets are computed "at a base yield equal to the lowest yield reported". The corn budget (p.16) uses **145 bu**. The lowest OSU corn yield in 2020–2026 is 140 bu, the 2026 budget's lowest is 154 bu, and the Olympic average of the seven low yields is 147 bu. The N amount at the base, **159.9 lb**, likewise matches none of these (the Olympic average of OSU's low-yield N is 167.2 lb). | Sets the corn base cost and the yield above which the additional cost applies. This repository's calculation comes out $5.28 high on 2026 corn base cost and can't reproduce ODT's figure from the budgets. |
| 2022 | Surface drainage conversion cost | TY2022 (p.5) uses **$445**. TY2021 and TY2023 use **$440**, and TY2023 says the 2020 Ohio Farm Custom Rates figure "has been retained". | Woodland values only. A one-off figure that disagrees with the stated source. |

## 2. Rounding and precision the explainers do not describe

**The capitalization rate is rounded before it is applied.** Since TY2021, the cap-rate block prints the rounded rate as though it were the computed result. In TY2021 the block's own lines sum to 0.0776 (0.0616 subtotal + 0.0160 additur), yet the result is printed as "0.0780 or 7.8%". TY2018–2020 printed the unrounded result (0.0798, 0.0802, 0.0794) and then also applied the rate rounded to one decimal place. Rounding raises or lowers every cropland value above the minimum:

| Tax year | Cap rate computed from ODT's inputs | Rate used | Effect on cropland values |
|---|---|---|---|
| 2020 | 0.0794 | 0.079 | +0.6% |
| 2021 | 0.0776 | 0.078 | −0.6% |
| 2022 | 0.0776 | 0.078 | −0.5% |
| 2023 | 0.0795 | 0.080 | −0.6% |
| 2024 | 0.0822 | 0.082 | +0.2% |
| 2025 | 0.0838 | 0.084 | −0.2% |
| 2026 | 0.0858 (0.0856 with the exact additur) | 0.086 | −0.2% (−0.4%) |

**Precision changes from year to year.**

- **Mortgage constant.** TY2020 and TY2022 compute it from the interest rate rounded to two decimals (5.69%, 5.55%). TY2023–2026 use the unrounded seven-year average (5.756%, 6.198%, 6.804%). In TY2025 the two coincide.
- **Sinking fund factor.** TY2021–2026 compute it from the unrounded 25-year equity average. TY2020's printed factor, 0.015001, matches neither the printed 7.36% (0.015012) nor the unrounded average 7.3552% (0.015022).
- **Tax additur.** Through TY2021 it is rounded to 1.6%. TY2022–2025 use six significant decimals (0.015516, 0.015323, 0.014261, 0.013943). TY2026 prints **0.0140** although its own formula, (0.35 × 39.42)/1000, gives **0.0138**.
- **Interest on operating capital.** Exhibit D (TY2026 p.14) shows only the corn budget's interest rate, and the crop budgets apply it to soybeans and wheat as well (6.02% in TY2025, 6.32% in TY2026), although OSU's soybean and wheat budgets carry their own rates. The explainer doesn't say so. The averaged rate is kept to hundredths of a percent.
- **Seed prices.** Through TY2024 the wheat and soybean seed prices per 1,000 seeds are rounded to cents before multiplying (wheat: 1,400 × $0.03 = $42.00 in every year 2021–2024). From TY2025 they carry a tenth of a cent (1,400 × $0.032 = $44.80 in TY2025 p.15, × $0.034 = $47.60 in TY2026), while Exhibit D still prints them to the cent. Soybeans are not consistent even before 2025: TY2021 uses $0.414 (170 × = $70.38) and TY2024 $0.418, but TY2022–2023 use $0.41.
- **Prices and costs.** Through TY2025, the sample calculation uses the rounded prices and costs printed in the tables. In TY2026 it uses unrounded figures: corn at $4.4873 rather than the printed $4.49, and wheat additional cost at $1.5925. A reader working from the published tables cannot reproduce ODT's 2026 sample value exactly.

## 3. Earlier years restated without explanation

- **Non-land costs.** The TY2022 cost table (p.3) restates earlier years without comment:
  - TY2020 base costs as $504.73 / $331.32 / $307.93 (corn, soybeans, wheat). The TY2020 values used $503.44 / $331.48 / $303.88.
  - TY2020 corn and soybean additional costs as $1.40 and $0.88, against $1.38 and $0.89 used.
  - TY2021 soybean and wheat base costs as $323.11 and $284.98, against $322.85 and $284.91 used.
- **TY2021 soybean base cost in later tables.** The TY2022–2024 comparison tables give it as **$323.17**, yet the TY2024 Sec. D table still prints **$322.85**. The year-over-year differences in those comparison tables are computed from $323.17.
- **Farm Credit Services rates.** The 2021 rate is **4.42%** in TY2021 Exhibit E (p.14) and **4.27%** from TY2022 on. The 2024 rate is **8.36%** in TY2024 Exhibit E (p.18) and **8.55%** from TY2025 on. Neither revision is noted. Both enter later years' Olympic averages.
- **USDA equity rates.** Exhibit E's equity series changes every year. For example, the 2019 rate is 2.68 (TY2021), 2.53 (TY2022), 2.54 (TY2023), 2.59 (TY2024), then 1.95 (TY2025). These probably reflect USDA data revisions, but the explainers do not say so or give a data vintage beyond a release date.

## 4. Typographical errors

| Tax year | Page | Printed | Should be |
|---|---|---|---|
| 2020 | 4 | "annual debt service of 0.75937" | 0.075937 (the line's own result, 0.0607, implies it) |
| 2021 | 4 | "annual debt service of 0.74259" | 0.074259 |
| 2021 | 4 | "equity yield rate of 0.721" | 0.0721 |
| 2025 | 4 | "reduces this rate further to 39.83 mills … (0.35 x 39.84)/1000" | One figure; the additur used (0.013943) implies 39.84 |
| 2024 | 6 | "updated from $1,000 to $,4,476" | $4,476 |
| 2025 | 5 | "updated from $4,476 to $,4,583" | $4,583 |
| 2022 | 25 | Comparison of inputs: cap-rate difference 2019–2022 "(0.02)" | (0.20): 7.8% − 8.0% |
| 2026 | 27 | Comparison of inputs: wheat additional-cost difference 2025–2026 "$0.10" | $0.11 using the $1.62 in the same table ($0.08 using the $1.59 actually applied) |
| 2026 | 19 | Exhibit E footnote on the interest rate: "To calculate the weighted average price…" | Wording copied from the crop-price section; the interest rate is not a weighted average price |
| 2020 | 3 | "in 2019, a minimum value of $350 is used" | 2020 |
| 2020 | 6 | Exhibit A: "for use in TY 2019 CAUV land values" | TY 2020 |
| 2026 | 2 | "in 2025, a minimum value of $350 is used" | 2026 |

## How this repository handles them

[0-data/odt/odt_values_used.csv](0-data/odt/odt_values_used.csv) and [0-data/cap_rate/capitalization_rate.csv](0-data/cap_rate/capitalization_rate.csv) record the value ODT actually applied in each year's calculation, and the sample calculation is used to decide where tables disagree. Earlier years keep the values as first published, not ODT's later restatements. Revised FCS rates are the exception: they use the latest published figure, because ODT's later averages are built from it. [0-data/odt/odt_values_sources.csv](0-data/odt/odt_values_sources.csv) gives the PDF page for every value from tax year 2021 on (and for the 2020 mills and tax additur), and [0-data/odt/odt_values_notes.md](0-data/odt/odt_values_notes.md) explains each judgment call.

Please add to this page when a new explainer is published.

## TODO: OCR and review the scanned explainers

The 2009–2017 explainers in `0-data/odt/explainers/` have no text layer, and the 2018 and 2019 ones have a poor one (for example "$346 .26" and ".0_1~5~1"). The plan:

1. **Digitize.** Run the PDFs through OCR (for example `ocrmypdf` with Tesseract, which are not installed yet). Keep the originals unchanged and write searchable copies and plain-text extracts next to them, such as `0-data/odt/explainers/ocr/`. Check OCR'd numbers against the page images, since misread digits would look like ODT errors.
2. **Review.** Apply the checks used for 2018–2026 to each year:
   - recompute the cap-rate block (mortgage constant, sinking fund factor, mills × rollback, additur, subtotals);
   - recompute the Exhibit A yield averages, the Exhibit B rotation shares and the Exhibit C weighted Olympic prices;
   - compare the summary tables with the crop budgets, the sample calculation and the comparison of inputs;
   - compare each year's "previous years" columns with what those years originally published.
3. **Cross-check the repository.** Compare the 2009–2019 rows of `odt_values_used.csv` and `capitalization_rate.csv` with the OCR'd explainers, cite pages in `odt_values_sources.csv`, and list every discrepancy here. Those rows were originally entered from other ODT tables.
