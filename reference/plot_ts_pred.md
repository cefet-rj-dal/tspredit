# Plot time series with predictions

Plot original series plus dashed lines for in-sample adjustment and
optional out-of-sample predictions.

## Usage

``` r
plot_ts_pred(
  x = NULL,
  y,
  yadj,
  ypred = NULL,
  label_x = "",
  label_y = "",
  color = "black",
  color_adjust = "blue",
  color_prediction = "green"
)
```

## Arguments

- x:

  time index (numeric vector) or NULL to use 1:length(y)

- y:

  numeric time series

- yadj:

  fitted/adjusted values for the training window

- ypred:

  optional predicted values after the training window

- label_x:

  x-axis title

- label_y:

  y-axis title

- color:

  color for the original series

- color_adjust:

  color for the adjusted values (dashed)

- color_prediction:

  color for the predictions (dashed)

## Value

returns a ggplot2::ggplot graphic

## Details

`yadj` length defines the training segment; `ypred` (if provided) is
appended after `yadj`.

## References

Hyndman, R. J. and Athanasopoulos, G. (2021). Forecasting: Principles
and Practice (3rd ed.). OTexts. Wickham, H. (2016). ggplot2: Elegant
Graphics for Data Analysis. Springer.

## Examples

``` r
x <- base::seq(0, 10, 0.25)
yvalues <- sin(x) + rnorm(41,0,0.1)
adjust <- sin(x[1:35])
prediction <- sin(x[36:41])
grf <- plot_ts_pred(y=yvalues, yadj=adjust, ypred=prediction)
plot(grf)
```
