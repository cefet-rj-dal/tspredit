# Time Series Smooth

Remove or reduce randomness (noise) using a robust smoothing strategy
that first mitigates outliers and then smooths residual variation.

## Usage

``` r
ts_fil_smooth()
```

## Value

A `ts_fil_smooth` object.

## References

- Tukey JW (1977). Exploratory Data Analysis. Addison-Wesley (boxplot
  outlier fences and resistant smoothing).

## Examples

``` r
# Robust smoothing with iterative outlier mitigation
# Load package and example data
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2 * tsd$y[9]  # inject an outlier

# Fit smoother and transform to reduce spikes/noise
filter <- ts_fil_smooth()
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# Compare original vs smoothed series
plot_ts_pred(y = tsd$y, yadj = y)
```
