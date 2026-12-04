# Aggregate case counts to regional or national incidence

Sums case counts over the units (for example districts) belonging to
each group (for example regions) and divides by the corresponding
population, giving incidence per `per` inhabitants. This is how the
national and regional series of the vignettes are obtained from
district-level counts.

## Usage

``` r
aggregate_incidence(cases, population, group = NULL, per = 1e+05)
```

## Arguments

- cases:

  Numeric matrix of counts, weeks by units (a vector is treated as a
  single unit).

- population:

  Population of each unit: either a vector with one value per unit
  (constant over time) or a matrix of the same shape as `cases`
  (time-varying, for example the previous year-end population).

- group:

  Vector with one group label per unit (column of `cases`). `NULL`
  (default) aggregates all units into a single series.

- per:

  Multiplier of the incidence, by default 100,000.

## Value

A numeric matrix with one row per week and one column per group (named
by the group labels, sorted), or a single column named `"all"`.

## Examples

``` r
set.seed(1)
cases <- matrix(rpois(10 * 4, 5), nrow = 10, ncol = 4)   # 10 weeks, 4 districts
pop <- c(1e5, 2e5, 5e4, 1e5)
aggregate_incidence(cases, pop, group = c("north", "north", "south", "south"))
#>          north    south
#>  [1,] 2.333333 9.333333
#>  [2,] 2.333333 5.333333
#>  [3,] 3.666667 7.333333
#>  [4,] 4.000000 4.000000
#>  [5,] 3.333333 7.333333
#>  [6,] 4.333333 6.666667
#>  [7,] 5.000000 5.333333
#>  [8,] 5.666667 4.000000
#>  [9,] 3.333333 9.333333
#> [10,] 3.000000 5.333333
aggregate_incidence(cases, pop)    # national
#>            all
#>  [1,] 4.666667
#>  [2,] 3.333333
#>  [3,] 4.888889
#>  [4,] 4.000000
#>  [5,] 4.666667
#>  [6,] 5.111111
#>  [7,] 5.111111
#>  [8,] 5.111111
#>  [9,] 5.333333
#> [10,] 3.777778
```
