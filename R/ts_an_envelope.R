#' @title Causal Output Envelope for Adaptive Normalization
#' @description
#' Compute empirical causal horizon bounds from observed historical changes and
#' clip post-inversion forecasts onto that interval.
#'
#' @details
#' At a forecast origin \eqn{t} and horizon \eqn{h}, the admissible output is
#' \eqn{y_t + [\min(d), \max(d)]}, where \eqn{d = y_{s+h} - y_s} ranges over
#' all observed historical \eqn{h}-step changes (\eqn{s + h \le t}). Projecting
#' a forecast onto this interval bounds post-inversion extrapolation using only
#' observed information. It does not fit a forecasting model and does not claim
#' nominal prediction-interval coverage. Apply it after inverse normalization,
#' in the original units of the series.
#'
#' @param history Numeric vector. Causal observed series up to the forecast
#'   origin (must be finite and one-dimensional).
#' @param horizon Integer. Forecast horizon in steps; must satisfy
#'   `1 <= horizon < length(history)`.
#' @return For `an_envelope_bounds()`, a named numeric vector `c(lower = ..., upper = ...)`.
#'   For `apply_an_envelope()`, the clipped forecast with the same length as `prediction`.
#'
#' @references
#' Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G. L.,
#' Mattoso, M. (2010). Adaptive Normalization: A novel data normalization
#' approach for non-stationary time series. Proceedings of the International
#' Joint Conference on Neural Networks (IJCNN). doi:10.1109/IJCNN.2010.5596746
#'
#' @examples
#' library(tspredit)
#' data(tsd)
#' bounds <- an_envelope_bounds(tsd$y[1:30], horizon = 3)
#' bounds
#' apply_an_envelope(c(-10, 0.2, 10), tsd$y[1:30], horizon = 3)
#' @export
an_envelope_bounds <- function(history, horizon) {
  values <- as.numeric(history)
  if (!is.null(dim(history)) || length(values) == 0L || !all(is.finite(values))) {
    stop("history must be a finite one-dimensional series")
  }
  if (!is.numeric(horizon) || length(horizon) != 1L || is.logical(horizon) ||
      !is.finite(horizon) || horizon != as.integer(horizon)) {
    stop("horizon must be an integer smaller than history")
  }
  h <- as.integer(horizon)
  n <- length(values)
  if (h < 1L || h >= n) {
    stop("horizon must be an integer smaller than history")
  }
  changes <- values[(h + 1L):n] - values[1L:(n - h)]
  lower <- values[n] + min(changes)
  upper <- values[n] + max(changes)
  if (!is.finite(lower) || !is.finite(upper) || lower > upper) {
    stop("invalid historical envelope")
  }
  c(lower = lower, upper = upper)
}

#' @rdname an_envelope_bounds
#' @param prediction Numeric scalar or vector of inverted forecasts to clip.
#' @export
apply_an_envelope <- function(prediction, history, horizon) {
  bounds <- an_envelope_bounds(history, horizon)
  values <- as.numeric(prediction)
  if (!all(is.finite(values))) {
    stop("prediction must be finite")
  }
  pmin(pmax(values, bounds[["lower"]]), bounds[["upper"]])
}
