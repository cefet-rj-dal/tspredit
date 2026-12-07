# Simple Exponential Smoothing

Exponential smoothing focused on the level component, with optional
extensions to trend/seasonality via Holt–Winters variants.

## Usage

``` r
ts_fil_ses(gamma = FALSE)
```

## Arguments

- gamma:

  If TRUE, enables the gamma seasonality component.

## Value

A `ts_fil_ses` object. The transformed series is aligned to the input
length and may contain a leading `NA` while the Holt-Winters state is
being initialized.

## References

- R. G. Brown (1959). Statistical Forecasting for Inventory Control.

## Examples

``` r
# time series with noise
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2*tsd$y[9]

# filter
filter <- ts_fil_ses()
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# plot
plot_ts_pred(y=tsd$y, yadj=y)
#> Warning: Removed 1 row containing missing values or values outside the scale range
#> (`geom_line()`).
```
