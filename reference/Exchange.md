# Exchange Rate – Daily Foreign Exchange Multivariate Benchmark

Daily exchange rates of eight foreign currencies against the US dollar
(1990–2016), widely used in multivariate forecasting benchmarks.
Observations: 7,588 daily rows (30 rows in the embedded miniature), 8
columns.

## Usage

``` r
data(Exchange)
```

## Format

A data frame with 8 numeric columns: `AUD`, `GBP`, `CAD`, `CHF`, `CNY`,
`JPY`, `NZD`, and `SGD`.

## Source

<https://github.com/laiguokun/multivariate-time-series-data>

## References

Lai, G., Chang, W.-C., Yang, Y., & Liu, H. (2018). *Modeling Long- and
Short-Term Temporal Patterns with Deep Neural Networks*. Proceedings of
the 41st International ACM SIGIR Conference, 95-104.
doi:10.1145/3209978.3210006

## Examples

``` r
data(Exchange)
# Exchange <- loadfulldata(Exchange)
head(Exchange)
#>      AUD    GBP      CAD      CHF      CNY      JPY    NZD      SGD
#> 1 0.7855 1.6110 0.861698 0.634196 0.211242 0.006838 0.5930 0.525486
#> 2 0.7818 1.6100 0.861104 0.633513 0.211242 0.006863 0.5940 0.523972
#> 3 0.7867 1.6293 0.861030 0.648508 0.211242 0.006975 0.5973 0.526316
#> 4 0.7860 1.6370 0.862069 0.650618 0.211242 0.006953 0.5970 0.523834
#> 5 0.7849 1.6530 0.861995 0.656254 0.211242 0.006940 0.5985 0.527426
#> 6 0.7866 1.6537 0.861030 0.654879 0.211242 0.006887 0.6040 0.526177
ts.plot(Exchange$AUD, ylab = "Rate", xlab = "Day", main = "Exchange: AUD/USD")
```
