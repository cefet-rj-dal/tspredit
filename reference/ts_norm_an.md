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
  margin = 0.1,
  envelope = TRUE,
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

- margin:

  Numeric. Fraction reserved on each side of the global min-max range in
  `[0, 0.5)` after folding causal one-step training successors (default
  `0.1`, mapping known inputs and successors into `[0.1, 0.9]`). Set `0`
  to disable successor-margin padding.

- envelope:

  Logical. When `TRUE` (default), clamp inverted forecasts (`x`-path of
  [`inverse_transform()`](https://rdrr.io/pkg/daltoolbox/man/inverse_transform.html))
  onto the causal one-step historical change envelope learned at
  [`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) time.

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

When `margin > 0` (default `0.1`),
[`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) folds the causal
one-step training successors already present inside the sliding windows
into the global min-max range and reserves `margin` on each side
(`[margin, 1 - margin]`). When `envelope = TRUE` (default),
[`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html) records the
historical one-step change bounds and
[`inverse_transform()`](https://rdrr.io/pkg/daltoolbox/man/inverse_transform.html)
clamps inverted forecasts (`x`-path) onto
`origin + [min_change, max_change]`, preventing post-inversion bursts
across iterative multi-step feedback.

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
#> [1,] 0.7756046 0.7787489 0.7816977 0.7842677 0.7862991 0.7876655 0.7882821
#> [2,] 0.7784969 0.7812093 0.7835733 0.7854419 0.7866988 0.7872659 0.7871080
#> [3,] 0.7811103 0.7834326 0.7852681 0.7865028 0.7870599 0.7869048 0.7860470
#>             t2        t1        t0
#> [1,] 0.7881104 0.7871611 0.7854934
#> [2,] 0.7862348 0.7847007 0.7826011
#> [3,] 0.7845400 0.7824775 0.7799876

# subtractive adaptive normalization
preproc <- ts_norm_an(operation = "subtract")
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.2580107 0.3456656 0.4278705 0.4995144 0.5561428 0.5942347 0.6114219
#> [2,] 0.3244618 0.4066668 0.4783106 0.5349390 0.5730310 0.5902181 0.5854319
#> [3,] 0.4019100 0.4735539 0.5301823 0.5682742 0.5854614 0.5806752 0.5542131
#>             t2        t1        t0
#> [1,] 0.6066357 0.5801736 0.5336810
#> [2,] 0.5589698 0.5124773 0.4488448
#> [3,] 0.5077205 0.4440881 0.3672722

# EMA-based soft division
preproc <- ts_norm_an(average = "ema", operation = "softdivide", scale = "mad")
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.2635821 0.3340588 0.4001536 0.4577570 0.5032876 0.5339145 0.5477334
#> [2,] 0.3362368 0.4039341 0.4629342 0.5095687 0.5409381 0.5550921 0.5511505
#> [3,] 0.4181310 0.4823358 0.5330842 0.5672210 0.5826235 0.5783343 0.5546199
#>             t2        t1        t0
#> [1,] 0.5438851 0.5226090 0.4852278
#> [2,] 0.5293585 0.4910710 0.4386685
#> [3,] 0.5129548 0.4559295 0.3870897

# variance-stabilizing adaptive normalization
preproc <- ts_norm_an(operation = "stab", scale = "sd")
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.2576808 0.3453802 0.4277145 0.4995050 0.5562512 0.5944154 0.6116319
#> [2,] 0.3241549 0.4064718 0.4782564 0.5350041 0.5731724 0.5903916 0.5855966
#> [3,] 0.4017067 0.4734897 0.5302375 0.5684065 0.5856262 0.5808311 0.5543176
#>             t2        t1        t0
#> [1,] 0.6068377 0.5803286 0.5337435
#> [2,] 0.5590838 0.5124952 0.4487299
#> [3,] 0.5077284 0.4439636 0.3670145
```
