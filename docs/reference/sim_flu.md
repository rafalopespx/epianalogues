# Simulated weekly influenza-like-illness incidence for five regions

A synthetic data set used in the examples, tests and the introductory
vignette. It has 15 July-June seasons of weekly incidence (per 100,000
inhabitants) in five regions of different size. Each season has one
epidemic wave whose size, timing and shape vary from season to season;
the regions share the wave but differ somewhat in size and by a week or
two in timing, and weekly counts are noisy (negative binomial). The
first season (2000/01) is the largest in the record, so it is out of
range for any method that can only reproduce values it has already seen.
**The data are simulated and contain no real surveillance information.**
The generating script is installed with the package:
`system.file("scripts", "sim_flu.R", package = "epianalogues")`.

## Usage

``` r
sim_flu
```

## Format

A data frame with 780 rows (15 seasons of 52 weeks) and 8 variables:

- `year`:

  calendar year of the week;

- `week`:

  week of the year (1-52);

- `season`:

  season label, the calendar year in which the season starts in week 27
  (see
  [`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md));

- `region_1`:

  simulated weekly incidence per 100,000 inhabitants in region 1;

- `region_2`:

  simulated weekly incidence per 100,000 inhabitants in region 2;

- `region_3`:

  simulated weekly incidence per 100,000 inhabitants in region 3;

- `region_4`:

  simulated weekly incidence per 100,000 inhabitants in region 4;

- `region_5`:

  simulated weekly incidence per 100,000 inhabitants in region 5.

## Source

Simulated; see
`system.file("scripts", "sim_flu.R", package = "epianalogues")`.

## Details

Weeks are indexed 1 to 52 in every year, as in many surveillance data
sets; week 27 starts a season.

## Examples

``` r
head(sim_flu)
#>   year week season region_1 region_2 region_3 region_4 region_5
#> 1 2000   27   2000    0.381    0.286    0.281    0.000    0.278
#> 2 2000   28   2000    0.381    0.429    0.188    0.444    0.222
#> 3 2000   29   2000    0.286    0.214    0.375    0.000    0.167
#> 4 2000   30   2000    0.333    0.429    0.188    0.444    0.000
#> 5 2000   31   2000    0.190    0.286    0.188    0.000    0.389
#> 6 2000   32   2000    0.143    0.357    0.375    0.000    0.111
matplot(as.matrix(sim_flu[, grep("^region_", names(sim_flu))]), type = "l",
        lty = 1, xlab = "Week", ylab = "Incidence per 100,000")
```
