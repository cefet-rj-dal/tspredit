# Exponential Moving Average (EMA)

Smooth a series by exponentially decaying weights that give more
importance to recent observations.

## Usage

``` r
ts_fil_ema(ema = 3)
```

## Arguments

- ema:

  exponential moving average size

## Value

A `ts_fil_ema` object.

## Details

EMA is related to simple exponential smoothing; it reacts faster to
level changes than a simple moving average while reducing noise.

## References

- C. C. Holt (1957). Forecasting trends and seasonals by exponentially
  weighted moving averages. O.N.R. Research Memorandum.

## Examples

``` r
# Exponential moving average smoothing on a noisy series
# Load package and example data
library(daltoolbox)
library(tspredit)
data(tsd)

# Inject an outlier to illustrate smoothing effect
tsd$y[9] <- 2 * tsd$y[9]

# Define EMA filter, fit and transform the series
filter <- ts_fil_ema(ema = 3)
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# Compare original vs smoothed series
plot_ts_pred(y = tsd$y, yadj = y)
#> Warning: Removed 2 rows containing missing values or values outside the scale range
#> (`geom_line()`).
```
