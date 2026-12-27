# ODT official values: sources and notes (tax years 2021–2026)

Errors and inconsistencies found in ODT's explainers are collected on [the errata page](../../errata.md).

Tax years 2021–2026 in `odt_values_used.csv` and the ODT columns of `../cap_rate/capitalization_rate.csv` come from the explainer PDFs in `explainers/`. `odt_values_sources.csv` lists every value (plus the 2020 mills and additur) with its PDF, its page (the PDF page number, not the printed one), and the text as printed there.

## How the file is made

`../0-odt-values.R` writes `odt_values_used.csv`. ODT prints each figure in several places: the tables of Sections A to D, the exhibits, and the sample calculations, which a later explainer repeats. The script reads all of them, lists them in `odt_values_readings.csv`, and stops if they disagree. The choices made where they do, and the few figures that can't be read, are in `odt_values_by_hand.csv`.

Until December 2026 the file was typed in by hand. The script gives the same values for every year from 2009 to 2026. It corrected two earlier rows, which aren't used in any calculation:

- 2006 and 2007 yields had been rounded to whole bushels. They now have one decimal, like the other years.
- The 2007 rotation was the one for sloping soils (37% soybeans, 13% hay). It is now the one for flat soils (45% and 5%), as in 2006, 2008 and 2009.

`odt_values_sources.csv` was written by hand for the same figures and for the ODT columns of `../cap_rate/capitalization_rate.csv`, which are still entered by hand. The script doesn't update it.

## Column mapping

The mapping follows the 2019 and 2020 rows and their PDFs.

| Column | Where in "Explanation of YYYY calculations.pdf" |
|---|---|
| `*_yield_odt` | Sec. A table, TY YYYY column (10-year average; same as the Exhibit A average) |
| `*_rotate_odt` | Sec. B sentence "x% corn, y% beans, z% wheat" (same as the Exhibit B five-year average) |
| `*_price_odt` | Sec. C table (after the 5% management allowance; same as Exhibit C) |
| `*_cost_odt`, `*_cost_add_odt`, `*_base_odt` | Sec. D table (base cost, additional cost per unit, base yield); checked against budgets D-1 to D-3 and the sample calculation |
| `cap_rate_odt` (both files) | Sec. E "Capitalization Rate … or x%", rounded value used in the sample calculation |
| `interest_rate_odt`, `equity_rate_odt` | Sec. E Farm Credit Services rate and 25-year equity rate |
| `mortgage_pct_odt`, `mortgage_years_odt`, `sinking_years_odt` | Sec. E (80% loan, 25-year loan, equity buildup over 25 years) |
| `tax_additur_odt` | Sec. E "Tax Additur Adjustment" line in **that** tax year's formula |
| `mills_post_reduction_odt`, `rollback_odt`, `mills_post_rollback_odt` | Row Y comes from the **TY Y+1** explainer ("… mills for tax year Y"). The TY2015 PDF (49.58 mills for TY2014 into row 2014) and the TY2018 PDF (49.89 mills for TY2017 into row 2017) confirm this. Row 2020 comes from the TY2021 explainer (p.4). Row 2026 stays NA until the TY2027 explainer comes out. |
| `interest_rate_25_odt` | Exhibit E annual FCS rate for calendar year Y. Where ODT later revised a rate, the latest published value is used (see below). |

`equity_rate_usda_odt`, `equity_rate_bankrate` and `interest_rate_15_odt` stay NA from 2021 on, as they already were for 2018–2020. ODT revises its equity series every year, so Exhibit E of the latest PDF is the reference for those values.

## Values that need a judgment call

- **TY2020 row.** The mills (49.11, 8.8% rollback, 44.80 after the rollback, all from the TY2021 PDF p.4) and the 0.016 additur (TY2020 PDF p.4) were blank because they were not yet available at the last update. They are now filled in.
- **TY2020 cap rate in `odt_values_used.csv`: corrected from 0.08 to 0.079.** The TY2020 explainer (Sec. E) gives "0.0794 or 7.9%", and `capitalization_rate.csv` already had 0.079. With 0.08 the formula reproduces 59% of ODT's published 2020 soil values; with 0.079 it reproduces all of them (`tests/validate-odt.R`). Apart from this correction, the 2009–2020 values are unchanged.
- **TY2024 soybean and wheat base yields:** 44 and 60. The Sec. D table (p.4) prints 43 and 59 bu. The soybean and wheat budgets (pp.16–17) and the sample calculation (p.19) use 44 and 60, and the sample value reproduces with them.
- **TY2026 wheat additional cost:** \$1.62, from the wheat budget (p.18) and the comparison table (p.27), which include \$0.03/bu for repairs. The Sec. D table (p.4) and the sample calculation (p.20, \$84.40 / 53 bu = \$1.5925) use \$1.59. ODT's published 2026 soil table reproduces only with \$1.62 and the rounded printed prices, not with \$1.59 (see `tests/validate-odt.R`). So the sample calculation does not match the values ODT actually published.
- **TY2021 soybean base cost:** \$322.85 as published in TY2021 (pp.3, 12). Later PDFs restate TY2021 as \$323.11 (TY2022 Sec. D) or \$323.17 (TY2022–2024 comparison tables). TY2022 also restates TY2020 corn as \$504.73 against \$503.44 used in 2020. The as-published values are kept.
- **Revised FCS rates.** 2021 was first printed as 4.42% (TY2021) and became 4.27% from TY2022 on. 2024 was first printed as 8.36% (TY2024) and became 8.55% from TY2025 on. The CSV uses 4.27% and 8.55%, which are the figures ODT's later Olympic averages use.
- **TY2026 tax additur:** printed as 0.0140, although (0.35 × 39.42)/1000 = 0.0138. Either value gives the 8.6% rate. The CSV keeps ODT's 0.0140 for 2026; the projections use 0.0138 (`2-calc/2-calc-caprate.R`).
- **Typos in the PDFs** (for example, the TY2021 equity yield printed as ".721") are listed on the [errata page](../../errata.md) and were not used.

## Check

With these rows, the Millgrove silt loam sample calculation (PI 100; 1984 yields 144/52/64) reproduces ODT's total rotational net return and unadjusted value to the cent for TY2021–2025. For TY2026 the result differs from ODT's \$377.87, because the 2026 sample alone uses unrounded prices (\$4.4873, \$11.1147, \$5.525) and a \$1.5925 wheat add-on cost. The published 2026 soil table uses the rounded printed figures.

## Changes to the formula since the 2017 reform (H.B. 49)

The core cropland formula has not changed. It still uses 10-year average yields indexed to 1984, a 5-year average rotation, Olympic 5-of-7 weighted prices with a 5% management allowance, Olympic 5-of-7 OSU budget costs, and a mortgage-equity cap rate (80/20, 25-year loan, 25-year USDA equity average, 25-year equity buildup, tax additur). The \$350 cropland minimum is also unchanged. The changes are:

1. **The tax additur is no longer rounded** (TY2022 on). Up to TY2021 it was rounded to 1.6%. From TY2022 the exact value enters the formula (0.015516, 0.015323, 0.014261, 0.013943, 0.0140). It has also fallen from 1.6% to 1.4%, because effective agricultural mills fell from 49.11 (TY2020) to 43.07 (TY2025). Most of the drop came in TY2023 (47.90 to 44.58).
2. **The FCS interest-rate averaging is described explicitly as Olympic** (TY2021 on): seven years, dropping the highest and lowest. The TY2020 rate (5.69%) already equals that calculation, so only the description changed.
3. **The 2026 sample calculation differs from the tables.** The sample uses unrounded prices and a \$1.59 wheat add-on cost, but the published soil values use the rounded prices and \$1.62. The budgets now also show a per-bushel repairs cost.
4. **Woodland conversion costs** (affects the woodland column only):
   - Clearing was \$1,000 through TY2023. It became \$4,476 in TY2024 (the 2017 Ohio Forestry Association survey, \$3,659.65, inflated by the GDP deflator) and \$4,583 in TY2025. In TY2026 a new average of thirteen jobs, from Ohio Forestry Association and Ohio Farm Bureau members, set it at \$3,738, with no inflation added.
   - Tile drainage went from \$890 (TY2021–2023) to \$1,030 (TY2024, the 2020 OSU custom rate inflated) and then \$1,060 (TY2025–2026).
   - Surface drainage went from \$440–445 to \$520 (TY2024) and then \$530.
5. **Permanent pasture** (TY2026, "Revised Final Values", July 29, 2026, Sec. H): permanent pasture is now valued from the **woodland** column, with a \$230 minimum. Before TY2026 the explainers said pasture "should be valued as cropland".
6. **Wording of the reform section.** The H.B. 49 "Formula Changes" section says the phase-in was completed with TY2022. The TY2025 and TY2026 PDFs drop that section and are restyled.
