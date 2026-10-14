#' Forecast an epidemic time series with the method of analogues
#'
#' Forecasts the series `horizon` weeks beyond a forecast origin. The last
#' `window` weeks up to the origin are compared with every eligible historical
#' window; the `v` nearest ones (squared Euclidean distance) are the
#' *analogues*, and the forecast is the weighted average of the values observed
#' `h` weeks after each analogue window. With several series (regions) the
#' same analogues and weights are used for every series, matched jointly on all
#' of them.
#'
#' Because the forecast is an average of values that have already been
#' observed, it can never leave the range of the historical record: epidemics
#' larger than anything in the library are necessarily under-forecast.
#'
#' @param x For `analogue_forecast()`, the incidence history: a numeric vector,
#'   matrix (weeks by regions), data frame of numeric columns, or `ts` object
#'   without missing values. For the methods, an `"analogue_forecast"` object.
#' @param horizon Whole numbers: forecast horizons in weeks.
#' @param origin Index (row of `x`) of the week the forecast is made from.
#'   Defaults to the last week, i.e. a genuine forecast of the future. Using an
#'   earlier origin gives a retrospective forecast that can be compared with
#'   what happened.
#' @param window Number of weeks in the window that describes the current state
#'   (`l + 1` in the notation of the original paper, which used 5).
#' @param v Number of nearest neighbours. If fewer than `v` windows are
#'   eligible, all eligible windows are used.
#' @param weights `"inverse"` (weights proportional to the inverse squared
#'   distance, as in the paper) or `"equal"`.
#' @param library Which historical windows may serve as analogues:
#'   `"prospective"` (only windows whose outcome was known at the origin, i.e.
#'   a real-time forecast), `"cv"` (all windows that do not overlap the
#'   origin's window or horizon, as in the paper's cross-validation; uses data
#'   after the origin) or `"loso"` (leave-one-season-out; needs `season`).
#' @param season Optional vector with one season label per week; required for
#'   `library = "loso"`.
#' @param transform `NULL` or a function applied to the series before
#'   distances are computed; see [window_distance()].
#' @param eps Small constant added to distances before inverting, so that an
#'   exact match does not produce an infinite weight.
#'
#' @return An object of class `"analogue_forecast"`, a list with elements
#'   \describe{
#'   \item{`forecast`}{matrix of forecasts, one row per horizon and one column
#'     per series;}
#'   \item{`neighbours`}{data frame with, for each horizon, the rank, the index
#'     of the last week (`end`), the squared `distance` and the normalised
#'     `weight` of every analogue;}
#'   \item{`origin`, `horizon`, `window`, `v`, `weights`, `library`}{the
#'     settings used;}
#'   \item{`data`}{the series as a numeric matrix.}
#'   }
#'   Use `as.data.frame()` for a long-format table of the forecasts and
#'   `plot()` for a quick graph.
#'
#' @references
#' Viboud C, Boelle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
#' Prediction of the spread of influenza epidemics by the method of analogues.
#' *American Journal of Epidemiology* 158(10):996-1006.
#' \doi{10.1093/aje/kwg239}
#'
#' @seealso [analogue_evaluate()] to score forecasts, [analogue_tune()] to
#'   choose `window`, `v` and `weights`.
#' @export
#' @examples
#' # Forecast the next 1-6 weeks of region 1 at the end of the record
#' f <- analogue_forecast(sim_flu[, "region_1"], horizon = 1:6)
#' f
#'
#' # Retrospective forecast made 4 weeks into the 2008/09 upswing, for all
#' # five regions at once (joint matching), compared with what happened
#' regions <- sim_flu[, grep("^region_", names(sim_flu))]
#' origin <- which(sim_flu$season == 2008)[32]
#' g <- analogue_forecast(regions, horizon = 1:4, origin = origin, v = 5)
#' round(g$forecast, 2)
#' round(as.matrix(regions)[origin + 1:4, ], 2)
analogue_forecast <- function(x, horizon = 1:4, origin = NULL, window = 5L,
                              v = 3L, weights = c("inverse", "equal"),
                              library = c("prospective", "cv", "loso"),
                              season = NULL, transform = NULL, eps = 1e-6) {
  weights <- match.arg(weights)
  library <- match.arg(library)
  X <- as_series(x)
  n <- nrow(X)
  horizon <- check_count(horizon, "horizon")
  window <- check_scalar_count(window, "window")
  v <- check_scalar_count(v, "v")
  if (window >= n) {
    stop("`window` must be smaller than the number of weeks (", n, ")",
         call. = FALSE)
  }
  origin <- if (is.null(origin)) n else check_scalar_count(origin, "origin")
  if (origin < window || origin > n) {
    stop("`origin` must be between `window` (", window, ") and the number of ",
         "weeks (", n, ")", call. = FALSE)
  }
  season <- check_season(season, n, required = library == "loso")
  l <- window - 1L

  D <- window_distance(X, window, transform)
  fc <- matrix(NA_real_, nrow = length(horizon), ncol = ncol(X),
               dimnames = list(horizon, colnames(X)))
  nb <- vector("list", length(horizon))
  short <- FALSE
  for (i in seq_along(horizon)) {
    r <- analog_core(D, X, l, origin, horizon[i], v, library, season,
                     weights, eps)
    if (is.null(r)) {
      next
    }
    if (length(r$end) < v) short <- TRUE
    fc[i, ] <- r$fc[nrow(r$fc), ]
    nb[[i]] <- data.frame(horizon = horizon[i], rank = seq_along(r$end),
                          end = r$end, distance = r$dist, weight = r$w)
  }
  if (anyNA(fc)) {
    warning("no eligible analogue window for horizon(s) ",
            paste(horizon[!stats::complete.cases(fc)], collapse = ", "),
            "; forecast set to NA", call. = FALSE)
  }
  if (short) {
    warning("fewer than `v` = ", v, " eligible windows for some horizons; ",
            "all eligible windows were used", call. = FALSE)
  }
  nb <- do.call(rbind, nb)
  if (is.null(nb)) {
    nb <- data.frame(horizon = integer(), rank = integer(), end = integer(),
                     distance = numeric(), weight = numeric())
  }
  structure(list(forecast = fc, neighbours = nb, origin = origin,
                 horizon = horizon, window = window, v = v, weights = weights,
                 library = library, data = X),
            class = "analogue_forecast")
}

#' @export
print.analogue_forecast <- function(x, digits = 3, ...) {
  cat("Method-of-analogues forecast\n")
  cat(sprintf("  origin: week %d of %d | window: %d weeks | neighbours: %d (%s weights) | library: %s\n",
              x$origin, nrow(x$data), x$window, x$v, x$weights, x$library))
  cat("\nForecast by horizon (weeks ahead):\n")
  print(round(x$forecast, digits))
  invisible(x)
}

#' @param row.names,optional Ignored; present for consistency with the generic.
#' @rdname analogue_forecast
#' @method as.data.frame analogue_forecast
#' @export
as.data.frame.analogue_forecast <- function(x, row.names = NULL,
                                            optional = FALSE, ...) {
  data.frame(origin = x$origin,
             horizon = rep(x$horizon, times = ncol(x$forecast)),
             target = x$origin + rep(x$horizon, times = ncol(x$forecast)),
             series = rep(colnames(x$forecast), each = nrow(x$forecast)),
             forecast = as.vector(x$forecast),
             stringsAsFactors = FALSE)
}

#' @param y Ignored.
#' @param series Name or number of the series to draw.
#' @param history Number of weeks of history to show before the origin.
#' @param main,xlab,ylab Plot title and axis labels.
#' @param ... Not used.
#' @rdname analogue_forecast
#' @method plot analogue_forecast
#' @export
plot.analogue_forecast <- function(x, y = NULL, series = 1, history = 26,
                                   main = NULL, xlab = "Week index",
                                   ylab = "Incidence", ...) {
  X <- x$data
  k <- if (is.character(series)) match(series, colnames(X)) else series
  if (length(k) != 1L || is.na(k) || k < 1 || k > ncol(X)) {
    stop("`series` does not match a column of the data", call. = FALSE)
  }
  n <- nrow(X)
  from <- max(1L, x$origin - history + 1L)
  past <- from:x$origin
  tgt <- x$origin + x$horizon
  obs_future <- tgt[tgt <= n]
  fc <- x$forecast[, k]
  yl <- range(c(X[past, k], X[obs_future, k], fc), na.rm = TRUE)
  plot.new()
  plot.window(xlim = c(from, max(tgt)), ylim = yl)
  axis(1)
  axis(2, las = 1)
  box()
  lines(past, X[past, k], lwd = 2)
  if (length(obs_future)) {
    lines(c(x$origin, obs_future), X[c(x$origin, obs_future), k], lty = 2)
  }
  lines(c(x$origin, tgt), c(X[x$origin, k], fc), col = "#0072B2", lwd = 2)
  points(tgt, fc, pch = 19, col = "#0072B2")
  abline(v = x$origin, col = "grey60", lty = 3)
  if (is.null(main)) main <- paste0("Analogue forecast: ", colnames(X)[k])
  title(main = main, xlab = xlab, ylab = ylab)
  legend("topleft", bty = "n", lty = c(1, 2, 1), lwd = c(2, 1, 2),
         col = c("black", "black", "#0072B2"), pch = c(NA, NA, 19),
         legend = c("observed", "observed after origin", "forecast"))
  invisible(x)
}
