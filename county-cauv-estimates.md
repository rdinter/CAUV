# Estimating Each County's Soil Value

The Ohio Department of Taxation's (ODT's) county CAUV totals [include homesites at market price](county-cauv.md), so they can't show what a county's soils are worth. Twenty-five counties publish records that do, and 21 of those match the 2025 totals. This page explains how the soils are estimated in the other 67 (four counties' records already use the 2026 table), and looks at the counties that don't fit. The results for all 88 are in [3-proj/county_cauv.csv](3-proj/county_cauv.csv).

## How the estimates are made

[3-proj/3-county-cauv.R](3-proj/3-county-cauv.R) works out the value of the soils from the [soil map](soil-map.md):

1. **Find the enrolled land.** Ohio's [statewide parcel map](https://ohioparcels-geohio.hub.arcgis.com) marks the parcels that [qualify for CAUV](county-soil-values.md#which-land-is-in-cauv), as of 2023. In 53 counties, the marked parcels add up to within 20% of the acres ODT reports.
2. **See how much of it is farmed.** [0-data/0-cauv-parcels.R](0-data/0-cauv-parcels.R) lays those parcels over the soil map and satellite crop maps.
3. **Fill in the other counties.** Satellites also see farmed land that isn't in CAUV, and there is more of it where fewer acres are enrolled. Where 80% of a county's land is in CAUV, about 88% of its farmed land is. Where 30% is, it's about 59%. The other counties use this pattern.
4. **Value it.** Farmed land gets its soil's cropland value and the rest gets the woodland value, from the ODT table the county uses. The farmed share is scaled up by 6%, because auditors count slightly more land as farmed than satellites see.
5. **Take the result away from ODT's average.** What's left is homesites and other land that isn't priced by its soil.

## How close they are

Each of the 25 counties with records was estimated without using its own records. The estimates were off by 4% on average, and by 12% at most. (Ten of the counties were added later. For the nine whose records use the same table, the estimates made before that were off by 4% on average, and by 6% at most.) The 12% was Medina, whose soils came out at \$1,168 an acre when the records give \$1,334. Satellites see only 63% of its CAUV land as farmed, but the auditor counts 78%. Other counties with many small farms could be too low as well, though Stark was less than 2% off. They are less certain where few acres are enrolled and the parcels aren't marked, such as Cuyahoga and Summit.

## Counties below their estimate

Thirteen counties report less CAUV than the estimate for their soils. Twelve are within about 8%, which is inside the largest error in the test above. Most are in the flat northwest, where homesites are a small part of the total. The other is Wyandot, at 11% below. [Its most common soil has the wrong value](county-soil-values.md#wyandot-flat-blount-soil-2025).

### Meigs, Vinton and Pike

Our first estimates for these three were far above what ODT reports. **The estimates were wrong, not the counties.** They assumed that nearly all of a county's farmed land is in CAUV. In the hills of southern Ohio, much of it isn't, and much of the enrolled land is woods.

| County | Land in CAUV | Farmed share of it | ODT's average | Soils alone (estimate) |
|---|---|---|---|---|
| Vinton | 29% | 20% | \$515 | \$408 |
| Meigs | 31% | 39% | \$544 | \$542 |
| Pike | 61% | 33% | \$726 | \$790 |

- **Vinton's CAUV land is mostly timber.** The state's map marks 65% of the acres in its CAUV parcels as timber, and satellites see crops or pasture on only 19%. ODT's total is now 26% above the soils, which leaves room for homesites, as in other counties. The marked parcels cover 81% of the acres that ODT reports.
- **Meigs doesn't mark its CAUV parcels,** so its farmed share comes from the pattern in other counties. Two other sources fit it. ODT's own totals since 2010 behave as if 41% of the enrolled land is farmed (see [the history check](#the-history-check)). And it implies about 34,000 farmed acres in CAUV, a little under the 38,500 acres of cropland and pasture that farmers reported for the whole county in the 2022 Census of Agriculture. Its soils are probably worth \$500–\$620 an acre, or about \$450 if it's more like Vinton. So we can't tell whether its total includes homesites. The best evidence for the method here is from other counties in the southern and southeastern hills, estimated the same way: \$532 in Washington when its records give \$558, \$481 in Morgan (records \$489), \$527 in Belmont (records \$498) and \$684 in Adams (records \$712).
- **Pike** is 8% below. The Conservation Reserve Program (CRP) could explain most of that. ODT gives land in federal conservation programs the lowest value (\$230), but satellites see it as grass, so the estimate can count it as farmland. Pike has 6,761 acres in CRP ([USDA](https://www.fsa.usda.gov/tools/informational/reports/conservation-statistics/crp), 2025), or 4% of its enrolled land. If all of it is counted as farmland, taking it out lowers the estimate to about \$735. Meigs has only 910 acres. The county records show that auditors do use the low value: Logan has 3,702 acres coded as CRP, and USDA counts 3,776 there. Some of Pike's [older acres are also wrong](errata-tax-data.md) in ODT's table.

## The history check

This is a second way to work out how much of a county's enrolled land is farmed. Each new ODT table changes farmed land and woods by different amounts, so the way a county's total moves shows how much of each it has. In the 25 counties with records, it came within 0.10 of the farmed share in 15. In Clermont it was 0.15 too low. In the other nine it was 0.11 to 0.51 too high, the most where homesites are a large part of the total. The results are in [3-proj/county_cauv_history.csv](3-proj/county_cauv_history.csv).
