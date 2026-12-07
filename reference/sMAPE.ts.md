# sMAPE

Compute symmetric mean absolute percent error (sMAPE).

## Usage

``` r
sMAPE.ts(actual, prediction)
```

## Arguments

- actual:

  Numeric vector of observed values.

- prediction:

  Numeric vector of predicted values.

## Value

Numeric scalar with the sMAPE.

## Details

sMAPE = mean( \|a - p\| / ((\|a\| + \|p\|)/2) ), excluding zero
denominators.

## References

- S. Makridakis and M. Hibon (2000). The M3-Competition: results,
  conclusions and implications. International Journal of Forecasting,
  16(4).
