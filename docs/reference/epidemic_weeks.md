# Identify epidemic and pre-epidemic weeks

Within each season, the epidemic is taken to run from the first to the
last week in which the series reaches `threshold` times that season's
peak, and the `pre` weeks before the first such week are labelled
pre-epidemic. Like the periodic-regression definition used by Viboud et
al. (2003), this rule is retrospective: it only decides *which weeks are
scored*, never what the forecaster is allowed to see. Scoring only these
weeks avoids flattering every method with the long flat off-season.

## Usage

``` r
epidemic_weeks(x, season, threshold = 0.05, pre = 4L, exclude = NULL)

# S3 method for class 'epidemic_weeks'
summary(object, ...)
```

## Arguments

- x:

  Numeric vector: the series used to define the epidemic, typically
  national counts or incidence.

- season:

  Vector of the same length giving each week's season (see
  [`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)).

- threshold:

  Fraction of the season's peak that marks the beginning and end of the
  epidemic (default 5%).

- pre:

  Number of pre-epidemic weeks (default 4).

- exclude:

  Seasons (values of `season`) to leave out, for example an incomplete
  last season whose peak has not been observed.

- object:

  An `"epidemic_weeks"` object.

- ...:

  Not used.

## Value

An object of class `"epidemic_weeks"`: a data frame with one row per
week and columns `season`, `epidemic`, `pre_epidemic` and `scored`
(either of the previous two).
[`summary()`](https://rdrr.io/r/base/summary.html) gives one row per
season with the peak value, the first and last epidemic week (as row
numbers), the number of epidemic weeks and the total.

## References

Viboud C, Boelle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
Prediction of the spread of influenza epidemics by the method of
analogues. *American Journal of Epidemiology* 158(10):996-1006.
[doi:10.1093/aje/kwg239](https://doi.org/10.1093/aje/kwg239)

## See also

[`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md),
[`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)

## Examples

``` r
ew <- epidemic_weeks(rowSums(sim_flu[, grep("^region_", names(sim_flu))]),
                     sim_flu$season)
head(summary(ew), 3)
#>   season    peak peak_week onset end epidemic_weeks    total
#> 1   2000 175.537        30    21  39             19 1579.005
#> 2   2001  54.944        87    76 100             25  669.045
#> 3   2002  28.785       129   108 155             48  363.335
table(ew$scored)
#> 
#> FALSE  TRUE 
#>   252   528 
```
