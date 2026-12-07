# Plot series

Line plot for one or more series over a common x index.

## Usage

``` r
plot_series(data, label_x = "", label_y = "", colors = NULL)
```

## Arguments

- data:

  data.frame with x in the first column and series in remaining columns

- label_x:

  x-axis label

- label_y:

  y-axis label

- colors:

  optional vector of colors for series

## Value

returns a ggplot2::ggplot graphic

## Details

Expects a data.frame where the first column is the x index and remaining
columns are numeric series. Points and lines are drawn per series;
supply `colors` to override the palette.

## References

Cleveland, W. S. (1985). The Elements of Graphing Data. Wadsworth.
Wickham, H. (2016). ggplot2: Elegant Graphics for Data Analysis.
Springer.

## Examples

``` r
x <- seq(0, 10, 0.25)
data <- data.frame(x, sin=sin(x))
head(data)
#>      x       sin
#> 1 0.00 0.0000000
#> 2 0.25 0.2474040
#> 3 0.50 0.4794255
#> 4 0.75 0.6816388
#> 5 1.00 0.8414710
#> 6 1.25 0.9489846

grf <- plot_series(data, colors=c("red"))
plot(grf)
```
