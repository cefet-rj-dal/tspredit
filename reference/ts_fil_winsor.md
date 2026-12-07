# Winsorization of Time Series

Apply Winsorization to limit extreme values by replacing them with
nearer order statistics, reducing the influence of outliers.

## Usage

``` r
ts_fil_winsor()
```

## Value

A `ts_fil_winsor` object.

## References

- J. W. Tukey (1962). The future of data analysis. Annals of
  Mathematical Statistics. (Winsorization discussed in robust
  summaries.)

## Examples

``` r
# Winsorization: cap extreme values to reduce outlier impact
# Load package and example data
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2 * tsd$y[9]  # inject an outlier

# Fit Winsor filter and transform series
filter <- ts_fil_winsor()
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# Plot original vs Winsorized series
plot_ts_pred(y = tsd$y, yadj = y)
```
