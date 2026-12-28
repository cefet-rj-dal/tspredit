## Adaptive Variance-Stabilizing Normalization

About the technique

- Adaptive variance-stabilizing normalization applies an inverse-hyperbolic-sine contrast around the adaptive local level, using a level-tied knee `a = max(R0^(1-pi) * |mu|^pi, kappa * S_floor)`.
- It is approximately linear near the reference level (the subtractive limit, `pi -> 0`) and progressively log-like for larger moves (the divisive limit, `pi -> 1`), with no singularity when the level is close to zero.
- Within the adaptive-normalization family implemented by `ts_norm_an()`, this corresponds to `operation = "stab"`.
- The variance exponent `pi` is estimated causally from the training windows (unless a fixed `stab_pi` is supplied), so the operator leans additive for homoscedastic series and relative for multiplicative ones on its own.

Didactic goal: understand a smooth nonlinear operator that interpolates between additive and multiplicative normalization without a hard switch, and that stays finite near zero.


``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/tspredit/main/examples/seed.R"))
# Adaptive Variance-Stabilizing Normalization

# Installing the package (if needed)
#install.packages("tspredit")
```

We start by loading the packages used throughout this example.


``` r
library(daltoolbox)
```

```
## Warning: package 'daltoolbox' was built under R version 4.5.3
```

```
## 
## Attaching package: 'daltoolbox'
```

```
## The following object is masked from 'package:base':
## 
##     transform
```

``` r
library(tspredit)
library(ggplot2)
```

```
## Warning: package 'ggplot2' was built under R version 4.5.3
```

We load the example series that will be used throughout the demonstration.


``` r
data(tsd)
```

The first plot shows the original series. This is the common visual reference
for all normalization examples in this folder.


``` r
plot_ts(x = tsd$x, y = tsd$y) + theme(text = element_text(size = 16))
```

![plot of chunk unnamed-chunk-4](fig/08-adaptive-stab-normalization/unnamed-chunk-4-1.png)

The next step organizes the series into sliding windows, which is the tabular
representation used by the later transformations and models.


``` r
sw_size <- 10
ts <- ts_data(tsd$y, sw_size)
ts_head(ts, 3)
```

```
##             t9        t8        t7        t6        t5        t4        t3
## [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
## [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
## [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
##             t2        t1        t0
## [1,] 0.9839859 0.9092974 0.7780732
## [2,] 0.9092974 0.7780732 0.5984721
## [3,] 0.7780732 0.5984721 0.3816610
```

``` r
summary(ts[, 10])
```

```
##        t0          
##  Min.   :-0.99929  
##  1st Qu.:-0.55091  
##  Median : 0.05397  
##  Mean   : 0.02988  
##  3rd Qu.: 0.63279  
##  Max.   : 0.99460
```

We now apply the adaptive variance-stabilizing operator and compare the
supervised target column (`t0`) before and after the transformation.


``` r
preproc <- ts_norm_an(operation = "stab", scale = "sd", lambda = 1)
set_example_seed()
preproc <- fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
```

```
##             t9        t8        t7        t6        t5        t4        t3
## [1,] 0.1424042 0.2712631 0.3922390 0.4977226 0.5811013 0.6371770 0.6624736
## [2,] 0.2400762 0.3610265 0.4665015 0.5498825 0.6059641 0.6312647 0.6242193
## [3,] 0.3540252 0.4594978 0.5428788 0.5989615 0.6242628 0.6172172 0.5782603
##             t2        t1        t0
## [1,] 0.6554294 0.6164789 0.5480303
## [2,] 0.5852634 0.5168096 0.4231175
## [3,] 0.5098056 0.4161143 0.3030509
```

``` r
summary(tst[, 10])
```

```
##        t0          
##  Min.   :0.001741  
##  1st Qu.:0.114528  
##  Median :0.402986  
##  Mean   :0.443818  
##  3rd Qu.:0.758511  
##  Max.   :1.000000
```

``` r
compare_t0 <- rbind(
  data.frame(idx = seq_len(nrow(ts)), value = as.vector(ts[, ncol(ts)]), series = "original t0"),
  data.frame(idx = seq_len(nrow(tst)), value = as.vector(tst[, ncol(tst)]), series = "transformed t0")
)

plot_ts_pred(
  x = compare_t0[compare_t0$series == "original t0", "idx"],
  y = compare_t0[compare_t0$series == "original t0", "value"],
  yadj = compare_t0[compare_t0$series == "transformed t0", "value"]
) + theme(text = element_text(size = 16))
```

![plot of chunk unnamed-chunk-6](fig/08-adaptive-stab-normalization/unnamed-chunk-6-1.png)

What to observe

- Near the reference level, the transformed target stays close to an additive contrast.
- For larger deviations, the transformation becomes progressively more log-like without switching abruptly, and it never diverges even when the local level approaches zero.

References

- Burbidge, J. B., Magee, L., Robb, A. L. (1988). Alternative Transformations to Handle Extreme Values of the Dependent Variable.
Journal of the American Statistical Association, 83(401), 123-127.
- Bellemare, M. F., Wichman, C. J. (2020). Elasticities and the Inverse Hyperbolic Sine Transformation.
Oxford Bulletin of Economics and Statistics, 82(1), 50-61. doi:10.1111/obes.12325
