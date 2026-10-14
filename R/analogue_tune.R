#' Grid-search tuning of the analogue method
#'
#' Evaluates every combination of window length, number of neighbours,
#' weighting scheme and horizon on a set of origins and reports the
#' normalised squared error (`nmse`, the cross-validation criterion of Viboud
#' et al. 2003) and the correlation. For each window length and horizon the
#' forecasts for all neighbour counts `1:max(v)` are obtained from a single
#' neighbour search, so large grids stay cheap.
#'
#' By default the cross-validation library (`library = "cv"`) is used, as in
#' the paper. That makes tuning on a short record possible but means the
#' reported scores are *optimistic* for the selected cell: parameters chosen
#' and scored on the same weeks are not an out-of-sample performance estimate.
#' Series are always matched jointly on all columns of `x`.
#'
#' @inheritParams analogue_forecast
#' @param x For `analogue_tune()`, the incidence history: a numeric vector,
#'   matrix (weeks by regions), data frame of numeric columns, or `ts` object
#'   without missing values. For the methods, an `"analogue_tune"` object.
#' @param origins Whole numbers: the weeks to score, typically the epidemic and
#'   pre-epidemic weeks from [epidemic_weeks()]. Origins that cannot be
#'   forecast at a given window length and horizon are skipped for that cell.
#' @param window Window lengths (in weeks) to try.
#' @param v Numbers of neighbours to try.
#' @param horizon Forecast horizons (weeks) to try.
#' @param weights Weighting schemes to try: any of `"inverse"` and `"equal"`.
#'
#' @return An object of class `"analogue_tune"`, a list with
#'   \describe{
#'   \item{`grid`}{data frame with one row per combination of `window`, `v`,
#'     `h` and `weights`, and columns `nmse` and `cor`;}
#'   \item{`best`}{the row of `grid` with the lowest `nmse` for each horizon
#'     and weighting scheme;}
#'   \item{`settings`}{the arguments used.}
#'   }
#'   `summary()` returns `best`, `plot()` draws the `nmse` surface for one
#'   weighting scheme, one panel per horizon, with the best cell marked by a
#'   cross. The colour scale is chosen separately for each panel (darker means
#'   higher error), so colours are not comparable between panels.
#'
#' @seealso [analogue_evaluate()] to score a chosen setting in real time.
#' @export
#' @examples
#' x <- sim_flu[, "region_1"]
#' ew <- epidemic_weeks(x, sim_flu$season)
#' tu <- analogue_tune(x, origins = which(ew$scored), window = c(3, 5, 7),
#'                     v = c(1, 3, 6, 12), horizon = c(2, 4))
#' summary(tu)
#' \donttest{
#' plot(tu)
#' }
analogue_tune <- function(x, origins, window = 1:11, v = 1:16,
                          horizon = c(1, 2, 3, 4, 6, 10),
                          weights = c("inverse", "equal"),
                          library = c("cv", "prospective", "loso"),
                          season = NULL, transform = NULL, eps = 1e-6) {
  library <- match.arg(library)
  weights <- match.arg(weights, c("inverse", "equal"), several.ok = TRUE)
  weights <- unique(weights)
  X <- as_series(x)
  n <- nrow(X)
  window <- sort(unique(check_count(window, "window")))
  v <- sort(unique(check_count(v, "v")))
  horizon <- sort(unique(check_count(horizon, "horizon")))
  origins <- sort(unique(check_count(origins, "origins")))
  if (any(origins > n)) {
    stop("`origins` must not exceed the number of weeks (", n, ")", call. = FALSE)
  }
  if (max(window) >= n) {
    stop("all `window` values must be smaller than the number of weeks (", n,
         ")", call. = FALSE)
  }
  season <- check_season(season, n, required = library == "loso")
  vmax <- max(v)

  rows <- list()
  for (w in window) {
    l <- w - 1L
    D <- window_distance(X, w, transform)
    for (h in horizon) {
      Tt <- origins[origins >= w & origins + h <= n]
      if (length(Tt) == 0L) {
        next
      }
      obs <- X[Tt + h, , drop = FALSE]
      for (wt in weights) {
        # array: neighbour count x origin x series
        P <- array(NA_real_, c(vmax, length(Tt), ncol(X)))
        for (i in seq_along(Tt)) {
          r <- analog_core(D, X, l, Tt[i], h, vmax, library, season, wt, eps)
          if (is.null(r)) next
          fc <- r$fc
          idx <- pmin(seq_len(vmax), nrow(fc))   # fewer eligible windows than vmax
          P[, i, ] <- fc[idx, , drop = FALSE]
        }
        for (vv in v) {
          Pv <- matrix(P[vv, , ], nrow = length(Tt), ncol = ncol(X))
          sc <- score_matrix(obs, Pv)
          rows[[length(rows) + 1L]] <- data.frame(
            window = w, v = vv, h = h, weights = wt, n = sc[["n"]],
            nmse = sc[["nmse"]], cor = sc[["cor"]], stringsAsFactors = FALSE)
        }
      }
    }
  }
  if (length(rows) == 0L) {
    stop("no origin can be forecast with the requested windows and horizons",
         call. = FALSE)
  }
  grid <- do.call(rbind, rows)
  rownames(grid) <- NULL
  structure(list(grid = grid, best = best_cells(grid),
                 settings = list(window = window, v = v, horizon = horizon,
                                 weights = weights, library = library,
                                 n_origins = length(origins))),
            class = "analogue_tune")
}

best_cells <- function(grid) {
  key <- paste(grid$h, grid$weights)
  best <- do.call(rbind, lapply(split(seq_len(nrow(grid)), key), function(i) {
    g <- grid[i, , drop = FALSE]
    g[which.min(g$nmse), , drop = FALSE]
  }))
  best <- best[order(best$weights != "inverse", best$h), , drop = FALSE]
  rownames(best) <- NULL
  best
}

#' @export
print.analogue_tune <- function(x, digits = 3, ...) {
  s <- x$settings
  cat("Grid search for the method of analogues\n")
  cat(sprintf("  %d window lengths x %d neighbour counts x %d horizons x %d weightings | library: %s | %d origins\n\n",
              length(s$window), length(s$v), length(s$horizon),
              length(s$weights), s$library, s$n_origins))
  cat("Best cell per horizon and weighting (lowest nmse):\n")
  print(summary(x, digits = digits), row.names = FALSE)
  invisible(x)
}

#' @param object An `"analogue_tune"` object.
#' @param digits Number of digits for `nmse` and `cor`.
#' @rdname analogue_tune
#' @method summary analogue_tune
#' @export
summary.analogue_tune <- function(object, digits = 3, ...) {
  b <- object$best
  b$nmse <- round(b$nmse, digits)
  b$cor <- round(b$cor, digits)
  b
}

#' @param y Ignored.
#' @param weights_plot Weighting scheme whose surface is drawn.
#' @param ... Not used.
#' @rdname analogue_tune
#' @method plot analogue_tune
#' @export
plot.analogue_tune <- function(x, y = NULL, weights_plot = x$settings$weights[1], ...) {
  g <- x$grid[x$grid$weights == weights_plot, , drop = FALSE]
  if (nrow(g) == 0L) {
    stop("no results for weighting scheme '", weights_plot, "'", call. = FALSE)
  }
  hs <- sort(unique(g$h))
  op <- par(mfrow = c(1, length(hs)), mar = c(4, 4, 3, 1))
  on.exit(par(op))
  for (h in hs) {
    gh <- g[g$h == h, ]
    ws <- sort(unique(gh$window))
    vs <- sort(unique(gh$v))
    z <- matrix(NA_real_, length(ws), length(vs))
    z[cbind(match(gh$window, ws), match(gh$v, vs))] <- gh$nmse
    image(seq_along(ws), seq_along(vs), z, axes = FALSE,
          col = rev(hcl.colors(32, "viridis")), xlab = "Window (weeks)",
          ylab = "Neighbours v")
    axis(1, at = seq_along(ws), labels = ws)
    axis(2, at = seq_along(vs), labels = vs, las = 1)
    box()
    ib <- which(z == min(z, na.rm = TRUE), arr.ind = TRUE)[1, ]
    points(ib[1], ib[2], pch = 4, col = "white", lwd = 2, cex = 1.5)
    title(main = paste0("h = ", h, " (", weights_plot, " weights)"), cex.main = 0.9)
  }
  invisible(x)
}
