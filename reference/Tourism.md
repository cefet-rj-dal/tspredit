# Tourism Forecasting Competition Dataset (Stratified Sample)

Stratified sample of 90 empirical tourism demand time series (30
monthly, 30 quarterly, 30 yearly) from the Tourism Forecasting
Competition (Monash Archive).

## Usage

``` r
data(Tourism)
```

## Format

A nested list with elements `monthly`, `quarterly`, and `yearly`, each
containing 30 numeric series (the embedded miniature ships the first
frequency).

## Source

Monash Time Series Forecasting Archive (Zenodo records 4656096, 4656093,
4656103).

## References

Athanasopoulos, G., Hyndman, R. J., Song, H., & Wu, D. C. (2011). *The
tourism forecasting competition*. International Journal of Forecasting,
27(3), 822-844. doi:10.1016/j.ijforecast.2010.04.009

Godahewa, R., Bergmeir, C., Webb, G. I., Hyndman, R. J., &
Montero-Manso, P. (2021). *Monash Time Series Forecasting Archive*.
NeurIPS Datasets and Benchmarks.

## Examples

``` r
data(Tourism)
# Tourism <- loadfulldata(Tourism)
names(Tourism)
#> [1] "monthly"
ts.plot(Tourism$monthly[[1]], ylab = "Visitors", xlab = "Month", main = "Tourism: Monthly")
```
