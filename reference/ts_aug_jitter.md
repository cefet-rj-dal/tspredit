# Augmentation by Jitter

Time series augmentation by adding low-amplitude random noise to each
point to increase robustness and reduce overfitting.

## Usage

``` r
ts_aug_jitter()
```

## Value

A `ts_aug_jitter` object.

## Details

Noise scale is estimated from within-window deviations.

## References

- J. T. Um et al. (2017). Data augmentation of wearable sensor data for
  Parkinson’s disease monitoring using convolutional neural networks.

- Q. Wen et al. (2021). Time Series Data Augmentation for Deep Learning:
  A Survey. IJCAI Workshop on Time Series.

## Examples

``` r
# Jitter augmentation with noise estimated from windows
# Load package and example dataset
library(daltoolbox)
library(tspredit)
data(tsd)

# Convert to sliding windows and preview
xw <- ts_data(tsd$y, 10)
ts_head(xw)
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

# Apply jitter (adds small noise; keeps target column unchanged)
augment <- ts_aug_jitter()
augment <- daltoolbox::fit(augment, xw)
xa <- transform(augment, xw)
ts_head(xa)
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
