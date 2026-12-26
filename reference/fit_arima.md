# Automatic ARIMA fit

Selects the ARIMA `(p, d, q)` order automatically and returns the fitted
model – the role of `forecast::auto.arima`. This is the univariate
auto-fit entry point used by
[`ts_arima()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_arima.md)
(constructor orders left `NULL` or set to `(0, 0, 0)`), and is exported
for standalone reuse (e.g. by harbinger).

## Usage

``` r
fit_arima(
  x,
  auto = "aicc",
  max_order = 12,
  cv_folds = 3,
  horizon = NULL,
  metric = c("smape", "mase")
)
```

## Arguments

- x:

  Numeric vector: the training series.

- auto:

  Selector: "aicc" (default, compact AICc search approximating
  `forecast::auto.arima`) or "cv" (**ARIMA++**: ACF/PACF-driven
  candidates plus horizon-matched rolling-origin cross-validation).

- max_order:

  Cap for the ACF/PACF-driven candidate lags (ARIMA++).

- cv_folds:

  Number of rolling origins for the CV selection (ARIMA++); default 3.

- horizon:

  CV horizon (ARIMA++); NULL -\> the detected seasonal period.

- metric:

  CV selection metric for `auto = "cv"`: `"smape"` (default) or
  `"mase"`.

## Value

A list with `order` (the selected `c(p, d, q)`), `include_mean`, and the
fitted `model` (a [`stats::arima`](https://rdrr.io/r/stats/arima.html)
object).

## Examples

``` r
x <- as.numeric(co2)[1:60]
sel <- fit_arima(x)
sel$order
#> [1] 2 1 1
```
