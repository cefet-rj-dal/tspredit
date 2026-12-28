#' @title Adaptive Normalization Utilities
#' @description
#' Utility object that groups helper functions used by the adaptive
#' normalization family implemented in `ts_norm_an()`.
#'
#' @details
#' These helpers separate the mathematical operators from the training flow of
#' the preprocessor itself.
#'
#' \strong{Stabilization helpers}
#'
#' - `an_stabilize_level()` avoids unstable divisive normalization when the
#'   adaptive reference is close to zero.
#' - `an_reference_scale()` blends local dispersion and local level to create
#'   a smooth transition between additive and relative normalization regimes.
#'
#' \strong{Adaptive normalization operators}
#'
#' - `an_divide()` and `an_divide_inverse()` implement divisive adaptive
#'   normalization.
#' - `an_subtract()` and `an_subtract_inverse()` implement subtractive adaptive
#'   normalization.
#' - `an_softdivide()` and `an_softdivide_inverse()` implement the stabilized
#'   hybrid operator based on a blended reference scale.
#' - `an_stab()` and `an_stab_inverse()` implement the variance-stabilizing
#'   inverse-hyperbolic-sine contrast with a level-tied knee
#'   \eqn{a = \max(R_0^{1-\pi} |c|^{\pi}, \kappa S_{floor})}: linear near the
#'   reference level (subtractive limit, \eqn{\pi \to 0}) and logarithmic for
#'   large moves (divisive limit, \eqn{\pi \to 1}), with no singularity when the
#'   level is near zero. `an_stab_knee()` computes the knee and
#'   `an_fit_stab_params()` estimates the causal \eqn{R_0}, scale floor, and
#'   variance exponent \eqn{\pi} from the training windows.
#'
#' This organization makes it easier to keep `ts_norm_an()` readable and to
#' compare operators as explicit members of the same adaptive-normalization
#' family.
#'
#' @return A `tsanutils` object exposing the helper functions.
#'
#' @examples
#' utils <- tsanutils()
#'
#' center <- c(0.1, 2)
#' scale_value <- c(0.2, 0.5)
#' values <- c(0.15, 2.3)
#'
#' utils$an_divide(list(epsilon = 1e-8), values, center, scale_value)
#' utils$an_softdivide(list(lambda = 1, epsilon = 1e-8), values, center, scale_value)
#'
#' @references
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
#'
#' @importFrom daltoolbox dal_base
#' @export
tsanutils <- function() {
  obj <- dal_base()
  class(obj) <- append("tsanutils", class(obj))

  obj$an_stabilize_level <- an_stabilize_level
  obj$an_reference_scale <- an_reference_scale
  obj$an_divide <- an_divide
  obj$an_divide_inverse <- an_divide_inverse
  obj$an_subtract <- an_subtract
  obj$an_subtract_inverse <- an_subtract_inverse
  obj$an_softdivide <- an_softdivide
  obj$an_softdivide_inverse <- an_softdivide_inverse
  obj$an_stab <- an_stab
  obj$an_stab_inverse <- an_stab_inverse
  obj$an_stab_knee <- an_stab_knee
  obj$an_fit_stab_params <- an_fit_stab_params

  obj
}

an_stabilize_level <- function(obj, center) {
  sign_center <- sign(center)
  sign_center[sign_center == 0] <- 1
  sign_center * pmax(abs(center), obj$epsilon)
}

an_reference_scale <- function(obj, center, scale_value) {
  # Blend local dispersion and local level to transition smoothly
  # between additive and relative normalization regimes.
  sqrt(scale_value^2 + (obj$lambda * center)^2 + obj$epsilon^2)
}

an_divide <- function(obj, data, center, scale_value) {
  center <- an_stabilize_level(obj, center)
  data / center
}

an_divide_inverse <- function(obj, data, center, scale_value) {
  center <- an_stabilize_level(obj, center)
  data * center
}

an_subtract <- function(obj, data, center, scale_value) {
  data - center
}

an_subtract_inverse <- function(obj, data, center, scale_value) {
  data + center
}

an_softdivide <- function(obj, data, center, scale_value) {
  reference_scale <- an_reference_scale(obj, center, scale_value)
  (data - center) / reference_scale
}

an_softdivide_inverse <- function(obj, data, center, scale_value) {
  reference_scale <- an_reference_scale(obj, center, scale_value)
  center + data * reference_scale
}

# Level-tied asinh knee a = max(R0^(1-pi) * |c|^pi, kappa * S_floor).
# Reads the causal parameters fitted by an_fit_stab_params() and stored on obj.
an_stab_knee <- function(obj, center) {
  pi <- if (!is.null(obj$stab_pi)) obj$stab_pi
        else if (!is.null(obj$stab_pi_est)) obj$stab_pi_est else 0
  r0 <- if (!is.null(obj$stab_R0)) obj$stab_R0 else 1
  sfloor <- if (!is.null(obj$stab_sfloor)) obj$stab_sfloor else obj$epsilon
  kappa <- if (!is.null(obj$kappa)) obj$kappa else 0.1
  floor <- max(kappa * sfloor, obj$epsilon)
  a <- exp((1 - pi) * log(r0) + pi * log(abs(center) + obj$epsilon))
  pmax(a, floor)
}

# Estimate causal R0, scale floor, and variance exponent pi from the windows.
an_fit_stab_params <- function(obj, data) {
  window <- obj$subset_recent_window(obj, data)
  mean_m <- apply(window, 1, mean)
  sd_m <- if (ncol(window) > 1) apply(window, 1, stats::sd) else rep(0, nrow(window))
  pos <- sd_m[sd_m > 0]
  obj$stab_R0 <- max(10 * max(abs(data)), obj$epsilon)
  obj$stab_sfloor <- if (length(pos)) stats::median(pos) else obj$epsilon
  obj$stab_pi_est <- 0
  if (is.null(obj$stab_pi) && nrow(data) >= 30 &&
      (all(mean_m > 0) || all(mean_m < 0))) {
    floor <- if (length(pos)) max(stats::median(pos) * 0.01, obj$epsilon) else obj$epsilon
    x <- log(abs(mean_m) + floor)
    y <- log(sd_m + floor)
    varx <- mean((x - mean(x))^2)
    if (varx > 1e-10) {
      covxy <- mean((x - mean(x)) * (y - mean(y)))
      raw <- min(max(covxy / varx, 0), 1)
      span_x <- stats::quantile(x, 0.9, names = FALSE) -
        stats::quantile(x, 0.1, names = FALSE)
      span_y <- stats::quantile(y, 0.9, names = FALSE) -
        stats::quantile(y, 0.1, names = FALSE)
      support <- min(1, span_x / max(span_y, obj$epsilon))
      obj$stab_pi_est <- raw * support
    }
  }
  obj
}

an_stab <- function(obj, data, center, scale_value) {
  a <- an_stab_knee(obj, center)
  a * asinh((data - center) / a)
}

an_stab_inverse <- function(obj, data, center, scale_value) {
  a <- an_stab_knee(obj, center)
  center + a * sinh(pmin(pmax(data / a, -50), 50))
}

