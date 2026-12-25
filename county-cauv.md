# What's in a County's CAUV Total

The Ohio Department of Taxation (ODT) reports the total CAUV and enrolled acres of every county. Dividing one by the other looks like the average value of the county's farmland, but it isn't. **The totals also include homesites, which are valued at market price.** This page shows how much that matters, and gives an average for the soils alone.

- **Statewide, about 11% of the CAUV total isn't soil value.** That's roughly $3.7 billion of $32.5 billion in 2025. ODT's totals give $2,032 an acre. The soils alone give about $1,800.
- **It varies a lot by county.** It's about 6% in Clinton County and 46% in Holmes. In 30 counties it's more than a quarter.
- **[3-proj/county_cauv.csv](3-proj/county_cauv.csv)** has the estimate for all 88 counties.

## Why homesites are included

[ODT's rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34) tells county auditors to value one acre for each home on a farm "in the same manner as similar homesites in the area on a market value basis" (paragraph I). A parcel's "agricultural use land value" is then the value of its soils plus "the value of the homesites" (paragraph K). ODT's county table doesn't mention this.

One acre can outweigh the rest of a small farm. In Fairfield County a homesite averages $78,000, about as much as 34 acres of the county's cropland under CAUV.

## What county records show

Nine county auditors let anyone download their appraisal records. These list every CAUV parcel by soil and use, with the acres and value of each.

| County | Soils | Homesites | Other land at market price | ODT's 2025 total |
|---|---|---|---|---|
| Clinton | $514M | $32M | $0M | $545M |
| Erie | $211M | $28M | $25M | $239M |
| Fairfield | $359M | $164M | $60M | $587M |
| Holmes | $213M | $160M | $57M | $395M |
| Logan | $471M | $42M | $38M | $522M |
| Morgan | $71M | $25M | $3M | $95M |
| Ottawa | $263M | $26M | $8M | $292M |
| Tuscarawas | $155M | $89M | $5M | $245M |
| Pickaway* | $591M | $121M | $1M | $702M |

\* Pickaway's records already use the 2026 table, so they can't be compared directly with the 2025 total.

- **The soils fall short of ODT's total in every county.** Adding the homesites comes within 2% of it in six of the eight that can be compared.
- **Fairfield** also counts its other land at market price, such as extra yard around a house. **Holmes** seems to count part of it.

### How the land is used

ODT's table has one value for cropland and a lower one for woods. The records show how much of each is enrolled:

| County | Cropland | Pasture | Woodland | Conservation | Other |
|---|---|---|---|---|---|
| Pickaway | 92% | | 5% | 3% | 0% |
| Ottawa | 90% | 0% | 5% | 5% | 0% |
| Clinton | 89% | 2% | 9% | 0% | 0% |
| Logan | 80% | 4% | 14% | 2% | 0% |
| Erie | 78% | 1% | 12% | 0% | 8% |
| Fairfield | 72% | 4% | 21% | 1% | 2% |
| Holmes | 65% | 0% | 33% | 0% | 2% |
| Tuscarawas | 45% | 1% | 52% | 0% | 1% |
| Morgan | 15% | 18% | 65% | 1% | 1% |

Conservation land gets the lowest value ($230) whatever its soil. "Other" is mostly roads, ponds and waste land.

## The estimate for every county

For the other 79 counties, [3-proj/3-county-cauv.R](3-proj/3-county-cauv.R) works out the value of the soils from the [soil map](soil-map.md):

1. **Find the enrolled land.** Ohio's [statewide parcel map](https://ohioparcels-geohio.hub.arcgis.com) marks the parcels that qualify for CAUV. In 53 counties, the marked parcels add up to within 20% of the acres ODT reports.
2. **See how much of it is farmed.** [0-data/0-cauv-parcels.R](0-data/0-cauv-parcels.R) lays those parcels over the soil map and satellite crop maps.
3. **Fill in the other counties.** Satellites also see farmed land that isn't in CAUV, and there is more of it where fewer acres are enrolled. Where 80% of a county's land is in CAUV, about 88% of its farmed land is. Where 30% is, it's about 59%. The other counties use this pattern.
4. **Value it.** Farmed land gets its soil's cropland value and the rest gets the woodland value, from the ODT table the county uses. The farmed share is scaled up by 7%, because auditors count slightly more land as farmed than satellites see.
5. **Take the result away from ODT's average.** What's left is homesites and other land that isn't priced by its soil.

**How close is it?** Each of the nine counties was estimated without using its own records. The estimates were off by 3% on average, and by 7% at most (Erie). They are less certain where few acres are enrolled and the parcels aren't marked, such as Cuyahoga and Summit.

| County | ODT's average | Soils alone | Not soils |
|---|---|---|---|
| Cuyahoga | $3,799 | $682 | 82% |
| Summit | $3,410 | $1,040 | 70% |
| Hamilton | $3,331 | $1,233 | 63% |
| Lake | $2,111 | $870 | 59% |
| Medina | $2,600 | $1,181 | 55% |
| Geauga | $2,068 | $944 | 54% |
| Holmes (records) | $1,919 | $1,032 | 46% |
| Hocking | $966 | $539 | 44% |
| Franklin | $4,070 | $2,305 | 43% |
| Stark | $2,466 | $1,428 | 42% |

Most of these counties have small farms, expensive land, or both.

## Counties that changed how they report

- **Stark, 2019:** CAUV rose from $915 to $1,542 an acre in a year with no new values. Market value rose by the same amount, so about $90 million of land at market price was probably added to both.
- **Warren, 2020:** the reverse. About $55 million came out of both. Warren's total is now within 4% of the estimate for its soils, so it may no longer include homesites.

## Counties below their estimate

Thirteen counties report less CAUV than the estimate for their soils. Twelve are within about 8%, close to the largest error in the test above. Most are in the flat northwest, where homesites are a small part of the total. The other is Wyandot, at 11% below. [One soil seems to be undervalued there](#wyandot-flat-blount-soil).

### Meigs, Vinton and Pike

Earlier versions of this page showed these three far below their estimates. **The estimates were wrong, not the counties.** They assumed that nearly all of a county's farmed land is in CAUV. In the hills of southern Ohio, much of it isn't, and much of the enrolled land is woods.

| County | Land in CAUV | Farmed share of it | ODT's average | Soils alone (estimate) |
|---|---|---|---|---|
| Vinton | 29% | 20% | $515 | $409 |
| Meigs | 31% | 39% | $544 | $544 |
| Pike | 61% | 33% | $726 | $792 |

- **Vinton's CAUV land is mostly timber.** The state's map marks 65% of the acres in its CAUV parcels as timber, and satellites see crops or pasture on only 19%. ODT's total is now 26% above the soils, which leaves room for homesites, as in other counties. The marked parcels cover 81% of the acres that ODT reports.
- **Meigs doesn't mark its CAUV parcels,** so its farmed share comes from the pattern in other counties. Two other sources fit it. ODT's own totals since 2010 behave as if 41% of the enrolled land is farmed (see the history check below). And it implies about 34,000 farmed acres in CAUV, a little under the 38,500 acres of cropland and pasture that farmers reported for the whole county in the 2022 Census of Agriculture. Its soils are probably worth $505–$590 an acre, or about $445 if it's more like Vinton. So we can't tell whether its total includes homesites.
- **Pike** is 8% below. The Conservation Reserve Program (CRP) could explain most of that. ODT gives land in federal conservation programs the lowest value ($230), but satellites see it as grass, so the estimate can count it as farmland. Pike has 6,761 acres in CRP ([USDA](https://www.fsa.usda.gov/tools/informational/reports/conservation-statistics/crp), 2025), or 4% of its enrolled land. If all of it is counted as farmland, taking it out lowers the estimate to about $735. Meigs has only 910 acres. The county records show that auditors do use the low value: Logan has 3,702 acres coded as CRP, and USDA counts 3,776 there. Some of Pike's [older acres are also wrong](errata-tax-data.md) in ODT's table.

*The history check* is in [3-proj/county_cauv_history.csv](3-proj/county_cauv_history.csv). Each new ODT table changes farmed land and woods by different amounts, so the way a county's total moves shows how much of each it has. In the nine counties with records, it came within 0.08 of the farmed share in five. In the others it was 0.13 to 0.50 too high, the most where homesites are a large part of the total.

## Soil values to ask two counties about

### Wyandot: flat Blount soil

Wyandot's 2025 total looks as if **Blount silt loam on 0 to 2% slopes was valued at about $1,700 an acre instead of ODT's $2,710.** We haven't seen the county's records, so this is a conclusion from ODT's totals, not proof.

ODT reports CAUV by taxing district, so we compared how much each of the 13 townships rose in the 2025 reappraisal with how much ODT's new table says it should have:

- Townships with little flat Blount rose about as much as expected: Sycamore, with none, rose $583 an acre against an expected $578.
- Townships with a lot fell far short: Ridge, with 31%, rose $346 against an expected $646.
- This one soil explains 93% of the difference between townships. It falls short by about $1,025 an acre (likely range $840 to $1,210). Blount on 2 to 4% slopes shows no shortfall, and neither did flat Blount in the 2022 update.

A rate entered as $1,710 instead of $2,710 would fit best. The old value of $1,950 left in place fits less well. It covers about 32,000 acres of farmed land in CAUV, so at $1,710 the county's total would be about $32 million (7%) too low. That would leave Wyandot about 5% below its estimate, similar to its neighbors.

The auditor publishes its own list of rates, "2025 Historical CAUV Rates", which would settle it. Its website blocks scripts, so it has to be opened in a browser. [3-proj/3-wyandot-townships.R](3-proj/3-wyandot-townships.R) makes the comparison, and [wyandot_townships.csv](3-proj/wyandot_townships.csv) has the results.

### Clinton: eroded Xenia soil

Clinton's records value Xenia silt loam, eroded (map symbol XaB2) at **$230 an acre** for every use, in 2023, 2024 and 2025. ODT's 2023 table has $2,210 for that soil as cropland. $230 is the value for woods and conservation land. It covers about 7,700 acres of cropland, so the county's CAUV would be about $15 million (3%) higher with ODT's value. It looks like an entry error, but the auditor may have a reason that the records don't show.

## What this means for using the data

- **Don't use ODT's CAUV per acre as the value of farmland.** Use `soil_value` in `county_cauv.csv`. The same goes for the CAUV tax per acre in `county_taxes.csv`.
- **The tax savings from CAUV aren't affected.** A homesite adds the same amount to the CAUV and to the market value.
- **For a single soil, use the [soil map](soil-map.md).** It gives the auditor's own value on 97% of the cropland in the nine counties.

## Sources

[0-data/0-county-soils.R](0-data/0-county-soils.R) downloads the nine counties' records. They include owners' names, so the script keeps only the soil and land tables, and the repository has only totals by soil ([county_soil_use.csv](0-data/soils/county_soil_use.csv)) and by county ([county_cauv_parts.csv](0-data/soils/county_cauv_parts.csv)).

Other sources found in December 2026, for anyone who wants to add a county:

| County | What it has | Why it isn't used |
|---|---|---|
| [Summit](https://fiscaloffice.summitoh.net/data-downloads) | Acres by soil and use (`SC713_AGLAND`) | No values |
| [Franklin](https://auditor.franklincountyohio.gov/Auditor/FTP) | CAUV of every parcel, back to 1997 | Not split by soil. In 2024, each house added about $66,000 |
| [Champaign](https://auditor.co.champaign.oh.us/Posts?category=CAMA+Data), [Van Wert](https://auditor.vanwertcountyohio.gov/Posts), [Washington](https://auditorwashingtoncountyohio.gov/Posts?category=Data+Downloads) | Appraisal records | The sites block scripts. Download them in a browser |
| [Mercer](https://auditor.mercercountyohio.gov/Posts) | A smaller table of parcels | Same. It may not have soils |
| [Stark](https://portal-starkcountyohio.opendata.arcgis.com/pages/data-downloads) | Appraisal records | The county's site blocks scripts |
| [Richland](https://www.richlandcountyoh.gov/departments/auditor/camadata) | Appraisal records | On Google Drive, so download by hand |
| [Medina](https://medinacountyauditor.org/download-data.htm) | Appraisal records | The site's security certificate had expired |
| [Greene](https://gis.greenecountyohio.gov/webgis2/rest/services/PAS/LandUse/MapServer/1) | A map of homesites, woods and cropland made for CAUV | No soils or values. It could be laid over the soil map |

Medina and Stark would be the most useful to add, because their totals are far above their soils and they can only be estimated so far. For Pike, Meigs and Gallia we found only pages for looking up one parcel at a time. The state's parcel map has no soils or values, but it would improve the estimates if more counties marked their CAUV parcels, Meigs among them.
