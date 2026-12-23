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
| 2022 | soybean machinery | $62.16 | $62.16 + $7.00 custom work | $62.16 (ODT) |
| 2025 | wheat chemicals | $11.50 | $11.00 | $11.50 (ODT) |
| 2026 | corn and soybean labor | $50.88, $32.56 | $49.52, $31.20 | spreadsheet |
| 2026 | machinery (corn, soybeans, wheat) | $156.11, $141.84, $118.84 | $154.53, $140.26, $118.05 | spreadsheet |

Where ODT and the spreadsheet disagree on a 2022–2025 line, the CSV follows ODT, since the goal is to reproduce ODT's values; the OSU figure is the one in the table above. ODT left the custom work out of 2022 soybean machinery only (the `hired_custom_work` rows still record OSU's $7). It included custom work for corn and wheat, and for soybeans in other years. The 2026 labor and machinery figures are the highest of their seven years, so the Olympic average drops them and they don't change ODT's 2026 costs. ODT probably used a slightly different revision of the 2026 corn and soybean sheets.

**The 2021 rows are OSU's final 2021 budget** (May 19, `raw/*/consistent/*-2021.xlsx`, read by `extract_osu_budget.R 2021`), which is the version ODT used. They replaced rows from OSU's preliminary budget (`*-2021-first.xlsx`), in which 92 of the 147 values differed; for example, corn N was $0.27 instead of $0.375 a pound.

Here is how close `2-calc/2-calc-nonland.R` comes to ODT's published base cost per acre (calculated − ODT), with the current CSV:

| Tax year | Corn | Soybeans | Wheat |
|---|---|---|---|
| 2015 | +0.15 | +1.07 | −0.67 |
| 2016 | +0.19 | +0.03 | −0.85 |
| 2017 | +0.41 | −0.39 | −0.34 |
| 2018 | +1.57 | +0.08 | +0.22 |
| 2019 | −0.08 | +0.03 | −0.75 |
| 2020 | 0.00 | +0.03 | +0.20 |
| 2021 | +0.10 | −0.24 | −0.55 |
| 2022 | +0.11 | +0.24 | −0.76 |
| 2023 | +0.06 | −0.20 | −0.56 |
| 2024 | +0.09 | +0.50 | +0.60 |
| 2025 | −0.01 | −0.09 | +1.33 |
| 2026 | +5.28 | −0.08 | −0.57 |

Getting this close took four changes to how `2-calc-nonland.R` follows ODT's Exhibit D (December 2026):

- **One interest rate.** ODT applies the corn budget's interest rate to all three crops.
- **Interest not rounded to cents.** The averaged rate is kept to hundredths of a percent (6.32% in 2026), not rounded to 6%.
- **Fixed miscellaneous.** It uses the 7-year Olympic average from tax year 2021, when seven years of it exist (wheat has no 2015 value, so its 2021 figure stays the 6-year mean).
- **Seed prices** per 1,000 seeds are rounded to cents through tax year 2024 and to tenths of a cent from 2025, as ODT does (wheat seed: 1,400 × $0.03 through 2024, then 1,400 × $0.032 and $0.034).

**Low yields keep OSU's decimals.** The CSV used to store 2013–2020 low yields as whole bushels (corn 2018: 133 for OSU's 133.3). They now hold OSU's figures, and `2-calc-nonland.R` applies ODT's recording: corn to OSU's decimals, soybeans and wheat in whole bushels through tax year 2021, and for 2017 wheat OSU's 2016 yields (58/73/88, as Exhibit D prints them; OSU's 2017 budget has 59/73.7/88.4). The Olympic average is then rounded half up. This fixed the 2022 corn base yield and the 2019–2021 wheat base yields (58, not 59).

**2011 lacks one budget year.** ODT's 2011 figures average the 2004–2010 budgets, and the CSV starts in 2005, so 2011 costs are $7–$12 off and its corn and soybean base yields miss by 2 and 1 bushels. 2011 doesn't feed the projections.

The CSV's 2020 wheat variable miscellaneous was also corrected from $10.70 (the fixed miscellaneous figure) to $3.00, as in OSU's 2020 sheet and ODT's 2025 table.

**Corn 2026 is the one gap left** (+$5.28). ODT's base yield is 145 bushels, where the Olympic average of OSU's low-yield levels gives 147. ODT's fertilizer amounts at that base are also lower: 159.9 lb of N against 167.2 lb. Neither follows from the budget rows, and ODT's 2026 explainer doesn't say how it got them, so `3-projection.R` still shifts projected corn costs by the 2026 gap (wheat and soybeans are now shifted by under $0.60). Every other base yield from 2012 to 2026 matches ODT (2011 needs the 2004 budgets, which the CSV doesn't have).

Add-on costs per bushel for 2022–2026 come within these amounts of ODT's. With the CSV as is: corn $0.07, soybeans $0.11 and wheat $0.08. With the final 2021 budget: corn $0.06, soybeans $0.05 and wheat $0.10. Wheat was already off by up to $0.08 in 2018–2021.
