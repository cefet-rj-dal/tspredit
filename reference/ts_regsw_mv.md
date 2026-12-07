# Multivariate Sliding-Window Regressor

Orchestrate one target model and one auxiliary model per covariate,
while reusing the existing univariate learners from `tspredit`.

## Usage

``` r
ts_regsw_mv(model_y, models_x, window_size = 30)
```

## Arguments

- model_y:

  A `ts_mv_spec` or a fitted-model constructor for the target variable.

- models_x:

  Named list with one `ts_mv_spec` (or plain model object) per auxiliary
  variable.

- window_size:

  Integer. Base window size available to each variable.

## Value

A `ts_regsw_mv` object.

## Details

`ts_regsw_mv()` is the first multivariate forecasting orchestrator in
`tspredit`. It keeps the package centered on a target variable `y`,
while allowing every auxiliary variable `x1, ..., xn` to be forecast by
its own pipeline.

The workflow is:

1.  store aligned multivariate observations in
    [`ts_data_mv()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_data_mv.md)

2.  define one
    [`ts_mv_spec()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_mv_spec.md)
    for `y`

3.  define one
    [`ts_mv_spec()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_mv_spec.md)
    for each `x`

4.  fit the composed system with
    [`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html)

5.  forecast recursively with `predict(..., steps_ahead = h)`

The current implementation keeps a single `window_size` as the base
temporal memory available to every variable. After that, each
specification decides which variables and which lag positions are
actually used by its learner.

This means the multivariate extension does not replace the existing
univariate models. It reuses them as polymorphic building blocks.

Supported configurations in this first version:

- the target model must inherit from `ts_regsw`

- auxiliary models may inherit from `ts_regsw` or from `ts_reg`

- raw-series auxiliary models such as
  [`ts_arima()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_arima.md)
  currently use only their own variable as input

The method returns the forecast of `y` as a numeric vector. The
recursive path of `y` and all auxiliary predictions is attached to that
vector as attributes, so the interface stays target-centered without
discarding the system forecast.

## Examples

``` r
data(tsd)
x1 <- c(tsd$y[-1], tail(tsd$y, 1))
x2 <- stats::filter(tsd$y, rep(1/3, 3), sides = 1)
x2[is.na(x2)] <- tsd$y[is.na(x2)]

mv <- ts_data_mv(data.frame(y = tsd$y, x1 = x1, x2 = x2), y = "y")
samp <- ts_sample(mv, test_size = 5)

model <- ts_regsw_mv(
  model_y = ts_mv_spec(
    ts_mlp(ts_norm_an(), input_size = 4, size = 4, decay = 0),
    variables = c("y", "x1", "x2"),
    transforms = list(y = ts_fil_ma(3))
  ),
  models_x = list(
    x1 = ts_mv_spec(ts_deterministic("periodic", period = 7)),
    x2 = ts_mv_spec(ts_deterministic("periodic", period = 7))
  ),
  window_size = 10
)

model <- daltoolbox::fit(model, samp$train)
predict(model, steps_ahead = 1)
#> [1] 0.4105743
#> attr(,"y_name")
#> [1] "y"
#> attr(,"x_names")
#> [1] "x1" "x2"
#> attr(,"variables")
#> [1] "y"  "x1" "x2"
#> attr(,"steps_ahead")
#> [1] 1
#> attr(,"prediction_x")
#> attr(,"prediction_x")$x1
#> [1] 0.938
#> 
#> attr(,"prediction_x")$x2
#> [1] 0.6433705
#> 
#> attr(,"system")
#>           y    x1        x2
#> 1 0.4105743 0.938 0.6433705
#> attr(,"class")
#> [1] "ts_mv_prediction" "numeric"         
predict(model, steps_ahead = 5)
#> [1] 0.4105743 0.6106415 1.7369021 1.7822202 3.9679382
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
#> [1] 0.9380000 0.9945988 0.9893582 0.9226042 0.7984871
#> 
#> attr(,"prediction_x")$x2
#> [1] 0.6433705 0.8060225 0.9185599 0.9739857 0.9688537
#> 
#> attr(,"system")
#>           y        x1        x2
#> 1 0.4105743 0.9380000 0.6433705
#> 2 0.6106415 0.9945988 0.8060225
#> 3 1.7369021 0.9893582 0.9185599
#> 4 1.7822202 0.9226042 0.9739857
#> 5 3.9679382 0.7984871 0.9688537
#> attr(,"class")
#> [1] "ts_mv_prediction" "numeric"         
pred <- predict(model, steps_ahead = 5)
attr(pred, "system")
#>           y        x1        x2
#> 1 0.4105743 0.9380000 0.6433705
#> 2 0.6106415 0.9945988 0.8060225
#> 3 1.7369021 0.9893582 0.9185599
#> 4 1.7822202 0.9226042 0.9739857
#> 5 3.9679382 0.7984871 0.9688537
```
