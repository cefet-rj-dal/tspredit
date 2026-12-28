# Divisive Admissibility Test

Check whether a causal prefix is strictly positive and stays bounded
away from zero relative to its median magnitude, so the divisive gear
`"D"` is numerically safe.

## Usage

``` r
an_admissible(series, holdout = 0L, rel_floor = 0.05)
```

## Arguments

- series:

  Numeric vector. One-dimensional time series.

- holdout:

  Integer. Tail length trimmed before testing (default `0L`).

- rel_floor:

  Numeric. Minimum ratio to median absolute level (default `0.05`).

## Value

Logical scalar.

## References

Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G.
L., Mattoso, M. (2010). Adaptive Normalization: A novel data
normalization approach for non-stationary time series. Proceedings of
the International Joint Conference on Neural Networks (IJCNN).
doi:10.1109/IJCNN.2010.5596746

## Examples

``` r
library(tspredit)
an_admissible(seq(1, 5, length.out = 20))
#> [1] TRUE
an_admissible(c(1, -2, 3))
#> [1] FALSE
```
