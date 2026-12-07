# Augmentation by Awareness Smooth

Recency-aware augmentation that also progressively smooths noise before
applying the weighting, producing cleaner augmented samples.

## Usage

``` r
ts_aug_awaresmooth(factor = 1)
```

## Arguments

- factor:

  Numeric factor controlling the recency weighting.

## Value

A `ts_aug_awaresmooth` object.

## References

- Q. Wen et al. (2021). Time Series Data Augmentation for Deep Learning:
  A Survey. IJCAI Workshop on Time Series.

## Examples

``` r
# Recency-aware augmentation with progressive smoothing
# Load package and example dataset
library(daltoolbox)
library(tspredit)
data(tsd)

# Convert to 10-lag sliding windows and preview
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

# Apply awareness+smooth augmentation and inspect result
augment <- ts_aug_awaresmooth()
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
