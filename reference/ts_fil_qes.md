# Quadratic Exponential Smoothing

Double/triple exponential smoothing capturing level, trend, and
optionally seasonality components.

## Usage

``` r
ts_fil_qes(gamma = FALSE)
```

## Arguments

- gamma:

  If TRUE, enables the gamma seasonality component.

## Value

A `ts_fil_qes` object. The transformed series is aligned to the input
length and may contain leading `NA` values while the Holt-Winters state
is being initialized.

## References

- P. R. Winters (1960). Forecasting sales by exponentially weighted
  moving averages. Management Science.

## Examples

``` r
# time series with noise
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2*tsd$y[9]

# filter
filter <- ts_fil_qes()
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# plot
plot_ts_pred(y=tsd$y, yadj=y)
#> Warning: Removed 2 rows containing missing values or values outside the scale range
#> (`geom_line()`).
```
