#' epianalogues: Forecasting Epidemic Time Series with the Method of Analogues
#'
#' Implements the nonparametric *method of analogues* (Lorenz 1969) as applied
#' to epidemic time series by Viboud et al. (2003). The current state of an
#' epidemic is described by a window of the last `window` weeks of incidence
#' (in one or several regions); the `v` historical windows closest to it in
#' squared Euclidean distance are located; and the forecast `h` weeks ahead is a
#' weighted average of the incidence observed `h` weeks after those
#' neighbouring windows.
#'
#' @section Main functions:
#' * [analogue_forecast()] forecasts from one origin week.
#' * [analogue_evaluate()] scores rolling-origin forecasts against naive and
#'   autoregressive benchmarks.
#' * [analogue_tune()] grid search over window length, number of neighbours
#'   and weighting.
#' * [epidemic_weeks()], [season_of()] and [aggregate_incidence()] prepare
#'   surveillance data.
#' * [window_distance()] exposes the distance matrix used by the engine.
#'
#' @section Library protocols:
#' Which historical windows may serve as analogues depends on the intended
#' use. `library = "prospective"` (the default) uses only information that
#' would have been available at the forecast origin and is what a real-time
#' user experiences. `library = "cv"` reproduces the leave-window-out
#' cross-validation of Viboud et al. (2003), which excludes only the windows
#' overlapping the origin and its forecast horizon and therefore also uses
#' *later* data; it is a tuning device, not a real-time performance estimate.
#' `library = "loso"` is leave-one-season-out.
#'
#' @references
#' Viboud C, Boelle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
#' Prediction of the spread of influenza epidemics by the method of analogues.
#' *American Journal of Epidemiology* 158(10):996-1006.
#' \doi{10.1093/aje/kwg239}
#'
#' Lorenz EN (1969). Atmospheric predictability as revealed by naturally
#' occurring analogues. *Journal of the Atmospheric Sciences* 26:636-646.
#'
#' @keywords internal
#' @importFrom graphics abline axis box image legend lines par plot.new
#'   plot.window points title
#' @importFrom grDevices hcl.colors
#' @importFrom stats ar cor dist predict sd
"_PACKAGE"
