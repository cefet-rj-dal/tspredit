# Periodic Deterministic Predictor

Forecast a univariate series by repeating a learned periodic cycle.

## Usage

``` r
ts_periodic(period, context_size = NULL)
```

## Arguments

- period:

  Integer. Cycle length to repeat.

- context_size:

  Optional integer. Most recent values used to identify the next state
  within the cycle. When omitted, the smallest non-ambiguous value is
  inferred automatically.

## Value

A `ts_periodic` object, inheriting from `ts_deterministic`.

## Examples

``` r
series <- c(4, 5, 6, 7, 1, 2, 3)
model <- ts_periodic(7)
model <- daltoolbox::fit(model, x = series)
predict(model, steps_ahead = 5)
#> [1] 4 5 6 7 1
```
