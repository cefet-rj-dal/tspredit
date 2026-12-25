# Time Series Tune

Create a `ts_tune` object for hyperparameter tuning of a time series
model.

Sets up a cross-validated search over hyperparameter ranges and input
sizes for a base model. Results include the evaluated configurations and
the selected best configuration.

## Usage

``` r
ts_tune(input_size, base_model, folds = 10, ranges = NULL)
```

## Arguments

- input_size:

  Integer vector. Candidate input window sizes.

- base_model:

  Base model object to tune (e.g.,
  [`ts_mlp()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_mlp.md)).

- folds:

  Integer. Number of cross-validation folds.

- ranges:

  Named list of hyperparameter ranges to explore.

## Value

A `ts_tune` object.

## References

- R. Kohavi (1995). A study of cross-validation and bootstrap for
  accuracy estimation and model selection. IJCAI.

- Salles, R., Pacitti, E., Bezerra, E., Marques, C., Pacheco, C.,
  Oliveira, C., Porto, F., Ogasawara, E. (2023). TSPredIT: Integrated
  Tuning of Data Preprocessing and Time Series Prediction Models.
  Lecture Notes in Computer Science.

## Examples

``` r
# Example: grid search over input_size and ELM hyperparameters
# Load library and example data
library(daltoolbox)
library(tspredit)
data(tsd)

# Prepare 10-lag windows and split into train/test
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
samp <- ts_sample(ts, test_size = 5)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

# Define tuning: vary input_size and ELM hyperparameters (nhid, actfun)
tune <- ts_tune(
  input_size = 3:5,
  base_model = ts_elm(ts_norm_gminmax()),
  ranges = list(nhid = 1:5, actfun = c('purelin'))
)

# Run CV-based search and get the best fitted model
model <- daltoolbox::fit(tune, x = io_train$input, y = io_train$output)

# Forecast and evaluate on the held-out horizon
prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
prediction <- as.vector(prediction)
output <- as.vector(io_test$output)

ev_test <- daltoolbox::evaluate(model, output, prediction)
ev_test
#> $values
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $prediction
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $smape
#> [1] 2.985638e-13
#> 
#> $mse
#> [1] 7.878358e-27
#> 
#> $R2
#> [1] 1
#> 
#> $metrics
#>            mse        smape R2
#> 1 7.878358e-27 2.985638e-13  1
#> 
```
