
## Exchange Rate Daily Multivariate Benchmark

This notebook introduces `Exchange`, daily exchange rates of 8 foreign
currencies (`AUD`, `GBP`, `CAD`, `CHF`, `CNY`, `JPY`, `NZD`, `SGD`)
against the US dollar.

``` r
library(tspredit)
library(ggplot2)
```

``` r
data(Exchange)
cat("Dataset: Exchange\n")
```

    ## Dataset: Exchange

``` r
cat("Rows:", nrow(Exchange), "\n")
```

    ## Rows: 30

``` r
cat("Columns:", paste(names(Exchange), collapse = ", "), "\n")
```

    ## Columns: AUD, GBP, CAD, CHF, CNY, JPY, NZD, SGD

``` r
head(Exchange)
```

    ##      AUD    GBP      CAD      CHF      CNY      JPY    NZD      SGD
    ## 1 0.7855 1.6110 0.861698 0.634196 0.211242 0.006838 0.5930 0.525486
    ## 2 0.7818 1.6100 0.861104 0.633513 0.211242 0.006863 0.5940 0.523972
    ## 3 0.7867 1.6293 0.861030 0.648508 0.211242 0.006975 0.5973 0.526316
    ## 4 0.7860 1.6370 0.862069 0.650618 0.211242 0.006953 0.5970 0.523834
    ## 5 0.7849 1.6530 0.861995 0.656254 0.211242 0.006940 0.5985 0.527426
    ## 6 0.7866 1.6537 0.861030 0.654879 0.211242 0.006887 0.6040 0.526177

``` r
plot_ts(y = Exchange$AUD) + theme(text = element_text(size = 16))
```

![](C:/Git/dal/tspredit/examples/datasets/23-exchange_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

References

- Lai, G., Chang, W.-C., Yang, Y., and Liu, H. (2018). Modeling Long-
  and Short-Term Temporal Patterns with Deep Neural Networks. SIGIR,
  95-104. <doi:10.1145/3209978.3210006>
