# Grid-search tuning of the analogue method

Evaluates every combination of window length, number of neighbours,
weighting scheme and horizon on a set of origins and reports the
normalised squared error (`nmse`, the cross-validation criterion of
Viboud et al. 2003) and the correlation. For each window length and
horizon the forecasts for all neighbour counts `1:max(v)` are obtained
from a single neighbour search, so large grids stay cheap.

## Usage

``` r
analogue_tune(
  x,
  origins,
  window = 1:11,
  v = 1:16,
  horizon = c(1, 2, 3, 4, 6, 10),
  weights = c("inverse", "equal"),
  library = c("cv", "prospective", "loso"),
  season = NULL,
  transform = NULL,
  eps = 1e-06
)

# S3 method for class 'analogue_tune'
summary(object, digits = 3, ...)

# S3 method for class 'analogue_tune'
plot(x, y = NULL, weights_plot = x$settings$weights[1], ...)
```

## Arguments

- x:

  For `analogue_tune()`, the incidence history: a numeric vector, matrix
  (weeks by regions), data frame of numeric columns, or `ts` object
  without missing values. For the methods, an `"analogue_tune"` object.

- origins:

  Whole numbers: the weeks to score, typically the epidemic and
  pre-epidemic weeks from
  [`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md).
  Origins that cannot be forecast at a given window length and horizon
  are skipped for that cell.

- window:

  Window lengths (in weeks) to try.

- v:

  Numbers of neighbours to try.

- horizon:

  Forecast horizons (weeks) to try.

- weights:

  Weighting schemes to try: any of `"inverse"` and `"equal"`.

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

- object:

  An `"analogue_tune"` object.

- digits:

  Number of digits for `nmse` and `cor`.

- ...:

  Not used.

- y:

  Ignored.

- weights_plot:

  Weighting scheme whose surface is drawn.

## Value

An object of class `"analogue_tune"`, a list with

- `grid`:

  data frame with one row per combination of `window`, `v`, `h` and
  `weights`, and columns `nmse` and `cor`;

- `best`:

  the row of `grid` with the lowest `nmse` for each horizon and
  weighting scheme;

- `settings`:

  the arguments used.

[`summary()`](https://rdrr.io/r/base/summary.html) returns `best`,
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
`nmse` surface for one weighting scheme, one panel per horizon, with the
best cell marked by a cross. The colour scale is chosen separately for
each panel (darker means higher error), so colours are not comparable
between panels.

## Details

By default the cross-validation library (`library = "cv"`) is used, as
in the paper. That makes tuning on a short record possible but means the
reported scores are *optimistic* for the selected cell: parameters
chosen and scored on the same weeks are not an out-of-sample performance
estimate. Series are always matched jointly on all columns of `x`.

## See also

[`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)
to score a chosen setting in real time.

## Examples

``` r
x <- sim_flu[, "region_1"]
ew <- epidemic_weeks(x, sim_flu$season)
tu <- analogue_tune(x, origins = which(ew$scored), window = c(3, 5, 7),
                    v = c(1, 3, 6, 12), horizon = c(2, 4))
summary(tu)
#>   window v h weights   n  nmse   cor
#> 1      7 3 2 inverse 549 0.132 0.932
#> 2      5 6 4 inverse 549 0.247 0.869
#> 3      7 3 2   equal 549 0.130 0.933
#> 4      5 3 4   equal 549 0.250 0.867
# \donttest{
plot(tu)

# }
```
