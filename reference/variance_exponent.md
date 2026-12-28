# Causal Variance Exponent

Estimate the causal variance exponent `pi_hat` and its bootstrap
standard error `se` from the log-log slope of squared one-step residuals
against squared trailing means.

## Usage

``` r
variance_exponent(
  series,
  m = 7L,
  n_boot = 200L,
  holdout = 0L,
  random_state = 1L
)
```

## Arguments

- series:

  Numeric vector. One-dimensional time series.

- m:

  Integer. Trailing window width (default `7L`).

- n_boot:

  Integer. Number of bootstrap replicates (default `200L`).

- holdout:

  Integer. Tail length trimmed before estimation (default `0L`).

- random_state:

  Integer. Random seed for bootstrap resampling (default `1L`).

## Value

Named numeric vector `c(pi_hat = ..., se = ...)`.

## References

Taylor, L. R. (1961). Aggregation, variance and the mean. Nature, 189,
732-735. doi:10.1038/189732a0

Efron, B., Tibshirani, R. J. (1993). An Introduction to the Bootstrap.
Chapman & Hall/CRC.

## Examples

``` r
library(tspredit)
data(tsd)
variance_exponent(tsd$y + 5, m = 7)
#>    pi_hat        se 
#> -1.325529  2.738481 
```
