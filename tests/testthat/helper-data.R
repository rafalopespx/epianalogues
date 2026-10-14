# small deterministic series used across the tests
toy_series <- function(n = 120, seed = 1) {
  set.seed(seed)
  t <- seq_len(n)
  # three seasonal waves of different size plus a little noise
  y <- 5 * exp(-0.5 * ((t - 20) / 4)^2) +
    9 * exp(-0.5 * ((t - 60) / 5)^2) +
    3 * exp(-0.5 * ((t - 100) / 4)^2) + abs(rnorm(n, 0, 0.2))
  y
}

toy_regions <- function(n = 120) {
  y <- toy_series(n)
  cbind(a = y, b = 0.5 * y + 1, c = rev(y) * 0.3 + 0.2)
}

# brute-force reference implementation of one forecast (no vectorisation)
brute_forecast <- function(Y, origin, h, window, v, library = "prospective",
                           weights = "inverse", eps = 1e-6, season = NULL) {
  Y <- as.matrix(Y)
  n <- nrow(Y)
  dist_to <- function(s) {
    sum(vapply(0:(window - 1), function(j) sum((Y[origin - j, ] - Y[s - j, ])^2), 0))
  }
  ok <- function(s) {
    if (s + h > n) return(FALSE)
    switch(library,
           prospective = s + h <= origin,
           cv = abs(s - origin) > window - 1 + h,
           loso = season[s] != season[origin] && season[s + h] != season[origin])
  }
  cand <- Filter(ok, window:n)
  d <- vapply(cand, dist_to, 0)
  o <- order(d)[seq_len(min(v, length(cand)))]
  w <- if (weights == "inverse") 1 / (d[o] + eps) else rep(1, length(o))
  end <- cand[o]
  colSums(Y[end + h, , drop = FALSE] * w) / sum(w)
}
