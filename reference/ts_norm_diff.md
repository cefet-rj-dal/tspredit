# First Differences

Transform a series by first differences to remove level and highlight
changes; normalization is then applied to the differenced series.

In sliding-window mode, this transformation reduces the window width by
one: a window with columns `t9 ... t0` becomes a differenced window with
`t8 ... t0` expressed as consecutive first differences. Any downstream
lag selection must therefore be learned on the transformed
representation.

## Usage

``` r
ts_norm_diff(outliers = outliers_boxplot())
```

## Arguments

- outliers:

  Indicate outliers transformation class. NULL can avoid outliers
  removal.

## Value

A `ts_norm_diff` object.

## References

Salles, R., Assis, L., Guedes, G., Bezerra, E., Porto, F., Ogasawara, E.
(2017). A framework for benchmarking machine learning methods using
linear models for univariate time series prediction. Proceedings of the
International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2017.7966139

## Examples

``` r
# Differencing + global min–max normalization
# Load package and example data
library(daltoolbox)
library(tspredit)
data(tsd)

# Convert to sliding windows and preview raw last column
ts <- ts_data(tsd$y, 10)
ts_head(ts, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
#> [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
#> [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
#>             t2        t1        t0
#> [1,] 0.9839859 0.9092974 0.7780732
#> [2,] 0.9092974 0.7780732 0.5984721
#> [3,] 0.7780732 0.5984721 0.3816610
summary(ts[,10])
#>        t0          
#>  Min.   :-0.99929  
#>  1st Qu.:-0.55091  
#>  Median : 0.05397  
#>  Mean   : 0.02988  
#>  3rd Qu.: 0.63279  
#>  Max.   : 0.99460  

# Fit differencing preprocessor and transform; note one fewer lag column
preproc <- ts_norm_diff()
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t8        t7        t6        t5        t4        t3        t2
#> [1,] 0.9982009 0.9672887 0.9073861 0.8222178 0.7170790 0.5985067 0.4738732
#> [2,] 0.9672887 0.9073861 0.8222178 0.7170790 0.5985067 0.4738732 0.3509276
#> [3,] 0.9073861 0.8222178 0.7170790 0.5985067 0.4738732 0.3509276 0.2373141
#>             t1         t0
#> [1,] 0.3509276 0.23731412
#> [2,] 0.2373141 0.14009662
#> [3,] 0.1400966 0.06531964
summary(tst[,9])
#>        t0         
#>  Min.   :0.00000  
#>  1st Qu.:0.06333  
#>  Median :0.29337  
#>  Mean   :0.40975  
#>  3rd Qu.:0.75129  
#>  Max.   :1.00000  
```
