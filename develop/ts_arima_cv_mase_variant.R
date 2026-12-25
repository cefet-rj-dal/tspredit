# ==============================================================================
# develop/ts_arima_cv_mase_variant.R  (TEST VARIANT -- not part of the package)
#
# Purpose: demonstrate adding MASE as the ARIMA++ (auto = "cv") selection metric.
# Today R/ts_arima.R hardcodes sMAPE in arima_cv_error() via arima_smape().
# This variant shows the *only* real change is a pluggable `metric`, defaulting
# to "smape" (backward-compatible). If it looks good, fold the `metric` argument
# into R/ts_arima.R (ts_arima / fit_arima / fit_arima -> arima_auto_cv ->
# arima_cv_error) and reinstall; nothing else needs to change.
#
# Self-contained so it can be sourced and tested without rebuilding the package.
# ==============================================================================

# ---- metric helpers ----------------------------------------------------------
.v_smape <- function(a, p) mean(2 * abs(a - p) / (abs(a) + abs(p) + 1e-9))

.v_mase <- function(a, p, train) {
  s <- mean(abs(diff(train)))
  if (!is.finite(s) || s <= 0) return(NA_real_)   # flat prefix: undefined scale
  mean(abs(a - p)) / s
}

# ---- native internals (copied verbatim from R/ts_arima.R for standalone test) -
.v_kpss <- function(x) {
  x <- as.numeric(x); n <- length(x)
  e <- x - mean(x); s <- cumsum(e)
  lags <- floor(4 * (n / 100)^0.25)
  s2 <- sum(e^2) / n
  if (lags >= 1) for (l in seq_len(lags)) {
    w <- 1 - l / (lags + 1)
    s2 <- s2 + 2 * w * sum(e[(l + 1):n] * e[1:(n - l)]) / n
  }
  if (s2 <= 0) return(0)
  (sum(s^2) / n^2) / s2
}

.v_ndiffs <- function(x, max_d = 2, crit = 0.463) {
  v <- as.numeric(x); d <- 0
  while (d < max_d && length(v) >= 10) {
    stat <- tryCatch(.v_kpss(v), error = function(e) NA_real_)
    if (is.na(stat) || stat <= crit) break
    v <- diff(v); d <- d + 1
  }
  d
}

.v_candidates <- function(x, d, max_order, base = 3) {
  v <- if (d > 0) diff(as.numeric(x), differences = d) else as.numeric(x)
  n <- length(v)
  base_set <- 0:min(base, max_order)
  maxlag <- as.integer(min(max_order, floor(n / 3), n - 2))
  if (maxlag < 1) return(list(p = base_set, q = base_set))
  band <- 1.96 / sqrt(n)
  a <- tryCatch(abs(stats::acf(v, lag.max = maxlag, plot = FALSE)$acf[-1]),
                error = function(e) numeric(0))
  pp <- tryCatch(abs(stats::pacf(v, lag.max = maxlag, plot = FALSE)$acf),
                 error = function(e) numeric(0))
  top_lag <- function(vals) {
    if (!length(vals)) return(integer(0))
    idx <- which(vals > band & seq_along(vals) > base)
    if (!length(idx)) integer(0) else idx[which.max(vals[idx])]
  }
  list(p = sort(unique(c(base_set, top_lag(pp)))),
       q = sort(unique(c(base_set, top_lag(a)))))
}

.v_fit <- function(x, order, include_mean) {
  tryCatch(
    suppressWarnings(stats::arima(x, order = order, include.mean = include_mean,
                                  method = "CSS-ML", optim.control = list(maxit = 100))),
    error = function(e) NULL
  )
}

# ---- metric-aware rolling-origin CV (the actual delta vs R/ts_arima.R) --------
arima_cv_error_m <- function(x, order, include_mean, folds, horizon,
                             metric = c("smape", "mase")) {
  metric <- match.arg(metric)
  x <- as.numeric(x); n <- length(x)
  need <- sum(order) + 2
  k <- min(folds, (n - need) %/% horizon)
  if (k < 1) return(NA_real_)
  errs <- numeric(0)
  for (i in 0:(k - 1)) {
    cut <- n - (k - i) * horizon
    if (cut <= need) return(NA_real_)
    fit <- .v_fit(x[1:cut], order, include_mean)
    if (is.null(fit)) return(NA_real_)
    pr <- tryCatch(as.numeric(predict(fit, n.ahead = horizon)$pred),
                   error = function(e) NULL)
    if (is.null(pr)) return(NA_real_)
    a <- x[(cut + 1):(cut + horizon)]
    e <- if (metric == "mase") .v_mase(a, pr, x[1:cut]) else .v_smape(a, pr)
    if (is.finite(e)) errs <- c(errs, e)   # skip undefined-scale folds (MASE)
  }
  if (!length(errs)) NA_real_ else mean(errs)
}

# ARIMA++ selector with a pluggable metric (default "smape" = current behavior).
arima_auto_cv_m <- function(x, max_order = 12, folds = 3, horizon = NULL,
                            metric = c("smape", "mase")) {
  metric <- match.arg(metric)
  x <- as.numeric(x)
  d <- .v_ndiffs(x)
  im <- (d == 0)
  cand <- .v_candidates(x, d, max_order)
  h <- if (!is.null(horizon)) as.integer(horizon) else max(2, max(c(cand$p, cand$q)))
  best <- NULL
  for (p in cand$p) {
    for (q in cand$q) {
      if ((p == 0 && q == 0) || (p + q > max_order + 3)) next
      e <- arima_cv_error_m(x, c(p, d, q), im, folds, h, metric = metric)
      if (!is.na(e) && (is.null(best) || e < best$err)) best <- list(err = e, order = c(p, d, q))
    }
  }
  if (is.null(best)) return(NULL)   # caller falls back to AICc, as today
  list(order = best$order, include_mean = im, metric = metric, cv_err = best$err)
}

# ---- quick self-test ---------------------------------------------------------
# set.seed(1); x <- as.numeric(arima.sim(list(ar = 0.6), 200)) + 1:200 / 20
# arima_auto_cv_m(x, folds = 3, horizon = 6, metric = "smape")$order
# arima_auto_cv_m(x, folds = 3, horizon = 6, metric = "mase")$order
