
## Tourism Forecasting Competition Benchmark

This notebook introduces `Tourism`, a stratified 30/30/30 sample (30
monthly, 30 quarterly, 30 yearly series in the full dataset) from the
Tourism Forecasting Competition (Monash Archive).

``` r
library(tspredit)
library(ggplot2)
```

``` r
data(Tourism)
cat("Dataset: Tourism\n")
```

    ## Dataset: Tourism

``` r
cat("Frequencies in miniature:", paste(names(Tourism), collapse = ", "), "\n")
```

    ## Frequencies in miniature: monthly

``` r
first_freq <- names(Tourism)[1]
first_series <- names(Tourism[[first_freq]])[1]
cat("First series:", first_freq, "/", first_series, "len =", length(Tourism[[first_freq]][[first_series]]), "\n")
```

    ## First series: monthly / T1 len = 187

``` r
plot_ts(y = Tourism[[first_freq]][[first_series]]) + theme(text = element_text(size = 16))
```

![](C:/Git/dal/tspredit/examples/datasets/24-tourism_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

References

- Athanasopoulos, G., Hyndman, R. J., Song, H., and Wu, D. C. (2011).
  The tourism forecasting competition. International Journal of
  Forecasting, 27(3), 822-844. <doi:10.1016/j.ijforecast.2010.04.009>
- Godahewa, R., Bergmeir, C., Webb, G. I., Hyndman, R. J., and
  Montero-Manso, P. (2021). Monash Time Series Forecasting Archive.
  NeurIPS Datasets and Benchmarks.
