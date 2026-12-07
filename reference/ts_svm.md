# SVM

Create a time series prediction object that uses Support Vector
Regression (SVR) on sliding-window inputs.

It wraps the `e1071` package to fit epsilon-insensitive regression with
linear, radial, polynomial, or sigmoid kernels.

## Usage

``` r
ts_svm(
  preprocess = NA,
  input_size = NA,
  input_map = ts_lagmap(),
  kernel = c("radial", "linear", "polynomial", "sigmoid"),
  epsilon = 0,
  cost = 10
)
```

## Arguments

- preprocess:

  Normalization preprocessor (e.g.,
  [`ts_norm_gminmax()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_gminmax.md)).

- input_size:

  Integer. Number of lagged inputs used by the model.

- input_map:

  Lag-selection strategy object created by
  [`ts_lagmap()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_lagmap.md).

- kernel:

  Character. One of 'linear', 'radial', 'polynomial', 'sigmoid'.

- epsilon:

  Numeric. Epsilon-insensitive loss width.

- cost:

  Numeric. Regularization parameter controlling margin violations.

## Value

A `ts_svm` object (S3) inheriting from `ts_regsw`.

## Details

SVR aims to find a function with at most epsilon deviation from each
training point while being as flat as possible. The `cost` parameter
controls the trade-off between margin width and violations; `epsilon`
controls the insensitivity tube width. RBF kernels often work well for
nonlinear series; tune `cost`, `epsilon`, and kernel hyperparameters.

## References

- C. Cortes and V. Vapnik (1995). Support-Vector Networks. Machine
  Learning, 20, 273–297.

## Examples

``` r
# Example: SVR with min–max normalization
# Load package and dataset
library(daltoolbox)
library(tspredit)
data(tsd)

# Create sliding windows and preview
ts <- ts_data(tsd$y, 10)
ts_head(ts, 3)
#>             t9        t8        t7        t6        t5        t4        t3
#> [1,] 0.0000000 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950
#> [2,] 0.2474040 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859
#> [3,] 0.4794255 0.6816388 0.8414710 0.9489846 0.9974950 0.9839859 0.9092974
#>             t2        t1        t0
#> [1,] 0.9839859 0.9092974 0.7780732
#> [2,] 0.9092974 0.7780732 0.5984721
#> [3,] 0.7780732 0.5984721 0.3816610

# Temporal split and (X, y) projection
samp <- ts_sample(ts, test_size = 5)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

# Define SVM regressor and fit to training data
model <- ts_svm(
  ts_norm_gminmax(),
  input_size = 4,
  input_map = ts_lagmap("seasonal", seasonality = 4)
)
model <- daltoolbox::fit(model, x = io_train$input, y = io_train$output)

# Multi-step forecast and evaluation
prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
prediction <- as.vector(prediction)
output <- as.vector(io_test$output)

ev_test <- daltoolbox::evaluate(model, output, prediction)
ev_test
#> $values
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $prediction
#> [1]  0.41203495  0.17357973 -0.07537384 -0.31945247 -0.54399857
#> 
#> $smape
#> [1] 0.001039026
#> 
#> $mse
#> [1] 3.14976e-08
#> 
#> $R2
#> [1] 0.9999997
#> 
#> $metrics
#>           mse       smape        R2
#> 1 3.14976e-08 0.001039026 0.9999997
#> 
```
