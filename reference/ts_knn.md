# KNN Time Series Prediction

Create a prediction object that uses the K-Nearest Neighbors regression
for time series via sliding windows.

## Usage

``` r
ts_knn(preprocess = NA, input_size = NA, input_map = ts_lagmap(), k = NA)
```

## Arguments

- preprocess:

  Normalization preprocessor (e.g.,
  [`ts_norm_gminmax()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_gminmax.md)).

- input_size:

  Integer. Number of lagged inputs.

- input_map:

  Lag-selection strategy object created by
  [`ts_lagmap()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_lagmap.md).

- k:

  Integer. Number of neighbors.

## Value

A `ts_knn` object (S3) inheriting from `ts_regsw`.

## Details

KNN regression predicts a value as the average (or weighted average) of
the outputs of the k most similar windows in the training set.
Similarity is computed in the feature space induced by lagged inputs.
Consider normalization for distance-based methods.

## References

- T. M. Cover and P. E. Hart (1967). Nearest neighbor pattern
  classification. IEEE Transactions on Information Theory, 13(1), 21–27.

## Examples

``` r
# Example: distance-based regression on sliding windows
# Load tools and example series
library(daltoolbox)
library(tspredit)
data(tsd)

# Build 10-lag windows and preview a few rows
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

# Split end of series as test and project (X, y)
samp <- ts_sample(ts, test_size = 5)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

# Define KNN regressor and fit (distance-based; normalization recommended)
model <- ts_knn(ts_norm_gminmax(), input_size = 4, input_map = ts_lagmap("pacf"), k = 3)
model <- daltoolbox::fit(model, x = io_train$input, y = io_train$output)

# Predict multiple steps ahead and evaluate
prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
prediction <- as.vector(prediction)
output <- as.vector(io_test$output)

ev_test <- daltoolbox::evaluate(model, output, prediction)
ev_test
#> $values
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $prediction
#> [1]  0.5349524  0.3737510  0.1381953 -0.1059528 -0.3435132
#> 
#> $smape
#> [1] 0.8890066
#> 
#> $mse
#> [1] 0.0372727
#> 
#> $R2
#> [1] 0.6780737
#> 
#> $metrics
#>         mse     smape        R2
#> 1 0.0372727 0.8890066 0.6780737
#> 
```
