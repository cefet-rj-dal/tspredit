# EUNITE Competition – Unified Daily Multivariate Electrical Load Dataset

Unified daily multivariate time series from the EUNITE 2001 electrical
load forecasting competition. Data Type: Electrical load and
meteorological/calendar covariates. Category: Benchmark. Observations:
761 days (730 train covering 1997–1998 + 31 test covering January 1999).

## Usage

``` r
data(EUNITE)
```

## Format

A data frame with 761 rows (30 rows in the embedded miniature) and 6
columns:

- load_max:

  Daily maximum electrical load (official competition target).

- load_mean:

  Daily mean electrical load across the 48 half-hourly intervals.

- temperature:

  Average daily temperature aligned to 1997–1999.

- weekday:

  Integer day-of-week indicator (1 = Sunday, ..., 7 = Saturday).

- holiday:

  Binary holiday indicator (1 = holiday, 0 = regular day).

- split:

  Official partition (`"train"` or `"test"`).

## Source

EUNITE Competition 2001 dataset.

## Details

Consolidates the original EUNITE half-hourly loads, daily temperature,
and calendar regressors into a single daily multivariate table suitable
for
[`ts_arimax()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_arimax.md),
[`ts_lm_mv()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_lm_mv.md),
[`ts_var()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_var.md),
and
[`ts_regsw_mv()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_regsw_mv.md).

## References

Chen, B.-J., Chang, M.-W., & Lin, C.-J. (2004). *Load forecasting using
support vector machines: a study on EUNITE competition 2001*. IEEE
Transactions on Power Systems, 19(4), 1821-1830.

## Examples

``` r
data(EUNITE)
# EUNITE <- loadfulldata(EUNITE)
head(EUNITE)
#>   load_max load_mean temperature weekday holiday split
#> 1      797  681.5625        -7.6       4       1 train
#> 2      777  714.4375        -6.3       5       0 train
#> 3      797  729.5417        -3.0       6       0 train
#> 4      757  687.5833         0.7       7       0 train
#> 5      707  648.5208        -1.9       1       0 train
#> 6      730  654.5625        -6.0       2       1 train
ts.plot(EUNITE$load_max, ylab = "Peak Load (MW)", xlab = "Day",
        main = "EUNITE: Daily Maximum Load")
```
