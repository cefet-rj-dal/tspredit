# Causal Gear Selector for AN-shift

Select the adaptive normalization gear (`"S"`, `"L"`, or `"D"`) from the
horizon regime, variance exponent diagnostics, and admissibility.

## Usage

``` r
choose_gear(
  horizon,
  pi_hat,
  se,
  admissible,
  confidence = 1,
  divide_max_horizon = 1L
)
```

## Arguments

- horizon:

  Integer. Forecast horizon regime in steps.

- pi_hat:

  Numeric. Estimated variance exponent.

- se:

  Numeric. Bootstrap standard error of `pi_hat`.

- admissible:

  Logical. Output of
  [`an_admissible()`](https://cefet-rj-dal.github.io/tspredit/reference/an_admissible.md).

- confidence:

  Numeric. Lower-bound threshold on `pi_hat - se` for `"D"` (default
  `1.0`).

- divide_max_horizon:

  Integer. Largest horizon that may engage `"D"` (default `1L`).

## Value

Character scalar: `"S"`, `"L"`, or `"D"`.

## References

Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G.
L., Mattoso, M. (2010). Adaptive Normalization: A novel data
normalization approach for non-stationary time series. Proceedings of
the International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2010.5596746

## Examples

``` r
library(tspredit)
choose_gear(1, pi_hat = 2.0, se = 0.1, admissible = TRUE)
#> [1] "D"
choose_gear(6, pi_hat = 2.0, se = 0.1, admissible = TRUE)
#> [1] "L"
```
