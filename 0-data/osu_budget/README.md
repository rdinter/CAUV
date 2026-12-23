# The Ohio State University Extension Budget Items

The intent behind the current methodology for ODT's calculation of non-land costs in the CAUV formula is to account for any costs related to the operation of farmland that is not related to purchasing the land itself or the landowner's time. Effectively this means that from the budget reports for each crop, the ODT will omit the land cost and management cost from the extension office budgets and construct the costs based on a 7 year Olympic average for each component.

There are a total of 137 different items for the corn, soybeans, and wheat costs. They have been grouped into 4 different categories (finances, fixed costs, production, and variable cost). There are also 20 different items which fit under each of the various categories. And there are then different levels for each item, the levels refer to either the production level (low, medium, or high) or the cost of an item.

Budget excel files are organized where they have a low, medium, and high yield value for each crop and are generally the furthest right columns for each data item. There are subtle changes form year to year in terms of where the items are ordered as well as what the category stands for. Because of this, it is near impossible to automate the process of maintaining historical values for the budget cost.

The [`osu_budgets - R.csv`](osu_budgets - R.csv) file is how I have organized historical budget data for corn, soybeans, and wheat. The variables in my formatted:

- `year` - the year of a budget
- `category` - see below.
- `item` - see below.
- `crop` - either corn, soybeans, or wheat.
- `level` - helps define the unit of observation and is either coded cost, l1_low, l2_med, or l3_high. The l1 is done to keep alphabetical order in sorting but they represent the value associated with a low-med-high scenario for yields of a crop. The cost category does not vary for different yields.
- `val` - value indicated on the budget for the particular item.
- `id` - concatenated category-item-crop-level to create a unique id for each year.

And lastly, here are the category-item combinations and descriptions (useful for inputting new values from OSU budgets):

- `finances` - category related to financing operations for variable costs, these values do not vary across yields and and found in approximately the middle of the excel file (in terms of rows and columns).
    - `interest` - the current interest rate on operation of capital, should be a percentage and the same across all crops.
    - `months` - current repayment period for operations, these will likely be different across crops.
- `fixed costs` - category in the budgets related to fixed cost of operation for a crop, should be on the lower end of the excel file. All categories are used except for the management charge and land charge.
    - `fixed_miscellaneous` - started in 2015 budgets, typically the last item in the fixed costs. Includes marketing, farm insurance, dues and professional fees, supplies, utilities, soil tests, small tools, software/hardware, business use of vehicle, transport of supplies/equipment, etc.
    - `labor` - usually first item under fixed costs and is a combination of hours and the prevailing wage rate. Use the average of all the yield levels, although they should all be equal.
    - `machine` - titled the "Mach. And Equip. Charge" and usually in the middle of fixed costs. All yields should be equal, so use the average. There was a large-scale change in 2018 which dramatically lowered this value, for 2018 and beyond this category must be a combination of `machine_new` and `hired_custom_work` for consistency.
    - `machine_new` - only tracked beginning in 2018, this is the actual value for "Mach. And Equip. Charge" after the new tracking of the category.
- `production` - top of the budgets, these are related to the agronomic issues for each crop. Actually placed under the variable costs section.
    - `seed` - usually the first item under the variable cost, should be the amount of seeds used for the various levels of yields and technically match the yield values.
    - `yield` - these are the high-medium-low values for yields in the budgets. The values are always found at the top right of the excel files in order of low to high.
- `variable cost` - close enough to the first section of each excel file for most of these items.
    - `chemicals` - cost of all chemicals related to the production of each crop, these are typically fixed values but if not take the average across the yield values.
    - `crop_insurance` - crop insurance which depends on the expected yields for each crop and will vary across the different levels.
    - `drying` - only corn needs drying, but the cost value needs to be converted into cent per bushel.
    - `fuel_oil_grease` - in about the middle of each variable cost section, but it usually doesn't vary across yield levels.
    - `hired_custom_work` - began in 2018 split of how the budgets were calculated, should be documented across the different production levels but the average should be used to add onto the `machine` category in fixed costs.
    - `k2o` - fertilizer cost is documented as per pound, this should be a column within the category. There should also be different levels in terms of how much fertilizer should be sued, which are to the left of the cost and should be inputted into the low-med-high categories.
    - `lime` - both cost and production units should be used here, although in the situation where there is only one production unit used it should be applied to low-med-high equally.
    - `n` - stands for nitrogen and is used in corn and wheat production (not soybeans). Cost and the production levels are recorded for this and the cost may differ across crops. Cost is in a per-pound cost at the middle right while the production levels are to the left of this value.
    - `p2o5` - cost and the production levels are recorded for this and the cost may differ across crops. Cost is in a per-pound cost at the middle right while the production levels are to the left of this value.
    - `repairs` - should usually be equal across all yields but if not, then the average should be used.
    - `seed` - cost of seed, which is usually the first row in variable costs and in the middle. Corn is per 1,000.
    - `trucking` - category changed in 2018 to be called "Hauling" which includes a per bushel cost that should be used. Prior to 2017, this value needed to be calculated by taking the total cost for low production divided by the yields for the low production yield.
    - `variable_miscellaneous` - usually one of the last line items for this category, it varies across yield levels and is expressed as a cost. It should be recorded as so too.





## Budgets for 2022–2026 (added December 2026)

The 2022–2026 rows were read from OSU's own spreadsheets with [`extract_osu_budget.R`](extract_osu_budget.R), which finds each line by its label rather than by cell position. The spreadsheets are on the Farm Office's [enterprise budgets page](https://farmoffice.osu.edu/farm-management/enterprise-budgets), and in December 2026 both the page and the files downloaded with ordinary scripted requests. Copies are in `raw/<crop>/consistent/` as `<crop>-<year>.xlsx`:

| Year | Corn | Soybeans | Wheat |
|---|---|---|---|
| 2021 (final, raw file only) | `corn-con2021 May19.xlsx` | `soy-rr-no2021 May19.xlsx` | `wheat-con 2021 May19.xlsx` |
| 2022 | `corn-con2022 May16.xlsx` | `soy-rr-no2022 May16.xlsx` | `wheat-con 2022 Oct31 May16.xlsx` |
| 2023 | `corn-con2023 Final.xlsx` | `soy-rr-no2023 Final.xlsx` | `wheat-con 2023 Final.xlsx` |
| 2024 | `corn-con2024 May8_0.xlsx` | `soy-rr-no2024 May8.xlsx` | `wheat-con 2024 Oct31 May8.xlsx` |
| 2025 | `corn-con2025 May14_0.xlsx` | `soy-no2025 May14_0.xlsx` | `wheat-con 2025 May14_1.xlsx` |
| 2026 | `corn-con2026 May27.xlsx` | `soy-con2026 May27.xlsx` | `wheat-con 2026 May27.xlsx` |

Corn and wheat are conservation tillage and soybeans no-till, as before. For 2026, OSU published only a conservation-tillage soybean budget. ODT's 2026 explainer still labels its soybean budget "No-Tillage", but its 2026 soybean figures match this file.

How each line was recorded, beyond the rules above:

- Values are kept to 4 decimals instead of being rounded by hand.
- `machine` = `machine_new` + the average `hired_custom_work`, following the 2018 rule.
- `chemicals` is the sum of the herbicide, insecticide and fungicide lines.
- `drying` is the cents-per-bushel-per-point figure (0.047 in 2022), as in earlier years. ODT uses the same number as its drying cost per bushel.
- `labor` is the per-acre labor charge.
- In 2026, OSU's fuel and repairs differ slightly between yield levels. They were recorded as given.
- 2026 lime is $44.50 a ton (it was $25 in every earlier year).

### Check against ODT

Each ODT explainer's Exhibit D lists the per-unit costs ODT took from each of the seven budget years. The tax-year-2026 tables cover budget years 2020–2026. Rounded to cents, the extracted 2021–2026 values match them in every line except these:

| Budget year | Item | ODT | OSU spreadsheet | Row in the CSV |
|---|---|---|---|---|
| 2022 | soybean machinery | $62.16 | $62.16 + $7.00 custom work | $69.16 (2018 rule) |
| 2025 | wheat chemicals | $11.50 | $11.00 | $11.00 |
| 2026 | corn and soybean labor | $50.88, $32.56 | $49.52, $31.20 | spreadsheet |
| 2026 | machinery (corn, soybeans, wheat) | $156.11, $141.84, $118.84 | $154.53, $140.26, $118.05 | spreadsheet |

ODT left the custom work out of 2022 soybean machinery only. It included custom work for corn and wheat, and for soybeans in other years. The 2026 labor and machinery figures are the highest of their seven years, so the Olympic average drops them and they don't change ODT's 2026 costs. ODT probably used a slightly different revision of the 2026 corn and soybean sheets.

**The existing 2021 rows are from OSU's preliminary 2021 budget** (`*-2021-first.xlsx`). ODT used the final May 19 version, and 92 of the 147 values differ. Examples are corn N at $0.27 against $0.375 a pound, and corn crop insurance at $11–15 against $19–26. The 2021 rows were left unchanged. `raw/*/consistent/*-2021.xlsx` holds the final version, and `extract_osu_budget.R 2021` reads it.

`2-calc/2-calc-nonland.R` runs unchanged on the updated CSV. Here is how close its expected base cost per acre comes to ODT's published base cost (calculated − ODT):

| Tax year | Corn, CSV as is | Soybeans, CSV as is | Wheat, CSV as is | Corn, final 2021 | Soybeans, final 2021 | Wheat, final 2021 |
|---|---|---|---|---|---|---|
| 2022 | −7.08 | −3.38 | −4.41 | −0.32 | +1.48 | −0.64 |
| 2023 | −8.32 | −3.76 | −3.46 | −0.22 | +1.16 | +0.09 |
| 2024 | −8.05 | −2.57 | −1.76 | +0.68 | +2.30 | +0.55 |
| 2025 | −8.64 | −3.18 | −4.85 | +0.08 | +1.22 | −2.52 |
| 2026 | −3.61 | −4.18 | −8.38 | +5.00 | −0.35 | −6.15 |

With the final 2021 budget, the 2022–2025 soybean gap of about +$1.40 is ODT's omission of the 2022 custom work: $7 spread over the five averaged years. The remaining gaps come from how `2-calc-nonland.R` computes costs, not from the budget rows:

- The 7-year averages are rounded to cents, so the interest rate becomes 6%. ODT used 6.32% in 2026.
- `fixed_miscellaneous` still uses the 6-year rolling mean it needed when the item was new, where ODT uses the Olympic average. For 2026 corn, that's $22.72 against ODT's $22.16.
- ODT's fertilizer amounts at the base yield are lower than the Olympic average of OSU's low-yield rates. For 2026 corn N, it's 159.9 lb against 167.2 lb. That gap is worth about $4 of the 2026 corn difference.
- Base yields match ODT except corn in 2022 (136 against 137) and 2026 (147 against 145). With the CSV as is, soybeans also run 1 bushel low in 2022–2025.

Add-on costs per bushel for 2022–2026 come within these amounts of ODT's. With the CSV as is: corn $0.07, soybeans $0.11 and wheat $0.08. With the final 2021 budget: corn $0.06, soybeans $0.05 and wheat $0.10. Wheat was already off by up to $0.08 in 2018–2021.
