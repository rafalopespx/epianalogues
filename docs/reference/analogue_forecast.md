# Forecast an epidemic time series with the method of analogues

Forecasts the series `horizon` weeks beyond a forecast origin. The last
`window` weeks up to the origin are compared with every eligible
historical window; the `v` nearest ones (squared Euclidean distance) are
the *analogues*, and the forecast is the weighted average of the values
observed `h` weeks after each analogue window. With several series
(regions) the same analogues and weights are used for every series,
matched jointly on all of them.

## Usage

``` r
analogue_forecast(
  x,
  horizon = 1:4,
  origin = NULL,
  window = 5L,
  v = 3L,
  weights = c("inverse", "equal"),
  library = c("prospective", "cv", "loso"),
  season = NULL,
  transform = NULL,
  eps = 1e-06
)

# S3 method for class 'analogue_forecast'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)

# S3 method for class 'analogue_forecast'
plot(
  x,
  y = NULL,
  series = 1,
  history = 26,
  main = NULL,
  xlab = "Week index",
  ylab = "Incidence",
  ...
)
```

## Arguments

- x:

  For `analogue_forecast()`, the incidence history: a numeric vector,
  matrix (weeks by regions), data frame of numeric columns, or `ts`
  object without missing values. For the methods, an
  `"analogue_forecast"` object.

- horizon:

  Whole numbers: forecast horizons in weeks.

- origin:

  Index (row of `x`) of the week the forecast is made from. Defaults to
  the last week, i.e. a genuine forecast of the future. Using an earlier
  origin gives a retrospective forecast that can be compared with what
  happened.

- window:

  Number of weeks in the window that describes the current state
  (`l + 1` in the notation of the original paper, which used 5).

- v:

  Number of nearest neighbours. If fewer than `v` windows are eligible,
  all eligible windows are used.

- weights:

  `"inverse"` (weights proportional to the inverse squared distance, as
  in the paper) or `"equal"`.

- library:

  Which historical windows may serve as analogues: `"prospective"` (only
  windows whose outcome was known at the origin, i.e. a real-time
  forecast), `"cv"` (all windows that do not overlap the origin's window
  or horizon, as in the paper's cross-validation; uses data after the
  origin) or `"loso"` (leave-one-season-out; needs `season`).

- season:

  Optional vector with one season label per week; required for
  `library = "loso"`.

- transform:

  `NULL` or a function applied to the series before distances are
  computed; see
  [`window_distance()`](https://rafalopespx.github.io/epianalogues/reference/window_distance.md).

- eps:

  Small constant added to distances before inverting, so that an exact
  match does not produce an infinite weight.

- row.names, optional:

  Ignored; present for consistency with the generic.

- ...:

  Not used.

- y:

  Ignored.

- series:

  Name or number of the series to draw.

- history:

  Number of weeks of history to show before the origin.

- main, xlab, ylab:

  Plot title and axis labels.

## Value

An object of class `"analogue_forecast"`, a list with elements

- `forecast`:

  matrix of forecasts, one row per horizon and one column per series;

- `neighbours`:

  data frame with, for each horizon, the rank, the index of the last
  week (`end`), the squared `distance` and the normalised `weight` of
  every analogue;

- `origin`, `horizon`, `window`, `v`, `weights`, `library`:

  the settings used;

- `data`:

  the series as a numeric matrix.

Use [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) for a
long-format table of the forecasts and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) for a quick
graph.

## Details

Because the forecast is an average of values that have already been
observed, it can never leave the range of the historical record:
epidemics larger than anything in the library are necessarily
under-forecast.

## References

Viboud C, Boelle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
Prediction of the spread of influenza epidemics by the method of
analogues. *American Journal of Epidemiology* 158(10):996-1006.
[doi:10.1093/aje/kwg239](https://doi.org/10.1093/aje/kwg239)

## See also

[`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)
to score forecasts,
[`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)
to choose `window`, `v` and `weights`.

## Examples

``` r
# Forecast the next 1-6 weeks of region 1 at the end of the record
f <- analogue_forecast(sim_flu[, "region_1"], horizon = 1:6)
f
#> Method-of-analogues forecast
#>   origin: week 780 of 780 | window: 5 weeks | neighbours: 3 (inverse weights) | library: prospective
#> 
#> Forecast by horizon (weeks ahead):
#>   series
#> 1  0.575
#> 2  0.601
#> 3  0.871
#> 4  0.837
#> 5  1.229
#> 6  0.899

# Retrospective forecast made 4 weeks into the 2008/09 upswing, for all
# five regions at once (joint matching), compared with what happened
regions <- sim_flu[, grep("^region_", names(sim_flu))]
origin <- which(sim_flu$season == 2008)[32]
g <- analogue_forecast(regions, horizon = 1:4, origin = origin, v = 5)
round(g$forecast, 2)
#>   region_1 region_2 region_3 region_4 region_5
#> 1     1.21     1.16     1.72     1.58     1.12
#> 2     1.89     1.38     2.57     3.01     1.63
#> 3     2.86     2.09     3.86     3.52     2.31
#> 4     3.49     3.47     4.54     4.78     3.44
round(as.matrix(regions)[origin + 1:4, ], 2)
#>      region_1 region_2 region_3 region_4 region_5
#> [1,]     1.67     1.71     1.69     2.44     0.39
#> [2,]     3.24     3.29     1.94     3.11     1.00
#> [3,]     2.33     4.36     2.06     3.89     1.56
#> [4,]     2.14     7.21     3.25     5.22     2.06
```
