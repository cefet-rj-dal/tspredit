# Pesticides Use Statistics

Statistics on the use of major pesticide groups and relevant chemical
families. Data Type: pesticides use. Category: Environments. Creation
Date 2024.

## Usage

``` r
data(pesticides)
```

## Format

A list of time series.

## Source

[Pesticides Use Database](https://www.fao.org/faostat/en/#data/RP)

## Details

Series are named by country with `_pesticides` suffix; values are annual
usage amounts.

## References

FAO. 2024. FAOSTAT: Pesticides Use. RP_e_README_Domain_Information_2024.
[FAOSTAT Pesticides Use
Database](https://www.fao.org/faostat/en/#data/RP)

## Examples

``` r
# Load pesticides list and plot one series
data(pesticides)
# pesticides <- loadfulldata(pesticides)
series <- pesticides[[1]]
ts.plot(series, ylab = "tonnes", xlab = "Year", main = "Pesticides example")
```
