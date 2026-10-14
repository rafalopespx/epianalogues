# Internal engine --------------------------------------------------------------
#
# Terminology used throughout:
#   n       number of weeks in the series
#   window  number of weeks in a window (= l + 1 in Viboud et al. 2003)
#   l       window - 1
#   end     index of the last week of a window; windows are identified by `end`
#   origin  index of the week the forecast is made from (the "current" week T)
#   h       forecast horizon in weeks

# Coerce user input to a numeric weeks x series matrix ------------------------
as_series <- function(x, arg = "x") {
  if (is.data.frame(x)) {
    ok <- vapply(x, is.numeric, logical(1))
    if (!all(ok)) {
      stop("all columns of `", arg, "` must be numeric", call. = FALSE)
    }
    x <- as.matrix(x)
  }
  if (!(is.numeric(x) || is.logical(x))) {
    stop("`", arg, "` must be a numeric vector, matrix, data frame or ts object",
         call. = FALSE)
  }
  nm <- colnames(x)
  n <- NROW(x)
  K <- NCOL(x)
  X <- matrix(as.numeric(x), nrow = n, ncol = K)
  if (is.null(nm)) {
    nm <- if (K == 1L) "series" else paste0("series", seq_len(K))
  }
  colnames(X) <- nm
  if (n < 3L) {
    stop("`", arg, "` must have at least 3 rows (weeks)", call. = FALSE)
  }
  if (any(!is.finite(X))) {
    stop("`", arg, "` must not contain missing or infinite values; ",
         "windows with gaps cannot be compared", call. = FALSE)
  }
  X
}

check_count <- function(x, arg, min = 1L) {
  if (!is.numeric(x) || length(x) < 1L || anyNA(x) || any(x != round(x)) ||
      any(x < min)) {
    stop("`", arg, "` must be ", if (min == 1L) "positive" else paste0(">= ", min),
         " whole number(s)", call. = FALSE)
  }
  as.integer(x)
}

check_scalar_count <- function(x, arg, min = 1L) {
  x <- check_count(x, arg, min)
  if (length(x) != 1L) {
    stop("`", arg, "` must be a single whole number", call. = FALSE)
  }
  x
}

check_season <- function(season, n, required = FALSE) {
  if (is.null(season)) {
    if (required) {
      stop("`season` is required when `library = \"loso\"`", call. = FALSE)
    }
    return(NULL)
  }
  if (length(season) != n) {
    stop("`season` must have one entry per week (length ", n, ")", call. = FALSE)
  }
  if (anyNA(season)) {
    stop("`season` must not contain missing values", call. = FALSE)
  }
  season
}

apply_transform <- function(X, transform) {
  if (is.null(transform)) {
    return(X)
  }
  if (!is.function(transform)) {
    stop("`transform` must be NULL or a function", call. = FALSE)
  }
  Z <- transform(X)
  if (!is.numeric(Z) || length(Z) != length(X) || any(!is.finite(Z))) {
    stop("`transform` must return finite numeric values of the same shape as its input",
         call. = FALSE)
  }
  matrix(as.numeric(Z), nrow = nrow(X), ncol = ncol(X))
}

# Which windows (identified by their end week s) may be used as analogues for
# a forecast made from week `origin` at horizon `h`?
library_ok <- function(origin, h, l, n, library, season) {
  s <- (l + 1L):n
  ok <- (s + h) <= n
  if (library == "prospective") {
    ok <- ok & (s + h <= origin)
  } else if (library == "cv") {
    ok <- ok & (abs(s - origin) > l + h)
  } else if (library == "loso") {
    ok <- ok & season[s] != season[origin] &
      season[pmin(s + h, n)] != season[origin]
  }
  ok
}

# Nearest-neighbour forecast for one origin and one horizon. Returns the
# forecasts for 1, 2, ..., (at most) vmax neighbours at once (rows) in every
# series (columns), or NULL if no window is eligible.
#   D: squared distances between all windows (see window_distance)
#   Y: weeks x series matrix of the series to forecast
analog_core <- function(D, Y, l, origin, h, vmax, library, season, weights,
                        eps) {
  n <- nrow(Y)
  cand <- which(library_ok(origin, h, l, n, library, season))
  if (length(cand) == 0L) {
    return(NULL)
  }
  d <- D[origin - l, cand]
  o <- order(d)[seq_len(min(vmax, length(cand)))]
  end <- cand[o] + l
  w <- if (weights == "inverse") 1 / (d[o] + eps) else rep(1, length(o))
  fc <- apply(Y[end + h, , drop = FALSE] * w, 2, cumsum) / cumsum(w)
  if (is.null(dim(fc))) {
    fc <- matrix(fc, ncol = ncol(Y))
  }
  list(fc = fc, end = end, dist = d[o], w = w / sum(w))
}

# Squared-distance matrices, one per series (joint = FALSE) or a single one
make_distances <- function(X, window, transform, joint) {
  if (joint || ncol(X) == 1L) {
    list(window_distance(X, window, transform))
  } else {
    lapply(seq_len(ncol(X)), function(k) {
      window_distance(X[, k, drop = FALSE], window, transform)
    })
  }
}

# Forecasts for many origins at one horizon; returns an (origins x series)
# matrix (NA where no analogue is eligible), using `v` neighbours (or all
# eligible ones if there are fewer than `v`).
forecast_many <- function(Ds, X, window, origins, h, v, library, season,
                          weights, eps) {
  l <- window - 1L
  K <- ncol(X)
  one <- function(D, Yk, t) {
    r <- analog_core(D, Yk, l, t, h, v, library, season, weights, eps)
    if (is.null(r)) rep(NA_real_, ncol(Yk)) else r$fc[nrow(r$fc), ]
  }
  if (length(Ds) == 1L) {
    out <- vapply(origins, function(t) one(Ds[[1]], X, t), numeric(K))
    return(matrix(out, nrow = length(origins), ncol = K, byrow = TRUE))
  }
  vapply(seq_len(K), function(k) {
    vapply(origins, function(t) one(Ds[[k]], X[, k, drop = FALSE], t), numeric(1))
  }, numeric(length(origins)))
}

# Scores -----------------------------------------------------------------------
# obs, pred: matrices (rows = forecasts, columns = series)
score_matrix <- function(obs, pred) {
  keep <- stats::complete.cases(pred) & stats::complete.cases(obs)
  obs <- obs[keep, , drop = FALSE]
  pred <- pred[keep, , drop = FALSE]
  nn <- nrow(obs)
  if (nn == 0L) {
    return(c(n = 0, cor = NA_real_, rmse = NA_real_, nmse = NA_real_))
  }
  cors <- vapply(seq_len(ncol(obs)), function(k) {
    if (nn < 2L || sd(obs[, k]) == 0 || sd(pred[, k]) == 0) {
      NA_real_
    } else {
      cor(obs[, k], pred[, k])
    }
  }, numeric(1))
  mu <- matrix(colMeans(obs), nrow = nn, ncol = ncol(obs), byrow = TRUE)
  sst <- sum((obs - mu)^2)
  c(n = nn,
    cor = if (all(is.na(cors))) NA_real_ else mean(cors, na.rm = TRUE),
    rmse = sqrt(mean((obs - pred)^2)),
    nmse = if (sst > 0) sum((obs - pred)^2) / sst else NA_real_)
}
