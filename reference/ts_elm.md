# ELM

Create a time series prediction object that uses Extreme Learning
Machine (ELM) regression.

It wraps the `elmNNRcpp` package to train single-hidden-layer networks
with randomly initialized hidden weights and closed-form output weights.

## Usage

``` r
ts_elm(
  preprocess = NA,
  input_size = NA,
  input_map = ts_lagmap(),
  nhid = NA,
  actfun = "purelin"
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

- nhid:

  Integer. Hidden layer size.

- actfun:

  Character. One of 'sig', 'radbas', 'tribas', 'relu', 'purelin'.

## Value

A `ts_elm` object (S3) inheriting from `ts_regsw`.

## Details

ELMs are efficient to train and can perform well with appropriate hidden
size and activation choice. Consider normalizing inputs and tuning
`nhid` and the activation function.

## References

- G.-B. Huang, Q.-Y. Zhu, and C.-K. Siew (2006). Extreme Learning
  Machine: Theory and Applications. Neurocomputing, 70(1–3), 489–501.

## Examples

``` r
# Example: ELM with sliding-window inputs
# Load package and toy dataset
library(daltoolbox)
library(tspredit)
data(tsd)

# Create sliding windows of length 10 (t9 ... t0)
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

# Split last 5 rows as test set
samp <- ts_sample(ts, test_size = 5)
# Project to inputs (X) and outputs (y)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

# Define ELM with global min-max normalization and fit
imap <- ts_lagmap("acf")
model <- ts_elm(ts_norm_gminmax(), input_size = 4, input_map = imap,
  nhid = 3, actfun = "purelin")
model <- daltoolbox::fit(model, x = io_train$input, y = io_train$output)

# Forecast 5 steps ahead starting from the last known window
prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
prediction <- as.vector(prediction)
output <- as.vector(io_test$output)

# Evaluate forecast error on the test horizon
ev_test <- daltoolbox::evaluate(model, output, prediction)
ev_test
#> $values
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $prediction
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $smape
#> [1] 1.665947e-12
#> 
#> $mse
#> [1] 2.244117e-25
#> 
#> $R2
#> [1] 1
#> 
#> $metrics
#>            mse        smape R2
#> 1 2.244117e-25 1.665947e-12  1
#> 
```
