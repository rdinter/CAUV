# Prices


<!-- prices.md is generated from prices.qmd. Please edit prices.qmd for corrections -->

Price for each commodity is a 7-year Olympic average of past marketing year prices that is also weighted by total production as measured in bushels for each marketing year with 5% subtracted from the price to account for management costs. Both the price and production values are from USDA-NASS reports. The prices for corn, soybeans, and wheat come from official USDA data which are automatically downloaded with the [0-data/0-ohio-nass.R](0-data/0-ohio-nass.R) script. These data technically come from [NASS Price Program](https://www.nass.usda.gov/Surveys/Guide_to_NASS_Surveys/Prices/) which are also historically available from [Cornell](https://usda.library.cornell.edu/concern/publications/c821gj76b?locale=en). Data are provided for every month but the year for prices are related to the marketing year, which requires the knowledge of how much volume was sold for each month to calculate the marketing year price.

| Crop     | Marketing Year |
|:---------|:--------------:|
| Corn     |  Sept to Aug   |
| Soybeans |  Sept to Aug   |
| Wheat    |  June to May   |

USDA will typically release a yearly crop values summary for Ohio in February (can be found [in these press releases](https://www.nass.usda.gov/Statistics_by_State/Ohio/Publications/Current_News_Releases/index.php) and titled “20XX Ohio Crop Values Summary”). These are actually preliminary values for the marketing year in question (ie 2016 values were released on 2017-02-27) as the marketing year is still in progress. The final official values won’t be known until after the marketing year is over but the preliminary value from February is used in CAUV calculations for the last year of prices.

Prices used in the CAUV formula are based off of an Olympic average of the previous 7 years. The marketing year depends on the crop, although the for the most recent year’s USDA price included in CAUV calculations are based off of projections for what the marketing year will be. By example, the 2018 CAUV values were finalized in June of 2018 yet the marketing year prices for corn, soybeans, and wheat for the 2018 values were not finalized but based off of March mid-year values.

| Tax Year | Prices                  |
|---------:|:------------------------|
|     2005 | 1997-2003               |
|     2006 | 1998-2004               |
|     2007 | 1999-2005               |
|     2008 | 2000-2006               |
|     2009 | 2001-2007               |
|     2010 | 2002-2008               |
|     2011 | 2003-2009               |
|     2012 | 2004-2010               |
|     2013 | 2005-2011               |
|     2014 | 2006-2012               |
|     2015 | 2008-2014               |
|     2016 | 2009-2015               |
|     2017 | 2010-2016               |
|     2018 | 2011-2017               |
|     2019 | 2012-2018               |
|     2020 | 2013-2019               |
|   Future | previous-7 years ago    |
|    Years | 7 Olympic, one year lag |

## Current Projections

Because of the Olympic averaging nature of the prices, projecting one year into the future for prices has an upper bound and a lower bound even without knowing what the marketing year price will end up being. This is because the highest and lowest values are always discarded in calculating the prices component of CAUV. If the missing year ends up with extremely high price, then that value will be omitted and the previous 6 years of data (minus the lowest price) are then averaged. The reverse can be said if the missing year ends up with extremely low price. Therefore, we can have an upper bound and a lower bound one year ahead. Further ahead, more than one year is missing and the “low” and “high” columns change only the newest one, so actual values can fall outside them. The range around our [projected values](projections.md) is worked out differently, and covers every unknown year.

### What We Expect

USDA forecasts the national price of each crop every month in its [World Agricultural Supply and Demand Estimates](https://esmis.nal.usda.gov/publication/world-agricultural-supply-and-demand-estimates) (WASDE). ODT uses Ohio’s price, which is a little different. So for the next price, we expect Ohio’s latest price to change by the same percent that USDA expects the national price to change:

$$ {Expected Price}_{Ohio,t} = {Price}_{Ohio,t-1} \times \frac{ {USDA Forecast}_{t} }{ {National Price}_{t-1} } $$

This is what USDA’s December 2026 report gives for 2026, in dollars per bushel:

| Crop | National, 2025 | National, 2026 (USDA’s forecast) | Ohio, 2025 | Ohio, 2026 (expected) |
|:---|---:|---:|---:|---:|
| Corn | \$4.16 | \$4.60 | \$4.39 | \$4.85 |
| Soybeans | \$10.50 | \$12.10 | \$11.00 | \$12.68 |
| Wheat | \$5.06 | \$6.10 | \$5.19 | \$6.26 |

There is no forecast for the years after that, so those prices stay at the same level. This is how far off December forecasts were on average for 2004 to 2025, compared with repeating the latest price:

| Crop     | Using USDA’s Forecast | Repeating the Latest Price |
|:---------|----------------------:|---------------------------:|
| Corn     |                  5.3% |                      16.1% |
| Soybeans |                  3.7% |                      12.5% |
| Wheat    |                  6.2% |                      14.0% |

USDA’s forecasts get closer as the marketing year goes on. The first one for each crop comes out in May. The forecasts are downloaded with the [0-data/0-usda-forecasts.R](0-data/0-usda-forecasts.R) script.

### In the CAUV Formula

Our current expectations for the prices of corn, soybeans, and wheat in the CAUV formula, using ODT’s figures through tax year 2026.

#### Corn

| Year | ODT Price | USDA Price | Low Projection | Expected Projection | High Projection |
|-----:|:----------|:-----------|:---------------|:--------------------|:----------------|
| 2006 | \$1.99    | \$3.08     | \$1.96         | \$1.98              | \$2.04          |
| 2007 | \$1.96    | \$4.29     | \$1.96         | \$1.97              | \$2.04          |
| 2008 | \$2.02    | \$4.21     | \$1.97         | \$2.06              | \$2.06          |
| 2009 | \$2.29    | \$3.55     | \$2.06         | \$2.29              | \$2.29          |
| 2010 | \$2.66    | \$5.45     | \$2.28         | \$2.70              | \$2.79          |
| 2011 | \$2.89    | \$6.44     | \$2.57         | \$2.89              | \$3.05          |
| 2012 | \$3.19    | \$7.09     | \$2.80         | \$3.26              | \$3.26          |
| 2013 | \$3.91    | \$4.41     | \$3.26         | \$3.93              | \$3.93          |
| 2014 | \$4.48    | \$3.78     | \$3.93         | \$4.54              | \$4.54          |
| 2015 | \$4.55    | \$3.89     | \$4.55         | \$4.57              | \$5.18          |
| 2016 | \$4.49    | \$3.61     | \$4.42         | \$4.50              | \$5.00          |
| 2017 | \$4.51    | \$3.61     | \$4.50         | \$4.50              | \$5.09          |
| 2018 | \$4.18    | \$3.74     | \$4.17         | \$4.16              | \$4.73          |
| 2019 | \$3.68    | \$3.91     | \$3.68         | \$3.70              | \$4.22          |
| 2020 | \$3.63    | \$4.69     | \$3.54         | \$3.59              | \$3.70          |
| 2021 | \$3.59    | \$5.92     | \$3.54         | \$3.59              | \$3.59          |
| 2022 | \$3.77    | \$6.28     | \$3.56         | \$3.77              | \$3.77          |
| 2023 | \$4.21    | \$4.39     | \$3.72         | \$4.21              | \$4.21          |
| 2024 | \$4.40    | \$4.28     | \$4.21         | \$4.35              | \$4.73          |
| 2025 | \$4.46    | \$4.39     | \$4.35         | \$4.47              | \$4.85          |
| 2026 | \$4.49    | \-         | \$4.47         | \$4.51              | \$4.86          |
| 2027 | \-        | \-         | \$4.51         | \$4.61              | \$4.88          |
| 2028 | \-        | \-         | \$4.54         | \$4.64              | \$4.90          |
| 2029 | \-        | \-         | \$4.33         | \$4.44              | \$4.69          |

#### Soybeans

| Year | ODT Price | USDA Price | Low Projection | Expected Projection | High Projection |
|-----:|:----------|:-----------|:---------------|:--------------------|:----------------|
| 2006 | \$4.84    | \$6.46     | \$4.61         | \$4.88              | \$5.12          |
| 2007 | \$4.89    | \$9.93     | \$4.78         | \$5.04              | \$5.28          |
| 2008 | \$5.19    | \$10.30    | \$4.98         | \$5.38              | \$5.46          |
| 2009 | \$5.60    | \$9.78     | \$5.35         | \$5.83              | \$5.83          |
| 2010 | \$6.41    | \$11.50    | \$5.83         | \$6.63              | \$6.63          |
| 2011 | \$7.22    | \$13.00    | \$6.63         | \$7.45              | \$7.42          |
| 2012 | \$7.74    | \$14.60    | \$7.16         | \$7.93              | \$7.93          |
| 2013 | \$8.98    | \$13.00    | \$7.94         | \$9.08              | \$9.08          |
| 2014 | \$10.13   | \$10.30    | \$9.08         | \$10.40             | \$10.40         |
| 2015 | \$11.09   | \$9.16     | \$11.00        | \$11.08             | \$11.95         |
| 2016 | \$10.91   | \$9.66     | \$10.91        | \$10.91             | \$11.78         |
| 2017 | \$10.83   | \$9.62     | \$10.77        | \$10.83             | \$11.78         |
| 2018 | \$10.43   | \$8.69     | \$10.38        | \$10.46             | \$11.35         |
| 2019 | \$9.78    | \$9.04     | \$9.78         | \$9.78              | \$10.70         |
| 2020 | \$9.12    | \$11.30    | \$9.00         | \$9.10              | \$9.78          |
| 2021 | \$9.10    | \$13.60    | \$8.77         | \$9.10              | \$9.10          |
| 2022 | \$9.32    | \$14.40    | \$8.77         | \$9.32              | \$9.32          |
| 2023 | \$10.22   | \$12.50    | \$9.20         | \$10.22             | \$10.22         |
| 2024 | \$10.81   | \$10.30    | \$10.01        | \$10.79             | \$11.19         |
| 2025 | \$10.90   | \$11.00    | \$10.56        | \$10.91             | \$11.73         |
| 2026 | \$11.11   | \-         | \$10.91        | \$11.19             | \$11.85         |
| 2027 | \-        | \-         | \$11.19        | \$11.63             | \$11.96         |
| 2028 | \-        | \-         | \$11.47        | \$11.89             | \$12.22         |
| 2029 | \-        | \-         | \$11.31        | \$11.73             | \$12.05         |

#### Wheat

| Year | ODT Price | USDA Price | Low Projection | Expected Projection | High Projection |
|-----:|:----------|:-----------|:---------------|:--------------------|:----------------|
| 2006 | \$2.49    | \$3.35     | \$2.20         | \$2.41              | \$2.44          |
| 2007 | \$2.64    | \$5.37     | \$2.36         | \$2.59              | \$2.61          |
| 2008 | \$2.89    | \$5.82     | \$2.59         | \$2.87              | \$2.87          |
| 2009 | \$3.05    | \$4.41     | \$2.87         | \$3.05              | \$3.05          |
| 2010 | \$3.41    | \$5.21     | \$3.05         | \$3.37              | \$3.37          |
| 2011 | \$3.64    | \$6.73     | \$3.37         | \$3.62              | \$3.95          |
| 2012 | \$3.98    | \$7.94     | \$3.64         | \$3.96              | \$4.20          |
| 2013 | \$4.54    | \$6.54     | \$3.96         | \$4.55              | \$4.55          |
| 2014 | \$5.16    | \$5.60     | \$4.55         | \$5.19              | \$5.19          |
| 2015 | \$5.67    | \$4.57     | \$5.38         | \$5.69              | \$5.99          |
| 2016 | \$5.53    | \$4.25     | \$5.32         | \$5.53              | \$6.02          |
| 2017 | \$5.53    | \$4.90     | \$5.53         | \$5.53              | \$6.02          |
| 2018 | \$5.52    | \$5.08     | \$5.33         | \$5.51              | \$5.97          |
| 2019 | \$5.15    | \$5.22     | \$4.96         | \$5.15              | \$5.62          |
| 2020 | \$4.84    | \$5.27     | \$4.63         | \$4.83              | \$5.15          |
| 2021 | \$4.76    | \$6.49     | \$4.50         | \$4.75              | \$4.83          |
| 2022 | \$4.75    | \$7.85     | \$4.50         | \$4.75              | \$4.75          |
| 2023 | \$5.20    | \$6.13     | \$4.64         | \$5.20              | \$5.20          |
| 2024 | \$5.52    | \$5.46     | \$5.20         | \$5.47              | \$5.79          |
| 2025 | \$5.53    | \$5.19     | \$5.47         | \$5.52              | \$5.97          |
| 2026 | \$5.52    | \-         | \$5.52         | \$5.52              | \$5.92          |
| 2027 | \-        | \-         | \$5.46         | \$5.66              | \$5.92          |
| 2028 | \-        | \-         | \$5.61         | \$5.82              | \$6.08          |
| 2029 | \-        | \-         | \$5.56         | \$5.77              | \$6.03          |
