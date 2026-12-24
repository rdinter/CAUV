# What's in a County's CAUV Total

The Ohio Department of Taxation (ODT) reports the total CAUV and enrolled acres of every county. Dividing one by the other looks like the average value of the county's farmland, but it isn't. **The totals also include homesites, which are valued at market price.** This page shows how much that matters, and gives an average for the soils alone.

- **Statewide, about 13% of the CAUV total isn't soil value.** That's roughly $4.2 billion of $32.5 billion in 2025. ODT's totals give $2,032 an acre. The soils alone give about $1,770.
- **It varies a lot by county.** It's about 6% in Clinton County and 46% in Holmes. In 22 counties it's more than a quarter.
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

1. Take the average value of the land that satellites show as cropped or in pasture, from the ODT table the county uses.
2. Count 89% of that land as enrolled farmland, and the rest of the enrolled acres as woods, at the average woodland value of the land that isn't farmed. The 89% comes from the nine counties. Satellites also see lawns, horse pasture and small farms that aren't enrolled.
3. Take the result away from ODT's average. What's left is homesites and other land that isn't priced by its soil.

**How close is it?** Each of the nine counties was estimated without using its own records. The estimates were off by 4% on average, and by 11% at most (Fairfield).

| County | ODT's average | Soils alone | Not soils |
|---|---|---|---|
| Hamilton | $3,331 | $1,370 | 59% |
| Cuyahoga | $3,799 | $1,573 | 59% |
| Summit | $3,410 | $1,574 | 54% |
| Holmes (records) | $1,919 | $1,032 | 46% |
| Medina | $2,600 | $1,432 | 45% |
| Geauga | $2,068 | $1,220 | 41% |
| Fairfield (records) | $2,915 | $1,761 | 40% |
| Franklin | $4,070 | $2,511 | 38% |
| Lake | $2,111 | $1,313 | 38% |
| Harrison | $699 | $441 | 37% |
| Tuscarawas (records) | $1,015 | $640 | 37% |

Most of these counties have small farms, expensive land, or both.

## Counties that changed how they report

- **Stark, 2019:** CAUV rose from $915 to $1,542 an acre in a year with no new values. Market value rose by the same amount, so about $90 million of land at market price was probably added to both.
- **Warren, 2020:** the reverse. About $55 million came out of both. Warren's total is now 10% *below* the estimate for its soils, so it may no longer include homesites.

## Counties below their estimate

Seven counties report less CAUV than the estimate for their soils alone. Union, Ross and Wyandot are within 4%, and Warren is covered above. The other three are in the hills of southern Ohio:

| County | ODT's average | Soils alone (estimate) | Difference |
|---|---|---|---|
| Meigs | $544 | $663 | −18% |
| Pike | $726 | $847 | −14% |
| Vinton | $515 | $581 | −11% |

**In all three, the estimate probably counts too much farmland.** Farmed land is worth several times as much as woods there, so the result depends heavily on how much of each is enrolled.

- **Meigs:** satellites show 52,000 acres of crops and pasture. Farmers reported 38,500 acres of cropland and pasture in the 2022 Census of Agriculture. ODT's own totals suggest at most about 35,000: Meigs's CAUV has followed its soils closely through six tables since 2010, as if 41% of the enrolled land were farmed. With that share, the estimate is $557, within 3% of ODT's $544.
- **Pike:** 171,600 acres are enrolled, but the Census counts only 87,500 acres of land in farms, so much of the enrolled land is probably timber. ODT's $726 fits about 50,000 farmed acres. The Census has 57,000 and satellites 71,000. Pike's soils aren't the problem, because 94% of its farmed acres match an ODT soil exactly. Its history can't settle it, because some of its [older acres are wrong](errata-tax-data.md).
- **Vinton:** the same pattern as Meigs. Satellites show 34,000 acres and the Census 20,400.

So the estimates for these counties are probably too high. We can't tell whether their totals include homesites. That would take the auditors' records, and we found no download for Meigs or Pike.

**The Conservation Reserve Program (CRP) explains some of Pike and Vinton, but not Meigs.** ODT gives land in a federal conservation program the lowest value ($230), but satellites see it as grass, so the estimate can count it as farmland. The county records show auditors do use the low value: Logan has 3,702 acres coded as CRP, and [USDA](https://www.fsa.usda.gov/tools/informational/reports/conservation-statistics/crp) counts 3,776 there in 2025.

| County | CRP acres, 2025 | Share of enrolled land | Gap now | Gap with CRP taken out of farmland |
|---|---|---|---|---|
| Meigs | 910 | 1% | −18% | −18% |
| Pike | 6,761 | 4% | −14% | −10% |
| Vinton | 2,093 | 3% | −11% | −9% |

Pike's CRP nearly doubled between 2020 and 2023 (3,494 to 6,441 acres), which is also when its gap opened: it was only about 3% on the 2020 table. The estimates in `county_cauv.csv` don't take CRP out, because doing so made them slightly worse in the nine counties with records (off by 4.2% on average instead of 3.6%).

*The history check* is in [3-proj/county_cauv_history.csv](3-proj/county_cauv_history.csv). Each new ODT table changes farmed land and woods by different amounts, so the way a county's total moves shows how much of each it has. In the nine counties with records, it came within 0.08 of the farmed share in five. In the others it was 0.13 to 0.51 too high, the most where homesites are a large part of the total. It was never too low. Using Census acres for every county instead of satellites was tried too, but it made the estimates worse (off by 12% on average).

## Something to ask Clinton County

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

Medina and Stark would be the most useful to add, because their totals are far above their soils and they can only be estimated so far. For Pike, Meigs and Gallia we found only pages for looking up one parcel at a time.
