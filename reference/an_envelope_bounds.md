# Causal Output Envelope for Adaptive Normalization

Compute empirical causal horizon bounds from observed historical changes
and clip post-inversion forecasts onto that interval.

## Usage

``` r
an_envelope_bounds(history, horizon)

apply_an_envelope(prediction, history, horizon)
```

## Arguments

- history:

  Numeric vector. Causal observed series up to the forecast origin (must
  be finite and one-dimensional).

- horizon:

  Integer. Forecast horizon in steps; must satisfy
  `1 <= horizon < length(history)`.

- prediction:

  Numeric scalar or vector of inverted forecasts to clip.

## Value

For `an_envelope_bounds()`, a named numeric vector
`c(lower = ..., upper = ...)`. For `apply_an_envelope()`, the clipped
forecast with the same length as `prediction`.

## Details

At a forecast origin \\t\\ and horizon \\h\\, the admissible output is
\\y_t + \[\min(d), \max(d)\]\\, where \\d = y\_{s+h} - y_s\\ ranges over
all observed historical \\h\\-step changes (\\s + h \le t\\). Projecting
a forecast onto this interval bounds post-inversion extrapolation using
only observed information. It does not fit a forecasting model and does
not claim nominal prediction-interval coverage. Apply it after inverse
normalization, in the original units of the series.

## References

Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G.
L., Mattoso, M. (2010). Adaptive Normalization: A novel data
normalization approach for non-stationary time series. Proceedings of
the International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2010.5596746

## Examples

``` r
library(tspredit)
data(tsd)
bounds <- an_envelope_bounds(tsd$y[1:30], horizon = 3)
bounds
#>      lower      upper 
#> 0.09063666 1.55254045 
apply_an_envelope(c(-10, 0.2, 10), tsd$y[1:30], horizon = 3)
#> [1] 0.09063666 0.20000000 1.55254045
```
