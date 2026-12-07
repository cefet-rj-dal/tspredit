# Moving Average (MA)

Smooth out fluctuations and reduce noise by averaging over a fixed-size
rolling window.

## Usage

``` r
ts_fil_ma(ma = 3)
```

## Arguments

- ma:

  moving average size

## Value

A `ts_fil_ma` object.

## Details

Larger windows produce smoother series but may lag turning points.

## References

- Hyndman RJ, Athanasopoulos G (2021). Forecasting: Principles and
  Practice. Third Edition. OTexts. https://otexts.com/fpp3/ (moving
  average smoothing).

## Examples

``` r
# time series with noise
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2*tsd$y[9]

# filter
filter <- ts_fil_ma(3)
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# plot
plot_ts_pred(y=tsd$y, yadj=y)
#> Warning: Removed 2 rows containing missing values or values outside the scale range
#> (`geom_line()`).
```
