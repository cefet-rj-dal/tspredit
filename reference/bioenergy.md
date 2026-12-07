# FAOSTAT Bioenergy Database

Bioenergy data from FAOSTAT. Data Type: Bioenergy consumption and
production. Category: Environment. Creation Date 2024.

## Usage

``` r
data(bioenergy)
```

## Format

A list of time series.

## Source

[FAOSTAT Bioenergy Database](https://www.fao.org/faostat/en/#data/BE)

## Details

Series are named as `<country>_<bio_consumption|bio_production>` and
contain annual values.

## References

FAO 2024. FAOSTAT Bioenergy, FAO, Rome, Italy. ; United Nations
Statistics Division (UNSD), 2011; International Recommendations for
Energy Statistics (IRES).

## Examples

``` r
# Load bioenergy list and plot one series
data(bioenergy)
# bioenergy <- loadfulldata(bioenergy)
series <- bioenergy[[1]]
ts.plot(series, ylab = "TJ", xlab = "Year", main = "Bioenergy example")
```
