#' Squared Euclidean distances between all windows of a series
#'
#' Computes, once, the squared Euclidean distance between every pair of
#' windows of `window` consecutive weeks. For several series (regions) the
#' window is a weeks-by-regions block and the distance sums over lags *and*
#' regions, which is the joint matching used by Viboud et al. (2003) to
#' forecast all regions from the same neighbours.
#'
#' Row and column `i` of the result refer to the window ending at week
#' `i + window - 1`; the first window ends at week `window`.
#'
#' @param x A numeric vector, matrix (weeks by regions), data frame of numeric
#'   columns, or `ts` object. Missing values are not allowed.
#' @param window Number of weeks in a window (`l + 1` in the notation of the
#'   original paper). A whole number between 1 and `nrow(x) - 1`.
#' @param transform `NULL` (distances on the raw scale) or a function applied
#'   to the series before the distances are computed, for example `sqrt` or
#'   `function(z) log(z + 0.05)`. It affects only the matching; forecasts are
#'   always averages of the untransformed series.
#'
#' @return A symmetric numeric matrix with `nrow(x) - window + 1` rows and
#'   columns.
#' @seealso [analogue_forecast()]
#' @export
#' @examples
#' D <- window_distance(sim_flu[, "region_1"], window = 5)
#' dim(D)
#' # the window ending at week 100 is at distance zero from itself
#' D[100 - 4, 100 - 4]
window_distance <- function(x, window = 5L, transform = NULL) {
  X <- as_series(x)
  window <- check_scalar_count(window, "window")
  n <- nrow(X)
  if (window >= n) {
    stop("`window` must be smaller than the number of weeks (", n, ")",
         call. = FALSE)
  }
  l <- window - 1L
  Z <- apply_transform(X, transform)
  E <- do.call(cbind, lapply(0:l, function(j) {
    Z[(l + 1L - j):(n - j), , drop = FALSE]
  }))
  D <- as.matrix(dist(E))^2
  dimnames(D) <- NULL
  D
}
