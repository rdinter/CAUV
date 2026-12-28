# Data

Scripts that scrape online data from websites related to the CAUV program. There are some folders which contain data not found elsewhere on the internet related to the CAUV program. The `0-data` folder serves as an area where all raw data related to the CAUV calculations exist.

There are scripts which download information:

- [0-ohio-cauv.R](0-ohio-cauv.R) - downloads the CAUV values for each soil types since 2009 as well as county level averages for taxes collected related to CAUV.
- [0-ohio-nass.R](0-ohio-nass.R) - uses the [usdarnass package](https://rdinter.github.io/usdarnass) to download official USDA statistics for prices, yields,and harvested acreage in Ohio.
- [0-odt-explanations.R](0-odt-explanations.R) - downloads ODT's yearly explainers (PDF) to [odt/explainers](odt/explainers/) and saves their text.
- [0-odt-values.R](0-odt-values.R) - reads the yields, prices, costs, rotation and capitalization rate ODT used each year out of the explainers, and writes [odt_values_used.csv](odt/odt_values_used.csv). Don't edit that file by hand: the script overwrites it. Where an explainer prints a figure two ways, the choice and the reason go in [odt_values_by_hand.csv](odt/odt_values_by_hand.csv).
- The other `0-odt-*.R` scripts - property tax datasets from the Ohio Department of Taxation (ODT). Each script downloads its files to `odt/raw/` (not committed) and, except where noted, saves a `.csv` in [odt](odt/):
    - [0-odt-pd30.R](0-odt-pd30.R) - assessed value and taxes levied by county, through tax year 2018. ODT discontinued this table.
    - [0-odt-rpuabs.R](0-odt-rpuabs.R) - continues `pd30` from ODT's Abstract of the Tax Duplicate, added up from taxing districts. It has tax year 2018 on, and matches `pd30` for 2018. To compare counties or years, use `real_property_tax_adjusted` instead of `real_property_tax`, because [ODT doesn't add up the published tax the same way everywhere](../errata-tax-data.md#2-credits-on-tax-exempt-property). `agricultural_recoupment` is the tax charged when land leaves CAUV, and [some of its zeros are probably missing numbers](../errata-tax-data.md#recoupment-taxes-of-zero).
    - [0-odt-pd31.R](0-odt-pd31.R) - taxable value by class of property and county.
    - [0-odt-pd32.R](0-odt-pd32.R) - CAUV parcels, acres, and value by county. `appraisal` marks the years a county got new values, from [tax_reappraisals.csv](odt/tax_reappraisals.csv). The value [includes homesites at market price](../errata-tax-data.md#4-homesites-in-the-cauv-totals).
        - `tax_reappraisals.csv` has the tax years each county is reappraised or updated, from 2012 to 2031. CAUV only changes in those years. They used to be three years apart in every county. In January 2026 ODT [changed the schedule for 16 counties](https://content.govdelivery.com/accounts/OHTAX/bulletins/4048d9f): Lucas goes from its 2027 update to a reappraisal in 2028. Clinton, Delaware, Franklin, Geauga, Hamilton, Jackson, Mahoning, Mercer, Morrow and Pike wait until 2030 instead of 2029, and Crawford, Cuyahoga, Lake, Muskingum and Stark until 2031 instead of 2030.
        - It comes from ODT's lists for [2020–2025](https://dam.assets.ohio.gov/image/upload/tax.ohio.gov/real_estate/YEAROFSEXENNIALREAPPRAISALANDUPDATE-2020-2025.pdf) and [2026–2031](https://dam.assets.ohio.gov/image/upload/tax.ohio.gov/real_estate/yearofsexennialreappraisalandupdate-2026-2031.pdf) (revised February 4, 2026). 2012–2017 is from an earlier version of the file, and 2018–2019 continues its six-year cycle, which matches ODT's lists through 2026. Replace the years from 2026 on when ODT revises its list.
    - [0-odt-pr6.R](0-odt-pr6.R) - average tax rates by county.
    - [0-odt-td1.R](0-odt-td1.R) - delinquent taxes by county.
    - [0-odt-dte27.R](0-odt-dte27.R) - tax rates by school district (saved as `dte27_sd.csv`), joint vocational school district, and taxing district (both download only). About 270 MB.
    - [0-odt-dte93.R](0-odt-dte93.R) - property values by school, joint vocational school, and taxing district (download only). About 310 MB.
    - [0-odt-additur.R](0-odt-additur.R) - calculates the statewide millage in the tax additur from `dte27`, `rpuabs` and `dte93`, saved as [additur_mills.csv](odt/additur_mills.csv) and, by county, [additur_counties.csv](odt/additur_counties.csv). The [capitalization rate page](../caprate.md) explains it.
    - [0-odt-functions.R](0-odt-functions.R) - the download and reading steps these scripts share.
    - **`year` is always the tax year** in these files: the year the property is valued for. Taxes on real property are paid the year after, so tax year 2018 is paid in 2019. ODT names some of its tables for the tax year and others for the year of payment, and the scripts convert them all to the tax year.
    - `pd30`, `rpuabs`, `pr6`, and `td1` are about taxes paid, so they also have `payment_year`, the year the taxes were due. It is one year after `year`.
    - **ODT's tables have errors, and these files keep the numbers as ODT published them.** They are listed on the [errata page for the tax tables](../errata-tax-data.md). Check it before using Pickaway or Licking County for 2023, or taxes in Franklin, Hamilton, or Union County.
    - One exception in `pd30`: tangible personal property was taxed and paid in the same year. Its columns, and its part of the total columns, are for the tax year that matches `payment_year`. ODT's table has tangible property only through payment year 2010.
- [0-home-prices.R](0-home-prices.R) - home price indexes for Ohio and its counties from the Federal Housing Finance Agency, saved in [home_prices](home_prices/). They are used to project the tax additur.
- [0-usda-forecasts.R](0-usda-forecasts.R) - the national corn, soybean and wheat prices that USDA forecast in each monthly WASDE report since 1998, saved in [usda_forecasts](usda_forecasts/). The newest one is used to project prices, and the old ones to see how far off such forecasts are.
- [0-ohio-taxation.R](0-ohio-taxation.R) - an older version of the scripts above, kept for reference. It no longer runs because ODT removed the web pages it reads.
- [0-soil-db.R](0-soil-db.R) - query Soil Data Access (SDA) Web-Service for the soil types across Ohio. `nrcs_map_units.csv` has one row for each soil on NRCS's maps, and is what gets [matched to ODT's CAUV table](../soil-map.md).
- [0-county-soils.R](0-county-soils.R) - the CAUV that 24 county auditors assign to each soil, added up from their public parcel records. Stark County is only in the second file below, because its records don't list soils. Six counties' records have to be downloaded in a browser first (see the top of the script). [county_soil_use.csv](soils/county_soil_use.csv) has the acres and value by soil and use, and [county_cauv_parts.csv](soils/county_cauv_parts.csv) splits each county's total into soils, homesites and other land. `tests/validate-soil-match.R` uses the first file to check the soil match.
- [0-soil-grid.R](0-soil-grid.R) - overlays NRCS's soil map with USDA's Cropland Data Layer, to find how many acres of each soil grow crops (`nrcs_soil_use.csv`).

In addition, there are folders which have data that are not available to download from websites. At this moment, these files are ignored but can easily be opened up. Here are brief descriptions of the folders:

<!--- - `ODT` - data related to taxation on different types of properties across counties in Ohio. --->
- [ohio](ohio/) - data related to agricultural prices, yields, and acreage related to crops in Ohio.
- [osu_budget](osu_budget/) - The Ohio State University Extension's crop budgets. [0-osu-budgets.R](0-osu-budgets.R) downloads the spreadsheets and writes [osu_budgets - R.csv](osu_budget/osu_budgets%20-%20R.csv), so don't edit that file by hand: the script overwrites it.
    - To add a year, add OSU's file names to `budget_files` (final budgets) or `estimate_files` (earlier versions) in the script.
    - The [README](osu_budget/README.md) in the folder describes each variable and the steps for a new year.
- [soils](soils/) - previous official values for CAUV across every soil type and downloaded data from ODT
    - [offline](soils/offline/) - data not available for downloading online (currently ignored)
    - [raw](soils/raw/) - data that has been downloaded through R scripts