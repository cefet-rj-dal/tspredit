# Adaptive Normalization Utilities

Utility object that groups helper functions used by the adaptive
normalization family implemented in
[`ts_norm_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_an.md).

## Usage

``` r
tsanutils()
```

## Value

A `tsanutils` object exposing the helper functions.

## Details

These helpers separate the mathematical operators from the training flow
of the preprocessor itself.

**Stabilization helpers**

- `an_stabilize_level()` avoids unstable divisive normalization when the
  adaptive reference is close to zero.

- `an_reference_scale()` blends local dispersion and local level to
  create a smooth transition between additive and relative normalization
  regimes.

**Adaptive normalization operators**

- `an_divide()` and `an_divide_inverse()` implement divisive adaptive
  normalization.

- `an_subtract()` and `an_subtract_inverse()` implement subtractive
  adaptive normalization.

- `an_softdivide()` and `an_softdivide_inverse()` implement the
  stabilized hybrid operator based on a blended reference scale.

- `an_stab()` and `an_stab_inverse()` implement the variance-stabilizing
  inverse-hyperbolic-sine contrast with a level-tied knee \\a =
  \max(R_0^{1-\pi} \|c\|^{\pi}, \kappa S\_{floor})\\: linear near the
  reference level (subtractive limit, \\\pi \to 0\\) and logarithmic for
  large moves (divisive limit, \\\pi \to 1\\), with no singularity when
  the level is near zero. `an_stab_knee()` computes the knee and
  `an_fit_stab_params()` estimates the causal \\R_0\\, scale floor, and
  variance exponent \\\pi\\ from the training windows.

This organization makes it easier to keep
[`ts_norm_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_an.md)
readable and to compare operators as explicit members of the same
adaptive-normalization family.

## References

Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G.
L., Mattoso, M. (2010). Adaptive Normalization: A novel data
normalization approach for non-stationary time series. Proceedings of
the International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2010.5596746

Huber PJ (1964). Robust Estimation of a Location Parameter. Annals of
Mathematical Statistics, 35(1), 73-101. doi:10.1214/aoms/1177703732

Burbidge JB, Magee L, Robb AL (1988). Alternative Transformations to
Handle Extreme Values of the Dependent Variable. Journal of the American
Statistical Association, 83(401), 123-127.

Bellemare MF, Wichman CJ (2020). Elasticities and the Inverse Hyperbolic
Sine Transformation. Oxford Bulletin of Economics and Statistics, 82(1),
50-61. doi:10.1111/obes.12325

## Examples

``` r
utils <- tsanutils()

center <- c(0.1, 2)
scale_value <- c(0.2, 0.5)
values <- c(0.15, 2.3)

utils$an_divide(list(epsilon = 1e-8), values, center, scale_value)
#> [1] 1.50 1.15
utils$an_softdivide(list(lambda = 1, epsilon = 1e-8), values, center, scale_value)
#> [1] 0.2236068 0.1455214
```
