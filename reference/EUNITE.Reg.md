# EUNITE Competition – Regressors for Load Forecasting

Daily holiday and weekday indicators used as regressors in the EUNITE
load forecasting competition. Data Type: Categorical indicators.
Category: Benchmark. Observations: 730 (1997–1998). This dataset
provides binary holiday flags and weekday identifiers to support the
prediction of daily maximum electrical loads. It complements the
datasets
[`EUNITE.Loads`](https://cefet-rj-dal.github.io/tspredit/reference/EUNITE.Loads.md)
and
[`EUNITE.Temp`](https://cefet-rj-dal.github.io/tspredit/reference/EUNITE.Temp.md).
A test set with corresponding regressors for January 1999 is available.

## Usage

``` r
data(EUNITE.Reg)
```

## Format

A data frame with 730 rows and 3 columns:

- Holiday:

  Binary indicator (1 = holiday, 0 = regular day).

- Weekday:

  Integer encoding (1 = Sunday, ..., 7 = Saturday).

- split:

  Split into train and test

## Source

EUNITE Competition 2001 dataset (original competition website currently
unavailable).

## Details

Regressors complement the load profiles by providing daily-level
covariates (e.g., holidays and weekdays), which are known to improve
forecast accuracy when used with temperature.

## References

Chen, B.-J., Chang, M.-W., & Lin, C.-J. (2004). *Load forecasting using
support vector machines: a study on EUNITE competition 2001*. IEEE
Transactions on Power Systems, 19(4), 1821-1830.

## Examples

``` r
# Load EUNITE regressors
data(EUNITE.Reg)
# EUNITE.Reg <- loadfulldata(EUNITE.Reg)

# Peek at the first rows
head(EUNITE.Reg)
#>   Holiday Weekday split
#> 1       1       4 train
#> 2       0       5 train
#> 3       0       6 train
#> 4       0       7 train
#> 5       0       1 train
#> 6       1       2 train
```
