# Time series for forecasting examples

A synthetic univariate time series used throughout the introductory
`tspredit` examples.

- `x`: regular time index from 0 to 10.

- `y`: smooth sine-based signal used as the forecasting target.

## Usage

``` r
data(tsd)
```

## Format

A data frame with 100 rows and 2 columns:

- x:

  Numeric time index.

- y:

  Numeric response series used in forecasting demonstrations.

## Source

Generated for package documentation and examples.

## Details

`tsd` is the smallest dataset distributed with `tspredit` and acts as
the didactic entry point for the package. It is intentionally simple so
the reader can focus on the mechanics of sliding windows, train/test
splitting, preprocessing, and prediction workflows before moving to
larger benchmark collections documented in `R/tspredbench.R`, including
`EUNITE.Loads`, `EUNITE.Reg`, `EUNITE.Temp`, `ipeadata.d`, `ipeadata.m`,
`NN3`, `NN5`, `CATS`, `SantaFe.A`, `SantaFe.D`, `bioenergy`, `climate`,
`emissions`, `fertilizers`, `gdp`, `m1`, `m3`, `m4`, `pesticides`, and
`stocks`.

## Examples

``` r
# Load dataset and inspect the first rows
data(tsd)
head(tsd)
#>      x         y
#> 1 0.00 0.0000000
#> 2 0.25 0.2474040
#> 3 0.50 0.4794255
#> 4 0.75 0.6816388
#> 5 1.00 0.8414710
#> 6 1.25 0.9489846

# Plot the target series used in the examples
ts.plot(tsd$y, ylab = "Value", xlab = "Index", main = "Synthetic example series")
```
