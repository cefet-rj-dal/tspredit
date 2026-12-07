# ts_data

Construct a time series data object used throughout the DAL Toolbox.

Accepts either a vector (raw time series) or a matrix/data.frame already
organized in sliding windows. Internally, a `ts_data` is stored as a
matrix with `sw` lag columns named `t{lag}` (e.g., `t9, t8, ..., t0`).
When `sw = 1`, the series is stored as a single column (`t0`).

## Usage

``` r
ts_data(y, sw = 1)
```

## Arguments

- y:

  Numeric vector or matrix-like. Time series values or sliding windows.

- sw:

  Integer. Sliding-window size (number of lag columns). Use `sw = 1` for
  the single-series representation and `sw > 1` for lagged windows.

## Value

A `ts_data` object (matrix with attributes and column names).

## Examples

``` r
# Example: building sliding windows
data(tsd)
head(tsd)
#>      x         y
#> 1 0.00 0.0000000
#> 2 0.25 0.2474040
#> 3 0.50 0.4794255
#> 4 0.75 0.6816388
#> 5 1.00 0.8414710
#> 6 1.25 0.9489846

# 1) Single-column ts_data (no windows)
data <- ts_data(tsd$y)
ts_head(data)
#>             t0
#> [1,] 0.0000000
#> [2,] 0.2474040
#> [3,] 0.4794255
#> [4,] 0.6816388
#> [5,] 0.8414710
#> [6,] 0.9489846

# 2) 10-lag sliding windows (t9 ... t0)
data10 <- ts_data(tsd$y, 10)
ts_head(data10)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
#> [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
#> [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
#> [4,] 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732
#> [5,] 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732 0.5984721
#> [6,] 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732 0.5984721 0.3816610
#>             t2         t1         t0
#> [1,] 0.9839859  0.9092974  0.7780732
#> [2,] 0.9092974  0.7780732  0.5984721
#> [3,] 0.7780732  0.5984721  0.3816610
#> [4,] 0.5984721  0.3816610  0.1411200
#> [5,] 0.3816610  0.1411200 -0.1081951
#> [6,] 0.1411200 -0.1081951 -0.3507832
```
