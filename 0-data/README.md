# Data

Scripts that scrape online data from websites related to the CAUV program. There are some folders which contain data not found elsewhere on the internet related to the CAUV program. The `0-data` folder serves as an area where all raw data related to the CAUV calculations exist.

There are scripts which download information:

- [0-ohio-cauv.R](0-ohio-cauv.R) - downloads the CAUV values for each soil types since 2009 as well as county level averages for taxes collected related to CAUV.
- [0-ohio-nass.R](0-ohio-nass.R) - uses the [usdarnass package](https://rdinter.github.io/usdarnass) to download official USDA statistics for prices, yields,and harvested acreage in Ohio.
- `0-odt-*.R` - property tax datasets from the Ohio Department of Taxation (ODT). Each script downloads its files to `odt/raw/` (not committed) and, except where noted, saves a `.csv` in [odt](odt/):
    - [0-odt-pd30.R](0-odt-pd30.R) - assessed value and taxes levied by county, through tax year 2018. ODT discontinued this table.
    - [0-odt-rpuabs.R](0-odt-rpuabs.R) - continues `pd30` from ODT's Abstract of the Tax Duplicate, added up from taxing districts. It has tax year 2018 on, and matches `pd30` for 2018.
    - [0-odt-pd31.R](0-odt-pd31.R) - taxable value by class of property and county.
    - [0-odt-pd32.R](0-odt-pd32.R) - CAUV parcels, acres, and value by county.
    - [0-odt-pr6.R](0-odt-pr6.R) - average tax rates by county.
    - [0-odt-td1.R](0-odt-td1.R) - delinquent taxes by county.
    - [0-odt-dte27.R](0-odt-dte27.R) - tax rates by school district (saved as `dte27_sd.csv`), joint vocational school district, and taxing district (both download only). About 270 MB.
    - [0-odt-dte93.R](0-odt-dte93.R) - property values by school, joint vocational school, and taxing district (download only). About 310 MB.
    - [0-odt-functions.R](0-odt-functions.R) - the download and reading steps these scripts share.
    - **`year` is always the tax year** in these files: the year the property is valued for. Taxes on real property are paid the year after, so tax year 2018 is paid in 2019. ODT names some of its tables for the tax year and others for the year of payment, and the scripts convert them all to the tax year.
    - `pd30`, `rpuabs`, `pr6`, and `td1` are about taxes paid, so they also have `payment_year`, the year the taxes were due. It is one year after `year`.
    - ODT's files have a few errors. These numbers are kept as ODT published them, so watch for:
        - Pickaway County, tax year 2023: `rpuabs`, `pr6`, and `td1` repeat the 2022 numbers.
        - Licking County, tax year 2023: only half of the credit from the tax reduction factors was recorded, so taxes in `rpuabs` and rates in `pr6` are too high. The rates and values give about $325 million in real property tax, not $417 million.
        - Franklin County, tax year 2025: taxes levied in `rpuabs` are more than the tax rates times the values (28% more for class 2 property), which was not so in earlier years. Part of the 24% increase from 2024 comes from this.
        - `rpuabs` has zero special assessments for Vinton County in every year, for Jackson County in 2019, 2021, 2023, and 2025, and for Fulton County in 2025.
    - One exception in `pd30`: tangible personal property was taxed and paid in the same year. Its columns, and its part of the total columns, are for the tax year that matches `payment_year`. ODT's table has tangible property only through payment year 2010.
- [0-ohio-taxation.R](0-ohio-taxation.R) - an older version of the scripts above, kept for reference. It no longer runs because ODT removed the web pages it reads.
- [0-soil-db.R](0-soil-db.R) - query Soil Data Access (SDA) Web-Service for the soil types across Ohio.

In addition, there are folders which have data that are not available to download from websites. At this moment, these files are ignored but can easily be opened up. Here are brief descriptions of the folders:

<!--- - `ODT` - data related to taxation on different types of properties across counties in Ohio. --->
- [ohio](ohio/) - data related to agricultural prices, yields, and acreage related to crops in Ohio.
- [osu_budget](osu_budget/) - data on costs of operation from the extension offices at The Ohio State University. Due to the structure of the [website hosting](https://farmoffice.osu.edu/farm-management-tools/farm-budgets) these files, it is not feasible to automate downloading and therefore these are manually downloaded with the file naming convention of "crop-YEAR.xls" under the raw/crop/consistent folder. And because the format of each excel file changes randomly, the values must be manually put together into the "osu_budgets.csv" file.
    - For future years, the format of the [osu_budgets - R.csv](osu_budget/osu_budgets - R.csv) and [osu_budgets - odt values.csv](osu_budget/osu_budgets - odt values.csv) files should be followed for filling out information on each crop -- see below.
    - Description of each variable used can be found in the [README](osu_budget) file and used as a guideline for adding new data for future budgets.
- [soils](soils/) - previous official values for CAUV across every soil type and downloaded data from ODT
    - [offline](soils/offline/) - data not available for downloading online (currently ignored)
    - [raw](soils/raw/) - data that has been downloaded through R scripts