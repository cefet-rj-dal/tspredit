# Adjust `ts_data_mv`

Restore the multivariate time-series metadata after subsetting or data
manipulation.

## Usage

``` r
adjust_ts_data_mv(
  data,
  y,
  x = NULL,
  sw = 1,
  variables = NULL,
  lags = NULL,
  representation = c("aligned", "windowed")
)
```

## Arguments

- data:

  Matrix or data.frame.

- y:

  Character scalar. Target variable name.

- x:

  Character vector. Auxiliary variable names.

- sw:

  Integer. Temporal width of the representation.

- variables:

  Character vector. Variables represented in the object.

- lags:

  Named list of lag positions per variable.

- representation:

  Character. Either `"aligned"` or `"windowed"`.

## Value

A `ts_data_mv` object.

## Details

This helper mirrors
[`adjust_ts_data()`](https://cefet-rj-dal.github.io/tspredit/reference/adjust_ts_data.md)
from the univariate workflow. It preserves whether the multivariate
object is aligned (`sw = 1`) or lagged (`sw > 1`).
