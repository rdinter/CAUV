# Did Counties Use ODT's Soil Values?

The Ohio Department of Taxation (ODT) publishes a CAUV for each soil, and county auditors enter those values into their own systems. This page looks for soils that ended up with a different value.

- **We found four soils in three counties where the auditor's value isn't ODT's** and the county's totals agree: two in Wyandot, one in Clinton and one in Crawford.
- **The largest is Wyandot's flat Blount soil.** It makes the county's 2025 CAUV about \$28 million too low.
- **Three more counties price a common soil differently from [our match](soil-map.md).** Those may be choices, not mistakes.

## The township check

[3-proj/3-township-check.R](3-proj/3-township-check.R) looks for soils that may have been given a different value:

1. ODT reports CAUV by taxing district, which adds up to townships ([township_cauv.csv](0-data/soils/township_cauv.csv)).
2. When a county gets a new soil table, the script compares how much each township's CAUV per acre rose with how much ODT's tables say it should have. Homesites mostly cancel out.
3. If one soil has the wrong value, townships with more of it are further off.

It covers 120 reappraisals and updates in 48 counties since 2018. Five more counties mark their CAUV parcels but have too few usable townships. It flagged ten. We could compare seven of them with the auditor's own values:

| County | Year | Soil | ODT's value | Auditor's value | Actual difference | Difference the townships suggest (likely range) | Result |
|---|---|---|---|---|---|---|---|
| Clinton | 2023 | Xenia silt loam, 2–6%, eroded | \$2,210 | \$230 | −\$1,980 | −\$2,243 (−\$2,805 to −\$1,681) | **Confirmed** |
| Wyandot | 2025 | Blount silt loam, 0–2% | \$2,710 | \$1,820 on parcels (\$2,710 on its list) | −\$890 | −\$1,025 (−\$1,213 to −\$838) | **Confirmed** |
| Wyandot | 2022 | Milford silty clay loam | \$2,910 | \$2,290 | −\$620 | −\$629 (−\$755 to −\$503) | **Confirmed** |
| Crawford | 2021 | Condit-Bennington silt loams | \$470 | \$350 | −\$120 | −\$158 (−\$194 to −\$122) | **Confirmed** |
| Hancock | 2022 | Glynwood silt loam, 2–6% | \$1,120 | \$1,120 | \$0 | −\$558 (−\$681 to −\$435) | List is right. Maybe a changed soil map |
| Crawford | 2024 | Pewamo silty clay loam | \$3,870 | \$3,870 | \$0 | −\$215 (−\$285 to −\$145) | False alarm |
| Tuscarawas | 2025 | Coshocton-Guernsey, 8–15% | \$1,180 | \$1,180 | \$0 | +\$1,698 (\$1,193 to \$2,203) | False alarm, probably homesites |
| Defiance | 2023 | Hoytville clay | \$3,440 | not known | not known | −\$1,318 (−\$1,509 to −\$1,127) | Worth asking |
| Huron | 2021 | Pewamo silty clay loam | \$2,240 | not known | not known | +\$203 (\$141 to \$264) | Weak |
| Fulton | 2020 | Latty silty clay | \$1,360 | not known | not known | +\$273 (\$204 to \$342) | Weak |

**The two difference columns aren't the same thing.** The actual difference is the auditor's value less ODT's. The other is an estimate made from the township totals alone, without using the auditor's value: how far off the soil would have to be to explain why some townships rose more than others. Something else can cause that, so the estimate can be wrong. It was wrong for the three soils where the auditor's value is the same as ODT's. For the four confirmed soils it was close, though Crawford's actual difference is just outside the likely range.

**A flag is a reason to ask, not proof.** In four of the seven, the auditor did use a different value. Hancock's list has no value before 2022 for its flagged soil's main map symbol, so that land may have been mapped as another soil until then. The check also misses things:

- It can only see soils that cover a lot of land.
- It can't see a value that was already wrong before the update, because that cancels out.

All 120 results are in [township_check.csv](3-proj/township_check.csv), where `off_by` is the difference the townships suggest and `actual_off_by` is the actual difference. The auditors' values come from [Wyandot](https://wyandotcountyauditor.us)'s "2025 Historical CAUV Rates", [Hancock's list](https://www.co.hancock.oh.us/DocumentCenter/View/343/Soil-Values-From-2007-Through-2022-PDF), [a Crawford presentation](https://ccauditor.crawford-co.org/wp-content/uploads/2024/09/4Presentation-Crawford.pdf), [the parcel records](county-cauv.md#what-county-records-show), and four parcels on Wyandot's website. The `auditor` column has the list's \$2,710 for Wyandot's Blount soil, not the \$1,820 on the parcels, so its `actual_off_by` is 0.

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
- Using the auditor's list for every soil, flat Blount explains 96% of the difference between townships. It falls short by about \$890 an acre (likely range \$780 to \$1,010), and \$2,710 less \$1,820 is \$890.

It covers about 32,000 acres of farmed land in CAUV, so the county's 2025 total is about **\$28 million too low** (\$10 million in taxable value). With \$1,820 in the estimate, Wyandot is about 6% below it instead of 11%, similar to its neighbors. [wyandot_townships.csv](3-proj/wyandot_townships.csv) has each township.

**The sloped soil is less certain.** Only one parcel had it, on 3.5 acres. The townships suggest it's too high by about \$290 an acre, but the likely range runs from −\$30 to \$620. If \$3,020 is used on all 16,000 farmed acres, it adds back about \$10 million.

The website shows 2026 values. Wyandot's last update was in 2025, so the same table applies to both years.

## Wyandot: Milford soil, 2022

The auditor's list has \$2,290 for Milford silty clay loam in 2022, where ODT has \$2,910. The totals agree with the list. It covers about 10,300 acres, so the county's CAUV was about \$6 million lower than with ODT's value in 2022–2024. The 2025 value matches ODT's.

Six other soils with more than 200 acres differ from ODT's table by \$210 to \$430 in 2022 or 2025. Some are higher and some are lower.

## Clinton: eroded Xenia soil, 2023

Clinton's records value Xenia silt loam, eroded (map symbol XaB2) at **\$230 an acre** for every use, in 2023, 2024 and 2025. ODT's 2023 table has \$2,210 for that soil as cropland. \$230 is the value for woods and conservation land. It covers about 7,700 acres of cropland, so the county's CAUV would be about \$15 million (3%) higher with ODT's value. It looks like an entry error, but the auditor may have a reason that the records don't show.

## Crawford: Condit-Bennington soil, 2021

The auditor's slide has \$350 in 2021 for map symbol Cr, where ODT has \$470. \$350 is the lowest value for cropland. It covers about 19,600 acres, so the county's CAUV was about \$2 million lower than with ODT's value in 2021–2023. The 2024 value matches ODT's.

The same slide gives flat Tiro soil (TrA) the values ODT has for Tiro on 2 to 6% slopes, in both years. The township totals don't show a shortfall, so that may only be a mistake on the slide.

## Defiance: Hoytville clay, 2023

Hoytville clay rose from \$1,930 to \$3,440 in ODT's 2023 table, but the totals look as if it barely changed. It covers about 5,800 acres, so the old value would make the county's total about \$9 million too low. We haven't seen the county's values, so this is only inferred. The [auditor's page](https://defiance-county.com/auditor/current-agriculuture-use-value.php) links to a "CAUV Soil Types History Chart" that would show its listed value, but the link was broken in December 2026.

## Other differences in the parcel records

These come straight from the records, not from the township check. Apart from Clinton's Xenia soil above, these are the soils where the auditor's value differs from [our match](soil-map.md) by the most money:

| County | Soil | Acres of cropland | Auditor's value | ODT's value for our match | Difference |
|---|---|---|---|---|---|
| Brown (2024 table) | Jonesboro-Rossmoyne silt loams, 2–6% (JoR1B1) | 7,300 | \$1,620 | \$2,510 | −\$6.5M |
| Clermont (2026 table) | Jonesboro-Rossmoyne silt loams, 2–6%, eroded (JoR1B2) | 6,200 | \$1,250 | \$2,120 | −\$5.4M |
| Logan (2025 table) | Algiers silt loam, frequently flooded (Ag) | 5,800 | \$2,920 | \$2,060 | +\$5.0M |

**These may be choices, not mistakes.** An auditor picks the closest soil in ODT's table, and more than one can be reasonable. Brown and Clermont both use ODT's value for Jonesboro-Rossmoyne soils on 6–12% slopes that are moderately eroded. ODT's table has no eroded version for 2–6% slopes, so that may be why Clermont uses it. Brown's soil isn't mapped as eroded. Logan uses ODT's value for the Algiers soil without the flooding.
