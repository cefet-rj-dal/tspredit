# Time Series Sample

Split a time-series representation into train and test sets.

Extracts `test_size` rows from the end (minus an optional `offset`) as
the test set. The remaining initial rows form the training set. The
`offset` is useful to reproduce experiments with different forecast
origins.

For sliding-window workflows, the most coherent usage is to materialize
the lagged representation first and split it afterwards. This preserves
the lag context required by the earliest rows of the test partition,
mirroring the package's univariate forecasting examples.

## Usage

``` r
ts_sample(ts, test_size = 1, offset = 0)
```

## Arguments

- ts:

  A `ts_data` or `ts_data_mv` object.

- test_size:

  Integer. Number of rows in the test split (default = 1).

- offset:

  Integer. Offset from the end before the test split (default = 0).

## Value

A list with `$train` and `$test` (both `ts_data`).

## Examples

``` r
# Setting up a ts_data and making a temporal split
# Load example dataset and build windows
data(tsd)
ts <- ts_data(tsd$y, 10)

# Separating into train and test
test_size <- 3
samp <- ts_sample(ts, test_size)

# First five rows from training data
ts_head(samp$train, 5)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
#> [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
#> [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
#> [4,] 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732
#> [5,] 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732 0.5984721
#>             t2        t1         t0
#> [1,] 0.9839859 0.9092974  0.7780732
#> [2,] 0.9092974 0.7780732  0.5984721
#> [3,] 0.7780732 0.5984721  0.3816610
#> [4,] 0.5984721 0.3816610  0.1411200
#> [5,] 0.3816610 0.1411200 -0.1081951

# Last five rows from training data
ts_head(samp$train[-c(1:(nrow(samp$train)-5)),])
#>               t9          t8        t7        t6        t5        t4        t3
#> [1,] -0.27941550 -0.03317922 0.2151200 0.4500441 0.6569866 0.8230809 0.9380000
#> [2,] -0.03317922  0.21511999 0.4500441 0.6569866 0.8230809 0.9380000 0.9945988
#> [3,]  0.21511999  0.45004407 0.6569866 0.8230809 0.9380000 0.9945988 0.9893582
#> [4,]  0.45004407  0.65698660 0.8230809 0.9380000 0.9945988 0.9893582 0.9226042
#> [5,]  0.65698660  0.82308088 0.9380000 0.9945988 0.9893582 0.9226042 0.7984871
#>             t2        t1        t0
#> [1,] 0.9945988 0.9893582 0.9226042
#> [2,] 0.9893582 0.9226042 0.7984871
#> [3,] 0.9226042 0.7984871 0.6247240
#> [4,] 0.7984871 0.6247240 0.4121185
#> [5,] 0.6247240 0.4121185 0.1738895

# Testing data
ts_head(samp$test)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.8230809 0.9380000 0.9945988 0.9893582 0.9226042 0.7984871 0.6247240
#> [2,] 0.9380000 0.9945988 0.9893582 0.9226042 0.7984871 0.6247240 0.4121185
#> [3,] 0.9945988 0.9893582 0.9226042 0.7984871 0.6247240 0.4121185 0.1738895
#>               t2          t1          t0
#> [1,]  0.41211849  0.17388949 -0.07515112
#> [2,]  0.17388949 -0.07515112 -0.31951919
#> [3,] -0.07515112 -0.31951919 -0.54402111
```
