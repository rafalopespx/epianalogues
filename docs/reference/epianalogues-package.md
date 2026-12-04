# epianalogues: Forecasting Epidemic Time Series with the Method of Analogues

Implements the nonparametric *method of analogues* (Lorenz 1969) as
applied to epidemic time series by Viboud et al. (2003). The current
state of an epidemic is described by a window of the last `window` weeks
of incidence (in one or several regions); the `v` historical windows
closest to it in squared Euclidean distance are located; and the
forecast `h` weeks ahead is a weighted average of the incidence observed
`h` weeks after those neighbouring windows.

## Main functions

- [`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)
  forecasts from one origin week.

- [`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)
  scores rolling-origin forecasts against naive and autoregressive
  benchmarks.

- [`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)
  grid search over window length, number of neighbours and weighting.

- [`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md),
  [`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)
  and
  [`aggregate_incidence()`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)
  prepare surveillance data.

- [`window_distance()`](https://rafalopespx.github.io/epianalogues/reference/window_distance.md)
  exposes the distance matrix used by the engine.

## Library protocols

Which historical windows may serve as analogues depends on the intended
use. `library = "prospective"` (the default) uses only information that
would have been available at the forecast origin and is what a real-time
user experiences. `library = "cv"` reproduces the leave-window-out
cross-validation of Viboud et al. (2003), which excludes only the
windows overlapping the origin and its forecast horizon and therefore
also uses *later* data; it is a tuning device, not a real-time
performance estimate. `library = "loso"` is leave-one-season-out.

## References

Viboud C, Boelle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
Prediction of the spread of influenza epidemics by the method of
analogues. *American Journal of Epidemiology* 158(10):996-1006.
[doi:10.1093/aje/kwg239](https://doi.org/10.1093/aje/kwg239)

Lorenz EN (1969). Atmospheric predictability as revealed by naturally
occurring analogues. *Journal of the Atmospheric Sciences* 26:636-646.

## See also

Useful links:

- <https://github.com/rafalopespx/epianalogues>

- <https://rafalopespx.github.io/epianalogues/>

- Report bugs at <https://github.com/rafalopespx/epianalogues/issues>

## Author

**Maintainer**: Rafael Lopes <lopes1313@gmail.com> (0000-0002-9416-6145)
