# Fit Time Series Model

Generic for fitting a time series model. Descendants should implement
`do_fit.<class>`.

## Usage

``` r
do_fit(obj, x, y = NULL)
```

## Arguments

- obj:

  Model object to be fitted.

- x:

  Matrix or data.frame with input features.

- y:

  Vector or matrix with target values.

## Value

A fitted object (same class as `obj`).
