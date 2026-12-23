Non-Land Costs
================

<!-- nonland.md is generated from nonland.Rmd. Please edit nonland.Rmd for corrections file -->

# Non-land Costs

The non-land costs are calculated as 7-year Olympic averages for typical
costs of producing each commodity (corn, soybeans, and wheat). The [Farm
Office](https://farmoffice.osu.edu/farm-management-tools/farm-budgets)
at The Ohio State University Extension conducts annual surveys for costs
of production which serve as the yearly estimates that are used in the
7-year Olympic average. Budgets for a commodity marketing year are
generally released in October of the prior year and then finalized in
May of the marketing year – i.e. the 2019 marketing year was initially
released in October 2018 and will likely be finalized sometime after May
2019. There will typically be updates to the budgets throughout the year
with a finalized version sometime in May. Due to the complex nature of
the budgets, these data must be manually downloaded to each crops
respective folder in [0-data/osu_budget/raw](0-data/osu_budget/raw) and
the values manually input into the [0-data/osu_budget/osu_budgets -
R.csv](0-data/osu_budget/osu_budgets%20-%20R.csv) file. These budgets
will include both fixed (machinery, equipment, labor, etc.) and variable
(seeds, fertilizer, chemicals, hauling, etc.) costs involved in
producing corn, wheat, or soybeans and each of these individual
components are averaged for use in CAUV calculation.

Prior to 2015, the non-land costs were lagged one year – i.e. tax year
2014 used the values from budgets in 2007 to 2013. From 2015 onward, the
current year values are included in the non-land cost calculations.
Because of the nature of an Olympic average, the non-land costs used in
2019 CAUV is bounded between a “high” and a “low” value by averaging the
previous 6-years after dropping only the highest or lowest value
respectively. In the event that the “high” value of our projected
non-land costs occur, then this is where the 2019 non-land costs are all
the lowest values in the previous 7-years which causes the CAUV to be a
higher value. The opposite is true for the “low” value in that the
non-land costs are all 7-year highs.

Data description of each item in the budget can be found [in the README
for the folder](0-data/osu_budget/).

## Timing of Values

The non-land costs years of OSU Crop Budgets used to calculate a tax
year’s non-land cost are as follows:

| Tax Year | Non-Land Costs      |
|---------:|:--------------------|
|     2005 | 1998-2004           |
|     2006 | 1999-2005           |
|     2007 | 2000-2006           |
|     2008 | 2001-2007           |
|     2009 | 2002-2008           |
|     2010 | 2003-2009           |
|     2011 | 2004-2010           |
|     2012 | 2005-2011           |
|     2013 | 2006-2012           |
|     2014 | 2007-2013           |
|     2015 | 2009-2015           |
|     2016 | 2010-2016           |
|     2017 | 2011-2017           |
|     2018 | 2012-2018           |
|     2019 | 2013-2019           |
|     2020 | 2014-2020           |
|   Future | current-6 years ago |
|    Years | 7 Olympic           |

## Current Projections

Because of the Olympic averaging nature of the non-land costs,
projecting one year into the future for non-land costs has an upper
bound and a lower bound even without knowing what the OSU crop budgets
are. This is because the highest and lowest values are always discarded
in calculating the non-land costs component of CAUV. If the missing year
ends up with extremely high costs, then that value will be omitted and
the previous 6 years of data (minus the lowest costs) are then averaged.
The reverse can be said if the missing year ends up with extremely low
costs. Therefore, for each tax year we can have an upper bound and a
lower bound. In addition, we construct what we “expect” to be the
non-land costs based on carrying forward the previous year’s values in
place.

Our current expectations for the base cost and additional cost of each
commodities in the CAUV formula as of 2026-12-23.

### Corn

| Year | ODT Base Cost | Low Projection | Expected Projection | High Projection |
|-----:|:--------------|:---------------|:--------------------|:----------------|
| 2006 | \$232.83      | \-             | \-                  | \-              |
| 2007 | \$235.70      | \-             | \-                  | \-              |
| 2008 | \$242.39      | \-             | \$256.48            | \-              |
| 2009 | \$264.12      | \-             | \$263.38            | \-              |
| 2010 | \$286.65      | \-             | \$291.70            | \-              |
| 2011 | \$300.98      | \-             | \$313.42            | \-              |
| 2012 | \$350.71      | \$363.76       | \$349.40            | \$306.90        |
| 2013 | \$391.90      | \$402.66       | \$391.22            | \$346.77        |
| 2014 | \$437.85      | \$447.49       | \$435.82            | \$387.01        |
| 2015 | \$516.99      | \$534.55       | \$517.14            | \$482.29        |
| 2016 | \$524.47      | \$544.03       | \$524.66            | \$501.26        |
| 2017 | \$538.78      | \$558.62       | \$539.19            | \$520.37        |
| 2018 | \$529.28      | \$560.31       | \$530.85            | \$526.53        |
| 2019 | \$519.04      | \$551.90       | \$518.96            | \$508.91        |
| 2020 | \$503.44      | \$530.45       | \$503.44            | \$491.73        |
| 2021 | \$491.35      | \$510.48       | \$491.45            | \$475.58        |
| 2022 | \$491.16      | \$502.38       | \$491.07            | \$466.64        |
| 2023 | \$509.17      | \$531.87       | \$509.23            | \$470.10        |
| 2024 | \$530.29      | \$552.71       | \$530.38            | \$496.10        |
| 2025 | \$563.52      | \$587.03       | \$563.51            | \$526.01        |
| 2026 | \$593.42      | \$619.33       | \$598.70            | \$557.40        |
| 2027 | \-            | \$662.11       | \$640.00            | \$596.96        |
| 2028 | \-            | \$689.15       | \$666.98            | \$633.16        |
| 2029 | \-            | \$686.66       | \$673.46            | \$644.89        |

| Year | ODT Add Cost | Low Projection | Expected Projection | High Projection |
|-----:|:-------------|:---------------|:--------------------|:----------------|
| 2006 | \$0.92       | \-             | \-                  | \-              |
| 2007 | \$0.91       | \-             | \-                  | \-              |
| 2008 | \$0.90       | \-             | \$0.74              | \-              |
| 2009 | \$0.72       | \-             | \$0.74              | \-              |
| 2010 | \$0.83       | \-             | \$0.86              | \-              |
| 2011 | \$0.84       | \-             | \$0.89              | \-              |
| 2012 | \$0.90       | \$1.04         | \$0.97              | \$0.89          |
| 2013 | \$1.04       | \$1.15         | \$1.06              | \$0.94          |
| 2014 | \$1.18       | \$1.28         | \$1.20              | \$1.05          |
| 2015 | \$1.36       | \$1.45         | \$1.39              | \$1.24          |
| 2016 | \$1.38       | \$1.45         | \$1.37              | \$1.30          |
| 2017 | \$1.45       | \$1.55         | \$1.49              | \$1.41          |
| 2018 | \$1.44       | \$1.54         | \$1.45              | \$1.42          |
| 2019 | \$1.43       | \$1.54         | \$1.44              | \$1.35          |
| 2020 | \$1.38       | \$1.50         | \$1.38              | \$1.32          |
| 2021 | \$1.34       | \$1.45         | \$1.34              | \$1.27          |
| 2022 | \$1.30       | \$1.33         | \$1.26              | \$1.26          |
| 2023 | \$1.31       | \$1.43         | \$1.29              | \$1.21          |
| 2024 | \$1.28       | \$1.41         | \$1.27              | \$1.24          |
| 2025 | \$1.26       | \$1.37         | \$1.27              | \$1.23          |
| 2026 | \$1.35       | \$1.32         | \$1.30              | \$1.22          |
| 2027 | \-           | \$1.39         | \$1.32              | \$1.22          |
| 2028 | \-           | \$1.41         | \$1.36              | \$1.28          |
| 2029 | \-           | \$1.37         | \$1.34              | \$1.29          |

### Soybeans

| Year | ODT Base Cost | Low Projection | Expected Projection | High Projection |
|-----:|:--------------|:---------------|:--------------------|:----------------|
| 2006 | \$167.50      | \-             | \-                  | \-              |
| 2007 | \$168.14      | \-             | \-                  | \-              |
| 2008 | \$174.44      | \-             | \$181.59            | \-              |
| 2009 | \$175.21      | \-             | \$183.06            | \-              |
| 2010 | \$189.10      | \-             | \$200.71            | \-              |
| 2011 | \$204.60      | \-             | \$212.78            | \-              |
| 2012 | \$227.51      | \$238.30       | \$226.37            | \$205.28        |
| 2013 | \$248.69      | \$254.03       | \$247.45            | \$222.20        |
| 2014 | \$275.21      | \$281.06       | \$273.54            | \$244.93        |
| 2015 | \$325.42      | \$336.37       | \$326.49            | \$303.99        |
| 2016 | \$336.33      | \$345.95       | \$336.36            | \$317.16        |
| 2017 | \$347.10      | \$357.99       | \$346.71            | \$332.70        |
| 2018 | \$346.26      | \$362.64       | \$346.34            | \$338.62        |
| 2019 | \$338.54      | \$360.34       | \$338.57            | \$329.80        |
| 2020 | \$331.48      | \$349.33       | \$331.51            | \$321.80        |
| 2021 | \$322.85      | \$336.68       | \$322.61            | \$310.25        |
| 2022 | \$317.57      | \$330.92       | \$317.81            | \$302.78        |
| 2023 | \$323.41      | \$342.29       | \$323.21            | \$299.65        |
| 2024 | \$333.03      | \$347.30       | \$333.53            | \$314.03        |
| 2025 | \$349.55      | \$364.36       | \$349.46            | \$328.41        |
| 2026 | \$363.81      | \$379.90       | \$363.73            | \$345.86        |
| 2027 | \-            | \$406.97       | \$390.60            | \$361.57        |
| 2028 | \-            | \$427.69       | \$410.99            | \$386.45        |
| 2029 | \-            | \$431.46       | \$423.61            | \$403.47        |

| Year | ODT Add Cost | Low Projection | Expected Projection | High Projection |
|-----:|:-------------|:---------------|:--------------------|:----------------|
| 2006 | \$0.49       | \-             | \-                  | \-              |
| 2007 | \$0.49       | \-             | \-                  | \-              |
| 2008 | \$0.50       | \-             | \$0.54              | \-              |
| 2009 | \$0.57       | \-             | \$0.55              | \-              |
| 2010 | \$0.66       | \-             | \$0.71              | \-              |
| 2011 | \$0.77       | \-             | \$0.86              | \-              |
| 2012 | \$0.93       | \$1.13         | \$1.06              | \$0.80          |
| 2013 | \$1.12       | \$1.29         | \$1.16              | \$0.95          |
| 2014 | \$1.27       | \$1.45         | \$1.30              | \$1.10          |
| 2015 | \$1.24       | \$1.34         | \$1.11              | \$1.14          |
| 2016 | \$1.07       | \$1.14         | \$1.06              | \$1.06          |
| 2017 | \$1.05       | \$1.13         | \$1.00              | \$1.04          |
| 2018 | \$0.94       | \$1.03         | \$0.96              | \$0.93          |
| 2019 | \$0.90       | \$0.98         | \$0.91              | \$0.83          |
| 2020 | \$0.89       | \$0.96         | \$0.89              | \$0.80          |
| 2021 | \$0.89       | \$0.93         | \$0.92              | \$0.77          |
| 2022 | \$0.91       | \$0.93         | \$0.96              | \$0.80          |
| 2023 | \$1.03       | \$1.13         | \$1.02              | \$0.86          |
| 2024 | \$1.13       | \$1.25         | \$1.14              | \$0.98          |
| 2025 | \$1.22       | \$1.33         | \$1.24              | \$1.08          |
| 2026 | \$1.29       | \$1.43         | \$1.32              | \$1.18          |
| 2027 | \-           | \$1.49         | \$1.29              | \$1.29          |
| 2028 | \-           | \$1.50         | \$1.31              | \$1.35          |
| 2029 | \-           | \$1.40         | \$1.29              | \$1.33          |

### Wheat

| Year | ODT Base Cost | Low Projection | Expected Projection | High Projection |
|-----:|:--------------|:---------------|:--------------------|:----------------|
| 2006 | \$151.98      | \-             | \-                  | \-              |
| 2007 | \$153.67      | \-             | \-                  | \-              |
| 2008 | \$156.68      | \-             | \$157.73            | \-              |
| 2009 | \$159.01      | \-             | \$161.15            | \-              |
| 2010 | \$170.16      | \-             | \$176.05            | \-              |
| 2011 | \$192.94      | \-             | \$185.23            | \-              |
| 2012 | \$211.52      | \$217.63       | \$211.79            | \$187.59        |
| 2013 | \$230.62      | \$234.91       | \$229.95            | \$204.86        |
| 2014 | \$255.48      | \$268.00       | \$254.67            | \$226.00        |
| 2015 | \$296.98      | \$302.24       | \$296.31            | \$265.12        |
| 2016 | \$323.52      | \$330.00       | \$322.67            | \$296.54        |
| 2017 | \$336.21      | \$347.84       | \$335.87            | \$315.99        |
| 2018 | \$330.53      | \$349.57       | \$330.75            | \$325.90        |
| 2019 | \$319.08      | \$340.63       | \$318.38            | \$311.08        |
| 2020 | \$303.88      | \$328.33       | \$304.16            | \$299.72        |
| 2021 | \$284.91      | \$308.99       | \$284.47            | \$277.16        |
| 2022 | \$269.72      | \$288.57       | \$268.96            | \$259.05        |
| 2023 | \$264.36      | \$288.00       | \$263.80            | \$245.55        |
| 2024 | \$272.17      | \$288.15       | \$272.77            | \$256.83        |
| 2025 | \$288.28      | \$300.99       | \$289.61            | \$268.75        |
| 2026 | \$305.40      | \$314.71       | \$304.83            | \$281.29        |
| 2027 | \-            | \$346.83       | \$336.92            | \$303.60        |
| 2028 | \-            | \$372.82       | \$361.36            | \$336.12        |
| 2029 | \-            | \$384.23       | \$379.09            | \$356.20        |

| Year | ODT Add Cost | Low Projection | Expected Projection | High Projection |
|-----:|:-------------|:---------------|:--------------------|:----------------|
| 2006 | \$0.87       | \-             | \-                  | \-              |
| 2007 | \$0.81       | \-             | \-                  | \-              |
| 2008 | \$0.84       | \-             | \$0.83              | \-              |
| 2009 | \$0.86       | \-             | \$0.80              | \-              |
| 2010 | \$1.14       | \-             | \$1.12              | \-              |
| 2011 | \$1.19       | \-             | \$1.25              | \-              |
| 2012 | \$1.41       | \$1.59         | \$1.48              | \$1.25          |
| 2013 | \$1.61       | \$1.78         | \$1.70              | \$1.47          |
| 2014 | \$1.80       | \$1.99         | \$1.91              | \$1.68          |
| 2015 | \$1.77       | \$1.94         | \$1.75              | \$1.77          |
| 2016 | \$1.64       | \$1.79         | \$1.62              | \$1.65          |
| 2017 | \$1.62       | \$1.78         | \$1.60              | \$1.66          |
| 2018 | \$1.49       | \$1.68         | \$1.58              | \$1.49          |
| 2019 | \$1.41       | \$1.57         | \$1.49              | \$1.31          |
| 2020 | \$1.33       | \$1.47         | \$1.41              | \$1.25          |
| 2021 | \$1.29       | \$1.40         | \$1.37              | \$1.21          |
| 2022 | \$1.27       | \$1.33         | \$1.28              | \$1.19          |
| 2023 | \$1.37       | \$1.55         | \$1.37              | \$1.18          |
| 2024 | \$1.45       | \$1.71         | \$1.55              | \$1.35          |
| 2025 | \$1.51       | \$1.78         | \$1.54              | \$1.43          |
| 2026 | \$1.62       | \$1.84         | \$1.64              | \$1.47          |
| 2027 | \-           | \$2.01         | \$1.75              | \$1.55          |
| 2028 | \-           | \$2.06         | \$1.87              | \$1.71          |
| 2029 | \-           | \$1.93         | \$1.80              | \$1.70          |
