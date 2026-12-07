# Gross Domestic Product and Agriculture Value Added

Summary of global and regional trends in GDP and agriculture value. Data
Type: macroeconomic indicators. Category: Economy. Creation Date 2024.

## Usage

``` r
data(gdp)
```

## Format

list of time series.

## Source

[FAOSTAT Macro Indicators
Database](https://www.fao.org/faostat/en/#data/MK)

## References

FAO. 2024. Gross domestic product and agriculture value added 2013–2022
– Global and regional trends. FAOSTAT Analytical Briefs, No. 85. Rome.
[doi:10.4060/cd0763en](https://doi.org/10.4060/cd0763en)

## Examples

``` r
# Load GDP list and plot one series
data(gdp)
# gdp <- loadfulldata(gdp)
series <- gdp[[1]]
ts.plot(series, ylab = "US$", xlab = "Year", main = "GDP example")
```
