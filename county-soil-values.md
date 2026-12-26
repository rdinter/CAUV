# Did Counties Use ODT's Soil Values?

The Ohio Department of Taxation (ODT) publishes a CAUV for each soil, and county auditors enter those values into their own systems. This page looks for soils that ended up with a different value.

**The dollar amounts here are values, not taxes.** They're the full CAUV. Property tax is charged on 35% of it, called the taxable or assessed value, and is then a few percent of that.

- **We found soils in several counties where the auditor's value isn't ODT's:** in Wyandot, Clinton, Crawford, Huron and Lorain.
- **Morgan mostly didn't use ODT's 2021 table,** and [Trumbull had wrong values for 17 soils from 2020 to 2022](county-cauv.md#counties-whose-totals-should-have-changed-but-didnt), which it has since refunded.
- **The largest for one soil is Wyandot's flat Blount.** It makes the county's 2025 CAUV about \$28 million too low. That's \$10 million in taxable value, or roughly \$350,000 a year in tax at 2024 rates.
- **Most totals that are way off have a more ordinary explanation,** usually homesites. [Thirteen updates](#where-the-totals-are-way-off) stand out.
- **Three more counties price a common soil differently from [our match](soil-map.md).** Those may be choices, not mistakes.

**There are two checks.** The [parcel check](#the-parcel-check) is stronger, because it uses each parcel's own CAUV, but only 14 counties publish what it needs. The [township check](#the-township-check) covers 48 counties, but it only finds leads.

## The parcel check

Fourteen auditors publish the CAUV of every parcel for every past year, and the acres of each soil on it: Belmont, Brown, Carroll, Clinton, Erie, Fayette, Holmes, Huron, Knox, Logan, Lorain, Morgan, Seneca and Tuscarawas. So [3-proj/3-parcel-check.R](3-proj/3-parcel-check.R) can work out what a parcel's CAUV should have been, and compare.

1. **Take parcels with no homesite** or other land at market price. Their CAUV should be the value of their soils and nothing else.
2. **Multiply the acres of each soil by ODT's value** from the table the county should have used that year.
3. **Compare that with the parcel's CAUV.** If they agree, the county used ODT's values.
4. **If they don't, find the soil.** Take away the value of the other soils on the parcel, and divide what's left by the acres of the one in question. If many parcels give the same answer, that's the value the county used.

For example, 146 parcels in Clinton have a lot of Fincastle silt loam on 2–4% slopes. In 2020, 88% of them come out at \$1,590 an acre for that soil, when ODT's table has \$1,390.

**The acres are today's, not the ones from back then.** If a county has since corrected a parcel's soils, the earlier years won't fit, even if every value was right. So a bad fit isn't proof of a wrong value, and recent years are more reliable. Many parcels giving exactly the same wrong value is much better evidence.

It finds the two largest differences that the parcel records had already shown, Clinton's Xenia soil and Brown's Jonesboro-Rossmoyne soil, without being told about them. The results are totals by county and soil:

- [parcel_check.csv](3-proj/parcel_check.csv): how well each county fits ODT's table in each year
- [parcel_soil_values.csv](3-proj/parcel_soil_values.csv): the soils that seem to have another value
- [parcel_one_soil.csv](3-proj/parcel_one_soil.csv): the CAUV per acre of parcels that are nearly all one soil

### Morgan, 2021: a table that was mostly not used

ODT's 2021 table lowered the value of Morgan's better soils. For example, Westgate silt loam on 6–12% slopes went from \$870 to \$500. But the values on most parcels stayed where they were:

- Of the 1,105 parcels without homesites whose value should have changed by more than 5%, **93% had exactly the same CAUV in 2021 as in 2020.** In Morgan's other updates since 2012, 0 to 6% did.
- ODT's total agrees. It rose from \$70.2 to \$71.0 million, when the soils say it should have fallen.
- The 2024 table was used: 86% of parcels are within 2% of it.

The parcels that kept their old value had about **\$5 million** too much CAUV in each of 2021, 2022 and 2023 (\$1.75 million in taxable value, or roughly \$60,000 a year in tax at about 36 mills). Some of the other parcels may have been too high as well.

Fayette's records look similar for 2015, but that's only the records. ODT's total for that year has the new values.

### Clinton, 2020: soils with each other's values

| Soil | ODT's 2020 value | Value used | Whose value that is | Parcels that agree |
|---|---|---|---|---|
| Fincastle silt loam, 0–2% (FgA) | \$1,590 | \$1,390 | Fincastle, 2–4% | 87% of 100 |
| Fincastle silt loam, 2–4% (FgB) | \$1,390 | \$1,590 | Fincastle, 0–2% | 88% of 145 |
| Miamian silt loam, 2–6%, eroded (MhB2) | \$910 | \$660 | Miamian, 6–12%, eroded | 94% of 48 |
| Miamian silt loam, 6–12%, eroded (MhC2) | \$660 | \$350 | Miamian, 12–18%, eroded | 86% of 173 |
| Miamian silt loam, 12–18%, eroded (MhD2) | \$350 | \$910 | Miamian, 2–6%, eroded | 92% of 12 |
| Crouse-Miamian silt loams, 6–12%, eroded (CuC2) | \$890 | \$620 | A steeper Crouse-Miamian | 68% of 47 |

The two Fincastle values are swapped, and the three Miamian values are each one row off. It looks like a mistake in copying the table. Some values were too high and others too low, so the county's CAUV was only about \$4 million too low from 2020 to 2022. Owners with a lot of one soil were affected more. The 2023 values for these soils match ODT's. It also makes an entry error more likely for [Clinton's eroded Xenia soil](#clinton-eroded-xenia-soil-2023) in 2023.

### Huron, 2012 and 2021: another version of the table?

In two updates, nearly every soil in Huron was off in the same direction. These are parcels that are nearly all one soil:

| Soil | ODT, 2012 | Used, 2012 | ODT, 2021 | Used, 2021 |
|---|---|---|---|---|
| Bennington silt loam, 0–2% | \$980 | \$1,170 | \$1,020 | \$1,040 |
| Bennington silt loam, 2–6% | \$770 | \$960 | \$760 | \$780 |
| Cardington silt loam, 2–6% | \$990 | \$1,180 | \$1,020 | \$1,040 |
| Kibbie loam, 0–2% | \$1,860 | \$2,020 | \$2,200 | \$2,230 |
| Tuscola fine sandy loam, 2–6% | \$1,090 | \$1,280 | \$1,110 | \$1,130 |

- **2012:** the parcels add up to 13% more than ODT's values, and they stayed that way until 2015. The year before the update they were 1% less. That's roughly \$35 million too much CAUV in each of 2012, 2013 and 2014.
- **2021:** about 2% more, or roughly \$5 million a year until 2024.

A few wrong rows can't do that, but a different table can. **Our guess is that Huron used preliminary values** that ODT changed later. We haven't found a preliminary table for either year. For 2021 there's a hint: ODT's own slides from 2022 on give \$1,540 as the highest woodland value for 2021, where its table has \$1,520 ([errata](errata.md#5-the-hearing-presentations)).

### Lorain, 2023: Mahoning soil

Lorain's parcels have Mahoning silt loam on 2–6% slopes (MgB) at \$350 in 2023, where ODT has \$470. \$350 is ODT's value for the eroded version of the same soil (MgB2), which is \$470 in Lorain's records. So the two were probably swapped. It covers about 11,700 acres, so the county's CAUV was about \$1.4 million too low. It was probably the same in 2021 and 2022, but [the records don't fit those years well](county-cauv.md#counties-whose-totals-changed-without-new-values). The 2024 values match ODT's.

### Differences that look like choices

Logan has had Algiers silt loam well above our match in every table since 2013, always close to ODT's value for the version that doesn't flood. That fits [what its records say](#other-differences-in-the-parcel-records): it's a choice of soil, not an error.

## The township check

Most counties don't publish the value they used for each soil. ODT does publish each township's total CAUV ([township_cauv.csv](0-data/soils/township_cauv.csv)), and we can work out from maps roughly how much of each soil a township has. So [3-proj/3-township-check.R](3-proj/3-township-check.R) looks for a soil whose townships didn't change as they should have when the county got a new soil table.

### An example

ODT's value for Milford silty clay loam rose from \$2,750 to \$2,910 in Wyandot County's 2022 update. These are four of the county's 13 townships:

| Township | Share of CAUV land that's farmed Milford soil | Expected rise per acre | Actual rise per acre | Gap |
|---|---|---|---|---|
| Eden | 0.2% | \$149 | \$151 | +\$2 |
| Mifflin | 5.7% | \$151 | \$112 | −\$39 |
| Tymochtee | 7.5% | \$158 | \$98 | −\$60 |
| Pitt | 16.8% | \$157 | \$52 | −\$105 |

1. **The expected rise** is what the township's CAUV per acre should have gained if the auditor used ODT's new value for every soil.
2. **The gap** is the actual rise less the expected rise. It's larger where there's more Milford soil, which makes Milford a suspect.
3. **How far off?** If Milford's value were the only reason for the gaps, we can work out how wrong it would have to be. In Pitt, a gap of \$105 on 16.8% of the land is \$105 ÷ 0.168, or about \$625 for each acre of Milford. A line fitted through all 13 townships gives \$629 too low.

The auditor's own list has \$2,290 for Milford, which is \$620 below ODT's \$2,910. So here Milford's value was the reason. We picked this example because it worked. Often something else is the reason, as explained below.

### Where each township's soils come from

No one publishes a list of soils by township, so we work it out by laying four maps over each other:

| Map | What it tells us | Date |
|---|---|---|
| [Ohio's statewide parcel map](https://ohioparcels-geohio.hub.arcgis.com) | Which parcels are in CAUV. It has **no soils** | 2023 |
| NRCS's soil survey map (gSSURGO) | The soil in each 30-meter square of land | The yearly edition for fiscal year 2027, from the fall of 2026 |
| USDA's Cropland Data Layer | Whether satellites saw crops, hay or pasture there, or something else, such as woods | 2020–2023 |
| Ohio Department of Natural Resources' township map | Which township it's in | Downloaded in December 2026 |

For every square inside a CAUV parcel, the scripts look up the soil, the land use and the township, then add up the acres. NRCS's soil names are then [matched to ODT's](soil-map.md), which gives each soil's CAUV.

**These are estimates, not the auditors' own acres.** Two comparisons show how close they are:

- **Total acres:** we only use townships where the CAUV parcels on the map add up to about the acres ODT reports (from 15% less to 18% more). That's 718 of 797 townships in the 53 counties that mark their CAUV parcels. In all 13 of Wyandot's, the two are within 3%.
- **Acres of each soil:** 15 of those counties also publish parcel records that list the acres of each soil. For the 453 soils with more than 1,000 acres that both sources have under the same symbol, the map's acres are typically within 5% of the auditor's. For farmed acres, it's 7%. We can only check this for whole counties, not townships, and Wyandot isn't one of the 15. [tests/validate-soil-match.R](tests/validate-soil-match.R) makes the comparison.

The soil survey draws each area as one soil, though it can have small patches of others. And satellites and auditors don't always agree on what's farmed.

### Which land is "in CAUV"

**Land is in CAUV if its owner applied and the county auditor approved it.** [State law](https://codes.ohio.gov/ohio-revised-code/section-5713.30) requires at least 10 acres used only for commercial farming, timber or conservation for the last three years. Smaller farms qualify if they average \$2,500 a year in gross income. Owners [renew every year](https://codes.ohio.gov/ohio-revised-code/section-5713.31).

On the parcel map, we count a parcel as in CAUV if its land use code says so (codes 110 to 122, and 199). The map has parcels in all 88 counties, and 294 of 300 random points in Ohio fell inside one. Of the other six, four were on roads and two were in the Maumee River. But only 53 counties use the CAUV codes for enough of their land, so the check covers only those. A code covers the whole parcel, including any homesite on it.

**The land in CAUV changes slowly.** We have the parcels for one date only: the counties' data on the map was exported between April and December 2023 (Clinton's has no date). We use them for every year from 2017 to 2025. ODT's totals show how much that matters:

- The state had 16.01 million acres in CAUV in 2017 and 15.98 million in 2025.
- A typical township's acres change by 0.4% from one year to the next, and by 2.7% from 2017 to 2025. In 30% of townships, it was more than 5% over those eight years.
- The check leaves out a township if its acres changed by 10% or more in the year of the update.

These are totals, so they can't show it when some land leaves and other land joins.

### Slope, erosion and flooding

**These affect the value, but we don't track how they change.** They're part of the soil's name on NRCS's map, such as "2 to 6 percent slopes, eroded" or "occasionally flooded", and we use them to pick the soil in ODT's table. About 10% of the farmed CAUV acres on the map are labeled eroded, and 4% flooded. In ODT's 2026 table, moderate erosion typically lowers a soil's value by \$200 an acre, and by as much as \$920.

We use the same soil map for the years before and after an update. Two things can go wrong with that:

- **The auditor judged a field differently from the map.** The soil map is where an auditor starts, not the last word. [ODT's rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34) has the auditor view the land after an owner applies (paragraph A), and allows adjusting the value for "hazards, such as floods, weed infestation, etc., peculiar to a specific tract" (paragraph L). An auditor can also count badly eroded or stony cropland as permanent pasture ([definitions](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-30)). We can't see any of this from maps. If a lot of it happened in one update, on one soil, it could look like a wrong value.
- **The auditor's map isn't the one we have.** NRCS renames soils and changes their slope or erosion class, and auditors switch to the new version at different times. In 8 of the 23 counties whose records use NRCS's map symbols, more than 10% of the cropland has map symbols that aren't on NRCS's current map. If an auditor keeps the same old map, most of the error cancels out. If the auditor switches maps in the year of an update, it can look like a wrong value. That may be what happened in Hancock.

**How often do auditors adjust single fields?** Rarely, as far as the parcel records show. In the 24 counties whose records list soils, 99.8% of the cropland entries of 2 acres or more have the county's usual value for that soil. Knox has the most exceptions, at 1.7%. But the records don't show when an auditor changed a field's soil or land use, or made an adjustment somewhere else in the county's system.

We don't have NRCS's older maps or the auditors' field notes, so we can't correct for either one.

### What a flag can't tell us

**A gap between townships can have many causes, and a wrong soil value is only one of them.** Others include:

- homesites that were reappraised, or added to the total
- land that joined or left CAUV
- an auditor's adjustments for single fields
- a new version of the soil map
- mistakes in our own maps, or in how we match soils
- a wrong value for a different soil that's found in the same townships

The check can't tell these apart. It also **picks the best fit out of many**: it tried 1,871 combinations of soil, county and year, and kept the one soil that fit best in each of 120 reappraisals and updates. Some soil will always fit best, whatever the real cause. So a flag only tells us where to look. The evidence is the auditor's own value.

It also assumes that the county used ODT's value before the update. A value that was already wrong by the same amount doesn't show up at all.

### What it flagged

Ten soils stood out, in 48 counties since 2018. (Five more counties mark their CAUV parcels but have too few usable townships.) We found the auditor's own value for seven of them.

**In four, the auditor's value was different from ODT's:**

| County | Year | Soil | ODT's value | Auditor's value | Difference |
|---|---|---|---|---|---|
| Clinton | 2023 | Xenia silt loam, 2–6%, eroded | \$2,210 | \$230 | −\$1,980 |
| Wyandot | 2025 | Blount silt loam, 0–2% | \$2,710 | \$1,820 on parcels (\$2,710 on its list) | −\$890 |
| Wyandot | 2022 | Milford silty clay loam | \$2,910 | \$2,290 | −\$620 |
| Crawford | 2021 | Condit-Bennington silt loams | \$470 | \$350 | −\$120 |

**In the other three, the auditor's value was the same as ODT's, so the flag was a false alarm.** These were Glynwood silt loam in Hancock (2022), Pewamo silty clay loam in Crawford (2024) and Coshocton-Guernsey silt loam in Tuscarawas (2025). Something else caused those gaps. In Tuscarawas it was probably [homesites](#where-the-totals-are-way-off). In the other two, we don't know.

**For the last three, we don't have the auditor's value,** so we can't say either way. One of them is in [Defiance](#defiance-2023-a-gap-we-cant-explain). The evidence for the other two is too weak to list them here.

**Is a flag worth anything?** Some. We know the auditor's value for 348 of the combinations:

| | Combinations | Auditor's value was different |
|---|---|---|
| Flagged | 7 | 3 (43%), or 4 with Wyandot's parcels |
| Not flagged | 341 | 12 (4%) |

So a flagged soil is much more likely to have a different value, but the check is wrong about as often as it's right. It also missed 12 of the 15 differences on the auditors' lists and records. Most of those were small, or on soils that cover little land.

All 120 results are in [township_check.csv](3-proj/township_check.csv). There, `actual_off_by` is the auditor's value less ODT's. `off_by` is how wrong the soil's value would have to be if it were the only cause of the gaps, so it means little when something else is the cause. The auditors' values come from [Wyandot](https://wyandotcountyauditor.us)'s "2025 Historical CAUV Rates", [Hancock's list](https://www.co.hancock.oh.us/DocumentCenter/View/343/Soil-Values-From-2007-Through-2022-PDF), [Stark's 2024 list](https://www.starkcountyohio.gov/Auditor/Property%20and%20Assessment/CAUV/2024%20Stark%20County%20Soils.pdf), [a Crawford presentation](https://ccauditor.crawford-co.org/wp-content/uploads/2024/09/4Presentation-Crawford.pdf), [the parcel records](county-cauv.md#what-county-records-show), and four parcels on Wyandot's website. The `auditor` column has the list's \$2,710 for Wyandot's Blount soil, not the \$1,820 on the parcels.

## Where the totals are way off

Whatever the cause, it's worth knowing where the totals are far from what the soils and ODT's tables say to expect. This list doesn't assume that a soil value is wrong. It has every update where the county's rise was off by more than \$150 an acre, or one township's by more than \$300. That's 13 of 120. In a typical update, the county is off by about \$35.

| County | Year | Expected rise per acre | Actual rise | Gap | Township furthest off | What the data points to |
|---|---|---|---|---|---|---|
| Fairfield | 2025 | \$467 | \$982 | +\$515 | Violet, +\$1,101 | Homesites |
| Stark | 2024 | \$742 | \$1,055 | +\$313 | Lawrence, +\$867 | Homesites |
| Hamilton | 2023 | \$653 | \$356 | −\$297 | Anderson, −\$1,781 | Enrollment. Anderson lost 8% of its CAUV acres that year, and the county 3.5% |
| Medina | 2025 | \$354 | \$631 | +\$277 | Hinckley, +\$668 | Not clear. Every township but Montville rose more than expected |
| Medina | 2022 | \$123 | \$396 | +\$273 | Montville, +\$896 | Homesites |
| Coshocton | 2024 | \$288 | \$536 | +\$248 | Crawford, +\$401 | Homesites, and [land that isn't in CAUV](county-cauv.md#counties-whose-totals-changed-without-new-values) (about \$83 of the gap) |
| Holmes | 2025 | \$266 | \$436 | +\$169 | Walnut Creek, +\$565 | Homesites |
| Lorain | 2024 | \$769 | \$921 | +\$152 | Columbia, +\$543 | Homesites |
| Tuscarawas | 2025 | \$136 | \$259 | +\$122 | Sugar Creek, +\$366 | Homesites |
| Stark | 2021 | −\$268 | −\$159 | +\$109 | Lawrence, +\$382 | Homesites |
| Geauga | 2023 | \$559 | \$661 | +\$102 | Chester, +\$353 | Homesites |
| Wyandot | 2025 | \$605 | \$512 | −\$93 | Ridge, −\$301 | Flat Blount soil (below) |
| Marion | 2019 | −\$870 | −\$836 | +\$34 | Salt Rock, +\$322 | Not clear. Salt Rock's total was unusually low before the update, and then matched |

**"Homesites" means the gap follows the homesites.** The rules have auditors value homesites at market price, and those are reappraised in the same years. So where homesites are the cause, the townships whose totals already had the most beyond the soils' value should have the biggest gaps. That's the case in these nine updates (correlations of 0.51 to 0.97). It's a clue, not proof: farmed land that our maps miss could look similar.

For Stark in 2024, we can also rule out the soil values. [The auditor's own list](https://www.starkcountyohio.gov/Auditor/Property%20and%20Assessment/CAUV/2024%20Stark%20County%20Soils.pdf) has the same value as ODT for all 218 soils we could match by name. With the auditor's values instead of ours, the average farmed acre changes by only \$6, and the gap is \$313.

**Recoupment isn't in these totals.** It's a tax charged when land leaves CAUV, not part of the land's value. The land leaving does change the totals, and that's counted here as enrollment.

[township_gaps.csv](3-proj/township_gaps.csv) has all 120 updates, with the changes in acres and market value.

## Wyandot: flat Blount soil, 2025

Wyandot's parcels have flat Blount soil at **\$1,820 an acre**. The auditor's own list has \$2,710 for 2025, the same as ODT.

We looked up four farm parcels on the [auditor's website](https://wyandotcountyauditor.us) in December 2026. Three are in townships with a lot of this soil (Jackson, Mifflin and Ridge). The fourth, in Pitt Township, has none, for comparison:

| Soil on the parcel | Parcels | Value used | Auditor's list and ODT | Soil on the list with the value used |
|---|---|---|---|---|
| Blount silt loam, 0–2% (BOA) | 3 | **\$1,820** | \$2,710 | Bennington silt loam (BgB) |
| Blount silt loam, 2–6% (BOB) | 1 | **\$3,020** | \$2,420 | Bono silty clay (Br) |
| Pandora silty clay loam (PA) | 2 | \$2,360 | \$2,360 | |
| Pewamo silty clay loam (PM) | 2 | \$3,570 | \$3,570 | |
| Del Rey, Elliott, Kibbie-Blount, Milford and Tiro soils | 1 (comparison) | \$2,420–\$3,800 | The same for all five | |

All seven of the other soils match the 2025 list, so the parcels are using that list. The two Blount values look like an entry error: each belongs to a different soil, and flat Blount ends up worth less than sloped Blount. The parcels use the older symbols BOA and BOB, which aren't on the list. The list has Blg1A1 and Ble1A1 for the flat soil instead. That may be how it happened, but only the auditor can say.

**The flat soil's value seems to be used across the county.** Three parcels can't show that alone, but the township totals agree with them:

- Townships with little flat Blount rose about as much as expected in 2025: Sycamore, with none, rose \$583 an acre against an expected \$585.
- Townships with a lot fell far short: Ridge, with 31%, rose \$346 against an expected \$653.
- Using the auditor's list for every soil, flat Blount explains 96% of the difference between townships. It falls short by about \$890 an acre (\$780 to \$1,010, allowing for chance), and \$2,710 less \$1,820 is \$890.

It covers about 32,000 acres of farmed land in CAUV, so the county's 2025 total is about **\$28 million too low** (\$10 million in taxable value). At Wyandot's 2024 rate for homes and farms, 35.6 mills after reductions, that's roughly \$350,000 a year in tax. Local governments may not have lost that much: Ohio lowers the rates of many levies when values rise, so part of it would have been a lower rate for everyone else. With \$1,820 in the estimate, Wyandot is about 6% below it instead of 11%, similar to its neighbors. [wyandot_townships.csv](3-proj/wyandot_townships.csv) has each township.

**The sloped soil is less certain.** Only one parcel had it, on 3.5 acres. The townships suggest it's too high by about \$290 an acre, but allowing for chance it could be anywhere from \$30 too low to \$620 too high. If \$3,020 is used on all 16,000 farmed acres, it adds back about \$10 million.

The website shows 2026 values. Wyandot's last update was in 2025, so the same table applies to both years.

## Wyandot: Milford soil, 2022

The auditor's list has \$2,290 for Milford silty clay loam in 2022, where ODT has \$2,910. The totals agree with the list. **It may be the value for a different Milford soil.** \$2,290 is what ODT's 2022 table has for Milford silty clay, the row next to Milford silty clay loam. The soil covers about 10,300 acres, so the county's CAUV was about \$6 million lower than with ODT's value in 2022–2024. The 2025 value matches ODT's.

Six other soils with more than 200 acres differ from ODT's table by \$210 to \$430 in 2022 or 2025. Some are higher and some are lower.

## Clinton: eroded Xenia soil, 2023

Clinton's records value Xenia silt loam, eroded (map symbol XaB2) at **\$230 an acre** for every use, in 2023, 2024 and 2025. ODT's 2023 table has \$2,210 for that soil as cropland. No cropland in ODT's table is worth \$230. That's the value for conservation land, and for woods on about half of the soils in 2023. It covers about 7,700 acres of cropland, so the county's CAUV would be about \$15 million (3%) higher with ODT's value. It isn't a judgment about single fields, because every parcel has the same value. It looks like an entry error, but the auditor may have a reason that the records don't show.

## Crawford: Condit-Bennington soil, 2021

The auditor's slide has \$350 in 2021 for map symbol Cr, where ODT has \$470. **It may be the value for Condit soil by itself.** ODT's 2021 table has \$350 for that. But \$350 is also the lowest value for any cropland, so we can't be sure. The soil covers about 19,600 acres, so the county's CAUV was about \$2 million lower than with ODT's value in 2021–2023. The 2024 value matches ODT's.

The same slide gives flat Tiro soil (TrA) the values ODT has for Tiro on 2 to 6% slopes, in both years. The township totals don't show a shortfall, so that may only be a mistake on the slide.

## Defiance, 2023: a gap we can't explain

**We don't know that anything is wrong here.** Defiance isn't on the list of totals that are [way off](#where-the-totals-are-way-off). But its 2023 update has a pattern we can't account for.

Three townships rose less than ODT's tables say to expect: Richland by \$239 an acre, Highland by \$159 and Adams by \$140. The other nine were \$13 to \$76 short. Those three have nearly all of the county's Hoytville clay, which is why the check picked that soil.

- **Enrollment doesn't explain it.** No township's CAUV acres changed by more than 1% that year.
- **Homesites probably don't either.** The totals had very little beyond the value of the soils, and market values rose about the same everywhere.
- **It lasted.** The townships' values per acre were nearly the same in 2024 and 2025.

A different value for Hoytville clay would fit, but so would anything else that's particular to those three townships. The auditor's own values would settle it. The [auditor's page](https://defiance-county.com/auditor/current-agriculuture-use-value.php) links to a "CAUV Soil Types History Chart", but the link was broken in December 2026.

## Other differences in the parcel records

These come straight from the records, not from the township check. Apart from Clinton's Xenia soil above, these are the soils where the auditor's value differs from [our match](soil-map.md) by the most money:

| County | Soil | Acres of cropland | Auditor's value | ODT's value for our match | Difference in total CAUV | Soil in ODT's table that was probably used |
|---|---|---|---|---|---|---|
| Brown (2024 table) | Jonesboro-Rossmoyne silt loams, 2–6% (JoR1B1) | 7,300 | \$1,620 | \$2,510 | −\$6.5M | Jonesboro-Rossmoyne silt loam, 6–12%, moderately eroded |
| Clermont (2026 table) | Jonesboro-Rossmoyne silt loams, 2–6%, eroded (JoR1B2) | 6,200 | \$1,250 | \$2,120 | −\$5.4M | Jonesboro-Rossmoyne silt loam, 6–12%, moderately eroded |
| Logan (2025 table) | Algiers silt loam, frequently flooded (Ag) | 5,800 | \$2,920 | \$2,060 | +\$5.0M | Algiers silt loam, 0–2%, without the flooding |

The last column is our suggestion: the soil with the same name that has the auditor's value. A few unrelated soils have those values too.

- **Logan** is the clearest. Its own records call the soil "Algiers SIL 0-2", with nothing about flooding.
- **Clermont's may be a choice.** ODT's table has no eroded version of this soil for 2–6% slopes, so the auditor may have picked the closest eroded one.
- **Brown's may be a mix-up.** Its soil isn't mapped as eroded. The eroded version next to it (JoR1B2, only 38 acres of cropland) has \$2,510, which is the value we'd expect for the uneroded one. So the two values may have been swapped.

Only the auditors can say. An auditor picks the closest soil in ODT's table, and more than one can be reasonable.
