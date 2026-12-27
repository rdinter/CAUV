# Projections

This folder turns the projected prices, yields, costs, crop shares and capitalization rates from [2-calc/](../2-calc/) into a projected CAUV value for each soil.

- [3-projection.R](3-projection.R) makes the projections: a low, expected and high value for each soil and year.
- [3-organic.R](3-organic.R) works out which soils ODT values as organic soils, and saves the list as [3-organic.csv](3-organic.csv).
- [3-readme.R](3-readme.R) fills in the projections section of the [main README](../README.md).
- [3-soil-map.R](3-soil-map.R) draws the [soil map](../soil-map.md).
- [future/](future/) has the projected values, and [figures/](figures/) has the charts.
- [archive/](archive/) has the scripts behind the 2018–2020 projections. They are kept for reference and won't run as they are, but [rebuild-old-talks.R](archive/rebuild-old-talks.R) reruns them on the data from those dates.

## Current projections

For how to read the low, expected and high cases, see the [main README](../README.md).

![Average CAUV by soil productivity: published values and projections](figures/cauv_expected_projections_currently.png)
