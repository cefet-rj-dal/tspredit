# Sliding-Window Min–Max Normalization

Create an object for normalizing each window by its own min and max,
preserving local contrast while standardizing scales.

## Usage

``` r
ts_norm_swminmax(outliers = outliers_boxplot())
```

## Arguments

- outliers:

  Indicate outliers transformation class. NULL can avoid outliers
  removal.

## Value

A `ts_norm_swminmax` object.

## References

Ogasawara, E., Murta, L., Zimbrão, G., Mattoso, M. (2009). Neural
networks cartridges for data mining on time series. Proceedings of the
International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2009.5178615

## Examples

``` r
# Per-window min–max normalization for sliding windows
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

# Fit per-window min–max and transform; inspect post-scale values
preproc <- ts_norm_swminmax()
preproc <- daltoolbox::fit(preproc, ts)
tst <- transform(preproc, ts)
ts_head(tst, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2480253 0.4806295 0.6833506 0.8435842 0.9513678 1.0000000
#> [2,] 0.0000000 0.3093246 0.5789095 0.7919932 0.9353274 1.0000000 0.9819901
#> [3,] 0.1587515 0.4871082 0.7466460 0.9212282 1.0000000 0.9780638 0.8567835
#>             t2        t1        t0
#> [1,] 0.9864570 0.9115809 0.7800272
#> [2,] 0.8824175 0.7074731 0.4680341
#> [3,] 0.6436998 0.3520610 0.0000000
summary(tst[,10])
#>        t0        
#>  Min.   :0.0000  
#>  1st Qu.:0.0000  
#>  Median :0.2264  
#>  Mean   :0.4301  
#>  3rd Qu.:0.9974  
#>  Max.   :1.0000  
```
