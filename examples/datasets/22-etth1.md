
## ETTh1 Hourly Multivariate Benchmark

This notebook introduces `ETTh1` (Electricity Transformer Temperature,
hourly), a standard multivariate benchmark for long-horizon forecasting
(`date`, `HUFL`, `HULL`, `MUFL`, `MULL`, `LUFL`, `LULL`, and target
`OT`).

``` r
library(tspredit)
library(ggplot2)
```

    ## Warning: pacote 'ggplot2' foi compilado no R versão 4.5.3

``` r
data(ETTh1)
cat("Dataset: ETTh1\n")
```

    ## Dataset: ETTh1

``` r
cat("Rows:", nrow(ETTh1), "\n")
```

    ## Rows: 30

``` r
cat("Columns:", paste(names(ETTh1), collapse = ", "), "\n")
```

    ## Columns: date, HUFL, HULL, MUFL, MULL, LUFL, LULL, OT

``` r
head(ETTh1)
```

    ##                  date  HUFL  HULL  MUFL  MULL  LUFL  LULL     OT
    ## 1 2016-07-01 00:00:00 5.827 2.009 1.599 0.462 4.203 1.340 30.531
    ## 2 2016-07-01 01:00:00 5.693 2.076 1.492 0.426 4.142 1.371 27.787
    ## 3 2016-07-01 02:00:00 5.157 1.741 1.279 0.355 3.777 1.218 27.787
    ## 4 2016-07-01 03:00:00 5.090 1.942 1.279 0.391 3.807 1.279 25.044
    ## 5 2016-07-01 04:00:00 5.358 1.942 1.492 0.462 3.868 1.279 21.948
    ## 6 2016-07-01 05:00:00 5.626 2.143 1.528 0.533 4.051 1.371 21.174

``` r
plot_ts(y = ETTh1$OT) + theme(text = element_text(size = 16))
```

![](C:/Git/dal/tspredit/examples/datasets/22-etth1_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

References

- Zhou, H., Zhang, S., Peng, J., Zhang, S., Li, J., Xiong, H., and
  Zhang, W. (2021). Informer: Beyond Efficient Transformer for Long
  Sequence Time-Series Forecasting. AAAI, 35(12), 11106-11115.
  <doi:10.1609/aaai.v35i12.17325>
