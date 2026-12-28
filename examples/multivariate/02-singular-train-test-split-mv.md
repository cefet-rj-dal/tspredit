
## Train and Test Splits for Singular Multivariate Data

About the concept - The singular multivariate branch works with aligned
observations, that is, with `ts_data_mv(..., sw = 1)`. - This is the
natural input for the new `ts_reg_mv` family, which includes
`ts_lm_mv()`, `ts_arimax()`, and `ts_var()`.

Didactic goal: inspect how the aligned multivariate object is split in
time before fitting singular multivariate models.

``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/tspredit/main/examples/seed.R"))
# Train and test splits for singular multivariate data

# Installing the package (if needed)
# install.packages("tspredit")
```

``` r
library(daltoolbox)
library(tspredit)
```

For the singular branch, it is useful to start from a compact synthetic
multivariate system built from the benchmark series `tsd$y`.

``` r
data(EUNITE)

mv <- ts_data_mv(
  data.frame(y = EUNITE$load_max, x1 = EUNITE$load_mean, x2 = EUNITE$temperature),
  y = "y"
)

ts_head(mv, 5)
```

    ##     y       x1   x2
    ## 1 797 681.5625 -7.6
    ## 2 777 714.4375 -6.3
    ## 3 797 729.5417 -3.0
    ## 4 757 687.5833  0.7
    ## 5 707 648.5208 -1.9

Because this branch operates directly on synchronized observations, the
split is performed on the aligned object itself.

``` r
samp <- ts_sample(mv, test_size = 5)

ts_head(samp$train, 3)
```

    ##     y       x1   x2
    ## 1 797 681.5625 -7.6
    ## 2 777 714.4375 -6.3
    ## 3 797 729.5417 -3.0

``` r
ts_head(samp$test, 3)
```

    ##      y       x1    x2
    ## 26 713 639.4167  -5.0
    ## 27 790 733.2917  -7.5
    ## 28 814 753.5417 -10.0

The target remains explicit, but the future auxiliary values are also
available in the held-out partition. This matters because singular
multivariate models may use them in two different ways:

- directly, when the future auxiliaries are already known
- indirectly, when the auxiliaries must be forecast by their own
  univariate models

``` r
tail(samp$train$y, 3)
```

    ## [1] 814 780 737

``` r
as.data.frame(samp$test)[, c("x1", "x2")]
```

    ##          x1    x2
    ## 26 639.4167  -5.0
    ## 27 733.2917  -7.5
    ## 28 753.5417 -10.0
    ## 29 733.7500  -5.4
    ## 30 731.8125  -5.0

What this example shows - `ts_sample()` should be applied directly to
the aligned `ts_data_mv()` object in the singular multivariate branch. -
The test partition keeps the future rows of `x1, ..., xn`, which can be
supplied directly to `ts_lm_mv()` or `ts_arimax()`. - This branch is
conceptually different from the sliding-window branch, where the split
happens after the lagged materialization.
