# Random Forest

Create a time series prediction object that uses Random Forest
regression on sliding-window inputs.

It wraps the `randomForest` package to fit an ensemble of decision
trees.

## Usage

``` r
ts_rf(
  preprocess = NA,
  input_size = NA,
  input_map = ts_lagmap(),
  nodesize = 1,
  ntree = 100,
  mtry = NULL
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

- nodesize:

  Integer. Minimum terminal node size.

- ntree:

  Integer. Number of trees in the forest.

- mtry:

  Integer. Number of variables randomly sampled at each split.

## Value

A `ts_rf` object (S3) inheriting from `ts_regsw`.

## Details

Random Forests reduce variance by averaging many decorrelated trees. For
tabular sliding-window features, they can capture nonlinearities and
interactions without heavy feature engineering. Consider normalizing
inputs for comparability across windows and tuning `mtry`, `ntree`, and
`nodesize`. In recursive multi-step forecasting, very small forests can
be unstable, so the default uses a moderately larger ensemble.

## References

- L. Breiman (2001). Random forests. Machine Learning, 45(1), 5–32.

## Examples

``` r
# Example: sliding-window Random Forest
# Load tools and data
library(daltoolbox)
library(tspredit)
data(tsd)

# Turn series into 10-lag windows and preview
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

# Train/test split and (X, y) projection
samp <- ts_sample(ts, test_size = 5)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

# Define Random Forest and fit
model <- ts_rf(ts_norm_gminmax(), input_size = 9,
  nodesize = 1, ntree = 100)
model <- daltoolbox::fit(model, x = io_train$input, y = io_train$output)

# Forecast multiple steps and assess error
prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
prediction <- as.vector(prediction)
output <- as.vector(io_test$output)

ev_test <- daltoolbox::evaluate(model, output, prediction)
ev_test
#> $values
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $prediction
#> [1]  0.41546854  0.18818062  0.03568181 -0.12860447 -0.33426722
#> 
#> $smape
#> [1] 0.6833485
#> 
#> $mse
#> [1] 0.01858891
#> 
#> $R2
#> [1] 0.8394467
#> 
#> $metrics
#>          mse     smape        R2
#> 1 0.01858891 0.6833485 0.8394467
#> 
```
