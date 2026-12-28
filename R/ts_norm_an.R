#'@title Adaptive Normalization
#'@description Transform data to a common scale while adapting to changes in
#' distribution over time (optionally over a trailing window).
#'@param outliers Indicate outliers transformation class. NULL can avoid outliers removal.
#'@param nw integer: window size.
#'@param average Character. Adaptive reference statistic: `"mean"`, `"ema"`,
#' or `"last"` (the final observed value of each input window).
#'@param operation Character. Adaptive normalization operator:
#' `"divide"`, `"subtract"`, `"softdivide"`, or `"stab"`.
#'@param scale Character. Local scale estimator used by the hybrid operators:
#' `"sd"`, `"mad"`, `"diff_mad"` (MAD of recent first differences), or `"none"`.
#'@param lambda Numeric. Weight assigned to the adaptive level term inside the
#' hybrid reference scale.
#'@param kappa Numeric. Relative scale floor for `"stab"`, as a fraction of the
#' median local scale; guards the near-zero regime.
#'@param stab_pi Numeric or NULL. Fixed variance exponent for `"stab"` in
#' `[0, 1]`; `NULL` estimates it causally from the training windows.
#'@param margin Numeric. Fraction reserved on each side of the global min-max
#' range in `[0, 0.5)` after folding causal one-step training successors
#' (default `0.1`, mapping known inputs and successors into `[0.1, 0.9]`).
#' Set `0` to disable successor-margin padding.
#'@param envelope Logical. When `TRUE` (default), clamp inverted forecasts
#' (`x`-path of `inverse_transform()`) onto the causal one-step historical
#' change envelope learned at `fit()` time.
#'@param epsilon Numeric. Positive floor used to stabilize near-zero
#' denominators and local scales.
#'@return A `ts_norm_an` object.
#'
#'@details
#' `ts_norm_an()` supports a family of adaptive window-wise transformations:
#'
#' - `"divide"` rescales a window by its adaptive reference level.
#' - `"subtract"` recenters the window by subtracting the adaptive reference
#'   level.
#' - `"softdivide"` computes a stabilized relative deviation:
#'   \eqn{(x - \mu) / \sqrt{s^2 + (\lambda \mu)^2 + \epsilon^2}}.
#' - `"stab"` applies a variance-stabilizing inverse-hyperbolic-sine contrast
#'   \eqn{a \cdot \mathrm{asinh}((x - \mu) / a)} with a level-tied knee
#'   \eqn{a = \max(R_0^{1-\pi} |\mu|^{\pi}, \kappa S_{floor})}. It is linear near
#'   the reference level (the subtractive limit, \eqn{\pi \to 0}) and
#'   logarithmic for large moves (the divisive limit, \eqn{\pi \to 1}), with no
#'   singularity when the level is near zero. The variance exponent \eqn{\pi} is
#'   estimated causally from the training windows unless `stab_pi` is supplied.
#'
#' The concrete operators are implemented in `tsanutils()`, while
#' `ts_norm_an()` focuses on estimating the adaptive references and applying
#' the chosen transformation consistently during fit, transform, and inverse
#' transform.
#'
#' In the current contract, the adaptive reference is estimated from the full
#' supervised window passed to `fit()` or `transform()`. So when the input is a
#' sliding window produced by `ts_data()`, the terminal `t0` position is part of
#' the same window-wise reference used for the transformation.
#'
#' When `margin > 0` (default `0.1`), `fit()` folds the causal one-step training
#' successors already present inside the sliding windows into the global min-max
#' range and reserves `margin` on each side (`[margin, 1 - margin]`). When
#' `envelope = TRUE` (default), `fit()` records the historical one-step change
#' bounds and `inverse_transform()` clamps inverted forecasts (`x`-path) onto
#' `origin + [min_change, max_change]`, preventing post-inversion bursts across
#' iterative multi-step feedback.
#'
#' The adaptive reference \eqn{\mu} is estimated either by a simple mean or by an
#' exponentially weighted mean (`average = "ema"`), or is the last observed
#' value (`average = "last"`). With `average = "last"`,
#' `scale = "diff_mad"`, `operation = "softdivide"`, and `lambda = 0`, the
#' transformed target is a locally scaled change from the last observation.
#' The hybrid operators additionally use a local scale estimate `s` based on
#' either the standard deviation or the MAD.
#'
#'@references
#' Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G., Pappa, G. L.,
#' Mattoso, M. (2010). Adaptive Normalization: A novel data normalization
#' approach for non-stationary time series. Proceedings of the International
#' Joint Conference on Neural Networks (IJCNN). doi:10.1109/IJCNN.2010.5596746
#'
#' Huber PJ (1964). Robust Estimation of a Location Parameter. Annals of
#' Mathematical Statistics, 35(1), 73-101. doi:10.1214/aoms/1177703732
#'
#' Burbidge JB, Magee L, Robb AL (1988). Alternative Transformations to Handle
#' Extreme Values of the Dependent Variable. Journal of the American
#' Statistical Association, 83(401), 123-127.
#'
#' Bellemare MF, Wichman CJ (2020). Elasticities and the Inverse Hyperbolic
#' Sine Transformation. Oxford Bulletin of Economics and Statistics, 82(1),
#' 50-61. doi:10.1111/obes.12325
#'@examples
#'# time series to normalize
#'library(daltoolbox)
#'library(tspredit)
#'data(tsd)
#'
#'# convert to sliding windows
#'ts <- ts_data(tsd$y, 10)
#'ts_head(ts, 3)
#'summary(ts[,10])
#'
#'# divisive adaptive normalization (default)
#'preproc <- ts_norm_an()
#'preproc <- daltoolbox::fit(preproc, ts)
#'tst <- transform(preproc, ts)
#'ts_head(tst, 3)
#'
#'# subtractive adaptive normalization
#'preproc <- ts_norm_an(operation = "subtract")
#'preproc <- daltoolbox::fit(preproc, ts)
#'tst <- transform(preproc, ts)
#'ts_head(tst, 3)
#'
#'# EMA-based soft division
#'preproc <- ts_norm_an(average = "ema", operation = "softdivide", scale = "mad")
#'preproc <- daltoolbox::fit(preproc, ts)
#'tst <- transform(preproc, ts)
#'ts_head(tst, 3)
#'
#'# variance-stabilizing adaptive normalization
#'preproc <- ts_norm_an(operation = "stab", scale = "sd")
#'preproc <- daltoolbox::fit(preproc, ts)
#'tst <- transform(preproc, ts)
#'ts_head(tst, 3)
#'@importFrom daltoolbox outliers_boxplot
#'@export
ts_norm_an <- function(
  outliers = outliers_boxplot(),
  nw = 0,
  average = c("mean", "ema", "last"),
  operation = c("divide", "subtract", "softdivide", "stab"),
  scale = c("sd", "mad", "diff_mad", "none"),
  lambda = 1,
  kappa = 0.1,
  stab_pi = NULL,
  margin = 0.1,
  envelope = TRUE,
  epsilon = 1e-8
) {
  average <- match.arg(average)
  operation <- match.arg(operation)
  scale <- match.arg(scale)
  if (!is.numeric(margin) || length(margin) != 1L || margin < 0 || margin >= 0.5) {
    stop("margin must be in [0, 0.5).")
  }
  utils <- tsanutils()

  emean <- function(data, na.rm = FALSE) {
    n <- length(data)
    weights <- rep(0, n)
    alpha <- 1 - 2.0 / (n + 1)

    for (i in 0:(n - 1)) {
      weights[n - i] <- alpha^i
    }

    sum(weights * data, na.rm = na.rm) / sum(weights, na.rm = na.rm)
  }

  subset_recent_window <- function(obj, data) {
    if (obj$nw <= 0 || obj$nw >= ncol(data)) {
      return(data)
    }

    cols <- (ncol(data) - obj$nw + 1):ncol(data)
    data[, cols, drop = FALSE]
  }

  compute_row_stat <- function(data, fun) {
    values <- apply(data, 1, fun, na.rm = TRUE)
    values[!is.finite(values)] <- 0
    values
  }

  obj <- dal_transform()
  obj$outliers <- outliers
  obj$nw <- nw
  obj$average <- average
  obj$operation <- operation
  obj$scale <- scale
  obj$lambda <- lambda
  obj$kappa <- kappa
  obj$stab_pi <- stab_pi
  obj$margin <- as.numeric(margin)
  obj$envelope <- isTRUE(envelope)
  obj$epsilon <- epsilon
  obj$utils <- utils
  obj$subset_recent_window <- subset_recent_window
  obj$compute_row_stat <- compute_row_stat
  obj$center_fun <- switch(
    average,
    mean = mean,
    ema = emean,
    last = function(data, na.rm = FALSE) utils::tail(data, 1L)
  )
  obj$scale_fun <- switch(
    scale,
    sd = stats::sd,
    mad = stats::mad,
    diff_mad = function(data, na.rm = FALSE) {
      changes <- diff(data)
      if (length(changes) == 0L) return(1)
      local_scale <- stats::mad(changes)
      if (!is.finite(local_scale) || local_scale < epsilon)
        local_scale <- sqrt(mean(changes^2))
      if (!is.finite(local_scale) || local_scale < epsilon) 1 else local_scale
    },
    none = function(data, na.rm = FALSE) 0
  )
  obj$operators <- list(
    divide = list(
      forward = utils$an_divide,
      inverse = utils$an_divide_inverse
    ),
    subtract = list(
      forward = utils$an_subtract,
      inverse = utils$an_subtract_inverse
    ),
    softdivide = list(
      forward = utils$an_softdivide,
      inverse = utils$an_softdivide_inverse
    ),
    stab = list(
      forward = utils$an_stab,
      inverse = utils$an_stab_inverse
    )
  )
  class(obj) <- append("ts_norm_an", class(obj))
  obj
}

compute_adaptive_reference <- function(obj, data) {
  window_data <- obj$subset_recent_window(obj, data)
  center <- obj$compute_row_stat(window_data, obj$center_fun)
  scale_value <- obj$compute_row_stat(window_data, obj$scale_fun)

  list(center = center, scale = scale_value)
}

apply_adaptive_operation <- function(obj, data, center, scale_value) {
  obj$operators[[obj$operation]]$forward(obj, data, center, scale_value)
}

reverse_adaptive_operation <- function(obj, data, center, scale_value) {
  obj$operators[[obj$operation]]$inverse(obj, data, center, scale_value)
}

#'@exportS3Method fit ts_norm_an
fit.ts_norm_an <- function(obj, data, ...) {
  raw_data <- as.matrix(data)

  # The variance-stabilizing knee needs global (causal) parameters learned
  # once over all training windows; estimate them before the operator runs.
  if (obj$operation == "stab") {
    obj <- obj$utils$an_fit_stab_params(obj, raw_data)
  }

  # Estimate adaptive references from the full supervised window so the
  # adaptive center/scale is learned over the same geometry later used in
  # transform().
  reference <- compute_adaptive_reference(obj, raw_data)
  transformed <- apply_adaptive_operation(obj, raw_data, reference$center, reference$scale)

  if (!is.null(obj$outliers)) {
    out <- obj$outliers
    out <- fit(out, transformed)
    transformed <- transform(out, transformed)
  }

  obj$gmin <- min(transformed, na.rm = TRUE)
  obj$gmax <- max(transformed, na.rm = TRUE)
  obj$grange <- if (abs(obj$gmax - obj$gmin) < obj$epsilon) 1 else obj$gmax - obj$gmin

  # Optional successor-margin calibration using causal one-step successors
  # already present inside the sliding-window matrix.
  if (!is.null(obj$margin) && obj$margin > 0) {
    raw_min <- obj$gmin
    raw_max <- obj$gmax
    if (nrow(raw_data) > 1L) {
      n_rows <- nrow(raw_data)
      successors <- as.numeric(raw_data[-1L, ncol(raw_data)])
      succ_tr <- apply_adaptive_operation(
        obj, successors, reference$center[-n_rows], reference$scale[-n_rows]
      )
      finite <- succ_tr[is.finite(succ_tr)]
      if (length(finite) > 0L) {
        raw_min <- min(raw_min, min(finite))
        raw_max <- max(raw_max, max(finite))
      }
    }
    width <- raw_max - raw_min
    if (width < obj$epsilon) {
      width <- 1
      raw_min <- raw_min - 0.5
      raw_max <- raw_max + 0.5
    }
    padding <- obj$margin * width / (1 - 2 * obj$margin)
    obj$gmin <- raw_min - padding
    obj$gmax <- raw_max + padding
    obj$grange <- obj$gmax - obj$gmin
  }

  # Optional causal one-step output envelope learned from the reconstructed series.
  if (isTRUE(obj$envelope)) {
    series <- if (nrow(raw_data) == 1L) {
      as.numeric(raw_data[1L, ])
    } else {
      c(as.numeric(raw_data[1L, ]), as.numeric(raw_data[-1L, ncol(raw_data)]))
    }
    if (length(series) >= 2L && all(is.finite(series))) {
      changes <- diff(series)
      obj$min_change <- min(changes)
      obj$max_change <- max(changes)
    } else {
      obj$min_change <- NULL
      obj$max_change <- NULL
    }
  } else {
    obj$min_change <- NULL
    obj$max_change <- NULL
  }

  obj
}

#'@importFrom daltoolbox transform
#'@exportS3Method transform ts_norm_an
transform.ts_norm_an <- function(obj, data, x = NULL, ...) {
  if (!is.null(x)) {
    # Reuse the references computed for the corresponding input windows
    # when transforming aligned targets or forecasts.
    center <- attr(data, "an_center")
    scale_value <- attr(data, "an_scale")
    x <- apply_adaptive_operation(obj, x, center, scale_value)
    x <- (x - obj$gmin) / obj$grange
    return(x)
  }

  # Keep the fit/transform contract aligned: both phases use the full
  # supervised window when estimating the adaptive reference.
  raw_data <- as.matrix(data)
  origin <- as.numeric(raw_data[, ncol(raw_data)])
  reference <- compute_adaptive_reference(obj, raw_data)
  data <- apply_adaptive_operation(obj, data, reference$center, reference$scale)
  data <- (data - obj$gmin) / obj$grange
  attr(data, "an") <- reference$center
  attr(data, "an_center") <- reference$center
  attr(data, "an_scale") <- reference$scale
  attr(data, "an_origin") <- origin
  data
}

#'@importFrom daltoolbox inverse_transform
#'@exportS3Method inverse_transform ts_norm_an
inverse_transform.ts_norm_an <- function(obj, data, x = NULL, ...) {
  center <- attr(data, "an_center")
  scale_value <- attr(data, "an_scale")
  origin <- attr(data, "an_origin")

  if (!is.null(x)) {
    x <- x * obj$grange + obj$gmin
    inverted <- reverse_adaptive_operation(obj, x, center, scale_value)
    if (isTRUE(obj$envelope) && !is.null(obj$min_change) &&
        !is.null(obj$max_change) && !is.null(origin)) {
      inverted <- pmin(pmax(inverted, origin + obj$min_change), origin + obj$max_change)
    }
    return(inverted)
  }

  data <- data * obj$grange + obj$gmin
  data <- reverse_adaptive_operation(obj, data, center, scale_value)
  attr(data, "an") <- center
  attr(data, "an_center") <- center
  attr(data, "an_scale") <- scale_value
  attr(data, "an_origin") <- origin
  data
}
