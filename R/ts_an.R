#' @title AN-shift: Causal Horizon-Aware Adaptive Normalization
#' @description
#' Experiment-line entry point for adaptive normalization. Selects one of three
#' discrete adaptive gears (`"S"`, `"L"`, or `"D"`) causally during `fit()` and
#' exposes the standard `fit()` / `transform()` / `inverse_transform()`
#' contract, with successor-margin calibration (`margin = 0.1`) and causal
#' one-step output clamping (`envelope = TRUE`) enabled by default.
#'
#' @details
#' AN-shift treats the choice of adaptive operator as a discrete gear selected
#' causally during `fit(data)`:
#'
#' - `"S"` (subtract): recenters by the windowed mean without scale division;
#'   the safe additive gear for short horizons and homoscedastic series.
#' - `"L"` (lastvalue): centers on the last observation and scales by the MAD
#'   of recent first differences (`softdivide` / `diff_mad`, `lambda = 0`); the
#'   long-horizon gear where the last value is the best causal anchor.
#' - `"D"` (soft divide): variance-stabilizing `"stab"` operator forced to its
#'   multiplicative corner (`stab_pi = 1`), i.e., a saturating divide that stays
#'   finite near zero; engaged only at short horizons when the series is
#'   admissible (`an_admissible()`) and confidently multiplicative
#'   (`variance_exponent()`).
#'
#' During `fit(data)`, the causal 1-D training series is reconstructed from the
#' sliding-window matrix `data`, the gear is selected via `choose_gear()`
#' (unless forced via `gear`), and an underlying `ts_norm_an()` instance is
#' fitted with `margin` and `envelope`.
#'
#' @param horizon Integer. Target forecast horizon regime in steps (default `1L`).
#' @param m Integer. Trailing window width for the gear and the variance-exponent
#'   estimator (default `7L`).
#' @param margin Numeric. Successor-margin fraction in `[0, 0.5)` (default `0.1`).
#' @param envelope Logical. When `TRUE` (default), clamp inverted forecasts
#'   (`x`-path of `inverse_transform()`) onto the causal one-step historical
#'   change envelope learned at `fit()` time.
#' @param gear Character or `NULL`. Force `"S"`, `"L"`, or `"D"` and skip
#'   automatic selection during `fit()` (default `NULL`).
#' @param confidence Numeric. Lower-bound threshold on `pi_hat - se` for `"D"`
#'   (default `1.0`).
#' @param divide_max_horizon Integer. Largest horizon that may engage `"D"`
#'   (default `1L`).
#' @param outliers Optional outlier mitigator for the gear (default `NULL`).
#' @param epsilon Numeric. Numerical floor preventing division by zero
#'   (default `1e-8`).
#' @param random_state Integer. Seed for the variance-exponent bootstrap
#'   (default `1L`).
#' @return A `ts_an` object inheriting from `dal_transform`.
#'
#' @references
#' Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G. L.,
#' Mattoso, M. (2010). Adaptive Normalization: A novel data normalization
#' approach for non-stationary time series. Proceedings of the International
#' Joint Conference on Neural Networks (IJCNN). doi:10.1109/IJCNN.2010.5596746
#'
#' Taylor, L. R. (1961). Aggregation, variance and the mean. Nature, 189,
#' 732-735. doi:10.1038/189732a0
#'
#' Efron, B., Tibshirani, R. J. (1993). An Introduction to the Bootstrap.
#' Chapman & Hall/CRC.
#'
#' @examples
#' library(daltoolbox)
#' library(tspredit)
#' data(tsd)
#'
#' w <- ts_data(tsd$y, 10)
#' preproc <- daltoolbox::fit(ts_an(), w)
#' preproc$gear
#' wt <- transform(preproc, w)
#' ts_head(wt, 3)
#' @importFrom daltoolbox dal_transform
#' @export
ts_an <- function(
  horizon = 1L,
  m = 7L,
  margin = 0.1,
  envelope = TRUE,
  gear = NULL,
  confidence = 1.0,
  divide_max_horizon = 1L,
  outliers = NULL,
  epsilon = 1e-8,
  random_state = 1L
) {
  if (!is.null(gear) && !(gear %in% c("S", "L", "D"))) {
    stop("gear must be 'S', 'L', or 'D'.")
  }
  if (!is.numeric(margin) || length(margin) != 1L || margin < 0 || margin >= 0.5) {
    stop("margin must be in [0, 0.5).")
  }
  obj <- dal_transform()
  obj$horizon <- as.integer(horizon)
  obj$m <- as.integer(m)
  obj$margin <- as.numeric(margin)
  obj$envelope <- isTRUE(envelope)
  obj$fixed_gear <- gear
  obj$gear <- gear
  obj$confidence <- as.numeric(confidence)
  obj$divide_max_horizon <- as.integer(divide_max_horizon)
  obj$outliers <- outliers
  obj$epsilon <- as.numeric(epsilon)
  obj$random_state <- as.integer(random_state)
  obj$pi_hat <- NULL
  obj$se <- NULL
  obj$admissible <- NULL
  obj$prep <- NULL
  class(obj) <- append("ts_an", class(obj))
  obj
}

an_gear_builder <- function(obj, gear) {
  if (gear == "S") {
    return(ts_norm_an(
      outliers = obj$outliers, nw = obj$m, average = "mean",
      operation = "subtract", scale = "sd", lambda = 1,
      margin = obj$margin, envelope = obj$envelope, epsilon = obj$epsilon
    ))
  }
  if (gear == "L") {
    return(ts_norm_an(
      outliers = obj$outliers, nw = 1L, average = "last",
      operation = "softdivide", scale = "diff_mad", lambda = 0,
      margin = obj$margin, envelope = obj$envelope, epsilon = obj$epsilon
    ))
  }
  if (gear == "D") {
    return(ts_norm_an(
      outliers = obj$outliers, nw = obj$m, average = "mean",
      operation = "stab", stab_pi = 1.0, scale = "sd", lambda = 1,
      margin = obj$margin, envelope = obj$envelope, epsilon = obj$epsilon
    ))
  }
  stop("gear must be 'S', 'L', or 'D'.")
}

#' @exportS3Method fit ts_an
fit.ts_an <- function(obj, data, ...) {
  raw_data <- as.matrix(data)
  if (is.null(obj$fixed_gear)) {
    series <- if (nrow(raw_data) == 1L) {
      as.numeric(raw_data[1L, ])
    } else {
      c(as.numeric(raw_data[1L, ]), as.numeric(raw_data[-1L, ncol(raw_data)]))
    }
    ve <- variance_exponent(series, m = obj$m, random_state = obj$random_state)
    obj$pi_hat <- ve[["pi_hat"]]
    obj$se <- ve[["se"]]
    obj$admissible <- an_admissible(series)
    obj$gear <- choose_gear(
      obj$horizon, obj$pi_hat, obj$se, obj$admissible,
      confidence = obj$confidence, divide_max_horizon = obj$divide_max_horizon
    )
  } else {
    obj$gear <- obj$fixed_gear
    obj$pi_hat <- NULL
    obj$se <- NULL
    obj$admissible <- NULL
  }

  prep <- an_gear_builder(obj, obj$gear)
  obj$prep <- daltoolbox::fit(prep, data, ...)
  obj$gmin <- obj$prep$gmin
  obj$gmax <- obj$prep$gmax
  obj$grange <- obj$prep$grange
  obj$min_change <- obj$prep$min_change
  obj$max_change <- obj$prep$max_change
  obj
}

#' @importFrom daltoolbox transform
#' @exportS3Method transform ts_an
transform.ts_an <- function(obj, data, x = NULL, ...) {
  if (is.null(obj$prep)) {
    stop("ts_an must be fitted before calling transform().")
  }
  transform(obj$prep, data, x = x, ...)
}

#' @importFrom daltoolbox inverse_transform
#' @exportS3Method inverse_transform ts_an
inverse_transform.ts_an <- function(obj, data, x = NULL, ...) {
  if (is.null(obj$prep)) {
    stop("ts_an must be fitted before calling inverse_transform().")
  }
  inverse_transform(obj$prep, data, x = x, ...)
}

#' @title Causal Variance Exponent
#' @description
#' Estimate the causal variance exponent `pi_hat` and its bootstrap standard
#' error `se` from the log-log slope of squared one-step residuals against
#' squared trailing means.
#'
#' @param series Numeric vector. One-dimensional time series.
#' @param m Integer. Trailing window width (default `7L`).
#' @param n_boot Integer. Number of bootstrap replicates (default `200L`).
#' @param holdout Integer. Tail length trimmed before estimation (default `0L`).
#' @param random_state Integer. Random seed for bootstrap resampling (default `1L`).
#' @return Named numeric vector `c(pi_hat = ..., se = ...)`.
#'
#' @references
#' Taylor, L. R. (1961). Aggregation, variance and the mean. Nature, 189,
#' 732-735. doi:10.1038/189732a0
#'
#' Efron, B., Tibshirani, R. J. (1993). An Introduction to the Bootstrap.
#' Chapman & Hall/CRC.
#'
#' @examples
#' library(tspredit)
#' data(tsd)
#' variance_exponent(tsd$y + 5, m = 7)
#' @export
variance_exponent <- function(series, m = 7L, n_boot = 200L, holdout = 0L, random_state = 1L) {
  s <- as.numeric(series)
  m <- as.integer(m)
  holdout <- as.integer(holdout)
  prefix <- if (holdout > 0L && length(s) > holdout) s[1L:(length(s) - holdout)] else s
  len <- length(prefix)
  if (len <= m) {
    return(c(pi_hat = 0.0, se = 9.9))
  }
  idx_end <- seq.int(m, len - 1L)
  means <- vapply(idx_end, function(e) mean(prefix[max(1L, e - m + 1L):e]), numeric(1L))
  residuals <- prefix[idx_end + 1L] - means
  n <- length(means)
  if (n < 8L) {
    return(c(pi_hat = 0.0, se = 9.9))
  }
  x <- log(means^2 + 1e-12)
  y <- log(residuals^2 + 1e-12)
  slope <- function(ii) {
    xi <- x[ii]
    yi <- y[ii]
    xm <- mean(xi)
    ym <- mean(yi)
    denom <- sum((xi - xm)^2)
    if (denom <= 0) return(0.0)
    sum((xi - xm) * (yi - ym)) / denom
  }
  p_hat <- 2.0 * slope(seq_len(n))
  set.seed(as.integer(random_state))
  boots <- replicate(as.integer(n_boot), slope(sample.int(n, n, replace = TRUE)))
  se <- 2.0 * sqrt(mean((boots - mean(boots, na.rm = TRUE))^2, na.rm = TRUE))
  c(pi_hat = as.numeric(p_hat), se = as.numeric(se))
}

#' @title Divisive Admissibility Test
#' @description
#' Check whether a causal prefix is strictly positive and stays bounded away
#' from zero relative to its median magnitude, so the divisive gear `"D"` is
#' numerically safe.
#'
#' @param series Numeric vector. One-dimensional time series.
#' @param holdout Integer. Tail length trimmed before testing (default `0L`).
#' @param rel_floor Numeric. Minimum ratio to median absolute level (default `0.05`).
#' @return Logical scalar.
#'
#' @references
#' Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G. L.,
#' Mattoso, M. (2010). Adaptive Normalization: A novel data normalization
#' approach for non-stationary time series. Proceedings of the International
#' Joint Conference on Neural Networks (IJCNN). doi:10.1109/IJCNN.2010.5596746
#'
#' @examples
#' library(tspredit)
#' an_admissible(seq(1, 5, length.out = 20))
#' an_admissible(c(1, -2, 3))
#' @export
an_admissible <- function(series, holdout = 0L, rel_floor = 0.05) {
  s <- as.numeric(series)
  holdout <- as.integer(holdout)
  prefix <- if (holdout > 0L && length(s) > holdout) s[1L:(length(s) - holdout)] else s
  med <- stats::median(abs(prefix)) + 1e-12
  isTRUE(all(prefix > 0) && all(abs(prefix) >= rel_floor * med))
}

#' @title Causal Gear Selector for AN-shift
#' @description
#' Select the adaptive normalization gear (`"S"`, `"L"`, or `"D"`) from the
#' horizon regime, variance exponent diagnostics, and admissibility.
#'
#' @param horizon Integer. Forecast horizon regime in steps.
#' @param pi_hat Numeric. Estimated variance exponent.
#' @param se Numeric. Bootstrap standard error of `pi_hat`.
#' @param admissible Logical. Output of `an_admissible()`.
#' @param confidence Numeric. Lower-bound threshold on `pi_hat - se` for `"D"`
#'   (default `1.0`).
#' @param divide_max_horizon Integer. Largest horizon that may engage `"D"`
#'   (default `1L`).
#' @return Character scalar: `"S"`, `"L"`, or `"D"`.
#'
#' @references
#' Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G. L.,
#' Mattoso, M. (2010). Adaptive Normalization: A novel data normalization
#' approach for non-stationary time series. Proceedings of the International
#' Joint Conference on Neural Networks (IJCNN). doi:10.1109/IJCNN.2010.5596746
#'
#' @examples
#' library(tspredit)
#' choose_gear(1, pi_hat = 2.0, se = 0.1, admissible = TRUE)
#' choose_gear(6, pi_hat = 2.0, se = 0.1, admissible = TRUE)
#' @export
choose_gear <- function(horizon, pi_hat, se, admissible, confidence = 1.0, divide_max_horizon = 1L) {
  if (horizon <= divide_max_horizon) {
    if (isTRUE(admissible) && (pi_hat - se) > confidence) {
      return("D")
    }
    return("S")
  }
  "L"
}
