# What's in a County's CAUV Total

The Ohio Department of Taxation (ODT) reports the total CAUV and enrolled acres of every county. Dividing one by the other looks like the average value of the county's farmland, but it isn't. **The totals also include homesites, which are valued at market price.** This page shows how much that matters, and gives an average for the soils alone.

- **Statewide, about 10% of the CAUV total isn't soil value.** That's roughly $3.3 billion of $32.5 billion in 2025. ODT's totals give $2,032 an acre. The soils alone give about $1,800.
- **It varies a lot by county.** It's about 6% in Clinton County and 49% in Medina. In 30 counties it's more than a quarter.
- **[3-proj/county_cauv.csv](3-proj/county_cauv.csv)** has the estimate for all 88 counties.

## Why homesites are included

[ODT's rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34) tells county auditors to value one acre for each home on a farm "in the same manner as similar homesites in the area on a market value basis" (paragraph I). A parcel's "agricultural use land value" is then the value of its soils plus "the value of the homesites" (paragraph K). ODT's county table doesn't mention this.

One acre can outweigh the rest of a small farm. In Fairfield County a homesite averages $78,000, about as much as 34 acres of the county's cropland under CAUV.

## What county records show

Fifteen county auditors let anyone download their appraisal records. Fourteen of them list every CAUV parcel by soil and use, with the acres and value of each. Stark's don't have the soils, but they have enough to separate their total value from everything else.

| County | Soils | Homesites | Other land at market price | ODT's 2025 total |
|---|---|---|---|---|
| Champaign | $492M | $38M | $15M | $542M |
| Clinton | $514M | $32M | $0M | $545M |
| Erie | $211M | $28M | $25M | $239M |
| Fairfield | $359M | $164M | $60M | $587M |
| Holmes | $213M | $160M | $57M | $395M |
| Logan | $471M | $42M | $38M | $522M |
| Medina | $149M | $133M | | $308M |
| Morgan | $71M | $25M | $3M | $95M |
| Ottawa | $263M | $26M | $8M | $292M |
| Stark** | $219M | $101M | $60M | $370M |
| Tuscarawas | $155M | $89M | $5M | $245M |
| Washington | $108M | $45M | $2M | $151M |
| Pickaway* | $591M | $121M | $1M | $702M |
| Richland* | $284M | $50M | | $374M |
| Van Wert* | $663M | $14M | $3M | $706M |

\* These records already use the 2026 table, so they can't be compared directly with the 2025 total.

\** Stark's records are for tax year 2026, which still uses the 2024 table. They have about 4% more parcels than ODT's 2025 total.

- **The soils fall short of ODT's total in every county.** Adding the homesites comes within 2% of it in seven of the 12 that can be compared.
- **Fairfield** and **Stark** also count their other land at market price, such as extra yard around a house. **Holmes** seems to count part of it.
- **Medina** still falls $26 million (9%) short with the homesites added, and we don't know why. Its file is from July 2026, so it may have changed since ODT's total was reported.

### How the land is used

ODT's table has one value for cropland and a lower one for woods. The records show how much of each is enrolled:

| County | Cropland | Pasture | Woodland | Conservation | Other |
|---|---|---|---|---|---|
| Van Wert | 95% | 0% | 4% | 1% | |
| Pickaway | 92% | | 5% | 3% | 0% |
| Ottawa | 90% | 0% | 5% | 5% | 0% |
| Clinton | 89% | 2% | 9% | 0% | 0% |
| Champaign | 84% | 3% | 12% | 1% | 0% |
| Logan | 80% | 4% | 14% | 2% | 0% |
| Erie | 78% | 1% | 12% | 0% | 8% |
| Richland | 72% | 3% | 24% | 1% | |
| Fairfield | 72% | 4% | 21% | 1% | 2% |
| Holmes | 65% | 0% | 33% | 0% | 2% |
| Medina | 78% | 0% | 21% | 0% | 0% |
| Stark | 65% | 9% | 27% | | |
| Tuscarawas | 45% | 1% | 52% | 0% | 1% |
| Washington | 23% | 17% | 59% | | 1% |
| Morgan | 15% | 18% | 65% | 1% | 1% |

Conservation land gets the lowest value ($230) whatever its soil. "Other" is mostly roads, ponds and waste land.

## The estimate for every county

For the other 73 counties, [3-proj/3-county-cauv.R](3-proj/3-county-cauv.R) works out the value of the soils from the [soil map](soil-map.md):

1. **Find the enrolled land.** Ohio's [statewide parcel map](https://ohioparcels-geohio.hub.arcgis.com) marks the parcels that qualify for CAUV. In 53 counties, the marked parcels add up to within 20% of the acres ODT reports.
2. **See how much of it is farmed.** [0-data/0-cauv-parcels.R](0-data/0-cauv-parcels.R) lays those parcels over the soil map and satellite crop maps.
3. **Fill in the other counties.** Satellites also see farmed land that isn't in CAUV, and there is more of it where fewer acres are enrolled. Where 80% of a county's land is in CAUV, about 88% of its farmed land is. Where 30% is, it's about 59%. The other counties use this pattern.
4. **Value it.** Farmed land gets its soil's cropland value and the rest gets the woodland value, from the ODT table the county uses. The farmed share is scaled up by 8%, because auditors count slightly more land as farmed than satellites see.
5. **Take the result away from ODT's average.** What's left is homesites and other land that isn't priced by its soil.

**How close is it?** Each of the 15 counties was estimated without using its own records. The estimates were off by 4% on average, and by 12% at most. That was Medina, whose soils came out at $1,174 an acre when the records give $1,334. Satellites see only 63% of its CAUV land as farmed, but the auditor counts 78%. Other counties with many small farms could be too low as well, though Stark was less than 1% off. They are less certain where few acres are enrolled and the parcels aren't marked, such as Cuyahoga and Summit.

| County | ODT's average | Soils alone | Not soils |
|---|---|---|---|
| Cuyahoga | $3,799 | $686 | 82% |
| Summit | $3,410 | $1,044 | 69% |
| Hamilton | $3,331 | $1,241 | 63% |
| Lake | $2,111 | $877 | 58% |
| Geauga | $2,068 | $949 | 54% |
| Medina (records) | $2,600 | $1,334 | 49% |
| Holmes (records) | $1,919 | $1,032 | 46% |
| Hocking | $966 | $542 | 44% |
| Franklin | $4,070 | $2,319 | 43% |
| Stark (records) | $2,466 | $1,442 | 42% |

Most of these counties have small farms, expensive land, or both.

## Counties that changed how they report

- **Stark, 2019:** CAUV rose from $915 to $1,542 an acre in a year with no new values. Market value rose by the same amount, so about $90 million of land at market price was probably added to both. Its records now show $161 million of it.
- **Warren, 2020:** the reverse. About $55 million came out of both. Warren's total is now within about 3% of the estimate for its soils, so it may no longer include homesites.

## Counties below their estimate

Eighteen counties report less CAUV than the estimate for their soils. Seventeen are within about 9%, which is inside the largest error in the test above. Most are in the flat northwest, where homesites are a small part of the total. The other is Wyandot, at 12% below. [Its most common soil has the wrong value](#wyandot-flat-blount-soil-2025).

### Meigs, Vinton and Pike

Earlier versions of this page showed these three far below their estimates. **The estimates were wrong, not the counties.** They assumed that nearly all of a county's farmed land is in CAUV. In the hills of southern Ohio, much of it isn't, and much of the enrolled land is woods.

| County | Land in CAUV | Farmed share of it | ODT's average | Soils alone (estimate) |
|---|---|---|---|---|
| Vinton | 29% | 20% | $515 | $411 |
| Meigs | 31% | 40% | $544 | $548 |
| Pike | 61% | 33% | $726 | $797 |

- **Vinton's CAUV land is mostly timber.** The state's map marks 65% of the acres in its CAUV parcels as timber, and satellites see crops or pasture on only 19%. ODT's total is now 25% above the soils, which leaves room for homesites, as in other counties. The marked parcels cover 81% of the acres that ODT reports.
- **Meigs doesn't mark its CAUV parcels,** so its farmed share comes from the pattern in other counties. Two other sources fit it. ODT's own totals since 2010 behave as if 41% of the enrolled land is farmed (see the history check below). And it implies about 34,000 farmed acres in CAUV, a little under the 38,500 acres of cropland and pasture that farmers reported for the whole county in the 2022 Census of Agriculture. Its soils are probably worth $505–$620 an acre, or about $455 if it's more like Vinton. So we can't tell whether its total includes homesites. The best evidence for the method here is Washington County, which is also in the southeastern hills. Its estimate, made the same way, was $535 when its records give $558.
- **Pike** is 9% below. The Conservation Reserve Program (CRP) could explain most of that. ODT gives land in federal conservation programs the lowest value ($230), but satellites see it as grass, so the estimate can count it as farmland. Pike has 6,761 acres in CRP ([USDA](https://www.fsa.usda.gov/tools/informational/reports/conservation-statistics/crp), 2025), or 4% of its enrolled land. If all of it is counted as farmland, taking it out lowers the estimate to about $740. Meigs has only 910 acres. The county records show that auditors do use the low value: Logan has 3,702 acres coded as CRP, and USDA counts 3,776 there. Some of Pike's [older acres are also wrong](errata-tax-data.md) in ODT's table.

*The history check* is in [3-proj/county_cauv_history.csv](3-proj/county_cauv_history.csv). Each new ODT table changes farmed land and woods by different amounts, so the way a county's total moves shows how much of each it has. In the 15 counties with records, it came within 0.10 of the farmed share in nine. In the others it was 0.13 to 0.51 too high, the most where homesites are a large part of the total.

## Did counties use ODT's value for every soil?

Auditors enter ODT's soil values into their own systems. [3-proj/3-township-check.R](3-proj/3-township-check.R) looks for soils that may have been given a different value:

1. ODT reports CAUV by taxing district, which adds up to townships ([township_cauv.csv](0-data/soils/township_cauv.csv)).
2. When a county gets a new soil table, the script compares how much each township's CAUV per acre rose with how much ODT's tables say it should have. Homesites mostly cancel out.
3. If one soil has the wrong value, townships with more of it are further off.

It covers 120 reappraisals and updates in 48 counties since 2018. Five more counties mark their CAUV parcels but have too few usable townships. It flagged ten. We could compare seven of them with the auditor's own values:

| County | Year | Soil | ODT's value | Auditor's value | Estimated difference | Result |
|---|---|---|---|---|---|---|
| Clinton | 2023 | Xenia silt loam, 2–6%, eroded | $2,210 | $230 | −$2,243 | **Confirmed** |
| Wyandot | 2022 | Milford silty clay loam | $2,910 | $2,290 | −$629 | **Confirmed** |
| Crawford | 2021 | Condit-Bennington silt loams | $470 | $350 | −$158 | **Confirmed** |
| Wyandot | 2025 | Blount silt loam, 0–2% | $2,710 | $1,820 (its list says $2,710) | −$1,025 | **Confirmed** |
| Hancock | 2022 | Glynwood silt loam, 2–6% | $1,120 | $1,120 | −$558 | List is right. Maybe a changed soil map |
| Crawford | 2024 | Pewamo silty clay loam | $3,870 | $3,870 | −$215 | False alarm |
| Tuscarawas | 2025 | Coshocton-Guernsey, 8–15% | $1,180 | $1,180 | +$1,698 | False alarm, probably homesites |
| Defiance | 2023 | Hoytville clay | $3,440 | not known | −$1,318 | Worth asking |
| Huron | 2021 | Pewamo silty clay loam | $2,240 | not known | +$203 | Weak |
| Fulton | 2020 | Latty silty clay | $1,360 | not known | +$273 | Weak |

**A flag is a reason to ask, not proof.** In four of the seven, the auditor did use a different value. Hancock's list has no value before 2022 for its flagged soil's main map symbol, so that land may have been mapped as another soil until then. The check also misses things:

- It can only see soils that cover a lot of land.
- It can't see a value that was already wrong before the update, because that cancels out.

All 120 results are in [township_check.csv](3-proj/township_check.csv). The auditors' values come from [Wyandot](https://wyandotcountyauditor.us)'s "2025 Historical CAUV Rates", [Hancock's list](https://www.co.hancock.oh.us/DocumentCenter/View/343/Soil-Values-From-2007-Through-2022-PDF), [a Crawford presentation](https://ccauditor.crawford-co.org/wp-content/uploads/2024/09/4Presentation-Crawford.pdf), the parcel records described above, and four parcels on Wyandot's website. The `auditor` column has the list's $2,710 for Wyandot's Blount soil, not the $1,820 on the parcels.

### Wyandot: flat Blount soil, 2025

Wyandot's parcels have flat Blount soil at **$1,820 an acre**. The auditor's own list has $2,710 for 2025, the same as ODT.

We looked up four farm parcels on the [auditor's website](https://wyandotcountyauditor.us) in December 2026. Three are in townships with a lot of this soil (Jackson, Mifflin and Ridge). The fourth, in Pitt Township, has none, for comparison:

| Soil on the parcel | Parcels | Value used | Auditor's list and ODT | Soil on the list with the value used |
|---|---|---|---|---|
| Blount silt loam, 0–2% (BOA) | 3 | **$1,820** | $2,710 | Bennington silt loam (BgB) |
| Blount silt loam, 2–6% (BOB) | 1 | **$3,020** | $2,420 | Bono silty clay (Br) |
| Pandora silty clay loam (PA) | 2 | $2,360 | $2,360 | |
| Pewamo silty clay loam (PM) | 2 | $3,570 | $3,570 | |
| Del Rey, Elliott, Kibbie-Blount, Milford and Tiro soils | 1 (comparison) | $2,420–$3,800 | The same for all five | |

All seven of the other soils match the 2025 list, so the parcels are using that list. The two Blount values look like an entry error: each belongs to a different soil, and flat Blount ends up worth less than sloped Blount. The parcels use the older symbols BOA and BOB, which aren't on the list. The list has Blg1A1 and Ble1A1 for the flat soil instead. That may be how it happened, but only the auditor can say.

**The flat soil's value seems to be used across the county.** Three parcels can't show that alone, but the township totals agree with them:

- Townships with little flat Blount rose about as much as expected in 2025: Sycamore, with none, rose $583 an acre against an expected $585.
- Townships with a lot fell far short: Ridge, with 31%, rose $346 against an expected $653.
- Using the auditor's list for every soil, flat Blount explains 96% of the difference between townships. It falls short by about $890 an acre (likely range $780 to $1,010), and $2,710 less $1,820 is $890.

It covers about 32,000 acres of farmed land in CAUV, so the county's 2025 total is about **$28 million too low** ($10 million in taxable value). With $1,820 in the estimate, Wyandot is about 7% below it instead of 12%, similar to its neighbors. [wyandot_townships.csv](3-proj/wyandot_townships.csv) has each township.

**The sloped soil is less certain.** Only one parcel had it, on 3.5 acres. The townships suggest it's too high by about $290 an acre, but the likely range runs from −$30 to $620. If $3,020 is used on all 16,000 farmed acres, it adds back about $10 million.

The website shows 2026 values. Wyandot's last update was in 2025, so the same table applies to both years.

### Wyandot: Milford soil, 2022

The auditor's list has $2,290 for Milford silty clay loam in 2022, where ODT has $2,910. The totals agree with the list. It covers about 10,300 acres, so the county's CAUV was about $6 million lower than with ODT's value in 2022–2024. The 2025 value matches ODT's.

Six other soils with more than 200 acres differ from ODT's table by $210 to $430 in 2022 or 2025. Some are higher and some are lower.

### Clinton: eroded Xenia soil, 2023

Clinton's records value Xenia silt loam, eroded (map symbol XaB2) at **$230 an acre** for every use, in 2023, 2024 and 2025. ODT's 2023 table has $2,210 for that soil as cropland. $230 is the value for woods and conservation land. It covers about 7,700 acres of cropland, so the county's CAUV would be about $15 million (3%) higher with ODT's value. It looks like an entry error, but the auditor may have a reason that the records don't show.

### Crawford: Condit-Bennington soil, 2021

The auditor's slide has $350 in 2021 for map symbol Cr, where ODT has $470. $350 is the lowest value for cropland. It covers about 19,600 acres, so the county's CAUV was about $2 million lower than with ODT's value in 2021–2023. The 2024 value matches ODT's.

The same slide gives flat Tiro soil (TrA) the values ODT has for Tiro on 2 to 6% slopes, in both years. The township totals don't show a shortfall, so that may only be a mistake on the slide.

### Defiance: Hoytville clay, 2023

Hoytville clay rose from $1,930 to $3,440 in ODT's 2023 table, but the totals look as if it barely changed. It covers about 5,800 acres, so the old value would make the county's total about $9 million too low. We haven't seen the county's values, so this is only inferred. The [auditor's page](https://defiance-county.com/auditor/current-agriculuture-use-value.php) links to a "CAUV Soil Types History Chart" that would show its listed value, but the link was broken in December 2026.

## What this means for using the data

- **Don't use ODT's CAUV per acre as the value of farmland.** Use `soil_value` in `county_cauv.csv`. The same goes for the CAUV tax per acre in `county_taxes.csv`.
- **The tax savings from CAUV aren't affected.** A homesite adds the same amount to the CAUV and to the market value.
- **For a single soil, use the [soil map](soil-map.md).** It gives the auditor's own value on 97% of the cropland in the 13 counties whose records use NRCS's map symbols.

## Sources

[0-data/0-county-soils.R](0-data/0-county-soils.R) downloads nine counties' records. The other six (Champaign, Medina, Richland, Stark, Van Wert and Washington) have to be downloaded in a browser. They include owners' names, so the script keeps only the soil and land tables, and the repository has only totals by soil ([county_soil_use.csv](0-data/soils/county_soil_use.csv)) and by county ([county_cauv_parts.csv](0-data/soils/county_cauv_parts.csv)).

Other sources found in December 2026, for anyone who wants to add a county:

| County | What it has | Why it isn't used |
|---|---|---|
| [Summit](https://fiscaloffice.summitoh.net/data-downloads) | Acres by soil and use (`SC713_AGLAND`) | No values |
| [Franklin](https://auditor.franklincountyohio.gov/Auditor/FTP) | CAUV of every parcel, back to 1997 | Not split by soil. In 2024, each house added about $66,000 |
| [Mercer](https://auditor.mercercountyohio.gov/Posts) | The CAUV and acres of each parcel | No soils or land uses. Its CAUV total is 5% below ODT's |
| [Greene](https://gis.greenecountyohio.gov/webgis2/rest/services/PAS/LandUse/MapServer/1) | A map of homesites, woods and cropland made for CAUV | No soils or values. It could be laid over the soil map |

For Pike, Meigs and Gallia we found only pages for looking up one parcel at a time. The state's parcel map has no soils or values, but it would improve the estimates if more counties marked their CAUV parcels, Meigs among them.
