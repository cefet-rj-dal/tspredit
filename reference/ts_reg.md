# TSReg

Base class for time series regression models that operate directly on
time series (non-sliding-window specialization).

## Usage

``` r
ts_reg()
```

## Value

A `ts_reg` object (S3) to be extended by concrete models.

## Details

This class is intended to be subclassed by modeling backends that do not
require the sliding-window interface. Methods such as
[`fit()`](https://rdrr.io/pkg/daltoolbox/man/fit.html),
[`predict()`](https://rdrr.io/r/stats/predict.html), and
[`evaluate()`](https://rdrr.io/pkg/daltoolbox/man/evaluate.html)
dispatch on this class.

## Examples

``` r
# Abstract base class — instantiate concrete subclasses instead
# Examples: ts_mlp(), ts_rf(), ts_svm(), ts_arima()
```
