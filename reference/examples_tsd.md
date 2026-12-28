# Canonical 5-series synthetic didactic suite

A compact synthetic collection of five 120-point time series generated
by `tspredbench/etl/synthetic/01-extract_load-synthetic.R` to illustrate
distinct forecasting, filtering, and adaptive-normalization regimes
without relying on a single pure sine wave.

## Usage

``` r
data(examples_tsd)
```

## Format

A data frame with 120 rows and 6 numeric columns:

- x:

  Regular time index from 0 to 119.

- sine:

  Clean periodic baseline (period 12).

- noisy_spikes:

  Periodic signal with Gaussian noise, high-frequency ripple, and 4
  injected spikes (for filters).

- trend_seasonal:

  Linear trend plus additive seasonality and mild noise (for
  differencing, HP/STL, ARIMA).

- multiplicative:

  Growing amplitude modulating level and seasonality (for divisive/stab
  AN and
  [`ts_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_an.md)
  gear `"D"`).

- regime_drift:

  Piecewise level drift with a volatility shift (for
  [`ts_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_an.md)
  gear `"L"`, causal envelope, and augmentation).

## Source

Generated reproducibly by
`tspredbench/etl/synthetic/01-extract_load-synthetic.R`.

## Examples

``` r
data(examples_tsd)
head(examples_tsd)
#>   x      sine noisy_spikes trend_seasonal multiplicative regime_drift
#> 1 0 0.0000000  -0.09220684       19.97316       10.31059     15.34754
#> 2 1 0.5000000   0.63276669       22.61647       11.35955     16.09417
#> 3 2 0.8660254   0.72500311       23.65900       12.76337     15.87005
#> 4 3 1.0000000   0.99915987       23.74624       12.67103     16.65812
#> 5 4 0.8660254   0.78816279       22.59087       12.07451     16.33916
#> 6 5 0.5000000   0.52329046       22.00064       11.26965     16.24243
ts.plot(examples_tsd$multiplicative, ylab = "Value", xlab = "t",
        main = "examples_tsd: multiplicative regime")
```
