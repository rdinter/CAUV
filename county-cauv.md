# What's in a County's CAUV Total

The Ohio Department of Taxation (ODT) reports the total CAUV and enrolled acres of every county. Dividing one by the other looks like the average value of the county's farmland, but it isn't. **In most counties, the totals also include homesites, which are valued at market price.** (Hancock, Pike, Union and Warren are exceptions [now](#which-other-counties-leave-out-land-at-market-price).) This page shows how much that matters, and gives an average for the soils alone.

- **Statewide, about 11% of the CAUV total isn't soil value.** That's roughly \$3.6 billion of \$32.5 billion in 2025. ODT's totals give \$2,032 an acre. The soils alone give about \$1,800, by our estimate.
- **It varies a lot by county.** It's about 6% in Clinton County and 49% in Medina. In 30 counties it's more than a quarter.
- **[3-proj/county_cauv.csv](3-proj/county_cauv.csv)** has the estimate for all 88 counties.

**The dollar amounts here are values, not taxes.** They're the full CAUV. Property tax is charged on 35% of it, called the taxable or assessed value, and is then a few percent of that.

Two other pages go with this one:

- **[Estimating Each County's Soil Value](county-cauv-estimates.md):** how the soils are estimated in the other counties, how close the estimates are, and the counties that don't fit.
- **[Did Counties Use ODT's Soil Values?](county-soil-values.md):** a check for soils that an auditor may have given a different value from ODT's.

## What each number is

| Number | Where it comes from |
|---|---|
| **ODT's total** | What ODT reports for the county. It's the value of the soils, plus homesites in most counties, plus other land at market price in some |
| **Soils, from records** | The CAUV of the soils alone, added up from the auditor's own records. 21 counties |
| **Soils, estimated** | Our estimate of the same thing, for the 67 counties without usable records |

**The estimates aren't an attempt to reproduce ODT's total.** They're only the soil part of it. The difference between the two is homesites and other land at market price, plus any error in the estimate. [county_cauv.csv](3-proj/county_cauv.csv) says in its `source` column which counties are estimated.

## Why homesites are included

[ODT's rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34) tells county auditors to value one acre for each home on a farm "in the same manner as similar homesites in the area on a market value basis" (paragraph I). A parcel's "agricultural use land value" is then the value of its soils plus "the value of the homesites" (paragraph K). ODT's county table doesn't mention this.

One acre can outweigh the rest of a small farm. In Fairfield County a homesite averages \$78,000, about as much as 34 acres of the county's cropland under CAUV.

## What county records show

Twenty-five county auditors let anyone download the land in their appraisal records. All but one list every CAUV parcel by soil and use, with the acres and value of each. Stark's don't have the soils, but they have enough to separate their total value from everything else.

| County | Soils (records) | Homesites (records) | Other land at market price (records) | ODT's 2025 total |
|---|---|---|---|---|
| Adams | \$183M | \$23M | \$6M | \$214M |
| Belmont | \$67M | \$17M | \$15M | \$98M |
| Brown | \$360M | \$47M | \$22M | \$411M |
| Carroll | \$106M | \$45M | \$4M | \$154M |
| Champaign | \$492M | \$38M | \$15M | \$542M |
| Clinton | \$514M | \$32M | \$0M | \$545M |
| Erie | \$211M | \$28M | \$25M | \$239M |
| Fairfield | \$359M | \$164M | \$60M | \$587M |
| Fayette | \$676M | \$23M | \$26M | \$702M |
| Holmes | \$213M | \$160M | \$57M | \$395M |
| Huron | \$519M | \$34M | \$0M | \$554M |
| Knox | \$339M | \$88M | \$27M | \$461M |
| Logan | \$471M | \$42M | \$38M | \$522M |
| Lorain | \$189M | \$75M | \$110M | \$265M |
| Medina | \$149M | \$133M | | \$308M |
| Morgan | \$71M | \$25M | \$3M | \$95M |
| Ottawa | \$263M | \$26M | \$8M | \$292M |
| Seneca | \$711M | \$35M | \$29M | \$772M |
| Stark** | \$219M | \$101M | \$60M | \$370M |
| Tuscarawas | \$155M | \$89M | \$5M | \$245M |
| Washington | \$108M | \$45M | \$2M | \$151M |
| Clermont* | \$154M | \$132M | | \$256M |
| Pickaway* | \$591M | \$121M | \$1M | \$702M |
| Richland* | \$284M | \$50M | | \$374M |
| Van Wert* | \$663M | \$14M | \$3M | \$706M |

\* These records already use the 2026 table, so they can't be compared directly with the 2025 total.

\** Stark's records are for tax year 2026, which still uses the 2024 table. They have about 4% more parcels than ODT's 2025 total.

- **The soils fall short of ODT's total in every county.** Adding the homesites comes within about 2% of it in 12 of the 21 that can be compared.
- **Other land at market price,** such as extra yard around a house, seems to count in some counties and not in others. In **Adams, Belmont, Fairfield, Knox, Seneca** and **Stark**, the total only fits if it's counted. In **Lorain** it isn't: it would add \$110 million to a total that already fits. **Holmes** seems to count part of it.
- **Medina** still falls \$26 million (9%) short with the homesites added, and we don't know why. Its file is from July 2026, so it may have changed since ODT's total was reported.

### How the land is used

ODT's table has one value for cropland and a lower one for woods. The records show how much of each is enrolled:

| County | Cropland | Pasture | Woodland | Conservation | Other |
|---|---|---|---|---|---|
| Van Wert | 95% | 0% | 4% | 1% | |
| Pickaway | 92% | | 5% | 3% | 0% |
| Fayette | 90% | 1% | 4% | 3% | 2% |
| Ottawa | 90% | 0% | 5% | 5% | 0% |
| Clinton | 89% | 2% | 9% | 0% | 0% |
| Seneca | 86% | | 10% | 2% | 2% |
| Champaign | 84% | 3% | 12% | 1% | 0% |
| Huron | 80% | | 17% | 2% | 1% |
| Logan | 80% | 4% | 14% | 2% | 0% |
| Erie | 78% | 1% | 12% | 0% | 8% |
| Lorain | 73% | 2% | 21% | 1% | 3% |
| Richland | 72% | 3% | 24% | 1% | |
| Fairfield | 72% | 4% | 21% | 1% | 2% |
| Brown | 70% | 0% | 29% | 1% | 0% |
| Knox | 70% | 0% | 29% | | 1% |
| Holmes | 65% | 0% | 33% | 0% | 2% |
| Medina | 78% | 0% | 21% | 0% | 0% |
| Stark | 65% | 9% | 27% | | |
| Clermont | 55% | 0% | 44% | 0% | 1% |
| Belmont | 53% | | 47% | | 0% |
| Carroll | 49% | 0% | 51% | 0% | |
| Tuscarawas | 45% | 1% | 52% | 0% | 1% |
| Adams | 27% | 18% | 53% | 0% | 1% |
| Washington | 23% | 17% | 59% | | 1% |
| Morgan | 15% | 18% | 65% | 1% | 1% |

Conservation land gets the lowest value (\$230) whatever its soil. "Other" is mostly roads, ponds and waste land.

## The soils alone in every county

For 21 of the counties above, the value of the soils comes from their own records. The other 67 counties are estimated. They include the four marked * above, whose records already use the 2026 table. The estimates come from the [soil map](soil-map.md), the state's parcel map and satellite crop maps. Tested on the counties with records, the estimates were off by 4% on average, and by 12% at most. [The estimates page](county-cauv-estimates.md) explains how they're made.

These ten counties have the largest share that isn't soil value:

| County | ODT's average | Soils alone (estimated, unless marked "records") | Not soils |
|---|---|---|---|
| Cuyahoga | \$3,799 | \$679 | 82% |
| Summit | \$3,410 | \$1,037 | 70% |
| Hamilton | \$3,331 | \$1,229 | 63% |
| Lake | \$2,111 | \$866 | 59% |
| Geauga | \$2,068 | \$941 | 54% |
| Medina (records) | \$2,600 | \$1,334 | 49% |
| Holmes (records) | \$1,919 | \$1,032 | 46% |
| Hocking | \$966 | \$537 | 44% |
| Franklin | \$4,070 | \$2,297 | 44% |
| Stark (records) | \$2,466 | \$1,442 | 42% |

Most of these counties have small farms, expensive land, or both.

## Counties whose totals changed without new values

- **Stark, 2019:** CAUV rose from \$915 to \$1,542 an acre in a year with no new values. The county's reappraisal was the year before, in 2018. (CAUV fell 31% that year, but that was expected: ODT's values for Stark's soils fell 32%.) The total went up by \$92 million on nearly the same acres, and the market value of the same land went up by \$89 million. Both are values, not taxes, so a new levy or a higher tax rate can't explain it. **Land at market price, both homesites and other land, was missing from ODT's totals through 2018 and was added in 2019.** The value that owners were taxed on hardly changed ([how we know](#stark-the-owners-values-didnt-change)). From 2010 to 2018, the total was only \$4–\$12 million above our estimate for the soils alone. Since 2019 it has been about \$100 million or more above. The [phase-in of the 2017 reform](formula-history.md) doesn't explain the jump either: Stark's 2018 total fits ODT's phased-in values (about \$860 an acre for its soils), not the full drop (about \$716), and correcting that mistake would have added only about \$144 an acre, not \$627.
- **Stark, 2010:** the reverse of 2019. CAUV fell from \$723 to \$409 an acre, again with no new values. The total went down by \$54 million and the market value by \$48 million. The 2009 total was about \$55 million above our estimate for the soils, and the 2010 total about \$4 million. So it looks as if Stark's totals had land at market price in 2009, left it out from 2010 to 2018, and have had it again since 2019. The county's parcel records show that it was left out from 2010 on. They don't have 2009, but another ODT table does: the taxed value of Stark's agricultural land *rose* from \$258 to \$271 million in 2010 ([below](#which-other-counties-leave-out-land-at-market-price)). So the drop was very likely only in the report. We don't have ODT's soil values before 2009, but other counties give a clue. Next to the typical county on the same schedule, Stark's CAUV per acre was 24% to 44% higher from 2003 to 2008, and 41% lower in 2010. So the land at market price was probably in the total for years before 2010.
- **Warren, 2020:** the reverse. CAUV fell by \$55 million and market value by \$74 million, again with no new values. The CAUV acres also fell by about 5,000, but there were only 34 fewer parcels out of about 3,700. **Homesites were left out of ODT's totals starting in 2020, and probably other land at market price too.** What owners were taxed on didn't follow ([how we know](#warren-the-taxable-value-didnt-follow)). Warren's total is now within about 5% of the estimate for its soils alone, which fits.
- **Geauga, 2024:** CAUV rose from \$1,465 to \$2,079 an acre, the year after its reappraisal. This one is different from the others. The parcels hardly changed (−0.8%) and neither did their market value (−1.3%), but the CAUV acres fell by 13%, about 3 acres a parcel, and the CAUV total rose by \$29 million. All 27 of its tax districts with CAUV land in both years lost acres. We looked up three parcels in the county's property records, all the CAUV land in two of the districts, and they match ODT's figures. Two things changed:
    - **How the acres are counted.** ODT's acres used to be the whole parcel, including homesites and other land that isn't on CAUV. Since 2024 they're only the land on CAUV.
    - **Which land is on CAUV.** On the three parcels, about 12 of 72 acres moved from CAUV to market price, most of it cropland. That raised their total from \$361,000 to \$562,000 with no new soil values.

    Of the 22 acres these parcels lost in ODT's table, about 10 were the change in counting and 12 were land that moved. The records also went from two decimals to four and some of the land uses changed, so the county may have measured its CAUV land again. That's a guess, and three parcels can't show that the same thing happened everywhere. Our estimate for Geauga's soils (\$941 an acre) uses whole parcels, so it may be a little off.
- **Lorain, 2023:** CAUV fell from \$1,097 to \$948 an acre, the year before its reappraisal. The total went down by \$21 million (13%) on the same acres, while the market value rose 1%. **2023 is the first year that fits ODT's soil values. The years just before it are higher, most likely because of how the county classified some land.** We compared each parcel's CAUV with its soils at ODT's values ([how](county-soil-values.md#the-parcel-check)):

    | Year | Parcels within 2% of ODT's values | CAUV of the typical parcel, compared with ODT's values |
    |---|---|---|
    | 2020 | 34% | 3% higher |
    | 2021 | 24% | 7% higher |
    | 2022 | 23% | 8% higher |
    | 2023 | 68% | The same |
    | 2024 | 96% | The same |

    The county's value for each soil was mostly right all along. For example, land that is all flat Mahoning silt loam was at ODT's \$530 in 2021, 2022 and 2023. But 91% of parcels got a new CAUV in 2023, when there was no new table.

    There's a public explanation. In early 2023 the auditor [agreed to change how the county applies CAUV](https://ofbf.org/2023/02/08/lorain-county-cauv-designation-change/), starting that year. Waterways, fence lines and land with structures had been classed as "residual", which is valued higher. Now they get a CAUV crop value. So the total fell because more land got a CAUV rate, not because a soil value was corrected. The records don't include the older land classes, so we can't check this parcel by parcel, but the timing fits, and so does the size: the typical parcel fell by about \$50 an acre, and a few by much more. The change lasted: the same acres fit in 2024 and 2025. It's hard to see in the totals because everything went up in the 2024 reappraisal.

Four more changes are smaller, and we can't explain them fully. In all four, the acres changed by about 1% or less:

| County | Year | CAUV per acre | Change | Market value of the land | What the districts show |
|---|---|---|---|---|---|
| Coshocton | 2025 | \$1,149 to \$1,047 | −9% | −2% | 2024 was too high. It counted land that isn't in CAUV (below) |
| Guernsey | 2023 | \$600 to \$660 | +10% | +5% | It follows market value closely, so it's probably homesites |
| Gallia | 2024 | \$734 to \$674 | −8% | +1% | It fell in nearly every district, whatever happened to market value. Probably updated land records (below) |
| Vinton | 2025 | \$574 to \$515 | −10% | 0% | It fell in nearly every district too. The 2024 value was probably too high, and was corrected (below) |

**In Coshocton, 2024 was too high, not 2025 too low.** ODT's 2024 total includes about 180 parcels that aren't in CAUV. The auditor publishes every parcel's value and soils by year, so we can sort the parcels by whether they have any soils valued under CAUV ([script](3-proj/3-coshocton-check.R)):

| Parcels in the auditor's records | 2024 | 2025 |
|---|---|---|
| With CAUV soils | \$259.8M (5,514 parcels) | \$255.7M (5,620) |
| Without CAUV soils | \$20.2M (178) | \$19.5M (189) |
| Both | \$280.1M (5,692) | \$275.2M (5,809) |
| **ODT's total** | **\$279.8M (5,684)** | **\$255.7M (5,618)** |

- **Most of the 178 are in a different program.** 133 have the [land use codes](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-10) for Ohio's Forest Tax Law (123 and 124). It [taxes certified forest at half the local rate](https://codes.ohio.gov/ohio-revised-code/section-5713.23), and [the same land can't be in CAUV too](https://www.lakecountyohio.gov/auditor/forestry/). In the auditor's file, the "CAUV" of most of the 178 is their market value with the woods at exactly half.
- **ODT's total counted them in 2024 and not in 2025.** That's \$20 million of the \$24 million drop. Without them, CAUV fell by less than 2%. The tax districts show the same thing. In the 28 that have both kinds of parcels, ODT's total matches all of the parcels in 23 districts in 2024, and only the ones with soils in 22 districts in 2025.
- **Homesites weren't left out.** In 2025, ODT's total matches the auditor's values with the homesites in them. The soils alone come to only \$185 million.

So use 2025 instead of 2024. We don't know whether the county or ODT caught the mistake. (We downloaded the records in December 2026.)

**Gallia seems to have updated its land records.** We looked up two parcels in the auditor's records, both mostly or all woods now:

- **One was in CAUV as 105 acres of a single good soil and 61 acres of woods.** Allegheny loam at ODT's values (\$610, then \$1,860) gives exactly its CAUV in 2022 (\$78,080) and 2023 (\$209,330). In 2024, with no new ODT table, it fell to \$70,750, and in 2025 to \$38,180. Now it's listed as five poorer soils, all woods, at exactly ODT's \$230. So ODT's values were used in 2022, 2023 and 2025, and the land records are what changed.
- **The other was already all woods,** so it could hardly change. Its CAUV went down by less than 1% in 2024, because about 5 acres are now listed as waste.

Both changed in 2024, the year the county's total fell. But two parcels can't show that the same thing happened everywhere.

**In Vinton, 2024 looks too high, not 2025 too low.** We looked up two parcels in the auditor's records. On the same acres, one went from \$138,450 in 2024 to \$130,280 in 2025 (−6%), and the other from \$234,390 to \$182,720 (−22%, including a homesite).

- **The tax for 2024 was cut too, after the first bills.** For the first parcel, it came down to 94.21% of the first bill, and its total value for 2025 is 94.21% of the one for 2024. The second got \$571 back in April 2025, which is also about what its 2025 value would give. So the county seems to have corrected the 2024 values during 2025.
- **ODT's total for 2024 seems to have the values from before the correction.** Vinton's CAUV rose \$225 an acre that year, when its soils say to expect about \$118.
- **The 2025 values use ODT's table.** We could check three of the soils on the second parcel, and all three have ODT's value. So does the woods on both, at \$230. The other soils have older map symbols.

We don't know what was wrong in 2024, or how many parcels were corrected.

**In Guernsey, the 2023 rise came from only some parcels.** We looked up two farms in the auditor's records, and the CAUV of both was the same in 2023 as in 2022. ODT's totals for their tax districts still went up. The county also had 232 more CAUV parcels in 2023, on slightly fewer acres. So the values of soils didn't change. Homesites and newly added parcels are the likely reasons, but these two farms can't show which.

This isn't a full list. Hocking (+10%) and Pike (+17%) in 2015, and Vinton (+16%) in 2013, also changed with no new table and about the same acres.

**Did the land's taxable value change, or only the report?** ODT has a separate table of taxable value by class of property ([pd31](0-data/README.md)). CAUV land is part of its agricultural class, so a real change in CAUV should show up there too. Here both are at 100% of value:

| County | Year | Change in CAUV (`pd32`) | Change in all agricultural property (`pd31`) | What changed |
|---|---|---|---|---|
| Stark | 2010 | −\$54M | +\$22M | Only the CAUV report |
| Stark | 2019 | +\$92M | +\$2M | Only the CAUV report |
| Warren | 2020 | −\$55M | +\$38M | Only the CAUV report |
| Lorain | 2023 | −\$21M | −\$24M | The taxable value too |
| Guernsey | 2023 | +\$9M | \$0M | Only the CAUV report |
| Geauga | 2024 | +\$29M | +\$33M | The taxable value too |
| Gallia | 2024 | −\$8M | −\$6M | The taxable value too |

So in Stark and Warren, the tax base didn't follow the CAUV totals. That points to a change in the report, not in what owners were taxed on. More detailed records confirm it for Stark in 2019 and Warren in 2020 (both below). In Geauga, the value that owners are taxed on went up, and in Lorain it went down. `pd31` isn't out yet for 2025.

### Stark: the owners' values didn't change

Stark's records have the land value that each parcel was taxed on in every year since 2010. We added them up for the parcels in CAUV now, and compared them with ODT's total ([script](3-proj/3-stark-check.R), [every year](3-proj/stark_check.csv)):

| Year | Taxed land value of today's CAUV parcels | ODT's CAUV total | ODT's total as a share |
|---|---|---|---|
| 2010 | \$151M | \$64M | 42% |
| 2017 | \$265M | \$196M | 74% |
| 2018 | \$231M | \$136M | 59% |
| 2019 | \$233M | \$228M | 98% |
| 2025 | \$379M | \$370M | 98% |

Both are at 100% of value. Parcels that have left CAUV since aren't in the first column, so the early years are a little low, and the real gaps were a little bigger.

- **Owners' values stayed the same.** 95% of the parcels had exactly the same taxed land value in 2019 as in 2018. ODT's total rose 68%.
- **Small tax districts show it exactly.** In eight districts, with one to three parcels each, we can match ODT's total to the same parcels in both years. In 2019 all eight equal the taxed value, to within rounding. In 2018, seven were too low. In each of the seven, ODT's CAUV and market value both went up in 2019 by exactly the amount that was missing.
- **It was homesites and other land.** The eighth district has only soils, and nothing was missing there. One of the seven has a homesite and no other land at market price, and two have other land and no homesite. So both kinds were left out. (That's going by what the records list now.)
- **The auditor's website agrees.** We looked up five parcels by hand. Their CAUV matched the county's file, and both CAUV and market value were the same in 2018 and 2019. Two of the five are the only CAUV parcel in their tax district. For both, ODT's CAUV and market value were too low in 2018 and matched the website in 2019.

The website's value history starts in 2010 too, so it can't show whether this land was in the 2009 total. ODT's own tables suggest that it was (below).

We don't know why the county or ODT left this land out, or what changed in 2019. New software or new instructions are possible, but that's a guess.

### Warren: the taxable value didn't follow

ODT has two tables with values for each tax district: the CAUV table (`pd32`), and the taxable value of all agricultural property (`rpuabs`), which includes the land and buildings on CAUV farms. We compared 2019 with 2020 in the 36 districts that had the same number of CAUV parcels in both years ([script](3-proj/3-warren-check.R)):

- **In 24, CAUV and market value fell by the same amount, and the acres fell too.** In 7 of these, the drop is \$30,000 for each acre, which looks like one-acre homesites.
- **In 22 of those 24, the taxable value didn't change at all.** So the land was still taxed. It was only left out of the CAUV table.
- **In 7 more, nothing changed.** The other 5 don't fit either pattern.

Some districts lost more acres at a lower value an acre, so other land at market price was probably left out too.

**The auditor's records agree.** We looked up two farms by hand. Each has one acre priced as a homesite, and each is in a district where ODT's CAUV fell by \$30,000 and one acre. The tax bills, divided by the tax rate, give the same taxable value for both farms in 2018, 2019 and 2020. One is the only CAUV parcel in its district. Since 2021, ODT's CAUV and market value for that district have matched its farmland without the homesite, though the owner is still taxed on it.

We don't know whether the county or ODT left this land out, or why.

### Which other counties leave out land at market price?

ODT's abstract of real property (DTE-93) has the taxable value of all agricultural land, without buildings. If a county leaves homesites out of its CAUV total, CAUV falls but the taxed land doesn't. We compared the two for all 88 counties, from 1994 to 2025 except 1999–2001 ([script](3-proj/3-cauv-land-check.R), [every year](3-proj/cauv_land_check.csv)).

**In years with no new values, four changes stand out.** CAUV moved by at least 8%, market value moved by a similar amount, and the taxed land didn't follow:

| County | Year | Change in CAUV | Change in market value | Change in taxed agricultural land |
|---|---|---|---|---|
| Stark | 2010 | −\$54M | −\$48M | +\$13M |
| Stark | 2019 | +\$92M | +\$89M | −\$8M |
| Warren | 2020 | −\$55M | −\$74M | +\$22M |
| Coshocton | 2025 | −\$24M | −\$22M | −\$3M |

The first three are land at market price that was left out or added back. Coshocton is different: its 2024 total had about \$20 million of land that isn't in CAUV, and 2025 doesn't ([details](#counties-whose-totals-changed-without-new-values)).

What was left out, as far as we can tell:

| County | Homesites | Other land at market price |
|---|---|---|
| Stark, 2010–2018 | Yes | Yes |
| Warren, since 2020 | Yes | Probably |
| Hancock, recent years | Yes | Can't tell |
| Union, recent years | Yes | Can't tell (one farm's \$70 of waste land was) |
| Pike, since 2020 | Yes | No, at least not water |

**Hancock and Union leave homesites out in recent years.** Their CAUV totals are a little below our estimate for the soils alone, with nothing left over for homesites. But the taxed land is well above CAUV: by \$89 million in Hancock and \$162 million in Union in 2025. Not all of that is homesites, because the taxed land also has farmland that isn't in CAUV. In both counties:

- **A few small tax districts have no gap at all,** as you'd expect where no farm has a house.
- **Every district with 10 or more CAUV parcels has a gap,** of at least \$2,400 a parcel in Hancock and \$7,600 in Union.
- **In two of Hancock's small districts, the gap is one round number:** \$20,000, then \$24,000 after the 2022 reappraisal, then \$26,400 after the 2025 update.

We looked up two farms in each county on the auditors' websites, and they agree:

- **Hancock:** the two farms are in those two districts. Each has a one-acre homesite worth \$26,400, exactly the gap. The district gaps go back to at least 2017, when our district figures start.
- **Union:** both farms have a one-acre homesite taxed at market price. One farm's taxed land, with its homesite, is worth more than ODT's CAUV for its whole tax district, which has four CAUV parcels. That was true in 2022 through 2025. So ODT's total can't include the homesite. In that district, the farm's homesite and \$70 of waste land, plus one parcel that isn't in CAUV (\$45,230), add up to exactly the gap of \$74,200. In the other, the homesite leaves about \$8,100, which is about what four small lots outside CAUV should be worth.
- **A third district in Hancock has no homesites on its CAUV parcels** that we know of, but it has a gap of \$93,600. It's farmland that isn't in CAUV. We looked up the two such parcels, and in 2024 they add up to \$73,980, the same as that year's gap to within rounding. For 2025 they come to \$4,380 less than the gap, but the larger of the two is listed at \$4,370 more for 2026, so its value may have been changed after the report.

Four farms can't show that every homesite is left out. But the county totals have no room for homesites above the value of the soils, so it's probably countywide. We don't know when it started. In Union it may have been 2013, when CAUV rose about \$52 million less than its soils say to expect, and the taxed land didn't fall short.

**Pike has left homesites out since 2020.** It wasn't flagged above, because 2020 was an update year and the county was still [adding back missing parcels](errata-tax-data.md). In one small district, we looked up two parcels outside CAUV and four of the farms in it. These are taxable values (35%):

| | 2018 and 2019 | 2025 |
|---|---|---|
| Taxed land minus CAUV, from ODT | \$13,160 | \$36,010 |
| The two parcels outside CAUV | \$13,160 | \$12,070 |
| Left over | \$0 | \$23,940 |

Two of the four farms have a one-acre homesite with a taxable value of \$11,970. Together that's \$23,940, exactly what's left over. So the homesites were counted in 2018 and 2019, and aren't now. The gap appeared in 2020. Ponds priced at market value are still counted. Another small district also went from no gap in 2019 to one in 2020, and a farm there has a homesite. Two districts can't show that it's countywide, but Pike's total has no room for homesites above the value of its soils either.

**Ross and Defiance look similar, but they seem to count homesites.** Their totals are also close to or below our estimate for their soils, with taxed land well above CAUV. We looked up eight parcels on the auditors' websites:

- **Ross:** three farms have homesites worth \$7,620 to \$14,450. In their districts, ODT's CAUV equals all the taxed agricultural land: every year since 2017 in one, through 2024 in the second, and in 2017–2020 and 2025 in the third. So nothing was left out in those years. (The second district had a gap of \$172,000 in 2025, which we can't explain.)
- **Defiance:** in one district, a single parcel outside CAUV has the same value as the gap in every year from 2021 to 2025. In another, one parcel outside CAUV matches the gap in 2021 and 2022, though a CAUV farm there has a homesite. Since 2023, \$44,000 is left over, and we don't know why. It doesn't look countywide. The county's whole gap is only \$27 million. The state's parcel map shows about 9,800 acres of farmland outside CAUV. At the price of those two parcels (about \$3,900 an acre), that would be worth about \$38 million, more than the gap.

**Meigs could be leaving homesites out,** but the state's map doesn't mark its CAUV parcels, so we can't check.

**This check has limits:**

- **A gap isn't proof.** The abstract also has farmland that isn't in CAUV. Hill counties such as Pike have a lot of it. It took parcels to tell the two apart in Pike.
- **Changes in a reappraisal or update year are harder to see,** because soil values change at the same time. We take away the change that ODT's new values say to expect, but that's an estimate, and it only goes back to 2012.
- **It doesn't make the abstract a better source for CAUV.** It mixes in homesites and farmland outside CAUV. For the value of the soils, use `soil_value` in [county_cauv.csv](3-proj/county_cauv.csv).

## Counties whose totals should have changed, but didn't

The opposite can happen too: a county gets a new ODT table, and its total hardly moves. [county_cauv_updates.csv](3-proj/county_cauv_updates.csv) compares every reappraisal and update since 2012 with what the soils say to expect.

**Trumbull, 2020, stands out.** That year's table cut the value of its farmed soils by about half. In the 41 counties that got the table, CAUV per acre typically fell 36%. Trumbull's was the only one that rose, by 1%, and it was nearly the same in every district.

| Year | ODT's average | Soils alone (estimate) | The rest |
|---|---|---|---|
| 2017 | \$975 | \$747 | \$227 |
| 2020 | \$987 | \$400 | \$587 |
| 2023 | \$1,275 | \$1,016 | \$260 |

- **The error is confirmed.** The county auditor told the [Tribune Chronicle](https://www.tribtoday.com/news/local-news/2025/02/county-issues-2m-in-tax-refunds-to-area-farmers/) that 17 of 100 soil values were entered wrong in 2020 and used for 2020, 2021 and 2022. Owners were billed on values from 2014 and 2017, when they were much higher. More than 3,200 parcels were reviewed. In February 2025 the county sent out more than \$2 million in refunds, and about 30 owners owed more. [Ohio Farm Bureau](https://ofbf.org/2025/03/20/standing-up-for-farmers/), whose members found the problem, puts the refunds at over \$2.3 million.
- **Seventeen soils are enough to explain it.** We don't know which ones they were. But Trumbull's 17 soils with the most effect cover about 72% of its cropland, and by our rough estimate, five of them at 2014 values could explain most of the gap in the table above. So the total stayed near its 2017 level even though most soils were entered correctly. That's partly a coincidence: the county didn't simply keep its old table.
- **One farm's records don't settle which values were used.** We looked up a 248-acre farm. Its 2023 CAUV fits ODT's 2023 values. Its 2022 CAUV is higher than we'd expect from the 2020 values, but 46 of its acres are at a county rate that isn't listed for 2022, so more than one mix of old values fits.
- **Homesites don't explain it.** They would have had to grow by \$360 an acre in 2020 and shrink by \$330 in 2023. The market value of the same land rose only 8% in 2020.
- **It wasn't only the CAUV report.** When Trumbull's CAUV fell by \$77 million in 2017, its agricultural property in `pd31` fell by \$60 million. In 2020 it rose by \$86 million.
- **How much:** about \$49 million too much CAUV in each of 2020, 2021 and 2022. That's \$17 million in taxable value, or very roughly \$1 million a year in tax at Trumbull's rate for homes and farms (about 62 mills). The refunds come to about \$0.7–\$0.8 million a year, so our figure is about the right size but may be somewhat high. ODT's totals for 2020–2022 still have the wrong values.

Our estimate comes from totals, not from parcels. [Morgan County](county-soil-values.md#morgan-2021-a-table-that-was-mostly-not-used) also used old values, from 2021 to 2023, and there the parcels show it.

Athens in 2020 also fell less than expected (5% instead of about 25%). Its market value rose 21% that year, so homesites could explain that one.

**Ross is a weaker lead.** Its totals were \$230 to \$290 an acre *below* our estimate for its soils from 2013 to 2018, and have matched it since 2019. We don't know why.

## What this means for using the data

- **Don't use ODT's CAUV per acre as the value of farmland.** Use `soil_value` in `county_cauv.csv`. The same goes for the CAUV tax per acre in `county_taxes.csv`.
- **Don't assume that a total is based on the newest table.** Check the county in [county_cauv_updates.csv](3-proj/county_cauv_updates.csv) first.
- **Homesites don't affect the tax savings from CAUV.** A homesite adds the same amount to the CAUV and to the market value.
- **For a single soil, use the [soil map](soil-map.md).** It gives the auditor's own value on 96% of the cropland in the 23 counties whose records use NRCS's map symbols. [A few soils](county-soil-values.md) are different.

## Sources

[0-data/0-county-soils.R](0-data/0-county-soils.R) downloads 19 counties' records. The other six (Champaign, Medina, Richland, Stark, Van Wert and Washington) have to be downloaded in a browser. They include owners' names, so the script keeps only the soil and land tables, and the repository has only totals by soil ([county_soil_use.csv](0-data/soils/county_soil_use.csv)) and by county ([county_cauv_parts.csv](0-data/soils/county_cauv_parts.csv)).

Other sources found in December 2026, for anyone who wants to add a county:

| County | What it has | Why it isn't used |
|---|---|---|
| [Summit](https://fiscaloffice.summitoh.net/data-downloads) | Acres by soil and use (`SC713_AGLAND`) | No values |
| [Franklin](https://auditor.franklincountyohio.gov/Auditor/FTP) | CAUV of every parcel, back to 1997 | Not split by soil. In 2024, each house added about \$66,000 |
| [Mercer](https://auditor.mercercountyohio.gov/Posts) | The CAUV and acres of each parcel | No soils or land uses. Its CAUV total is 5% below ODT's |
| [Greene](https://gis.greenecountyohio.gov/webgis2/rest/services/PAS/LandUse/MapServer/1) | A map of homesites, woods and cropland made for CAUV | No soils or values. It could be laid over the soil map |

For Pike, Meigs and Gallia we found only pages for looking up one parcel at a time. The state's parcel map has no soils or values, but it would improve the estimates if more counties marked their CAUV parcels, Meigs among them.
