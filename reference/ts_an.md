# AN-shift: Causal Horizon-Aware Adaptive Normalization

Experiment-line entry point for adaptive normalization. Selects one of
three discrete adaptive gears (`"S"`, `"L"`, or `"D"`) causally during
[`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) and exposes the
standard [`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) /
[`transform()`](https://rdrr.io/pkg/daltoolbox/man/transform.html) /
[`inverse_transform()`](https://rdrr.io/pkg/daltoolbox/man/inverse_transform.html)
contract, with successor-margin calibration (`margin = 0.1`) and causal
one-step output clamping (`envelope = TRUE`) enabled by default.

## Usage

``` r
ts_an(
  horizon = 1L,
  m = 7L,
  margin = 0.1,
  envelope = TRUE,
  gear = NULL,
  confidence = 1,
  divide_max_horizon = 1L,
  outliers = NULL,
  epsilon = 1e-08,
  random_state = 1L
)
```

## Arguments

- horizon:

  Integer. Target forecast horizon regime in steps (default `1L`).

- m:

  Integer. Trailing window width for the gear and the variance-exponent
  estimator (default `7L`).

- margin:

  Numeric. Successor-margin fraction in `[0, 0.5)` (default `0.1`).

- envelope:

  Logical. When `TRUE` (default), clamp inverted forecasts (`x`-path of
  [`inverse_transform()`](https://rdrr.io/pkg/daltoolbox/man/inverse_transform.html))
  onto the causal one-step historical change envelope learned at
  [`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) time.

- gear:

  Character or `NULL`. Force `"S"`, `"L"`, or `"D"` and skip automatic
  selection during
  [`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) (default
  `NULL`).

- confidence:

  Numeric. Lower-bound threshold on `pi_hat - se` for `"D"` (default
  `1.0`).

- divide_max_horizon:

  Integer. Largest horizon that may engage `"D"` (default `1L`).

- outliers:

  Optional outlier mitigator for the gear (default `NULL`).

- epsilon:

  Numeric. Numerical floor preventing division by zero (default `1e-8`).

- random_state:

  Integer. Seed for the variance-exponent bootstrap (default `1L`).

## Value

A `ts_an` object inheriting from `dal_transform`.

## Details

AN-shift treats the choice of adaptive operator as a discrete gear
selected causally during `fit(data)`:

- `"S"` (subtract): recenters by the windowed mean without scale
  division; the safe additive gear for short horizons and homoscedastic
  series.

- `"L"` (lastvalue): centers on the last observation and scales by the
  MAD of recent first differences (`softdivide` / `diff_mad`,
  `lambda = 0`); the long-horizon gear where the last value is the best
  causal anchor.

- `"D"` (soft divide): variance-stabilizing `"stab"` operator forced to
  its multiplicative corner (`stab_pi = 1`), i.e., a saturating divide
  that stays finite near zero; engaged only at short horizons when the
  series is admissible
  ([`an_admissible()`](https://cefet-rj-dal.github.io/tspredit/reference/an_admissible.md))
  and confidently multiplicative
  ([`variance_exponent()`](https://cefet-rj-dal.github.io/tspredit/reference/variance_exponent.md)).

During `fit(data)`, the causal 1-D training series is reconstructed from
the sliding-window matrix `data`, the gear is selected via
[`choose_gear()`](https://cefet-rj-dal.github.io/tspredit/reference/choose_gear.md)
(unless forced via `gear`), and an underlying
[`ts_norm_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_an.md)
instance is fitted with `margin` and `envelope`.

## References

Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G.
L., Mattoso, M. (2010). Adaptive Normalization: A novel data
normalization approach for non-stationary time series. Proceedings of
the International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2010.5596746

Taylor, L. R. (1961). Aggregation, variance and the mean. Nature, 189,
732-735. doi:10.1038/189732a0

Efron, B., Tibshirani, R. J. (1993). An Introduction to the Bootstrap.
Chapman & Hall/CRC.

## Examples

``` r
library(daltoolbox)
library(tspredit)
data(tsd)

w <- ts_data(tsd$y, 10)
preproc <- daltoolbox::fit(ts_an(), w)
preproc$gear
#> [1] "S"
wt <- transform(preproc, w)
ts_head(wt, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.2266939 0.3038841 0.3762750 0.4393656 0.4892333 0.5227776 0.5379129
#> [2,] 0.3075910 0.3799818 0.4430725 0.4929402 0.5264845 0.5416198 0.5374049
#> [3,] 0.4004762 0.4635669 0.5134346 0.5469789 0.5621142 0.5578994 0.5345965
#>             t2        t1        t0
#> [1,] 0.5336981 0.5103952 0.4694532
#> [2,] 0.5141021 0.4731601 0.4171244
#> [3,] 0.4936545 0.4376189 0.3699737
```
