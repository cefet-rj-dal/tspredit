# Persistence Deterministic Predictor

Forecast a univariate series by repeating its most recent observed
value.

## Usage

``` r
ts_persist()
```

## Value

A `ts_persist` object, inheriting from `ts_deterministic`.

## Examples

``` r
series <- c(10, 11, 11, 11)
model <- ts_persist()
model <- daltoolbox::fit(model, x = series)
predict(model, steps_ahead = 3)
#> [1] 11 11 11
```
