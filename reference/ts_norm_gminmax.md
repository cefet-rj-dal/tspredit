# Global Min–Max Normalization

Rescale values so the global minimum maps to 0 and the global maximum
maps to 1 over the training set.

## Usage

``` r
ts_norm_gminmax(outliers = outliers_boxplot())
```

## Arguments

- outliers:

  Indicate outliers transformation class. NULL can avoid outliers
  removal.

## Value

A `ts_norm_gminmax` object.

## Details

The same scaling is applied to inputs and inverted on predictions via
`inverse_transform`.

## References

Ogasawara, E., Murta, L., Zimbrão, G., Mattoso, M. (2009). Neural
networks cartridges for data mining on time series. Proceedings of the
International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2009.5178615

## Examples

``` r
# Global min–max normalization across the full training set
# Load package and example data
library(daltoolbox)
library(tspredit)
data(tsd)

# Build 10-lag windows and preview raw scale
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

# Fit global min–max and transform; inspect post-scale values
preproc <- ts_norm_gminmax()
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.5004502 0.6243512 0.7405486 0.8418178 0.9218625 0.9757058 1.0000000
#> [2,] 0.6243512 0.7405486 0.8418178 0.9218625 0.9757058 1.0000000 0.9932346
#> [3,] 0.7405486 0.8418178 0.9218625 0.9757058 1.0000000 0.9932346 0.9558303
#>             t2        t1        t0
#> [1,] 0.9932346 0.9558303 0.8901126
#> [2,] 0.9558303 0.8901126 0.8001676
#> [3,] 0.8901126 0.8001676 0.6915877
summary(tst[,10])
#>        t0        
#>  Min.   :0.0000  
#>  1st Qu.:0.2246  
#>  Median :0.5275  
#>  Mean   :0.5154  
#>  3rd Qu.:0.8174  
#>  Max.   :0.9985  
```
