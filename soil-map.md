# CAUV on Ohio's Soil Maps

The Ohio Department of Taxation (ODT) publishes a CAUV value for 3,517 soils, but its table has no map symbols or codes. This page describes how each soil on the maps of the Natural Resources Conservation Service (NRCS) is matched to a soil in ODT's table, so that CAUV can be mapped anywhere in Ohio.

[![Map of the 2026 CAUV of Ohio's cropland](3-proj/figures/cauv_soil_map_2026.png)](3-proj/figures/cauv_soil_map_2026.png)

**The result is one table, [1-tidy/soils/soil_match.csv](1-tidy/soils/soil_match.csv)**, with a row for each of NRCS's 10,813 map units in Ohio. It can be joined to any NRCS soil map by `mukey`.

- 7,450 map units are suited to crops, covering 20.5 million acres. They include 99% of the land where crops are grown.
- 94% of those acres match a soil in ODT's table exactly, and 99.6% match exactly or closely.
- The average 2026 value is $1,943 an acre over all land suited to crops, and $2,411 over the 9.3 million acres that grow them.
- 2.2 million acres suited to crops have the $350 minimum value. Only 0.2 million of those acres grow crops.

## How soils are matched

ODT tells county auditors to look up each soil on their county's map by name, and to use "the most comparable" soil in the table if theirs isn't listed. The match does the same:

1. **Split the names into parts.** NRCS's "Miamian silt loam, 6 to 12 percent slopes, eroded" and ODT's `MIAMIAN`, `SIL`, `6-12`, `M` both give a soil series, texture, slope and erosion. Phases like "till substratum" (`T-SUBST`) or "occasionally flooded" (`OF-PH`) are parts too. NRCS phases that ODT never uses, like "ground moraine", are ignored.
2. **Pick the closest.** Each ODT soil of the same series gets points for every difference, and the one with the fewest is the match.
3. **Unlisted series.** For the few series that ODT doesn't list, use the ODT soil of the most similar map unit that did match, by slope, texture, drainage, soil taxonomy and productivity index.

| `match` | Meaning | Share of acres suited to crops |
|---|---|---|
| exact | Same series, texture, slope, erosion and phases | 94.0% |
| exact but phase | Only a phase differs | 0.4% |
| close | A small difference, usually a slope of 0–1% against 0–2% | 5.2% |
| one soil of a mix | Only one of the soils in the name is in the table | 0.4% |
| similar soil | The series isn't in the table | 0.1% |

`same series` also appears, for steep land and other land not suited to crops.

## Which soils can be farmed

| `farmable` | Rule | Million acres | Million acres cropped |
|---|---|---|---|
| cropland | NRCS land capability class 1 to 4, which NRCS considers suited to crops | 20.5 | 9.30 |
| pasture or woodland | Class 5 to 8, or no class | 1.1 | 0.03 |
| too steep | Slopes that start at 25% or go past 35%. ODT's table generally stops at 25%, and says to use the pasture and woodland minimum ($230) | 3.2 | 0.01 |
| developed or disturbed | A soil mixed with urban land, fill, pits or quarries | 1.0 | 0.01 |
| not soil | Water, and map units with no named soil, such as urban land or pits | 0.7 | 0.01 |

`acres_cropped` is from USDA's Cropland Data Layer: land with crops in at least two years of 2020–2023. Hay and pasture are counted separately, in `acres_hay_pasture`.

## How good is the match?

[tests/validate-soil-match.R](tests/validate-soil-match.R) makes three checks.

**County auditors.** Three counties publish the values they use for each symbol on their soil maps. The matched soil has the same value for 95% of the farm soils in Ashtabula County (2026), 97% in Seneca (2017) and 97% in Williams (2015). Five of the eight differences are soils that flood or have two names, where there's more than one reasonable choice. For its older lists (2011–2017), Ashtabula agrees for only 76–83% of soils. All three counties are in northern Ohio, so this doesn't test the southeast.

**Productivity index.** NRCS has a productivity index for most Ohio map units, on the same scale as ODT's. For exact matches the two are equal 98% of the time. The index was used only to settle ties, and for unlisted series.

**County averages.** ODT reports the total CAUV and acres enrolled in each county ([pd32](0-data/README.md)). For 2025, the average from the matched soils is typically 4–5% below ODT's. It is within 10% in half of the counties and within 20% in 73%. This is a rough check, because it has to guess how much enrolled land is woods. Wood County, which is nearly all cropland, is within 2%. Some counties, such as Medina, Holmes and Stark, report far more per acre than their soils are worth in ODT's table.

**The main reason is probably homesites, not the soil match.** [ODT's rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34) values one acre for each home on a farm at market price, and counts it in the parcel's agricultural use value. Some counties include homesites in the totals they report and others seem not to.

Fairfield County's published parcels show it. We valued each CAUV parcel from its own soils for 2025, counting land under forest as woodland:

| Parcels | Acres | County's CAUV per acre | Our soils per acre |
|---|---|---|---|
| No buildings | 88,000 | $1,962 | $1,947 |
| Buildings but no house | 35,000 | $2,220 | $1,825 |
| A house | 85,000 | $3,889 | $1,679 |

Without a house, 72% of parcels are within 10% of our value. With one, the typical parcel is about $80,000 higher. In Franklin County, homesites explain a little over half of the gap. Stark's reported CAUV jumped 69% in 2019, a year with no new values, and its market value rose by the same number of dollars. Medina and Holmes haven't been checked parcel by parcel.

## Things to know

- **Values are per acre of the soil, not of a farm.** A field usually has several soils.
- **Each county uses the table from its last reappraisal or update,** so the table has values for 2024, 2025 and 2026.
- **This is not what an auditor must use.** Auditors make their own match, and it can differ, for example on soils that flood.
- 772 soils in ODT's table don't match any map unit. Most are slope ranges or names that NRCS no longer uses.

## Running it

From the repository root:

1. `0-data/0-soil-db.R` downloads NRCS's map units.
2. `0-data/0-soil-grid.R` overlays the soil and crop maps.
3. `1-tidy/1-tidy-soil-match.R` makes the match.
4. `tests/validate-soil-match.R` checks it.
5. `3-proj/3-soil-map.R` draws the map.
