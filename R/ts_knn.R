#'@title KNN Time Series Prediction
#'@description Create a prediction object that uses the
#' K-Nearest Neighbors regression for time series via sliding windows.
#'
#'@details KNN regression predicts a value as the average (or weighted average)
#' of the outputs of the k most similar windows in the training set. Similarity
#' is computed in the feature space induced by lagged inputs. Consider
#' normalization for distance-based methods.
#'
#'@param preprocess Normalization preprocessor (e.g., `ts_norm_gminmax()`).
#'@param input_size Integer. Number of lagged inputs.
#'@param input_map Lag-selection strategy object created by `ts_lagmap()`.
#'@param k Integer. Number of neighbors.
#'@return A `ts_knn` object (S3) inheriting from `ts_regsw`.
#'
#'@references
#' - T. M. Cover and P. E. Hart (1967). Nearest neighbor pattern classification.
#'   IEEE Transactions on Information Theory, 13(1), 21–27.
#'@examples
#'# Example: distance-based regression on sliding windows
#' # Load tools and example series
#' library(daltoolbox)
#' library(tspredit)
#' data(tsd)
#'
#' # Build 10-lag windows and preview a few rows
#' ts <- ts_data(tsd$y, 10)
#' ts_head(ts, 3)
#'
#' # Split end of series as test and project (X, y)
#' samp <- ts_sample(ts, test_size = 5)
#' io_train <- ts_projection(samp$train)
#' io_test <- ts_projection(samp$test)
#'
#' # Define KNN regressor and fit (distance-based; normalization recommended)
#' model <- ts_knn(ts_norm_gminmax(), input_size = 4, input_map = ts_lagmap("pacf"), k = 3)
#' model <- daltoolbox::fit(model, x = io_train$input, y = io_train$output)
#'
#' # Predict multiple steps ahead and evaluate
#' prediction <- predict(model, x = io_test$input[1,], steps_ahead = 5)
#' prediction <- as.vector(prediction)
#' output <- as.vector(io_test$output)
#'
#' ev_test <- daltoolbox::evaluate(model, output, prediction)
#' ev_test
#'@export
ts_knn <- function(preprocess = NA, input_size = NA, input_map = ts_lagmap(), k = NA) {
  obj <- ts_regsw(preprocess, input_size, input_map)
  if (is.na(k))
    k <- input_size/3
  obj$k <- k

  class(obj) <- append("ts_knn", class(obj))
  return(obj)
}

#'@importFrom FNN knn.reg
#'@importFrom daltoolbox adjust_data.frame
#'@exportS3Method do_fit ts_knn
#'@inheritParams do_fit
#'@return A fitted `ts_knn` object storing training data for prediction.
#'@noRd
do_fit.ts_knn <- function(obj, x, y) {
  # Ensure inputs/targets are data.frames for FNN API
  x <- adjust_data.frame(x)
  y <- adjust_data.frame(y)

  # Store training data for lazy KNN predictions
  k <- if (is.null(obj$k) || is.na(obj$k)) max(1L, as.integer(obj$input_size / 3)) else obj$k
  obj$model <- list(x=x, y=y, k=k)

  return(obj)
}

#'@importFrom FNN knn.reg
#'@importFrom daltoolbox adjust_data.frame
#'@exportS3Method do_predict ts_knn
#'@inheritParams do_predict
#'@return Numeric vector with predictions.
#'@noRd
do_predict.ts_knn <- function(obj, x) {
  #develop from FNN https://daviddalpiaz.github.io/r4sl/knn-reg.html
  x <- adjust_data.frame(x)
  y_vec <- if (is.data.frame(obj$model$y)) as.numeric(obj$model$y[[1]]) else as.numeric(obj$model$y)
  prediction <- FNN::knn.reg(train = obj$model$x, test = x, y = y_vec, k = obj$model$k)
  prediction <- prediction$pred
  return(prediction)
}
