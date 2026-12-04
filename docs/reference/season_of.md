# Season labels for weekly surveillance data

Assigns each week to an influenza season that starts part-way through
the calendar year. The season is labelled by the calendar year in which
it starts, so the default (start in week 27, roughly 1 July) puts weeks
27-52 of 2005 and weeks 1-26 of 2006 in season 2005 ("2005/06").

## Usage

``` r
season_of(year, week, start_week = 27L)
```

## Arguments

- year:

  Calendar year of each week.

- week:

  Week number within the year (1-52 or 1-53).

- start_week:

  First week of a season. Weeks `>= start_week` belong to the season
  starting in `year`, earlier weeks to the season that started in the
  previous year.

## Value

An integer vector the length of `year`.

## See also

[`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md)

## Examples

``` r
season_of(c(2005, 2005, 2006, 2006), c(26, 27, 1, 26))
#> [1] 2004 2005 2005 2005
```
