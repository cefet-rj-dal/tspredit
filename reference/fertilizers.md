# FAOSTAT Fertilizers by Nutrient

Statistics on agricultural use, production, and trade of chemical and
mineral fertilizers. Data Type: Fertilizers use, production and trade.
Category: Environment. Creation Date 2024.

## Usage

``` r
data(fertilizers)
```

## Format

A list of time series.

## Source

[FAOSTAT Fertilizers by
Nutrient](https://www.fao.org/faostat/en/#data/RFN).

## References

FAO, 2024. FAOSTAT: Fertilizers by Nutrient. FAO & UNSD (2017). System
of Environmental-Economic Accounting for Agriculture, Forestry and
Fisheries (SEEA AFF). UNSD (2017). Framework for the Development of
Environment Statistics (FDES).

## Examples

``` r
# Load fertilizers list and plot one series
data(fertilizers)
# fertilizers <- loadfulldata(fertilizers)
series <- fertilizers[[1]]
ts.plot(series, ylab = "tonnes", xlab = "Year", main = "Fertilizers example")
```
