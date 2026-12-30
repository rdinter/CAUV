# CAUV on Ohio's Soil Maps

The Ohio Department of Taxation (ODT) publishes a CAUV value for 3,517 soils, but its table has no map symbols or codes. This page describes how each soil on the maps of the Natural Resources Conservation Service (NRCS) is matched to a soil in ODT's table, so that CAUV can be mapped anywhere in Ohio.

[![Map of the 2026 CAUV of Ohio's cropland, with woods and pasture shown in other colors](3-proj/figures/cauv_soil_map_2026.png)](3-proj/figures/cauv_soil_map_2026.png)

**Eastern Ohio is mostly woods.** ODT's table covers its soils too, but little of the land grows crops. In 24 counties of the east and southeast, about 65% of the land is woods, 20% is hay and pasture, and 6% is cropland. Woods have one color on the map because ODT gives the woodland on every soil the same value: \$230 an acre, in the 2024, 2025 and 2026 tables.

**The result is one table, [1-tidy/soils/soil_match.csv](1-tidy/soils/soil_match.csv)**, with a row for each of NRCS's 10,813 map units in Ohio. It can be joined to any NRCS soil map by `mukey`. To see the values for one soil, use the [soil lookup](soil-lookup.md).

- 7,450 map units are suited to crops, covering 20.5 million acres. They include 99% of the land where crops are grown.
- 94% of those acres match a soil in ODT's table exactly, and 99.6% match exactly or closely.
- The average 2026 value is \$1,942 an acre over all land suited to crops, and \$2,411 over the 9.3 million acres that grow them.
- 2.2 million acres suited to crops have the \$350 minimum value. Only 0.2 million of those acres grow crops.

## How soils are matched

ODT tells county auditors to look up each soil on their county's map by name, and to use "the most comparable" soil in the table if theirs isn't listed. The match does the same:

1. **Split the names into parts.** NRCS's "Miamian silt loam, 6 to 12 percent slopes, eroded" and ODT's `MIAMIAN`, `SIL`, `6-12`, `M` both give a soil series, texture, slope and erosion. Any [phases](#what-a-phase-is) are parts too.
2. **Pick the closest.** Each ODT soil of the same series gets points for every difference, and the one with the fewest is the match.
3. **Unlisted series.** For the few series that ODT doesn't list, use the ODT soil of the most similar map unit that did match, by slope, texture, drainage, soil taxonomy and productivity index.

### What a phase is

Soils with the same series name can still differ in ways that matter for farming, such as how often they flood or what lies beneath them. A **phase** is a label added to the name for one of these differences. NRCS writes phases out and ODT shortens them:

- **Flooding or ponding:** "occasionally flooded" is `OF-PH`, "frequently flooded" is `FF-PH` and "ponded" is `PO-PH`.
- **What is under the soil (the substratum):** "till substratum" is `T-SUBST`, for soil on top of glacial till, and "bedrock substratum" is `BR-SUBST`.

A phase can change the value a lot. In the 2026 table, Shoals silt loam on slopes of 0–2% is worth \$3,230 an acre if it's rarely flooded, \$2,630 if occasionally flooded and \$1,790 if frequently flooded.

Soil scientists also call slope and erosion phases. On this page they're counted separately, because ODT's table has its own columns for them. NRCS phases that ODT never uses, like "ground moraine", are ignored.

### How close the matches are

| `match` | Meaning | Share of acres suited to crops |
|---|---|---|
| exact | Same series, texture, slope, erosion and phases | 94.0% |
| exact but phase | Only a phase differs | 0.4% |
| close | A small difference, usually a slope of 0–1% against 0–2% | 5.2% |
| one soil of a mix | Only one of the soils in the name is in the table | 0.4% |
| similar soil | The series isn't in the table | 0.1% |

`same series` also appears, for steep land and other land not suited to crops.

## Which soils are suited to crops

The `farmable` column sorts every map unit into one of five groups. **It describes the soil, not whether the land can be in CAUV.** Farms also enroll woods, pasture and steep ground next to their fields, and those acres get a value too, usually the woodland one. Every group except "not soil" has a cropland and a woodland value in the table.

| `farmable` | Rule | Million acres | Million acres cropped |
|---|---|---|---|
| cropland | NRCS land capability class 1 to 4, which NRCS considers suited to crops | 20.5 | 9.30 |
| pasture or woodland | Class 5 to 8, or no class | 1.1 | 0.03 |
| too steep | Slopes that start at 25% or go past 35%. ODT's table generally stops at 25%, and its instructions say to use \$230 for steeper land. Most auditors use \$350 where it's farmed, so the match does too.[^steep] | 3.2 | 0.01 |
| developed or disturbed | A soil mixed with urban land, fill, pits or quarries | 1.0 | 0.01 |
| not soil | Water, and map units with no named soil, such as urban land or pits | 0.7 | 0.01 |

[^steep]: Belmont and Clinton use \$230, and so does Logan for steep pasture.

`acres_cropped` is from USDA's Cropland Data Layer: land with crops in at least two years of 2020–2023. Hay and pasture are counted separately, in `acres_hay_pasture`.

## How good is the match?

[tests/validate-soil-match.R](tests/validate-soil-match.R) makes five checks.

**Parcel records.** Twenty-four counties publish the soil, use, acres and value of every CAUV parcel.[^parcels] **The match gives the auditor's own value on 96% of the cropland we could compare, about 2.7 million acres.** It's more than 99% in 11 counties, and lowest, at 81% to 84%, in three.[^lowest] This leaves out cropland where the auditor uses a map symbol that NRCS has since replaced, which is a large share in four counties.[^symbols] It also leaves out one county that has its own soil numbers.[^numbers]

**County auditors.** Six counties publish the values they use for each symbol on their soil maps. The matched soil has the same value for 93% to 97% of each county's farm soils.[^auditors] In three of them, most of the differences are soils that flood or have two names, where there's more than one reasonable choice.[^choices] Two counties' older lists agree less well.[^older]

**Where these counties are.** The six counties with lists are all in northern Ohio. Of the 24 with parcel records, six are in the hills of the south and east, and two are in the southwest.[^regions]

[^parcels]: Adams, Belmont, Brown, Carroll, Champaign, Clermont, Clinton, Erie, Fairfield, Fayette, Holmes, Huron, Knox, Logan, Lorain, Medina, Morgan, Ottawa, Pickaway, Richland, Seneca, Tuscarawas, Van Wert and Washington.

[^lowest]: Belmont (81%), where most of the difference is steep land that the auditor values at \$230 instead of \$350; Ottawa (83%), where one common soil differs by \$80; and Brown (84%), where the auditor uses a lower value for [one common soil](county-soil-values.md#other-differences-in-the-parcel-records).

[^symbols]: 56% of the cropland in Van Wert, 48% in Brown, 41% in Seneca and 27% in Pickaway.

[^numbers]: Washington. Matched by name instead, 91% of the acres we could compare there have ODT's value.

[^auditors]: Ashtabula 95% (2026), Seneca 97% (2017), Williams 97% (2015), Wyandot 97% (2025), Hancock 93% (2022) and Stark 93% (2024). Stark's other soils cover little land, so 96% of its farmed acres get the auditor's value.

[^choices]: Five of the eight differences in Ashtabula, Seneca and Williams.

[^older]: For Ashtabula's lists from 2011–2017, only 76–83% of soils agree. Hancock's 2016 values are all about 2% below ODT's table, and we don't know why.

[^regions]: Adams, Belmont, Carroll, Morgan, Tuscarawas and Washington are in the hills. Brown and Clermont are in the southwest.

**Productivity index.** NRCS has a productivity index for most Ohio map units, on the same scale as ODT's. For exact matches the two are equal 98% of the time. The index was used only to settle ties, and for unlisted series.

**County averages.** ODT reports the total CAUV and acres enrolled in each county ([pd32](0-data/README.md)). These can't be compared directly with the soils, because most totals also include homesites at market price. [What's in a County's CAUV Total](county-cauv.md) explains this, and [Estimating Each County's Soil Value](county-cauv-estimates.md) shows how the soils alone are estimated in every county.

## Things to know

- **The soil map is NRCS's edition for fiscal year 2027** (from the fall of 2026). Slope, erosion and flooding are as that map has them. NRCS changes them from time to time, and an auditor may use an older map.
- **Values are per acre of the soil, not of a farm.** A field usually has several soils.
- **Each county uses the table from its last reappraisal or update,** so the table has values for 2024, 2025 and 2026.
- **This is not what an auditor must use.** Auditors make their own match, and it can differ, for example on soils that flood. They can also adjust the value of a single field for hazards such as flooding, after seeing it ([rule 5703-25-34](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34), paragraph L). Some also use the eroded soil for map symbols that end in 2, like WeC2, when NRCS's name doesn't mention erosion. ODT's [Bulletin 26](https://dam.assets.ohio.gov/image/upload/tax.ohio.gov/government/bulletins/Bulletin26.pdf) says to treat those as slightly eroded, so the match does.
- **Conservation land** gets \$230 an acre whatever its soil, which the match can't see.
- 771 soils in ODT's table don't match any map unit. Most are slope ranges or names that NRCS no longer uses.

## Running it

From the repository root:

1. `0-data/0-soil-db.R` downloads NRCS's map units.
2. `0-data/0-soil-grid.R` overlays the soil and crop maps.
3. `1-tidy/1-tidy-soil-match.R` makes the match.
4. `0-data/0-county-soils.R` downloads the counties' records. Six have to be downloaded by hand first.
5. `tests/validate-soil-match.R` checks the match.
6. `3-proj/3-soil-map.R` draws the map. It downloads the Census Bureau's county outlines. `3-proj/3-county-cauv.R` makes the county estimates.
