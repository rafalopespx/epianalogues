#' Rolling-origin evaluation of analogue forecasts
#'
#' Forecasts every week in `origins` at every horizon, using only the settings
#' given, and scores the forecasts against what was observed. Naive
#' (persistence) and autoregressive benchmarks can be scored on exactly the
#' same origins and targets.
#'
#' Three scores are reported per method and horizon, pooled over origins and
#' series:
#' \describe{
#' \item{`cor`}{Pearson correlation between observed and forecast values,
#'   computed separately for each series and then averaged (as in Viboud et
#'   al. 2003);}
#' \item{`rmse`}{root mean squared error, in the units of `x`;}
#' \item{`nmse`}{the normalised squared error
#'   \eqn{\sum (I - F)^2 / \sum (I - \bar I)^2}{sum((I - F)^2) / sum((I - mean(I))^2)},
#'   with the mean taken per series: 0 is perfect and 1 is no better than
#'   always forecasting the mean of the scored weeks. This is the
#'   cross-validation criterion of the original paper.}
#' }
#'
#' Benchmarks:
#' \describe{
#' \item{`"naive"`}{forecasts the value at the origin for every horizon;}
#' \item{`"ar"`}{a linear autoregressive model refitted at every origin on the
#'   data up to that origin only, with the order chosen by AIC (up to
#'   `ar_order_max`, via [stats::ar()]) and forecasts iterated forward;
#'   negative forecasts are set to zero. It has no seasonal or trend terms.}
#' }
#'
#' @inheritParams analogue_forecast
#' @param x For `analogue_evaluate()`, the incidence history: a numeric vector,
#'   matrix (weeks by regions), data frame of numeric columns, or `ts` object
#'   without missing values. For the methods, an `"analogue_evaluation"`
#'   object.
#' @param origins Whole numbers: the weeks (rows of `x`) forecasts are made
#'   from. For a fair score restrict them to the weeks you care about, for
#'   example epidemic and pre-epidemic weeks from [epidemic_weeks()], and, for
#'   `library = "prospective"`, leave an initial stretch of history as the
#'   starting library. Origins that cannot be forecast at a horizon
#'   (`origin < window`, `origin + h > nrow(x)`) are skipped for that horizon.
#'   Defaults to every week from `window` to `nrow(x) - 1`.
#' @param joint If `TRUE` (default) and `x` has several columns, windows are
#'   matched jointly on all series and the same analogues serve every series.
#'   If `FALSE`, each series is matched on its own history.
#' @param benchmarks Any of `"naive"` and `"ar"`, or `character(0)` for none.
#' @param ar_order_max Maximum autoregressive order for the `"ar"` benchmark.
#' @param label Name used for the analogue method in the results.
#'
#' @return An object of class `"analogue_evaluation"`, a list with
#'   \describe{
#'   \item{`scores`}{data frame with one row per method and horizon: columns
#'     `method`, `h`, `n` (number of origins scored),
#'     `cor`, `rmse` and `nmse`;}
#'   \item{`predictions`}{long data frame with `method`, `origin`, `h`,
#'     `target`, `series`, `observed` and `forecast`, for plotting or custom
#'     scores;}
#'   \item{`settings`}{list of the arguments used.}
#'   }
#'   `as.data.frame()` returns the scores. Scores from several runs can be
#'   compared by combining the `scores` data frames with `rbind()`.
#'
#' @seealso [analogue_forecast()], [analogue_tune()]
#' @export
#' @examples
#' x <- sim_flu[, "region_1"]
#' ew <- epidemic_weeks(x, sim_flu$season)
#' # score real-time forecasts for the last five seasons only
#' origins <- which(ew$scored & sim_flu$season >= 2010)
#' ev <- analogue_evaluate(x, origins = origins, horizon = c(1, 4, 8))
#' ev
#' # the same origins under the paper's cross-validation protocol
#' ev_cv <- analogue_evaluate(x, origins = origins, horizon = c(1, 4, 8),
#'                            library = "cv", benchmarks = character(0),
#'                            label = "analogues (cv)")
#' rbind(ev$scores, ev_cv$scores)
analogue_evaluate <- function(x, origins = NULL, window = 5L, v = 3L,
                              horizon = 1:10,
                              library = c("prospective", "cv", "loso"),
                              weights = c("inverse", "equal"),
                              transform = NULL, joint = TRUE, season = NULL,
                              benchmarks = c("naive", "ar"),
                              ar_order_max = 10L, eps = 1e-6,
                              label = "analogues") {
  library <- match.arg(library)
  weights <- match.arg(weights)
  benchmarks <- if (length(benchmarks) == 0L) {
    character(0)
  } else {
    match.arg(tolower(benchmarks), c("naive", "ar"), several.ok = TRUE)
  }
  X <- as_series(x)
  n <- nrow(X)
  K <- ncol(X)
  horizon <- check_count(horizon, "horizon")
  window <- check_scalar_count(window, "window")
  v <- check_scalar_count(v, "v")
  ar_order_max <- check_scalar_count(ar_order_max, "ar_order_max")
  if (window >= n) {
    stop("`window` must be smaller than the number of weeks (", n, ")",
         call. = FALSE)
  }
  origins <- if (is.null(origins)) window:(n - 1L) else check_count(origins, "origins")
  if (any(origins > n)) {
    stop("`origins` must not exceed the number of weeks (", n, ")", call. = FALSE)
  }
  origins <- sort(unique(origins))
  season <- check_season(season, n, required = library == "loso")
  if (!is.character(label) || length(label) != 1L) {
    stop("`label` must be a single string", call. = FALSE)
  }

  Ds <- make_distances(X, window, transform, joint)

  # AR forecasts are computed once for the longest horizon
  ar_fc <- NULL
  if ("ar" %in% benchmarks) {
    ar_fc <- ar_forecasts(X, origins, max(horizon), ar_order_max)
  }

  preds <- list()
  add <- function(method, Tt, h, P) {
    P <- matrix(P, nrow = length(Tt), ncol = K)
    preds[[length(preds) + 1L]] <<- data.frame(
      method = method,
      origin = rep(Tt, times = K),
      h = h,
      target = rep(Tt, times = K) + h,
      series = rep(colnames(X), each = length(Tt)),
      observed = as.vector(X[Tt + h, , drop = FALSE]),
      forecast = as.vector(P),
      stringsAsFactors = FALSE)
  }
  for (h in horizon) {
    ok <- origins >= window & origins + h <= n
    Tt <- origins[ok]
    if (length(Tt) == 0L) {
      next
    }
    add(label, Tt, h,
        forecast_many(Ds, X, window, Tt, h, v, library, season, weights, eps))
    if ("naive" %in% benchmarks) {
      add("naive", Tt, h, X[Tt, , drop = FALSE])
    }
    if ("ar" %in% benchmarks) {
      add("AR", Tt, h, ar_fc[match(Tt, origins), h, ])
    }
  }
  if (length(preds) == 0L) {
    stop("no origin can be forecast at any of the requested horizons",
         call. = FALSE)
  }
  predictions <- do.call(rbind, preds)
  scores <- score_predictions(predictions, K)
  structure(list(scores = scores, predictions = predictions,
                 settings = list(window = window, v = v, horizon = horizon,
                                 library = library, weights = weights,
                                 joint = joint, benchmarks = benchmarks,
                                 label = label, n_origins = length(origins))),
            class = "analogue_evaluation")
}

# Autoregressive forecasts: array origins x horizon x series
ar_forecasts <- function(X, origins, hmax, order.max) {
  K <- ncol(X)
  out <- array(NA_real_, c(length(origins), hmax, K))
  for (k in seq_len(K)) {
    for (i in seq_along(origins)) {
      t <- origins[i]
      om <- min(order.max, t - 2L)
      if (om < 1L) next
      fit <- tryCatch(ar(X[1:t, k], aic = TRUE, order.max = om),
                      error = function(e) NULL)
      if (is.null(fit)) next
      p <- tryCatch(as.numeric(predict(fit, n.ahead = hmax)$pred),
                    error = function(e) rep(NA_real_, hmax))
      out[i, , k] <- pmax(p, 0)
    }
  }
  out
}

# Score a long predictions data frame by method and horizon
score_predictions <- function(predictions, K) {
  key <- paste(predictions$method, predictions$h, sep = "\r")
  keys <- unique(key)
  rows <- lapply(keys, function(kk) {
    p <- predictions[key == kk, , drop = FALSE]
    ord <- order(p$series, p$origin)
    p <- p[ord, , drop = FALSE]
    nT <- nrow(p) %/% length(unique(p$series))
    obs <- matrix(p$observed, nrow = nT)
    prd <- matrix(p$forecast, nrow = nT)
    s <- score_matrix(obs, prd)
    data.frame(method = p$method[1], h = p$h[1], n = s[["n"]],
               cor = s[["cor"]], rmse = s[["rmse"]], nmse = s[["nmse"]],
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  methods <- unique(predictions$method)
  out <- out[order(match(out$method, methods), out$h), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' @export
print.analogue_evaluation <- function(x, digits = 3, ...) {
  s <- x$settings
  cat("Rolling-origin evaluation of analogue forecasts\n")
  cat(sprintf("  window: %d weeks | neighbours: %d (%s weights) | library: %s | %s matching\n",
              s$window, s$v, s$weights, s$library,
              if (s$joint) "joint" else "per-series"))
  cat(sprintf("  origins requested: %d | horizons: %s\n\n", s$n_origins,
              paste(s$horizon, collapse = ", ")))
  sc <- x$scores
  sc[c("cor", "rmse", "nmse")] <- lapply(sc[c("cor", "rmse", "nmse")],
                                         round, digits = digits)
  print(sc, row.names = FALSE)
  invisible(x)
}

#' @param row.names,optional Ignored.
#' @param ... Not used.
#' @rdname analogue_evaluate
#' @method as.data.frame analogue_evaluation
#' @export
as.data.frame.analogue_evaluation <- function(x, row.names = NULL,
                                              optional = FALSE, ...) {
  x$scores
}

#' @param y Ignored.
#' @param metric Score to plot: `"cor"`, `"rmse"` or `"nmse"`.
#' @param main,xlab,ylab Plot title and axis labels.
#' @rdname analogue_evaluate
#' @method plot analogue_evaluation
#' @export
plot.analogue_evaluation <- function(x, y = NULL, metric = c("cor", "rmse", "nmse"),
                                     main = NULL, xlab = "Forecast horizon (weeks)",
                                     ylab = NULL, ...) {
  metric <- match.arg(metric)
  sc <- x$scores
  methods <- unique(sc$method)
  cols <- c("#0072B2", "#D55E00", "#7F7F7F", "#009E73", "#CC79A7", "#E69F00")
  cols <- rep_len(cols, length(methods))
  yl <- range(sc[[metric]], na.rm = TRUE)
  plot.new()
  plot.window(xlim = range(sc$h), ylim = yl)
  axis(1, at = sort(unique(sc$h)))
  axis(2, las = 1)
  box()
  for (i in seq_along(methods)) {
    d <- sc[sc$method == methods[i], ]
    lines(d$h, d[[metric]], col = cols[i], lwd = 2)
    points(d$h, d[[metric]], col = cols[i], pch = 19)
  }
  if (is.null(ylab)) {
    ylab <- c(cor = "Correlation", rmse = "RMSE", nmse = "Normalised MSE")[[metric]]
  }
  title(main = main, xlab = xlab, ylab = ylab)
  legend(if (metric == "cor") "bottomleft" else "topleft", legend = methods,
         col = cols, lwd = 2, pch = 19, bty = "n")
  invisible(x)
}
