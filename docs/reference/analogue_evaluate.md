# Rolling-origin evaluation of analogue forecasts

Forecasts every week in `origins` at every horizon, using only the
settings given, and scores the forecasts against what was observed.
Naive (persistence) and autoregressive benchmarks can be scored on
exactly the same origins and targets.

## Usage

``` r
analogue_evaluate(
  x,
  origins = NULL,
  window = 5L,
  v = 3L,
  horizon = 1:10,
  library = c("prospective", "cv", "loso"),
  weights = c("inverse", "equal"),
  transform = NULL,
  joint = TRUE,
  season = NULL,
  benchmarks = c("naive", "ar"),
  ar_order_max = 10L,
  eps = 1e-06,
  label = "analogues"
)

# S3 method for class 'analogue_evaluation'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)

# S3 method for class 'analogue_evaluation'
plot(
  x,
  y = NULL,
  metric = c("cor", "rmse", "nmse"),
  main = NULL,
  xlab = "Forecast horizon (weeks)",
  ylab = NULL,
  ...
)
```

## Arguments

- x:

  For `analogue_evaluate()`, the incidence history: a numeric vector,
  matrix (weeks by regions), data frame of numeric columns, or `ts`
  object without missing values. For the methods, an
  `"analogue_evaluation"` object.

- origins:

  Whole numbers: the weeks (rows of `x`) forecasts are made from. For a
  fair score restrict them to the weeks you care about, for example
  epidemic and pre-epidemic weeks from
  [`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md),
  and, for `library = "prospective"`, leave an initial stretch of
  history as the starting library. Origins that cannot be forecast at a
  horizon (`origin < window`, `origin + h > nrow(x)`) are skipped for
  that horizon. Defaults to every week from `window` to `nrow(x) - 1`.

- window:

  Number of weeks in the window that describes the current state
  (`l + 1` in the notation of the original paper, which used 5).

- v:

  Number of nearest neighbours. If fewer than `v` windows are eligible,
  all eligible windows are used.

- horizon:

  Whole numbers: forecast horizons in weeks.

- library:

  Which historical windows may serve as analogues: `"prospective"` (only
  windows whose outcome was known at the origin, i.e. a real-time
  forecast), `"cv"` (all windows that do not overlap the origin's window
  or horizon, as in the paper's cross-validation; uses data after the
  origin) or `"loso"` (leave-one-season-out; needs `season`).

- weights:

  `"inverse"` (weights proportional to the inverse squared distance, as
  in the paper) or `"equal"`.

- transform:

  `NULL` or a function applied to the series before distances are
  computed; see
  [`window_distance()`](https://rafalopespx.github.io/epianalogues/reference/window_distance.md).

- joint:

  If `TRUE` (default) and `x` has several columns, windows are matched
  jointly on all series and the same analogues serve every series. If
  `FALSE`, each series is matched on its own history.

- season:

  Optional vector with one season label per week; required for
  `library = "loso"`.

- benchmarks:

  Any of `"naive"` and `"ar"`, or `character(0)` for none.

- ar_order_max:

  Maximum autoregressive order for the `"ar"` benchmark.

- eps:

  Small constant added to distances before inverting, so that an exact
  match does not produce an infinite weight.

- label:

  Name used for the analogue method in the results.

- row.names, optional:

  Ignored.

- ...:

  Not used.

- y:

  Ignored.

- metric:

  Score to plot: `"cor"`, `"rmse"` or `"nmse"`.

- main, xlab, ylab:

  Plot title and axis labels.

## Value

An object of class `"analogue_evaluation"`, a list with

- `scores`:

  data frame with one row per method and horizon: columns `method`, `h`,
  `n` (number of origins scored), `cor`, `rmse` and `nmse`;

- `predictions`:

  long data frame with `method`, `origin`, `h`, `target`, `series`,
  `observed` and `forecast`, for plotting or custom scores;

- `settings`:

  list of the arguments used.

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
the scores. Scores from several runs can be compared by combining the
`scores` data frames with
[`rbind()`](https://rdrr.io/r/base/cbind.html).

## Details

Three scores are reported per method and horizon, pooled over origins
and series:

- `cor`:

  Pearson correlation between observed and forecast values, computed
  separately for each series and then averaged (as in Viboud et al.
  2003);

- `rmse`:

  root mean squared error, in the units of `x`;

- `nmse`:

  the normalised squared error \\(\sum (I - F)^2 / \sum (I - \bar
  I)^2\\), with the mean taken per series: 0 is perfect and 1 is no
  better than always forecasting the mean of the scored weeks. This is
  the cross-validation criterion of the original paper.

Benchmarks:

- `"naive"`:

  forecasts the value at the origin for every horizon;

- `"ar"`:

  a linear autoregressive model refitted at every origin on the data up
  to that origin only, with the order chosen by AIC (up to
  `ar_order_max`, via [`stats::ar()`](https://rdrr.io/r/stats/ar.html))
  and forecasts iterated forward; negative forecasts are set to zero. It
  has no seasonal or trend terms.

## See also

[`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md),
[`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)

## Examples

``` r
x <- sim_flu[, "region_1"]
ew <- epidemic_weeks(x, sim_flu$season)
# score real-time forecasts for the last five seasons only
origins <- which(ew$scored & sim_flu$season >= 2010)
ev <- analogue_evaluate(x, origins = origins, horizon = c(1, 4, 8))
ev
#> Rolling-origin evaluation of analogue forecasts
#>   window: 5 weeks | neighbours: 3 (inverse weights) | library: prospective | joint matching
#>   origins requested: 187 | horizons: 1, 4, 8
#> 
#>     method h   n   cor  rmse  nmse
#>  analogues 1 187 0.943 1.597 0.127
#>  analogues 4 187 0.836 2.649 0.349
#>  analogues 8 184 0.679 3.815 0.706
#>      naive 1 187 0.951 1.406 0.098
#>      naive 4 187 0.688 3.543 0.625
#>      naive 8 184 0.134 5.957 1.722
#>         AR 1 187 0.962 1.227 0.075
#>         AR 4 187 0.846 2.415 0.290
#>         AR 8 184 0.483 3.997 0.775
# the same origins under the paper's cross-validation protocol
ev_cv <- analogue_evaluate(x, origins = origins, horizon = c(1, 4, 8),
                           library = "cv", benchmarks = character(0),
                           label = "analogues (cv)")
rbind(ev$scores, ev_cv$scores)
#>            method h   n       cor     rmse       nmse
#> 1       analogues 1 187 0.9430393 1.596946 0.12693093
#> 2       analogues 4 187 0.8361636 2.648827 0.34904436
#> 3       analogues 8 184 0.6788334 3.814731 0.70622706
#> 4           naive 1 187 0.9508502 1.406287 0.09843175
#> 5           naive 4 187 0.6880310 3.543338 0.62459524
#> 6           naive 8 184 0.1343749 5.956541 1.72188774
#> 7              AR 1 187 0.9624451 1.226753 0.07490332
#> 8              AR 4 187 0.8458887 2.414685 0.29006454
#> 9              AR 8 184 0.4833884 3.997377 0.77547307
#> 10 analogues (cv) 1 187 0.9407415 1.562180 0.12146446
#> 11 analogues (cv) 4 187 0.8398002 2.599328 0.33612092
#> 12 analogues (cv) 8 184 0.6710849 3.810517 0.70466788
```
