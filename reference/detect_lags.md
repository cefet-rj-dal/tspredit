# Detect Significant Causal PACF Lags

Identify the positive lags whose partial autocorrelation exceeds the
`1.96 / sqrt(n)` significance band, searched up to `max_lag` and bounded
by `floor(length(series) / 2) - 1`. Falls back to `1L` when none is
significant or when the PACF cannot be computed.

## Usage

``` r
detect_lags(series, max_lag)
```

## Arguments

- series:

  Numeric vector. One-dimensional time series.

- max_lag:

  Integer. Maximum lag searched (typically the sliding-window width).

## Value

Integer vector of significant 1-based lags (or `1L` fallback).

## References

Box GEP, Jenkins GM, Reinsel GC, Ljung GM (2015). Time Series Analysis:
Forecasting and Control. Fifth Edition. Wiley.

## Examples

``` r
library(tspredit)
data(tsd)
detect_lags(tsd$y, max_lag = 7)
#> [1] 1 2 3
```
