# Errors and Inconsistencies in ODT's Property Tax Tables

The Ohio Department of Taxation (ODT) publishes yearly tables of property values, tax rates and taxes by county and taxing district. The `0-odt-*.R` scripts in [0-data](0-data/README.md) download them. This page lists the errors and inconsistencies found in those tables. Errors in ODT's explanations of the CAUV calculation are on a [separate page](errata.md).

**The data files in this repository keep ODT's numbers as published.** Nothing on this page has been corrected in them, apart from the spelling of county names and the year labels noted in section 3. `rpuabs.csv` has an extra column, `real_property_tax_adjusted`, that can be compared between counties and years (see section 2).

All years are tax years: the year a property is valued for. Taxes on real property are paid the year after.

This is not a full audit. The checks compared each table with the others and with the years around it. The checks of rates against taxes use the Abstract of the Tax Duplicate for 2018–2025, the only years read in by taxing district.

## The tables

| Name here | ODT table | ODT's file names |
|---|---|---|
| `pd30` | PD-30, assessed value and taxes levied by county (ended with tax year 2018) | `pd30cyYY` |
| `pd31` | PD-31, taxable value by class of property | `pd31cyYY`, `pd31tyYY` |
| `pd32` | PD-32, CAUV parcels, acres and value | `pd32cyYY`, `pd32tyYY`, `cauvYY_allco` |
| `pr6` | PR-6, average tax rates by county | `pr6cyYY`, `pr6tyYY` |
| `td1` | TD-1, delinquent taxes by county | `td1cyYY`, `td1tyYY` |
| `rpuabs` | Abstract of the Tax Duplicate of Real and Public Utility Property, by taxing district | `rpuabsYY` |

Class 1 is residential and agricultural property. Class 2 is all other real property.

## How serious each item is

| Impact | Meaning |
|---|---|
| **Wrong number** | The published number contradicts ODT's own figures elsewhere, and it is clear which one is wrong. |
| **Not comparable** | The number was put together differently from other counties, other years or another part of the same table. Comparing them gives a wrong answer. |
| Unexplained | The number looks wrong, but nothing in the tables settles it. |
| Label or typo | A wrong year, misspelled name or misplaced file. The numbers are not affected. |

### What to watch for

| Tax year | County | Problem | Effect |
|---|---|---|---|
| 2023 | Pickaway | 2022 numbers published again (sec. 1) | Values, taxes and rates miss the 2023 reappraisal |
| 2023 | Licking | Only half of the tax reduction credit recorded (sec. 1) | Real property tax is about \$88 million (27%) too high |
| 2018–2024 | Franklin | Credits include tax-exempt property, levies don't (sec. 2) | Real property tax is \$82–\$264 million too low |
| 2025 | Franklin | Both now include it (sec. 2) | Taxes appear to rise 24% from 2024. On a consistent basis they rise about 1.5% |
| 2018–2025 | Hamilton | Same as Franklin before 2025 (sec. 2) | Real property tax is \$51–\$141 million too low |
| 2025 | Union | Same, new in 2025 (sec. 2) | Real property tax is about \$19 million too low |
| 2025 | Fulton | Special assessments of zero (sec. 1) | Probably missing: they were more than \$1 million a year before |
| All | Most counties, probably | CAUV totals include homesites at market price (sec. 4) | CAUV per acre is too high as a measure of farmland. Soils are 94% of the total in Clinton, but only 54% in Holmes |
| 2010 on | Stark, Warren, Pike, Hancock, Union | CAUV totals leave out homesites in some or all years (sec. 4) | They can't be compared with other counties, and Stark's, Warren's and Pike's can't be compared before and after the change |
| 2024 | Coshocton | CAUV total counts land that isn't in CAUV (sec. 4) | CAUV is about \$20 million too high |
| 2020–2022 | Trumbull | CAUV total based on wrong soil values, since refunded (sec. 4) | CAUV is about \$49 million a year too high (our estimate) |
| 2014–2015 | Ashtabula | CAUV acres too low (sec. 1) | CAUV and taxes per acre are too high |
| 2017–2019 | Pike | CAUV acres and parcels too low, mostly in 2017 (sec. 1) | CAUV and taxes per acre are far too high in 2017 |
| 2018–2025 | 42 counties | CAUV recoupment taxes of zero in at least one year (sec. 1) | Some are probably missing, so state totals are too low |

## 1. Numbers that look wrong

| Tax year | County | Table | Impact | What it says | Why it matters |
|---|---|---|---|---|---|
| 2023 | Pickaway | `rpuabs`, `td1`, `pr6` | **Wrong number** | In `rpuabs`, every value, tax, credit and assessment in all 42 taxing districts is identical to 2022. Only the tax rates of two districts and the rollback factors were updated. The county's real property value is **\$1,435.9 million** in both years and its special assessments are **\$964,478.10** in both. In `td1`, total delinquent taxes are \$7,723,938 in both years. In `pr6`, all five average rates are the same as 2022. | 2023 was a reappraisal year. `pd31` shows real property value rising from \$1,416.4 million to **\$1,974.1 million**, and `pd32` shows CAUV rising from \$130.5 million to \$247.2 million. Multiplying the new CAUV by the old tax rate (44.84 mills, against 40.32 in 2024) gives \$42.12 of CAUV tax per acre in `county_taxes.csv`, which is probably too high. |
| 2023 | Licking | `rpuabs`, `pr6` | **Wrong number** | The credit from the tax reduction factors is **half** of what the rates, factors and values in the same table give, in every taxing district with a credit and for both classes. | Real property tax is **\$416.7 million** as published, against about **\$329.1 million** with the full credit (\$273.8 million in 2022 and \$332.7 million in 2024). `pr6` has the same error: its net residential and agricultural rate is **57.50 mills**, against about 45.09 with the full credit (52.21 in 2022 and 44.61 in 2024). CAUV tax per acre in `county_taxes.csv` is \$45.12, and would be about \$35.40. |
| 2018–2020 | Fayette | `rpuabs` | **Wrong number** | The reduction factors are zero or blank in every taxing district, but the table has credits from them of more than \$6 million a year. | The credits can't come from factors of zero, so the factors are missing. The taxes are not affected, but the effective rates can't be used. |
| 2020 | Guernsey | `rpuabs` | Unexplained | The class 2 credit is \$0.85 million. The rates, factors and values give \$1.47 million. | If the factors are right, class 2 tax is about \$0.6 million too high. |
| 2019, 2021, 2023, 2025 | Jackson | `rpuabs` | Unexplained | Special assessments are **zero** in these years, and between \$2,863 and \$20,843 in 2018, 2020, 2022 and 2024. | The amounts are small, so this matters only for the county itself. The tables don't show whether zero means none or not reported. |
| 2017–2025 | Vinton | `pd30`, `rpuabs` | Unexplained | Special assessments are **zero** in every year. They were \$2,787 in 2016, and also zero in many years before 2003. | Same. |
| 2025 | Fulton | `rpuabs` | Unexplained | Special assessments are **zero**, after \$1.1–\$1.5 million a year in 2018–2024. | Probably not reported. Treat the number as missing. |
| 2018–2025 | 42 counties | `rpuabs` | Unexplained | Agricultural recoupment taxes, charged when land leaves CAUV, are **zero** for the whole county in 124 of 704 county-years. [The list is below](#recoupment-taxes-of-zero). | Some of these are probably not reported, but the tables don't show which. |
| 2023 | Van Wert | `rpuabs` | Unexplained | Total recoupment taxes are \$229,392, but the parts add up to \$223,041. | A difference of \$6,351. |
| 2014–2015 | Ashtabula | `pd32` | **Wrong number** | CAUV acres fall from 185,468 in 2013 to **156,143** and then **116,632**, and are back at 186,900 in 2016. Parcels, CAUV and market value don't fall with them. | About 30,000 acres are missing in 2014 and 70,000 in 2015. CAUV comes to \$1,788 an acre in 2015, against \$1,124 in 2016, when the total was almost the same. CAUV tax per acre in `county_taxes.csv` is \$34.02 in 2015, against \$21.50 in 2016. |
| 2017 | Pike | `pd32` | **Wrong number** | Enrolled land falls from 199,146 acres and 5,027 parcels in 2016 to **52,887 acres and 1,798 parcels**, but its market value *rises* 6%. Acres double in 2018, and reach 163,462 in 2020. | Most of the acres are missing. The table gives a market value of \$3,147 an acre, against \$788 in 2016 and \$1,851 in 2018 (2017 was also a reappraisal year). CAUV comes to \$1,603 an acre, against \$906 in 2018. CAUV tax per acre in `county_taxes.csv` is \$21.83, against \$9.56 in 2016 and \$12.55 in 2018. |
| 2018–2019 | Pike | `pd32` | Unexplained | Parcels (2,447 and 2,995) and acres (105,757 and 129,942) are still well below 2016 and 2020. CAUV rises 13% and 11% in years with no reappraisal or update. | It looks as if parcels were still being added back, so the county's totals are probably too low in both years. |
| 2019 | Pike | `pd32` (districts) | **Wrong number** | District 160 has **8,783 acres** on 15 parcels. It had 772 acres on 14 parcels in 2018, and 715 on 17 in 2020. | About 8,000 acres too many, which are also in the county's total. |
| 2014 | Cuyahoga | `pd32` | Unexplained | Parcels (177), CAUV (\$2,008,680) and market value (\$11,585,640) are identical to 2013. Acres are 2,184, against 2,183.962. | Possibly the 2013 numbers carried over. Cuyahoga has little farmland, so the effect on state totals is negligible. |
| 2020–2024 | Six counties | `rpuabs` | Unexplained | The total value is not the sum of real and public utility property. The total is off by −\$110 (Lucas 2020), +\$22,880 (Lucas 2021), −\$1,001,090 (Lucas 2022), +\$9,760 (Washington 2020), +\$117,350 (Ross 2021), +\$9,740 and +\$4,200 (Harrison 2023 and 2024), +\$126,450 (Van Wert 2023) and +\$9,310 (Monroe 2024). | Too small to affect most uses. Add up the parts if they need to match. |
| 2024 | Adams | `pd32` | Unexplained | CAUV is \$58,038,700 in the county table and \$58,025,500 in the taxing-district file. | A difference of 0.02%. |

### Recoupment taxes of zero

When land leaves CAUV, the owner pays back the tax savings from the last three years. ODT's abstract lists these as "Agricultural recoupment taxes" (`agricultural_recoupment` in `rpuabs.csv`). ODT enters a zero both for a county with none and, it seems, for a county that didn't report any. A real zero is possible, mostly in counties where little land leaves the program. These are the counties with four or more zeros from 2018 to 2025:

| County | Years with zero | Other years |
|---|---|---|
| Cuyahoga | All eight | None. It has only about 2,000 acres in CAUV. |
| Williams | All eight | None. It has about 225,000 acres in CAUV. |
| Morgan | All but 2019 | \$252 |
| Clark | All but 2019 and 2023 | \$1 in 2019 and \$109,718 in 2023 |
| Gallia | 2020–2025 | \$79,752 in 2018 and \$56,632 in 2019 |
| Richland | 2019–2024 | \$4,772 in 2018 and \$1,313 in 2025 |
| Clinton | 2018, 2020–2023 | \$72,180 to \$491,373 |
| Guernsey | 2019–2023 | \$46,370 to \$73,973 |
| Jefferson | 2018–2022 | \$1,403 to \$35,317 |
| Perry | 2019–2022, 2024 | \$1,639 to \$9,680 |
| Auglaize | 2019–2022 | \$1,315 to \$16,730 |
| Highland | 2018, 2020, 2023, 2025 | \$31,518 to \$204,329 |
| Lucas | 2022–2025 | \$359,347 to \$904,993 |

**Lucas is the clearest case.** It averaged about \$611,000 a year in 2018–2021 and then has four zeros, while its land in CAUV fell by about 1,300 acres from 2022 to 2025. Wood is similar: \$406,455 in 2022, zero in 2023 and 2024, and \$64,968 in 2025.

The other 29 counties have one to three zeros: Adams, Allen, Ashtabula, Athens, Belmont, Butler, Champaign, Columbiana, Coshocton, Defiance, Erie, Fayette, Geauga, Hancock, Harrison, Holmes, Huron, Jackson, Lake, Madison, Morrow, Ottawa, Pickaway, Pike, Sandusky, Seneca, Stark, Summit and Wood. To compare counties, leave out the zeros or average over several years.

## 2. Credits on tax-exempt property

Under tax increment financing (TIF), the increase in a property's value is exempt from property tax, and the owner makes payments in lieu of taxes instead. The Abstract of the Tax Duplicate lists this exempt value on its own line, apart from taxable value.

Real property tax is taxes levied minus the credit from the tax reduction factors. In most counties, ODT's levies and credits both cover taxable value only. In some, the **credits also include the TIF-exempt value but the levies do not**. Subtracting one from the other then takes away too much, and real property tax comes out too low. ODT's notes in the file don't mention that counties differ.

This was found by recomputing each amount from the rates, factors and values in the same file. In these counties the published credit matches to within 0.5% when TIF value is included (2% for class 2 property in Union), and doesn't when it is left out. The amounts below cover the reduction credit only.

| Tax year | County | Impact | What the abstract does | Why it matters |
|---|---|---|---|---|
| 2018–2024 | Franklin | **Not comparable** | Credits include TIF value, levies don't. | Real property tax is too low by **\$82 million** (2018) to **\$264 million** (2024). |
| 2025 | Franklin | **Not comparable** | Levies and credits **both** include TIF value. | Real property tax is **\$3,482 million** as published, against **\$3,121 million** on taxable value alone. The published 24% increase from 2024 (\$2,812 million) comes almost entirely from the change: with TIF value left out of both years, the increase is about 1.5%. |
| 2018–2025 | Hamilton | **Not comparable** | Credits include TIF value, levies don't. | Real property tax is too low by **\$51 million** (2018) to **\$141 million** (2025). |
| 2025 | Union | **Not comparable** | Credits include TIF value, levies don't. New in 2025. | Real property tax is **\$186.5 million** as published, against about **\$205.9 million** on taxable value alone. Growth from 2024 (\$157.4 million) looks smaller than it was. |
| 2018–2025 | 25 others | **Not comparable** | Credits include TIF value, levies don't, in at least one year or class of property. | The largest are Warren (up to \$14 million a year), Lorain (up to \$13 million) and Summit (up to \$9 million). In the rest it is \$3 million or less: Belmont, Brown, Carroll, Clinton, Erie, Fayette, Geauga, Greene, Henry, Lake, Licking, Logan, Madison, Mercer, Morgan, Morrow, Muskingum, Putnam, Shelby, Tuscarawas, Van Wert and Wood. |

The same problem affects two other tables:

- **`pr6`:** the net rates are worked out from the same taxes, so they are too low where the credits are too large. For 2024, the net residential and agricultural rate is 55.01 mills in Franklin, against 58.29 from the rates and factors, and 58.32 in Hamilton, against 61.98.
- **`pd30`:** its taxes for 2018 match the abstract, so it has the problem in that year. Earlier years have not been checked.

`county_taxes.csv` uses these tables, so its real property tax is too low in these counties as well. Its CAUV tax per acre is about 6% too low in Franklin and Hamilton for 2023 and 2024. CAUV land is class 1, and in most of the other counties the problem is only in class 2 or is about 1% or less.

### The adjusted column

In `rpuabs.csv`, `real_property_tax` is what ODT published and `real_property_tax_adjusted` is worked out here. For each taxing district and class, it is taxable value × tax rate × (1 − reduction factor), added up by county. This leaves TIF value out everywhere, and gives Licking County its full credit for 2023. The two columns are within 1% of each other in 94% of counties and years.

- **Pickaway, 2023** is blank, because the values it would be based on are from 2022.
- **Fayette, 2018–2020** uses ODT's published credits, because the reduction factors are missing. Those credits may include TIF value, as they do in 2021–2025, where the effect is 0.3–0.6% of the tax.
- **Guernsey, 2020** is 1.4% below the published tax, because of the unexplained credit in section 1.
- **`county_taxes.csv`** doesn't have this column. It still uses ODT's published taxes and rates.

## 3. Labels, spelling and missing files

| Tax year | Table | Impact | What it says | Why it matters |
|---|---|---|---|---|
| 2000 | `pd30` | Label or typo | The title of `pd30cy01.xls` says the taxes are payable in **2002**. Its footnote says tax year 2000, collected in 2001. | The footnote is right. This repository labels the file tax year 2000. |
| 1998 | `pd30` | Label or typo | The footnote of `pd30cy99.xls` says tax year **1997**, collected in 1998. Its title says 1999. | The title is right. This repository labels the file tax year 1998. |
| 2013 | `pr6` | Label or typo | The title of `pr6cy14.xls` says the taxes were collected in **2013**, the same as the title of `pr6cy13.xls`. | The two files have different numbers, so only the title was carried over. This repository labels the file tax year 2013. |
| 2011 | `td1` | Label or typo | There is no file for this year. | ODT named the files for the payment year through 2011 (tax year 2010) and for the tax year from 2012 on. The switch skipped tax year 2011, which is missing here too. |
| Many | `pd31`, `pd32`, `td1` | Label or typo | Putnam County is spelled **"Putnum"** in `pd31` (1985–2008), `pd32` (1985–2020) and many years of `td1`, including 2024. | Joining the files by county name drops Putnam. The scripts correct it. |
| 1985–1988 | `pd31` | Label or typo | Guernsey County is spelled **"Guernesey"**. | Same. |
| Several | `pr6`, `pd31` | Label or typo | The `pr6` files numbered 2011, 2012 and 2014 are in the server folder `real_estate_and_public_utility/rp/`, and the 2011 `pd31` file is in `real_property/`. | They look missing from the folders that hold the other years. The scripts check both places. |

## 4. Homesites in the CAUV totals

**The CAUV totals in `pd32` don't mean the same thing in every county and year, and ODT's table doesn't say so.** Most include homesites, but some don't. A homesite is one acre for each home on the parcel, valued at market price instead of from the soil table. [ODT's rule](https://codes.ohio.gov/ohio-administrative-code/rule-5703-25-34) (5703-25-34, paragraphs I and K) says the "agricultural use land value" is the soil values plus the value of the homesites, so including them isn't an error. But it means that CAUV per acre isn't the value of the farmland.

Eight counties publish parcel records that can be compared with ODT's 2025 totals. The soils alone fall short of the total in all eight:

| County | ODT's total | Soils | Homesites on the same parcels |
|---|---|---|---|
| Clinton | \$545M | \$514M | \$32M |
| Erie | \$239M | \$211M | \$28M |
| Fairfield | \$587M | \$359M | \$164M |
| Holmes | \$395M | \$213M | \$160M |
| Logan | \$522M | \$471M | \$42M |
| Morgan | \$95M | \$71M | \$25M |
| Ottawa | \$292M | \$263M | \$26M |
| Tuscarawas | \$245M | \$155M | \$89M |

In Fairfield, other land at market price makes up most of the rest (\$60M).

**These counties are the exceptions we've found.** There may be others: we checked all 88 counties' totals, but parcels in only some of them ([how we know](county-cauv.md#which-other-counties-leave-out-land-at-market-price)).

| County | Tax years | What's different about its CAUV total |
|---|---|---|
| Stark | 2010–2018 | Leaves out homesites and other land at market price |
| Warren | 2020 on | Leaves out homesites, and probably other land at market price |
| Pike | 2020 on | Leaves out homesites |
| Hancock | 2017 or earlier, on | Leaves out homesites |
| Union | Recent years, possibly since 2013 | Leaves out homesites |
| Coshocton | 2024 | Counts about \$20 million of land that isn't in CAUV, mostly in the Forest Tax Law program |

Owners are taxed on their homesites either way. We don't know whether the counties or ODT leave them out, or why.

In several counties, the total changed in a year with no new values. Stark's did twice. Stark's and Warren's changed what they include, and Lorain changed how it classes some land. Trumbull and Morgan are the opposite: their totals should have changed with a new ODT table, and didn't. The dollar amounts are full CAUV unless the row says taxable:

| Tax year | County | Impact | What the table says | Why it matters |
|---|---|---|---|---|
| 2010 | Stark | **Not comparable** | CAUV falls from **\$723 to \$409 an acre** in a year with no reappraisal or update. The CAUV total falls by \$54 million and the market value by \$48 million. | About \$50 million of land at market price seems to have been taken out of both totals. The county's records show that it was missing from 2010 on. They don't have 2009, but the taxed value of its agricultural land (DTE-93) rises by \$13 million in 2010, so only the report seems to have changed. It was put back in 2019 (next row). Only the report changed: the county's agricultural property as a whole (`pd31`) *rises* by \$22 million. |
| 2019 | Stark | **Not comparable** | CAUV rises from **\$915 to \$1,542 an acre** in a year with no reappraisal or update. Market value rises by the same amount, \$628 an acre. In the 27 districts with more than 500 acres, the median increase in market value is equal to the increase in CAUV. | About \$90 million of land at market price, both homesites and other land, was added to both totals. It had been left out since 2010. The county's records show that 95% of parcels kept the same taxed land value ([details](county-cauv.md#stark-the-owners-values-didnt-change)). Stark's CAUV before and after 2019 can't be compared. Only the report changed: `pd31` has agricultural property up just \$2 million. |
| 2020 | Warren | **Not comparable** | The reverse: CAUV falls from **\$1,676 to \$1,283 an acre** in a year with no reappraisal or update. The median district's fall in market value equals its fall in CAUV. | About \$55 million was taken out of the CAUV total: homesites, and probably other land at market price. Owners were still taxed on it ([details](county-cauv.md#warren-the-taxable-value-didnt-follow)). Warren's CAUV before and after 2020 can't be compared. Only the report changed: `pd31` has agricultural property up \$38 million. |
| 2021–2022 | Lorain | **Not comparable** | CAUV falls from **\$1,097 to \$948 an acre** in 2023, a year with no reappraisal or update, on the same acres and with market value up 1%. | 2023 isn't too low. On parcels without homesites it matches ODT's soil values, and 2021 and 2022 are typically 7–8% above them. The likely reason is that the county [stopped classing](https://ofbf.org/2023/02/08/lorain-county-cauv-designation-change/) waterways, fence lines and similar land as "residual", which is valued higher, in 2023 ([details](county-cauv.md#counties-whose-totals-changed-without-new-values)). Agricultural property in `pd31` falls by \$24 million, so the taxable value changed too. Use 2023 instead of 2021 or 2022. |
| 2020–2022 | Trumbull | **Not comparable** | CAUV rises 1% in the 2020 update, from \$974 to \$987 an acre, while ODT's values for its soils fall by almost half. It's the only one of the 41 counties updated that year that rises. | The county entered 17 of 100 soil values wrong in 2020, and has [refunded more than \$2 million in tax](https://www.tribtoday.com/news/local-news/2025/02/county-issues-2m-in-tax-refunds-to-area-farmers/). We estimate that CAUV is about \$49 million a year too high ([details](county-cauv.md#counties-whose-totals-should-have-changed-but-didnt)). |
| 2021–2023 | Morgan | **Not comparable** | CAUV rises 3.5% in the 2021 update, from \$482 to \$499 an acre, when ODT's soil values fell. | Most parcels kept their 2018 soil values until 2024. The total is at least \$5 million a year too high ([details](county-soil-values.md#morgan-2021-a-table-that-was-mostly-not-used)). |
| 2012–2014 | Huron | **Not comparable** | The total is in line with the county's own records, but its soil values are not ODT's: they're typically \$160–\$190 an acre higher. | The total is roughly \$35 million a year too high. The county may have used a preliminary table ([details](county-soil-values.md#huron-2012-and-2021-another-version-of-the-table)). |
| 2023–2025 | Coshocton, Gallia, Guernsey, Vinton | Partly explained | CAUV per acre changes by 8–10% in a year with no new values and about the same acres: Guernsey +10% (2023), Gallia −8% (2024), Coshocton −9% and Vinton −10% (2025). | Some of it is probably homesites. Coshocton's 2024 total is about \$20 million too high: it counts about 180 parcels that aren't in CAUV, mostly forest taxed under the Forest Tax Law. 2025 doesn't have them, so use 2025 instead. Gallia probably updated its land records. Vinton's 2024 total looks too high, and was probably corrected in 2025, so use 2025 instead ([details](county-cauv.md#counties-whose-totals-changed-without-new-values)). |
| 2017–2025 | Hancock, Union | **Not comparable** | CAUV is slightly below the value of the soils alone, while the taxed value of agricultural land (DTE-93) is \$89 million (Hancock) and \$162 million (Union) higher in 2025. Part of that is farmland that isn't in CAUV. | These totals leave out homesites, unlike most counties'. We can't tell whether other land at market price is left out too. Two farms in each county confirm it for recent years, and it may have started earlier ([details](county-cauv.md#which-other-counties-leave-out-land-at-market-price)). |
| 2020–2025 | Pike | **Not comparable** | In two small districts, the taxed value of agricultural land (DTE-93) goes from matching CAUV plus farmland outside CAUV in 2019 to being higher from 2020 on. | Homesites have been left out since 2020. In one district, the homesites on two farms are exactly the difference in 2025 ([details](county-cauv.md#which-other-counties-leave-out-land-at-market-price)). |
| 2024 | Geauga | **Not comparable** | CAUV acres fall 13% (81,996 to 71,530) in a year with no reappraisal or update, while parcels fall 0.8% and market value 1.3%. The CAUV total *rises* 24%, so CAUV goes from **\$1,465 to \$2,079 an acre**. | The acres are counted differently: whole parcels through 2023, and only the land on CAUV since 2024. Some land also moved from CAUV to market price, so it left the acres but stayed in the total. The county's records show both on the three parcels we checked ([details](county-cauv.md#counties-whose-totals-changed-without-new-values)). Unlike Stark and Warren, the taxable value changed too: agricultural property in `pd31` rises by \$33 million. Geauga's acres and CAUV before and after 2024 can't be compared. |

**What this affects:** CAUV per acre, and the CAUV tax per acre in `county_taxes.csv`, are too high as measures of farmland, by the most where farms are small or land is expensive. Homesites don't affect the tax *savings* from CAUV, because a homesite adds the same amount to the market value.
