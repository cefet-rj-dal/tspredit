# Time Series Projection

Split a `ts_data` (sliding windows) into input features and output
targets for modeling.

## Usage

``` r
ts_projection(ts)
```

## Arguments

- ts:

  Matrix or data.frame containing a `ts_data` representation.

## Value

A `ts_projection` object with two elements: `$input` and `$output`.

## Details

For a multi-column `ts_data`, returns all but the last column as inputs
and the last column as the output. For a single-row matrix, returns
`ts_data`-wrapped inputs/outputs preserving names and window size.

## Examples

``` r
# Setting up a ts_data and projecting (X, y)
# Load example dataset and create windows
data(tsd)
ts <- ts_data(tsd$y, 10)

io <- ts_projection(ts)

# Input data (features)
ts_head(io$input)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
#> [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
#> [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
#> [4,] 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732
#> [5,] 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732 0.5984721
#> [6,] 0.9489846 0.9974950 0.9839859 0.9092974 0.7780732 0.5984721 0.3816610
#>             t2         t1
#> [1,] 0.9839859  0.9092974
#> [2,] 0.9092974  0.7780732
#> [3,] 0.7780732  0.5984721
#> [4,] 0.5984721  0.3816610
#> [5,] 0.3816610  0.1411200
#> [6,] 0.1411200 -0.1081951

# Output data (target)
ts_head(io$output)
#>              t0
#> [1,]  0.7780732
#> [2,]  0.5984721
#> [3,]  0.3816610
#> [4,]  0.1411200
#> [5,] -0.1081951
#> [6,] -0.3507832
```
