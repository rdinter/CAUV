# Non-Land Costs


<!-- nonland.md is generated from nonland.qmd. Please edit nonland.qmd for corrections -->

The non-land costs are calculated as 7-year Olympic averages for typical costs of producing each commodity (corn, soybeans, and wheat). The [Farm Office](https://farmoffice.osu.edu/farm-management-tools/farm-budgets) at The Ohio State University Extension conducts annual surveys for costs of production which serve as the yearly estimates that are used in the 7-year Olympic average. The first estimate of a year’s budgets generally comes out in the fall of the prior year, updates may follow in the spring, and the final version is usually posted in May – e.g. the first 2027 budgets came out in December 2026 and the final ones are expected around May 2027. ODT uses the final version. The [0-data/0-osu-budgets.R](0-data/0-osu-budgets.R) script downloads the budget spreadsheets, reads each cost and saves them in the [0-data/osu_budget/osu_budgets - R.csv](0-data/osu_budget/osu_budgets%20-%20R.csv) file. The one manual step is adding each new year’s file names to the script, because OSU’s names change every year. These budgets will include both fixed (machinery, equipment, labor, etc.) and variable (seeds, fertilizer, chemicals, hauling, etc.) costs involved in producing corn, wheat, or soybeans and each of these individual components are averaged for use in CAUV calculation.

Prior to 2015, the non-land costs were lagged one year – i.e. tax year 2014 used the values from budgets in 2007 to 2013. From 2015 onward, the current year values are included in the non-land cost calculations. Because of the nature of an Olympic average, the non-land costs used in 2019 CAUV is bounded between a “high” and a “low” value by averaging the previous 6-years after dropping only the highest or lowest value respectively. In the event that the “high” value of our projected non-land costs occur, then this is where the 2019 non-land costs are all the lowest values in the previous 7-years which causes the CAUV to be a higher value. The opposite is true for the “low” value in that the non-land costs are all 7-year highs.

Data description of each item in the budget can be found [in the README for the folder](0-data/osu_budget/).

## Timing of Values

The non-land costs years of OSU Crop Budgets used to calculate a tax year’s non-land cost are as follows:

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

Because of the Olympic averaging nature of the non-land costs, projecting one year into the future for non-land costs has an upper bound and a lower bound even without knowing what the OSU crop budgets are. This is because the highest and lowest values are always discarded in calculating the non-land costs component of CAUV. If the missing year ends up with extremely high costs, then that value will be omitted and the previous 6 years of data (minus the lowest costs) are then averaged. The reverse can be said if the missing year ends up with extremely low costs. Therefore, we can have an upper bound and a lower bound one year ahead. Further ahead, more than one year is missing and the “low” and “high” columns change only the newest one, so actual values can fall outside them. The range around our [projected values](projections.md) is worked out differently, and covers every unknown year. In addition, we construct what we “expect” to be the non-land costs using OSU’s newest estimate for a budget year that has no final version yet, and carrying forward the latest budget for years with no estimate.

Our current expectations for the base cost and additional cost of each commodities in the CAUV formula, using ODT’s figures through tax year 2026.

### Corn

| Year | ODT Base Cost | Low Projection | Expected Projection | High Projection |
|-----:|:--------------|:---------------|:--------------------|:----------------|
| 2006 | \$232.83      | \-             | \-                  | \-              |
| 2007 | \$235.70      | \-             | \-                  | \-              |
| 2008 | \$242.39      | \-             | \-                  | \-              |
| 2009 | \$264.12      | \-             | \$271.04            | \-              |
| 2010 | \$286.65      | \$284.28       | \$276.09            | \$243.21        |
| 2011 | \$300.98      | \$321.96       | \$300.99            | \$273.25        |
| 2012 | \$350.71      | \$364.56       | \$350.73            | \$307.96        |
| 2013 | \$391.90      | \$404.10       | \$391.90            | \$348.15        |
| 2014 | \$437.85      | \$448.44       | \$437.85            | \$387.78        |
| 2015 | \$516.99      | \$535.18       | \$516.99            | \$482.66        |
| 2016 | \$524.47      | \$544.19       | \$524.47            | \$501.42        |
| 2017 | \$538.78      | \$558.67       | \$538.78            | \$520.61        |
| 2018 | \$529.28      | \$558.85       | \$529.44            | \$525.29        |
| 2019 | \$519.04      | \$551.93       | \$518.92            | \$508.92        |
| 2020 | \$503.44      | \$530.36       | \$503.44            | \$491.67        |
| 2021 | \$491.35      | \$510.21       | \$491.47            | \$475.44        |
| 2022 | \$491.16      | \$502.37       | \$491.27            | \$466.62        |
| 2023 | \$509.17      | \$531.82       | \$509.22            | \$470.09        |
| 2024 | \$530.29      | \$552.68       | \$530.39            | \$496.28        |
| 2025 | \$563.52      | \$587.15       | \$563.47            | \$526.28        |
| 2026 | \$593.42      | \$610.18       | \$593.45            | \$554.83        |
| 2027 | \-            | \$662.10       | \$640.10            | \$597.38        |
| 2028 | \-            | \$694.36       | \$673.30            | \$635.36        |
| 2029 | \-            | \$697.37       | \$683.68            | \$651.26        |

| Year | ODT Add Cost | Low Projection | Expected Projection | High Projection |
|-----:|:-------------|:---------------|:--------------------|:----------------|
| 2006 | \$0.92       | \-             | \-                  | \-              |
| 2007 | \$0.91       | \-             | \-                  | \-              |
| 2008 | \$0.90       | \-             | \-                  | \-              |
| 2009 | \$0.72       | \-             | \$0.96              | \-              |
| 2010 | \$0.83       | \$1.04         | \$0.94              | \$0.79          |
| 2011 | \$0.84       | \$1.14         | \$0.93              | \$0.86          |
| 2012 | \$0.90       | \$1.12         | \$0.97              | \$0.85          |
| 2013 | \$1.04       | \$1.16         | \$1.07              | \$0.95          |
| 2014 | \$1.18       | \$1.28         | \$1.21              | \$1.05          |
| 2015 | \$1.36       | \$1.45         | \$1.35              | \$1.24          |
| 2016 | \$1.38       | \$1.48         | \$1.37              | \$1.27          |
| 2017 | \$1.45       | \$1.57         | \$1.45              | \$1.37          |
| 2018 | \$1.44       | \$1.55         | \$1.43              | \$1.38          |
| 2019 | \$1.43       | \$1.54         | \$1.42              | \$1.33          |
| 2020 | \$1.38       | \$1.50         | \$1.38              | \$1.32          |
| 2021 | \$1.34       | \$1.42         | \$1.34              | \$1.27          |
| 2022 | \$1.30       | \$1.38         | \$1.30              | \$1.20          |
| 2023 | \$1.31       | \$1.50         | \$1.27              | \$1.16          |
| 2024 | \$1.28       | \$1.50         | \$1.28              | \$1.18          |
| 2025 | \$1.26       | \$1.46         | \$1.26              | \$1.17          |
| 2026 | \$1.35       | \$1.42         | \$1.35              | \$1.23          |
| 2027 | \-           | \$1.37         | \$1.31              | \$1.22          |
| 2028 | \-           | \$1.41         | \$1.36              | \$1.29          |
| 2029 | \-           | \$1.38         | \$1.33              | \$1.30          |

### Soybeans

| Year | ODT Base Cost | Low Projection | Expected Projection | High Projection |
|-----:|:--------------|:---------------|:--------------------|:----------------|
| 2006 | \$167.50      | \-             | \-                  | \-              |
| 2007 | \$168.14      | \-             | \-                  | \-              |
| 2008 | \$174.44      | \-             | \-                  | \-              |
| 2009 | \$175.21      | \-             | \$190.30            | \-              |
| 2010 | \$189.10      | \$200.61       | \$193.26            | \$173.41        |
| 2011 | \$204.60      | \$214.88       | \$204.60            | \$190.25        |
| 2012 | \$227.51      | \$239.29       | \$227.52            | \$205.96        |
| 2013 | \$248.69      | \$256.03       | \$248.68            | \$223.36        |
| 2014 | \$275.21      | \$282.68       | \$275.20            | \$246.11        |
| 2015 | \$325.42      | \$335.40       | \$325.43            | \$303.47        |
| 2016 | \$336.33      | \$345.94       | \$336.33            | \$316.75        |
| 2017 | \$347.10      | \$358.74       | \$347.11            | \$333.40        |
| 2018 | \$346.26      | \$363.01       | \$346.68            | \$338.81        |
| 2019 | \$338.54      | \$360.20       | \$338.65            | \$330.21        |
| 2020 | \$331.48      | \$349.45       | \$331.50            | \$321.95        |
| 2021 | \$322.85      | \$336.65       | \$322.61            | \$310.25        |
| 2022 | \$317.57      | \$330.87       | \$317.82            | \$302.74        |
| 2023 | \$323.41      | \$342.16       | \$323.21            | \$299.43        |
| 2024 | \$333.03      | \$347.15       | \$333.54            | \$313.92        |
| 2025 | \$349.55      | \$363.94       | \$349.52            | \$328.06        |
| 2026 | \$363.81      | \$379.52       | \$363.86            | \$345.54        |
| 2027 | \-            | \$406.73       | \$391.89            | \$361.27        |
| 2028 | \-            | \$432.17       | \$417.42            | \$387.91        |
| 2029 | \-            | \$440.66       | \$433.84            | \$408.91        |

| Year | ODT Add Cost | Low Projection | Expected Projection | High Projection |
|-----:|:-------------|:---------------|:--------------------|:----------------|
| 2006 | \$0.49       | \-             | \-                  | \-              |
| 2007 | \$0.49       | \-             | \-                  | \-              |
| 2008 | \$0.50       | \-             | \-                  | \-              |
| 2009 | \$0.57       | \-             | \$0.62              | \-              |
| 2010 | \$0.66       | \$0.77         | \$0.74              | \$0.46          |
| 2011 | \$0.77       | \$0.95         | \$0.83              | \$0.69          |
| 2012 | \$0.93       | \$1.10         | \$0.97              | \$0.73          |
| 2013 | \$1.12       | \$1.24         | \$1.11              | \$0.87          |
| 2014 | \$1.27       | \$1.39         | \$1.25              | \$0.99          |
| 2015 | \$1.24       | \$1.33         | \$1.17              | \$1.13          |
| 2016 | \$1.07       | \$1.17         | \$1.07              | \$1.06          |
| 2017 | \$1.05       | \$1.17         | \$1.06              | \$1.04          |
| 2018 | \$0.94       | \$1.06         | \$0.96              | \$0.94          |
| 2019 | \$0.90       | \$0.99         | \$0.91              | \$0.86          |
| 2020 | \$0.89       | \$0.96         | \$0.88              | \$0.83          |
| 2021 | \$0.89       | \$0.93         | \$0.89              | \$0.80          |
| 2022 | \$0.91       | \$0.93         | \$0.92              | \$0.82          |
| 2023 | \$1.03       | \$1.13         | \$1.03              | \$0.87          |
| 2024 | \$1.13       | \$1.24         | \$1.13              | \$0.99          |
| 2025 | \$1.22       | \$1.32         | \$1.22              | \$1.09          |
| 2026 | \$1.29       | \$1.41         | \$1.29              | \$1.18          |
| 2027 | \-           | \$1.46         | \$1.37              | \$1.29          |
| 2028 | \-           | \$1.51         | \$1.42              | \$1.37          |
| 2029 | \-           | \$1.44         | \$1.40              | \$1.36          |

### Wheat

| Year | ODT Base Cost | Low Projection | Expected Projection | High Projection |
|-----:|:--------------|:---------------|:--------------------|:----------------|
| 2006 | \$151.98      | \-             | \-                  | \-              |
| 2007 | \$153.67      | \-             | \-                  | \-              |
| 2008 | \$156.68      | \-             | \-                  | \-              |
| 2009 | \$159.01      | \-             | \$168.45            | \-              |
| 2010 | \$170.16      | \$182.03       | \$168.21            | \$154.92        |
| 2011 | \$192.94      | \$200.34       | \$192.94            | \$172.55        |
| 2012 | \$211.52      | \$215.37       | \$211.53            | \$187.55        |
| 2013 | \$230.62      | \$235.69       | \$230.62            | \$204.57        |
| 2014 | \$255.48      | \$268.93       | \$255.48            | \$226.68        |
| 2015 | \$296.98      | \$301.69       | \$296.98            | \$265.56        |
| 2016 | \$323.52      | \$330.26       | \$323.11            | \$297.36        |
| 2017 | \$336.21      | \$348.19       | \$336.19            | \$316.51        |
| 2018 | \$330.53      | \$349.41       | \$330.48            | \$326.02        |
| 2019 | \$319.08      | \$340.58       | \$318.36            | \$310.90        |
| 2020 | \$303.88      | \$327.84       | \$304.08            | \$299.48        |
| 2021 | \$284.91      | \$308.14       | \$284.35            | \$276.52        |
| 2022 | \$269.72      | \$287.34       | \$268.95            | \$258.05        |
| 2023 | \$264.36      | \$286.03       | \$263.80            | \$244.29        |
| 2024 | \$272.17      | \$285.21       | \$272.76            | \$254.84        |
| 2025 | \$288.28      | \$299.80       | \$288.24            | \$265.88        |
| 2026 | \$305.40      | \$315.24       | \$305.30            | \$280.12        |
| 2027 | \-            | \$348.91       | \$340.44            | \$304.25        |
| 2028 | \-            | \$380.63       | \$371.94            | \$340.16        |
| 2029 | \-            | \$398.57       | \$394.65            | \$366.03        |

| Year | ODT Add Cost | Low Projection | Expected Projection | High Projection |
|-----:|:-------------|:---------------|:--------------------|:----------------|
| 2006 | \$0.87       | \-             | \-                  | \-              |
| 2007 | \$0.81       | \-             | \-                  | \-              |
| 2008 | \$0.84       | \-             | \-                  | \-              |
| 2009 | \$0.86       | \-             | \$1.11              | \-              |
| 2010 | \$1.14       | \$1.20         | \$1.15              | \$0.86          |
| 2011 | \$1.19       | \$1.44         | \$1.25              | \$1.14          |
| 2012 | \$1.41       | \$1.53         | \$1.45              | \$1.24          |
| 2013 | \$1.61       | \$1.73         | \$1.65              | \$1.45          |
| 2014 | \$1.80       | \$1.92         | \$1.85              | \$1.64          |
| 2015 | \$1.77       | \$1.90         | \$1.76              | \$1.71          |
| 2016 | \$1.64       | \$1.76         | \$1.64              | \$1.61          |
| 2017 | \$1.62       | \$1.76         | \$1.62              | \$1.63          |
| 2018 | \$1.49       | \$1.66         | \$1.50              | \$1.47          |
| 2019 | \$1.41       | \$1.54         | \$1.41              | \$1.32          |
| 2020 | \$1.33       | \$1.45         | \$1.33              | \$1.26          |
| 2021 | \$1.29       | \$1.38         | \$1.30              | \$1.21          |
| 2022 | \$1.27       | \$1.34         | \$1.28              | \$1.15          |
| 2023 | \$1.37       | \$1.56         | \$1.37              | \$1.14          |
| 2024 | \$1.45       | \$1.71         | \$1.45              | \$1.29          |
| 2025 | \$1.51       | \$1.76         | \$1.52              | \$1.38          |
| 2026 | \$1.62       | \$1.81         | \$1.62              | \$1.42          |
| 2027 | \-           | \$1.90         | \$1.77              | \$1.60          |
| 2028 | \-           | \$1.97         | \$1.84              | \$1.77          |
| 2029 | \-           | \$1.89         | \$1.84              | \$1.77          |
