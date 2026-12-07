# FAOSTAT Emissions Totals

National and global estimates of greenhouse gas (GHG) emissions. Data
Type: Greenhouse gas emissions. Category: Environment. Creation Date
2023.

## Usage

``` r
data(emissions)
```

## Format

A list of time series.

## Source

[FAOSTAT Emissions Totals](https://www.fao.org/faostat/en/#data/GT).

## References

FAO, 2023. FAOSTAT Climate Change: Agrifood systems emissions, Emissions
Totals. IPCC Guidelines and Reports: 1996, 2000, 2006, 2014, 2019.
PRIMAP-hist dataset v2.4.2: Gütschow et al., 2023.

## Examples

``` r
# Load emissions list and plot one series
data(emissions)
# emissions <- loadfulldata(emissions)
series <- emissions[[1]]
ts.plot(series, ylab = "kt CO2e", xlab = "Year", main = "Emissions example (CH4/N2O)")
```
