# The Ohio State University Extension Budget Items

The intent behind the current methodology for ODT's calculation of non-land costs in the CAUV formula is to account for any costs related to the operation of farmland that is not related to purchasing the land itself or the landowner's time. Effectively this means that from the budget reports for each crop, the ODT will omit the land cost and management cost from the extension office budgets and construct the costs based on a 7 year Olympic average for each component.

There are a total of 137 different items for the corn, soybeans, and wheat costs. They have been grouped into 4 different categories (finances, fixed costs, production, and variable cost). There are also 20 different items which fit under each of the various categories. And there are then different levels for each item, the levels refer to either the production level (low, medium, or high) or the cost of an item.

Budget excel files are organized where they have a low, medium, and high yield value for each crop and are generally the furthest right columns for each data item. Items move up and down from year to year and some are renamed, so [`../0-osu-budgets.R`](../0-osu-budgets.R) finds each row by its label rather than by its cell position (see below).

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





## How the CSV is built (December 2026)

`osu_budgets - R.csv` is written by [`0-data/0-osu-budgets.R`](../0-osu-budgets.R); run it from the repository root. Don't edit the CSV by hand. The script:

1. **files**: lists OSU's final corn, soybean and wheat budget for each year in `budget_files`.
2. **download**: fetches any of them missing from `raw/<crop>/consistent/<crop>-<year>.xls(x)`, and records which OSU file each copy is in `osu_budgets - downloads.csv`. If you change a file name in `budget_files`, the script downloads the new file over the old copy. Every budget OSU has posted since 2003 is still on the Farm Office server (`https://farmoffice.osu.edu/sites/aglaw/files/site-library/farmmgtpdf/enterprisebudgets/<file>`).
3. **read**: reads every spreadsheet with `read_budget()`, which finds the header row ("ITEM" … "PRICE PER"), the yield row and each cost item by label.
4. **odt**: applies the places where ODT's explainers show it used something other than OSU's final budget (below).
5. **write**: writes the CSV, values kept to 4 decimals.

**To add a new year**, add a row to `budget_files` with the file names of that year's final budgets, from the [enterprise budgets page](https://farmoffice.osu.edu/farm-management/enterprise-budgets), and rerun the script. Then compare the new year with Exhibit D of the next ODT explainer, and record any difference in the adjustments file.

### Which version of a budget

OSU revises each year's budgets: a first estimate in the fall before the crop year, updates during planting season, and a final version, usually in May. **ODT uses the final version**, so `budget_files` lists only finals and only finals go into `osu_budgets - R.csv`. For example, the 2021 first estimate had corn N at \$0.27 a pound, against \$0.375 in the final.

### Estimates

The earlier versions are listed in `estimate_files` in the same script and written to [`osu_budgets - estimates.csv`](osu_budgets%20-%20estimates.csv), with a `version` and `released` column. They are saved in `raw/` as `<crop>-<year>-<version>.xlsx`. The 2018–2021 first estimates were downloaded before the script existed, and some of their file names on OSU's server aren't known, so the script reads the copies in `raw/`. The 2022, 2023, 2025 and 2026 versions were added in December 2026, using file names from old copies of OSU's page in the [Internet Archive](https://web.archive.org/). Two are missing: the first 2022 version, which OSU's server refuses, and any early 2024 version. Add a row when OSU posts a new version; its file names are on the [enterprise budgets page](https://farmoffice.osu.edu/farm-management/enterprise-budgets) until the final replaces them.

`2-calc/2-calc-nonland.R` uses the newest estimate for any budget year that has no final yet, in place of repeating the latest final. In December 2026 that is OSU's first estimate of the 2027 budgets (December 10), which raises fuel, oil and grease by \$7–\$12 an acre, repairs by \$2.24 and the P2O5 price from \$0.82 to \$0.94 a pound. When OSU posts its final 2027 budgets, add them to `budget_files` and the estimate is no longer used.

How much does a first estimate help? Swapping each year's first estimate in for its final and recomputing that tax year's base cost per acre, against repeating the previous year's final instead (calculated − final-based):

| Tax year | Corn: estimate | Corn: repeat | Soybeans: estimate | Soybeans: repeat | Wheat: estimate | Wheat: repeat |
|---|---|---|---|---|---|---|
| 2018 | +8.95 | +8.73 | +4.23 | +4.23 | +5.80 | +4.34 |
| 2019 | −1.40 | −2.26 | −0.40 | −1.28 | +0.18 | −1.42 |
| 2020 | +0.80 | −1.28 | +1.23 | −0.04 | +3.42 | +2.76 |
| 2021 | −4.61 | −5.32 | −3.27 | −4.01 | −3.58 | −3.24 |

Over these four years the estimate is a little closer for corn and soybeans (mean absolute gap \$3.94 and \$2.28, against \$4.40 and \$2.39) and a little further for wheat (\$3.25 against \$2.94). Either way, a budget year that isn't final yet can move a tax year's base cost by several dollars an acre. The effect on a projection is larger in later years, because the estimate also stands in for the budget years after it.

The budgets are conservation-tillage corn and wheat and no-till Roundup Ready soybeans. Where ODT's explainers show it used a different sheet, the script follows ODT: 2003 corn is conventional tillage, 2003 and 2005 soybeans are conservation tillage, and 2026 soybeans are conservation tillage (OSU published no no-till sheet that year; ODT's 2026 explainer still says "No-Tillage", but its figures match this file).

| Year | Corn | Soybeans | Wheat |
|---|---|---|---|
| 2003 | `corn-conv.xls` | `soy-con(1).xls` | `wheat(1).xls` |
| 2005 | `corn-con.xls` | `soy-con.xls` | `wheat.xls` |
| 2006 | `corn-con-06Final.xls` | `soy-rr-no-06Final.xls` | `wheat-06Final.xls` |
| 2007 | `corn-con-07.xls` | `soy-rr-no-07.xls` | `wheat-07.xls` |
| 2008 | `corn-con08-NH3.xls` | `soy-rr-no08.xls` | `wheat08.xls` |
| 2009–2012 | `corn-con<year> …` | `soy-rr-no<year> …` | `wheat-con<year> …` |
| 2013–2017 | `cornproduction<year>.xlsx` | `soyrr<year>.xlsx` | `wheatproduction<year>.xlsx` |
| 2018–2026 | `corn-con<year> May<day>.xlsx` | `soy-rr-no<year> …` / `soy-con2026 May27.xlsx` | `wheat-con <year> …` |

The exact file names are in `budget_files`.

### How each line is recorded

- `chemicals` is the herbicide, fungicide and insecticide lines added together (one line before 2008).
- `trucking` is the low-yield cost divided by the low yield, which works whether OSU gives a per-bushel rate or not.
- `drying` is the price on the drying line (cents per bushel per point), which ODT uses as its drying cost per bushel.
- `machine` is "Mach. & Equip." plus the average `hired_custom_work` from 2018 on, when OSU split the line.
- Low yields keep OSU's decimals (corn 2018 is 133.3). `2-calc-nonland.R` applies ODT's own recording rules to them.
- In 2026, OSU's fuel and repairs differ slightly between yield levels. They are recorded as given.

### Where the CSV follows ODT instead of OSU

The goal is to reproduce ODT's numbers, so the **odt** section of the script makes these changes:

- **2004.** OSU published no field-crop budgets for 2004 (none are on the server or in the Wayback Machine). ODT's exhibits give 2004 the same values as 2003, apart from corn drying, so 2004 is a copy of 2003.
- **2003–2005 whole dollars.** ODT rounded these years' per-acre chemical, crop insurance, fuel, machinery and repair costs to whole dollars, halves up (2005 corn fuel is \$9.00 in ODT's exhibits and \$8.71 in OSU's budget). Labor isn't rounded.
- **[`osu_budgets - odt adjustments.csv`](osu_budgets%20-%20odt%20adjustments.csv)** lists every other value taken from ODT's exhibits, with OSU's figure (`osu`) and the exhibit it came from (`source`). These are mostly cases where ODT used an earlier version of a budget: 2008 crop insurance, 2016 and 2017 wheat, 2018 wheat repairs, 2022 soybean machinery (without custom work) and 2025 wheat chemicals. They also include 2008 soybean K2O (an outdated amount that ODT apparently left in, inferred from its TY2011–2014 soybean sheets), 2004–2007 corn drying and the 2003/2004 seed rows. From TY2010, ODT entered OSU's drying cost for each of the 2005–2008 budgets one year too early ([errata.md](../../errata.md)); its TY2009 table has them under the right years.

Two differences are left as OSU has them, because the Olympic average drops them: 2026 corn and soybean labor (\$50.88 and \$32.56 in ODT, \$49.52 and \$31.20 in OSU) and 2026 machinery for all three crops. ODT probably used a slightly different revision of the 2026 sheets.

The rebuilt CSV differs from the hand-entered one it replaces in 842 of the 2,382 rows they share. Most differences are tiny, mainly because the old file was rounded: 191 are over 1% and 104 over 5%. The largest group is **budget year 2021** (50 of those 104). The old file held OSU's first estimate for 2021, and the new one holds the final budget: corn N is \$0.375 a pound instead of \$0.27, for example, and corn crop insurance at the low yield is \$19 an acre instead of \$11. Budget year 2021 is in the averages through tax year 2027.

The rebuilt CSV also fixes these entry errors: 2020 wheat variable miscellaneous (\$10.70 for \$3.00), 2005 miscellaneous, 2006 machinery (it held the 2007 figure), 2006 corn repairs (\$10.27 for \$10.72), 2015 soybean P2O5 at medium yield, 2018 soybean P2O5 at high yield and the 2019 wheat high yield (89 for 90.4). The 2002 rows are gone; no tax year from 2010 on uses them, and OSU's 2002 budgets aren't on the server.

## ODT's rules in `2-calc-nonland.R`

ODT's explainers print the per-unit values it took from each budget (Exhibit D) and a budget sheet for each crop (Exhibits D-1 to D-3). Reproducing them takes these rules, on top of the 7-year Olympic average:

- **One interest rate**, the corn budget's, for all three crops. The average is kept to hundredths of a percent (6.32% in 2026).
- **Interest base.** Through tax year 2017, the rate × months/12, unrounded, on the whole variable-cost subtotal. From 2018, the rate rounded to a tenth of a percent, on variable costs except drying, hauling and crop insurance.
- **Crop insurance** at the low (base) yield through tax year 2015, at the middle yield from 2016. None before tax year 2012 ("For 2012, crop insurance costs are included").
- **One lime price and one set of P2O5 and K2O prices**, from the corn budget. Wheat has its own P2O5 and K2O prices from budget year 2014; before that it uses corn's.
- **Yearly prices rounded to cents before averaging** for N, P2O5, K2O and lime. Seed prices are too, from tax year 2012. Tax year 2011 used unrounded seed prices.
- **Averages rounded to cents**, except soybean and wheat averages from tax year 2025, which ODT leaves unrounded (wheat seed 1,400 × \$0.034).
- **Fertilizer amounts rounded**: corn to tenths of a pound, wheat to whole pounds through tax year 2019, soybeans to whole pounds in 2016–2019.
- **Fixed miscellaneous** uses the Olympic average from tax year 2021, when seven years of it exist.
- **Added cost per bushel, tax years 2011–2015.** The script charges trucking on every added bushel. ODT left it out in 2011–2014 ([errata.md](../../errata.md)), so the script's figures for those years are up to \$0.09 higher. ODT also added the difference in crop insurance between the middle and low yields in 2012–2015, which the script leaves out.
- **Base yield** is the Olympic average of the low yields, rounded half up. Corn uses OSU's decimals; soybeans and wheat use whole bushels through tax year 2021, as Exhibit D prints them.

A few of ODT's averaged values don't follow from any rule, usually a cell ODT didn't update; for example, its corn budgets kept TY2012's seeding rate of 27.6 thousand through TY2018. [`0-data/odt/odt_nonland_overrides.csv`](../odt/odt_nonland_overrides.csv) lists each one by tax year, with the value calculated here and the exhibit it comes from, and `2-calc-nonland.R` uses ODT's figure. The ODT errors among them are on the errata page.

### Check against ODT

Calculated base cost per acre minus ODT's:

| Tax year | Corn | Soybeans | Wheat |
|---|---|---|---|
| 2011 | +0.01 | 0.00 | 0.00 |
| 2012 | +0.02 | +0.01 | +0.01 |
| 2013 | 0.00 | −0.01 | 0.00 |
| 2014 | 0.00 | −0.01 | 0.00 |
| 2015 | 0.00 | +0.01 | 0.00 |
| 2016 | 0.00 | 0.00 | −0.41 |
| 2017 | 0.00 | +0.01 | −0.02 |
| 2018 | +0.16 | +0.42 | −0.05 |
| 2019 | −0.12 | +0.11 | −0.72 |
| 2020 | 0.00 | +0.02 | +0.20 |
| 2021 | +0.12 | −0.24 | −0.56 |
| 2022 | +0.11 | +0.25 | −0.77 |
| 2023 | +0.05 | −0.20 | −0.56 |
| 2024 | +0.10 | +0.51 | +0.59 |
| 2025 | −0.05 | −0.03 | −0.04 |
| 2026 | +0.03 | +0.05 | −0.10 |

The mean absolute gap for 2011–2026 is \$0.05, \$0.12 and \$0.25 (corn, soybeans, wheat); it was \$1.74, \$1.58 and \$1.34 with the hand-entered CSV and the earlier rules. Every year from 2011 to 2017 is within \$0.02, except wheat 2016 (−\$0.41). Add-on costs per bushel are within \$0.09 of ODT's in every year, and within \$0.04 from 2018. ODT works out each budget year's seed and fertilizer per extra bushel and then averages those amounts, so the calculation does too.

Every base yield from 2011 to 2026 matches ODT's (2026 corn through an override, below). Tax year 2010 doesn't: ODT then used the lowest yield of the latest budget (117 bushels for corn), not an Olympic average, and the script doesn't model that.

**The 2026 corn budget has stale quantities.** ODT updated the 2026 corn prices but kept the TY2025 budget's quantities: 145 bu, 50.50 lb of P2O5 and 28.74 lb of K2O are the 2019–2025 averages, and 159.9 lb of N is the same average with OSU's 2026 amount (145 lb) in place of the 170 lb of 2024 or 2025. The four figures are in `odt_nonland_overrides.csv`, so the table above matches ODT for 2026. Overrides apply only to the tax year they are listed for, so the projections use the correct averages. With the 2020–2026 quantities, ODT's own arithmetic gives \$599.13 at 147 bu (see [errata.md](../../errata.md)). OSU's earlier versions of the 2022, 2023, 2025 and 2026 corn budgets don't explain the 145 either: using any one of them in place of the final gives a base of 147 or 148 (the first 2024 estimate couldn't be found). `3-projection.R` anchors projected costs to ODT's latest published values, which are now within \$0.10 of the calculation. The other gaps of \$0.10 or more (2018–2024) haven't been traced line by line yet; TY2018's printed P2O5 average (\$0.54, where its own yearly prices give \$0.546) explains part of 2018.
