# Adaptive Normalization

Transform data to a common scale while adapting to changes in
distribution over time (optionally over a trailing window).

## Usage

``` r
ts_norm_an(
  outliers = outliers_boxplot(),
  nw = 0,
  average = c("mean", "ema", "last"),
  operation = c("divide", "subtract", "softdivide", "stab"),
  scale = c("sd", "mad", "diff_mad", "none"),
  lambda = 1,
  kappa = 0.1,
  stab_pi = NULL,
  epsilon = 1e-08
)
```

## Arguments

- outliers:

  Indicate outliers transformation class. NULL can avoid outliers
  removal.

- nw:

  integer: window size.

- average:

  Character. Adaptive reference statistic: `"mean"`, `"ema"`, or
  `"last"` (the final observed value of each input window).

- operation:

  Character. Adaptive normalization operator: `"divide"`, `"subtract"`,
  `"softdivide"`, or `"stab"`.

- scale:

  Character. Local scale estimator used by the hybrid operators: `"sd"`,
  `"mad"`, `"diff_mad"` (MAD of recent first differences), or `"none"`.

- lambda:

  Numeric. Weight assigned to the adaptive level term inside the hybrid
  reference scale.

- kappa:

  Numeric. Relative scale floor for `"stab"`, as a fraction of the
  median local scale; guards the near-zero regime.

- stab_pi:

  Numeric or NULL. Fixed variance exponent for `"stab"` in `[0, 1]`;
  `NULL` estimates it causally from the training windows.

- epsilon:

  Numeric. Positive floor used to stabilize near-zero denominators and
  local scales.

## Value

A `ts_norm_an` object.

## Details

`ts_norm_an()` supports a family of adaptive window-wise
transformations:

- `"divide"` rescales a window by its adaptive reference level.

- `"subtract"` recenters the window by subtracting the adaptive
  reference level.

- `"softdivide"` computes a stabilized relative deviation: \\(x - \mu) /
  \sqrt{s^2 + (\lambda \mu)^2 + \epsilon^2}\\.

- `"stab"` applies a variance-stabilizing inverse-hyperbolic-sine
  contrast \\a \cdot \mathrm{asinh}((x - \mu) / a)\\ with a level-tied
  knee \\a = \max(R_0^{1-\pi} \|\mu\|^{\pi}, \kappa S\_{floor})\\. It is
  linear near the reference level (the subtractive limit, \\\pi \to 0\\)
  and logarithmic for large moves (the divisive limit, \\\pi \to 1\\),
  with no singularity when the level is near zero. The variance exponent
  \\\pi\\ is estimated causally from the training windows unless
  `stab_pi` is supplied.

The concrete operators are implemented in
[`tsanutils()`](https://cefet-rj-dal.github.io/tspredit/reference/tsanutils.md),
while `ts_norm_an()` focuses on estimating the adaptive references and
applying the chosen transformation consistently during fit, transform,
and inverse transform.

In the current contract, the adaptive reference is estimated from the
full supervised window passed to
[`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) or
[`transform()`](https://rdrr.io/pkg/daltoolbox/man/transform.html). So
when the input is a sliding window produced by
[`ts_data()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_data.md),
the terminal `t0` position is part of the same window-wise reference
used for the transformation.

The adaptive reference \\\mu\\ is estimated either by a simple mean or
by an exponentially weighted mean (`average = "ema"`), or is the last
observed value (`average = "last"`). With `average = "last"`,
`scale = "diff_mad"`, `operation = "softdivide"`, and `lambda = 0`, the
transformed target is a locally scaled change from the last observation.
The hybrid operators additionally use a local scale estimate `s` based
on either the standard deviation or the MAD.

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
# time series to normalize
library(daltoolbox)
library(tspredit)
data(tsd)

# convert to sliding windows
ts <- ts_data(tsd$y, 10)
ts_head(ts, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
#> [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
#> [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
#>             t2        t1        t0
#> [1,] 0.9839859 0.9092974 0.7780732
#> [2,] 0.9092974 0.7780732 0.5984721
#> [3,] 0.7780732 0.5984721 0.3816610
summary(ts[,10])
#>        t0          
#>  Min.   :-0.99929  
#>  1st Qu.:-0.55091  
#>  Median : 0.05397  
#>  Mean   : 0.02988  
#>  3rd Qu.: 0.63279  
#>  Max.   : 0.99460  

# divisive adaptive normalization (default)
preproc <- ts_norm_an()
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.4149898 0.4690512 0.5197513 0.5639379 0.5988636 0.6223569 0.6329571
#> [2,] 0.4647178 0.5113539 0.5519987 0.5841248 0.6057350 0.6154855 0.6127702
#> [3,] 0.5096517 0.5495785 0.5811372 0.6023656 0.6119439 0.6092766 0.5945294
#>             t2        t1        t0
#> [1,] 0.6300052 0.6136847 0.5850102
#> [2,] 0.5977579 0.5713819 0.5352822
#> [3,] 0.5686194 0.5331573 0.4903483

# subtractive adaptive normalization
preproc <- ts_norm_an(operation = "subtract")
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.1426727 0.2715416 0.3923982 0.4977280 0.5809822 0.6369844 0.6622527
#> [2,] 0.2403681 0.3612247 0.4665545 0.5498087 0.6058109 0.6310792 0.6240425
#> [3,] 0.3542314 0.4595612 0.5428154 0.5988176 0.6240859 0.6170493 0.5781452
#>             t2        t1        t0
#> [1,] 0.6552160 0.6163119 0.5479592
#> [2,] 0.5851384 0.5167857 0.4232342
#> [3,] 0.5097925 0.4162410 0.3033073

# EMA-based soft division
preproc <- ts_norm_an(average = "ema", operation = "softdivide", scale = "mad")
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.1667770 0.2713265 0.3693756 0.4548281 0.5223710 0.5678048 0.5883046
#> [2,] 0.2745574 0.3749838 0.4625082 0.5316887 0.5782241 0.5992209 0.5933738
#> [3,] 0.3960444 0.4912898 0.5665732 0.6172137 0.6400628 0.6336998 0.5985204
#>             t2        t1        t0
#> [1,] 0.5825959 0.5510335 0.4955800
#> [2,] 0.5610462 0.5042481 0.4265110
#> [3,] 0.5367119 0.4521171 0.3499958

# variance-stabilizing adaptive normalization
preproc <- ts_norm_an(operation = "stab", scale = "sd")
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.1424042 0.2712631 0.3922390 0.4977226 0.5811013 0.6371770 0.6624736
#> [2,] 0.2400762 0.3610265 0.4665015 0.5498825 0.6059641 0.6312647 0.6242193
#> [3,] 0.3540252 0.4594978 0.5428788 0.5989615 0.6242628 0.6172172 0.5782603
#>             t2        t1        t0
#> [1,] 0.6554294 0.6164789 0.5480303
#> [2,] 0.5852634 0.5168096 0.4231175
#> [3,] 0.5098056 0.4161143 0.3030509
```
