#' Season labels for weekly surveillance data
#'
#' Assigns each week to an influenza season that starts part-way through the
#' calendar year. The season is labelled by the calendar year in which it
#' starts, so the default (start in week 27, roughly 1 July) puts weeks 27-52
#' of 2005 and weeks 1-26 of 2006 in season 2005 ("2005/06").
#'
#' @param year Calendar year of each week.
#' @param week Week number within the year (1-52 or 1-53).
#' @param start_week First week of a season. Weeks `>= start_week` belong to the
#'   season starting in `year`, earlier weeks to the season that started in the
#'   previous year.
#'
#' @return An integer vector the length of `year`.
#' @seealso [epidemic_weeks()]
#' @export
#' @examples
#' season_of(c(2005, 2005, 2006, 2006), c(26, 27, 1, 26))
season_of <- function(year, week, start_week = 27L) {
  if (length(year) != length(week)) {
    stop("`year` and `week` must have the same length", call. = FALSE)
  }
  if (!is.numeric(year) || !is.numeric(week) || anyNA(year) || anyNA(week)) {
    stop("`year` and `week` must be numeric without missing values", call. = FALSE)
  }
  start_week <- check_scalar_count(start_week, "start_week")
  as.integer(ifelse(week >= start_week, year, year - 1L))
}

#' Identify epidemic and pre-epidemic weeks
#'
#' Within each season, the epidemic is taken to run from the first to the last
#' week in which the series reaches `threshold` times that season's peak, and
#' the `pre` weeks before the first such week are labelled pre-epidemic. Like
#' the periodic-regression definition used by Viboud et al. (2003), this rule
#' is retrospective: it only decides *which weeks are scored*, never what the
#' forecaster is allowed to see. Scoring only these weeks avoids flattering
#' every method with the long flat off-season.
#'
#' @param x Numeric vector: the series used to define the epidemic, typically
#'   national counts or incidence.
#' @param season Vector of the same length giving each week's season (see
#'   [season_of()]).
#' @param threshold Fraction of the season's peak that marks the beginning and
#'   end of the epidemic (default 5%).
#' @param pre Number of pre-epidemic weeks (default 4).
#' @param exclude Seasons (values of `season`) to leave out, for example an
#'   incomplete last season whose peak has not been observed.
#'
#' @return An object of class `"epidemic_weeks"`: a data frame with one row per
#'   week and columns `season`, `epidemic`, `pre_epidemic` and `scored` (either
#'   of the previous two). `summary()` gives one row per season with the peak
#'   value, the first and last epidemic week (as row numbers), the number of
#'   epidemic weeks and the total.
#' @references
#' Viboud C, Boelle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
#' Prediction of the spread of influenza epidemics by the method of analogues.
#' *American Journal of Epidemiology* 158(10):996-1006.
#' \doi{10.1093/aje/kwg239}
#' @seealso [season_of()], [analogue_evaluate()]
#' @export
#' @examples
#' ew <- epidemic_weeks(rowSums(sim_flu[, grep("^region_", names(sim_flu))]),
#'                      sim_flu$season)
#' head(summary(ew), 3)
#' table(ew$scored)
epidemic_weeks <- function(x, season, threshold = 0.05, pre = 4L,
                           exclude = NULL) {
  if (!is.numeric(x) || anyNA(x)) {
    stop("`x` must be a numeric vector without missing values", call. = FALSE)
  }
  if (length(season) != length(x)) {
    stop("`season` must have the same length as `x`", call. = FALSE)
  }
  if (!is.numeric(threshold) || length(threshold) != 1L || threshold <= 0 ||
      threshold >= 1) {
    stop("`threshold` must be a single number between 0 and 1", call. = FALSE)
  }
  pre <- check_scalar_count(pre, "pre", min = 0L)
  n <- length(x)
  epi <- pre_epi <- rep(FALSE, n)
  info <- list()
  for (s in setdiff(unique(season), exclude)) {
    idx <- which(season == s)
    pk <- max(x[idx])
    if (!(pk > 0)) {
      next
    }
    above <- idx[x[idx] >= threshold * pk]
    on <- min(above)
    off <- max(above)
    epi[on:off] <- TRUE
    if (pre > 0L && on > 1L) {
      pre_epi[max(1L, on - pre):(on - 1L)] <- TRUE
    }
    info[[length(info) + 1L]] <- data.frame(
      season = s, peak = pk, peak_week = idx[which.max(x[idx])],
      onset = on, end = off, epidemic_weeks = off - on + 1L,
      total = sum(x[idx]), stringsAsFactors = FALSE)
  }
  seasons <- if (length(info)) do.call(rbind, info) else NULL
  out <- data.frame(season = season, epidemic = epi, pre_epidemic = pre_epi,
                    scored = epi | pre_epi)
  structure(out, seasons = seasons, threshold = threshold, pre = pre,
            class = c("epidemic_weeks", "data.frame"))
}

#' @param object An `"epidemic_weeks"` object.
#' @param ... Not used.
#' @rdname epidemic_weeks
#' @method summary epidemic_weeks
#' @export
summary.epidemic_weeks <- function(object, ...) {
  s <- attr(object, "seasons")
  if (is.null(s)) {
    return(data.frame())
  }
  rownames(s) <- NULL
  s
}

#' @method print epidemic_weeks
#' @export
print.epidemic_weeks <- function(x, ...) {
  if (is.null(attr(x, "seasons"))) {
    return(NextMethod())
  }
  cat(sprintf("Epidemic weeks: threshold %g%% of seasonal peak, %d pre-epidemic weeks\n",
              100 * attr(x, "threshold"), attr(x, "pre")))
  cat(sprintf("  %d of %d weeks scored (%d epidemic, %d pre-epidemic)\n\n",
              sum(x$scored), nrow(x), sum(x$epidemic), sum(x$pre_epidemic)))
  print(summary(x), row.names = FALSE)
  invisible(x)
}

#' Aggregate case counts to regional or national incidence
#'
#' Sums case counts over the units (for example districts) belonging to each
#' group (for example regions) and divides by the corresponding population,
#' giving incidence per `per` inhabitants. This is how the national and regional
#' series of the vignettes are obtained from district-level counts.
#'
#' @param cases Numeric matrix of counts, weeks by units (a vector is treated
#'   as a single unit).
#' @param population Population of each unit: either a vector with one value
#'   per unit (constant over time) or a matrix of the same shape as `cases`
#'   (time-varying, for example the previous year-end population).
#' @param group Vector with one group label per unit (column of `cases`).
#'   `NULL` (default) aggregates all units into a single series.
#' @param per Multiplier of the incidence, by default 100,000.
#'
#' @return A numeric matrix with one row per week and one column per group
#'   (named by the group labels, sorted), or a single column named `"all"`.
#' @export
#' @examples
#' set.seed(1)
#' cases <- matrix(rpois(10 * 4, 5), nrow = 10, ncol = 4)   # 10 weeks, 4 districts
#' pop <- c(1e5, 2e5, 5e4, 1e5)
#' aggregate_incidence(cases, pop, group = c("north", "north", "south", "south"))
#' aggregate_incidence(cases, pop)    # national
aggregate_incidence <- function(cases, population, group = NULL, per = 1e5) {
  cases <- as.matrix(cases)
  if (!is.numeric(cases) || anyNA(cases)) {
    stop("`cases` must be numeric without missing values", call. = FALSE)
  }
  nr <- nrow(cases)
  nc <- ncol(cases)
  if (is.matrix(population) || is.data.frame(population)) {
    pop <- as.matrix(population)
    if (!identical(dim(pop), dim(cases))) {
      stop("`population` given as a matrix must have the same dimensions as `cases`",
           call. = FALSE)
    }
  } else {
    if (length(population) != nc) {
      stop("`population` must have one value per column of `cases`", call. = FALSE)
    }
    pop <- matrix(population, nrow = nr, ncol = nc, byrow = TRUE)
  }
  if (!is.numeric(pop) || anyNA(pop) || any(pop <= 0)) {
    stop("`population` must be positive and without missing values", call. = FALSE)
  }
  if (is.null(group)) {
    group <- rep("all", nc)
  }
  if (length(group) != nc) {
    stop("`group` must have one label per column of `cases`", call. = FALSE)
  }
  labs <- sort(unique(group))
  out <- vapply(labs, function(g) {
    sel <- which(group == g)
    rowSums(cases[, sel, drop = FALSE]) / rowSums(pop[, sel, drop = FALSE]) * per
  }, numeric(nr))
  out <- matrix(out, nrow = nr, ncol = length(labs), dimnames = list(NULL, as.character(labs)))
  out
}
