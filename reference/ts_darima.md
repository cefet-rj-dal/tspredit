# DARIMA

Create a delegated-differencing ARIMA-like regressor for the
sliding-window workflow of `tspredit`.

## Usage

``` r
ts_darima(
  preprocess = ts_norm_none(),
  input_size = NA,
  input_map = ts_lagmap(),
  intercept = TRUE
)
```

## Arguments

- preprocess:

  Preprocessing object. This is where delegated differencing and
  adaptive normalization usually live. Defaults to
  [`ts_norm_none()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_none.md).

- input_size:

  Integer. Number of lagged inputs used by the model.

- input_map:

  Lag-selection strategy object created by
  [`ts_lagmap()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_lagmap.md).

- intercept:

  Logical. Whether to include an intercept in the linear model fitted
  over the lagged inputs.

## Value

A `ts_darima` object inheriting from `ts_regsw`.

## Details

`ts_darima()` is a univariate model in the `ts_regsw` lineage. It was
designed as an elegant `tspredit` adaptation of classical ARIMA ideas to
the supervised sliding-window world already used by the package.

The key design decision is that the integration component is delegated
to the preprocessing pipeline rather than embedded inside the model
itself. In practice, this means that:

- autoregressive structure is learned directly from lagged windows

- the `d` of the ARIMA logic is handled by preprocessors such as
  [`ts_norm_diff()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_diff.md)
  or
  [`ts_norm_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_an.md)

- multi-step forecasting reuses the standard recursive engine of
  `ts_regsw`

This keeps the model computationally light and naturally compatible with
the target-centered multivariate workflow, where each endogenous
auxiliary variable may need its own univariate learner.

`ts_darima()` is therefore best understood as a `tspredit` adaptation,
inspired by ARIMA but intentionally expressed in the package's own
object-oriented pipeline.

In particular, the class is meant to be read together with the package's
preprocessing abstractions:

- use
  [`ts_norm_none()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_none.md)
  when no integration-like step is desired

- use
  [`ts_norm_diff()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_diff.md)
  when first differencing should be delegated to the pipeline

- use
  [`ts_norm_an()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_an.md)
  when an adaptive normalization view is preferred

## References

- Box GEP, Jenkins GM, Reinsel GC, Ljung GM (2015). Time Series
  Analysis: Forecasting and Control. Wiley.

- Hyndman RJ, Athanasopoulos G (2021). Forecasting: Principles and
  Practice. Third Edition. OTexts. https://otexts.com/fpp3/

- Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G.,
  Pappa, G. L., Mattoso, M. (2010). Adaptive Normalization: A novel data
  normalization approach for non-stationary time series. IJCNN.
  doi:10.1109/IJCNN.2010.5596746

## Examples

``` r
data(tsd)

ts <- ts_data(tsd$y, 8)
samp <- ts_sample(ts, test_size = 5)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

model <- ts_darima(ts_norm_diff(), input_size = 5)
model <- daltoolbox::fit(model, io_train$input, io_train$output)

prediction <- predict(model, io_test$input[1, ], steps_ahead = 5)
prediction
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
```
