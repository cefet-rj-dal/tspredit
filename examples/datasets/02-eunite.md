
## EUNITE Daily Multivariate Load Dataset

This notebook introduces `EUNITE`, the unified daily multivariate
dataset from the EUNITE 2001 electrical load forecasting competition.

It combines:

- `load_max`: daily maximum electrical load (official competition
  target)
- `load_mean`: daily mean electrical load across the 48 half-hourly
  intervals
- `temperature`: daily average temperature
- `weekday`: day of week (`1..7`)
- `holiday`: binary holiday indicator (`0/1`)
- `split`: official competition split (`train`/`test`)

``` r
library(tspredit)
library(ggplot2)
```

    ## Warning: pacote 'ggplot2' foi compilado no R versão 4.5.3

``` r
data(EUNITE)
cat("Dataset: EUNITE\n")
```

    ## Dataset: EUNITE

``` r
cat("Rows:", nrow(EUNITE), "\n")
```

    ## Rows: 30

``` r
cat("Columns:", paste(names(EUNITE), collapse = ", "), "\n")
```

    ## Columns: load_max, load_mean, temperature, weekday, holiday, split

``` r
head(EUNITE)
```

    ##   load_max load_mean temperature weekday holiday split
    ## 1      797  681.5625        -7.6       4       1 train
    ## 2      777  714.4375        -6.3       5       0 train
    ## 3      797  729.5417        -3.0       6       0 train
    ## 4      757  687.5833         0.7       7       0 train
    ## 5      707  648.5208        -1.9       1       0 train
    ## 6      730  654.5625        -6.0       2       1 train

``` r
plot_ts(y = EUNITE$load_max) + theme(text = element_text(size = 16))
```

![](C:/Git/dal/tspredit/examples/datasets/02-eunite_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

References

- Chen, B.-J., Chang, M.-W., and Lin, C.-J. (2004). Load forecasting
  using support vector machines: a study on EUNITE competition 2001.
  IEEE Transactions on Power Systems, 19(4), 1821-1830.
