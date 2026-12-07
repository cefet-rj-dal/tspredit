# Vector Autoregression

Create a target-centered vector autoregression over aligned multivariate
observations.

## Usage

``` r
ts_var(target = NULL, p = NULL, p_max = 5, intercept = TRUE)
```

## Arguments

- target:

  Optional target variable name. When omitted, use the `y` attribute
  stored in `ts_data_mv`.

- p:

  Optional lag order. When `NULL`, choose the order automatically.

- p_max:

  Maximum lag order considered in the automatic search.

- intercept:

  Logical. Whether to include an intercept in each equation.

## Value

A `ts_var` object inheriting from `ts_reg_mv`.

## Details

`ts_var()` models the multivariate system directly, but keeps the
`tspredit` interface centered on a distinguished target variable `y`.

This means:

- the full system is learned jointly

- [`predict()`](https://rdrr.io/r/stats/predict.html) returns the target
  forecast by default

- `predict(..., return_all = TRUE)` exposes the forecast path of all
  system variables

The current implementation uses ordinary least squares over lagged
aligned observations and can choose the lag order automatically by
minimizing AICc over `1:p_max`.

This makes `ts_var()` conceptually different from
[`ts_arimax()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_arimax.md):

- [`ts_arimax()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_arimax.md)
  treats the auxiliaries as regressors for one main target

- `ts_var()` treats all variables as part of the dynamic system

Even so, `tspredit` still lets the user mark one variable as the main
target for evaluation and default return behavior.

## References

- Lütkepohl H (2005). New Introduction to Multiple Time Series Analysis.
  Springer.

- Tsay RS (2014). Multivariate Time Series Analysis with R and Financial
  Applications. Wiley.

## Examples

``` r
data(tsd)
x1 <- c(tsd$y[-1], tail(tsd$y, 1))
x2 <- stats::filter(tsd$y, rep(1/3, 3), sides = 1)
x2[is.na(x2)] <- tsd$y[is.na(x2)]

mv <- ts_data_mv(data.frame(y = tsd$y, x1 = x1, x2 = as.numeric(x2)), y = "y")
samp <- ts_sample(mv, test_size = 5)

model <- ts_var(p_max = 3)
model <- daltoolbox::fit(model, samp$train)
predict(model, steps_ahead = 5)
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> attr(,"y_name")
#> [1] "y"
#> attr(,"x_names")
#> [1] "x1" "x2"
#> attr(,"variables")
#> [1] "y"  "x1" "x2"
#> attr(,"steps_ahead")
#> [1] 5
#> attr(,"prediction_x")
#> attr(,"prediction_x")$x1
#> [1]  0.17388949 -0.07515112 -0.31951919 -0.54402111 -0.73469843
#> 
#> attr(,"prediction_x")$x2
#> [1]  0.61177652  0.40357731  0.17028562 -0.07359361 -0.31289714
#> 
#> attr(,"system")
#>             y          x1          x2
#> 1  0.41211849  0.17388949  0.61177652
#> 2  0.17388949 -0.07515112  0.40357731
#> 3 -0.07515112 -0.31951919  0.17028562
#> 4 -0.31951919 -0.54402111 -0.07359361
#> 5 -0.54402111 -0.73469843 -0.31289714
#> attr(,"class")
#> [1] "ts_mv_prediction" "numeric"         
```
