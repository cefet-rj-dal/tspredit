# MLP

Create a time series prediction object based on a Multilayer Perceptron
(MLP) regressor.

It wraps the `nnet` package to train a single-hidden-layer neural
network on sliding-window inputs. Use `ts_regsw` utilities to project
inputs/outputs.

## Usage

``` r
ts_mlp(
  preprocess = NA,
  input_size = NA,
  input_map = ts_lagmap(),
  size = NA,
  decay = 0.01,
  maxit = 1000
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

- size:

  Integer. Number of hidden neurons.

- decay:

  Numeric. L2 weight decay (regularization) parameter.

- maxit:

  Integer. Maximum number of training iterations.

## Value

A `ts_mlp` object (S3) inheriting from `ts_regsw`.

## Details

The MLP is a universal function approximator capable of learning
non-linear mappings from lagged inputs to next-step values. For
stability, consider normalizing inputs (e.g.,
[`ts_norm_gminmax()`](https://cefet-rj-dal.github.io/tspredit/reference/ts_norm_gminmax.md)).
Hidden size and weight decay control capacity and regularization
respectively.

## References

- D. E. Rumelhart, G. E. Hinton, and R. J. Williams (1986). Learning
  representations by back-propagating errors. Nature 323, 533–536.

- W. N. Venables and B. D. Ripley (2002). Modern Applied Statistics
  with S. Fourth Edition. Springer. (for the `nnet` package)

## Examples

``` r
# Example: MLP on sliding windows with min–max normalization
# Load package and dataset
library(daltoolbox)
library(tspredit)
data(tsd)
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

# Prepare projection (X, y)
samp <- ts_sample(ts, test_size = 5)
io_train <- ts_projection(samp$train)
io_test <- ts_projection(samp$test)

# Define and fit the MLP
imap <- ts_lagmap("even")
model <- ts_mlp(ts_norm_gminmax(), input_size = 4, input_map = imap,
 size = 4, decay = 0)
model <- daltoolbox::fit(model, x=io_train$input, y=io_train$output)

# Predict 5 steps ahead
prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
prediction <- as.vector(prediction)
output <- as.vector(io_test$output)

# Evaluate
ev_test <- daltoolbox::evaluate(model, output, prediction)
ev_test
#> $values
#> [1]  0.41211849  0.17388949 -0.07515112 -0.31951919 -0.54402111
#> 
#> $prediction
#> [1]  0.41551111  0.17693114 -0.07537757 -0.32372457 -0.54884551
#> 
#> $smape
#> [1] 0.01009035
#> 
#> $mse
#> [1] 1.235457e-05
#> 
#> $R2
#> [1] 0.9998933
#> 
#> $metrics
#>            mse      smape        R2
#> 1 1.235457e-05 0.01009035 0.9998933
#> 
```
