# Data

Scripts that scrape online data from websites related to the CAUV program. There are some folders which contain data not found elsewhere on the internet related to the CAUV program. The `0-data` folder serves as an area where all raw data related to the CAUV calculations exist.

There are scripts which download information:

- [0-ohio-cauv.R](0-ohio-cauv.R) - downloads the CAUV values for each soil types since 2009 as well as county level averages for taxes collected related to CAUV.
- [0-ohio-nass.R](0-ohio-nass.R) - uses the [usdarnass package](https://rdinter.github.io/usdarnass) to download official USDA statistics for prices, yields,and harvested acreage in Ohio.
- [0-ohio-taxation.R](0-ohio-taxation.R) - property tax related datasets for Ohio.
- [0-soil-db.R](0-soil-db.R) - query Soil Data Access (SDA) Web-Service for the soil types across Ohio.

In addition, there are folders which have data that are not available to download from websites. At this moment, these files are ignored but can easily be opened up. Here are brief descriptions of the folders:

<!--- - `ODT` - data related to taxation on different types of properties across counties in Ohio. --->
- [ohio](ohio/) - data related to agricultural prices, yields, and acreage related to crops in Ohio.
- [osu_budget](osu_budget/) - The Ohio State University Extension's crop budgets. [0-osu-budgets.R](0-osu-budgets.R) downloads the spreadsheets and writes [osu_budgets - R.csv](osu_budget/osu_budgets%20-%20R.csv), so don't edit that file by hand: the script overwrites it.
    - To add a year, add OSU's file names to `budget_files` (final budgets) or `estimate_files` (earlier versions) in the script.
    - The [README](osu_budget/README.md) in the folder describes each variable and the steps for a new year.
- [soils](soils/) - previous official values for CAUV across every soil type and downloaded data from ODT
    - [offline](soils/offline/) - data not available for downloading online (currently ignored)
    - [raw](soils/raw/) - data that has been downloaded through R scripts