# Predict Time Series Model

Generic for predicting with a fitted time series model. Descendants
should implement `do_predict.<class>`.

## Usage

``` r
do_predict(obj, x)
```

## Arguments

- obj:

  Fitted model object.

- x:

  Matrix or data.frame with input features to predict.

## Value

Numeric vector with predicted values.
