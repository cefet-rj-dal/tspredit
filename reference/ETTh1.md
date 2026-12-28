# ETTh1 – Electricity Transformer Temperature (Hourly)

Multivariate hourly electricity transformer load and oil temperature
dataset widely used in long-horizon and multivariate time series
forecasting benchmarks. Observations: 17,420 hourly rows (30 rows in the
embedded miniature), 8 columns.

## Usage

``` r
data(ETTh1)
```

## Format

A data frame with columns `date`, `HUFL`, `HULL`, `MUFL`, `MULL`,
`LUFL`, `LULL`, and `OT` (oil temperature target).

## Source

<https://github.com/zhouhaoyi/ETDataset>

## References

Zhou, H., Zhang, S., Peng, J., Zhang, S., Li, J., Xiong, H., & Zhang, W.
(2021). *Informer: Beyond Efficient Transformer for Long Sequence
Time-Series Forecasting*. Proceedings of the AAAI Conference on
Artificial Intelligence, 35(12), 11106-11115.
doi:10.1609/aaai.v35i12.17325

## Examples

``` r
data(ETTh1)
# ETTh1 <- loadfulldata(ETTh1)
head(ETTh1)
#>                  date  HUFL  HULL  MUFL  MULL  LUFL  LULL     OT
#> 1 2016-07-01 00:00:00 5.827 2.009 1.599 0.462 4.203 1.340 30.531
#> 2 2016-07-01 01:00:00 5.693 2.076 1.492 0.426 4.142 1.371 27.787
#> 3 2016-07-01 02:00:00 5.157 1.741 1.279 0.355 3.777 1.218 27.787
#> 4 2016-07-01 03:00:00 5.090 1.942 1.279 0.391 3.807 1.279 25.044
#> 5 2016-07-01 04:00:00 5.358 1.942 1.492 0.462 3.868 1.279 21.948
#> 6 2016-07-01 05:00:00 5.626 2.143 1.528 0.533 4.051 1.371 21.174
ts.plot(ETTh1$OT, ylab = "Oil Temperature", xlab = "Hour", main = "ETTh1: OT")
```
