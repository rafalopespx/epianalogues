# Squared Euclidean distances between all windows of a series

Computes, once, the squared Euclidean distance between every pair of
windows of `window` consecutive weeks. For several series (regions) the
window is a weeks-by-regions block and the distance sums over lags *and*
regions, which is the joint matching used by Viboud et al. (2003) to
forecast all regions from the same neighbours.

## Usage

``` r
window_distance(x, window = 5L, transform = NULL)
```

## Arguments

- x:

  A numeric vector, matrix (weeks by regions), data frame of numeric
  columns, or `ts` object. Missing values are not allowed.

- window:

  Number of weeks in a window (`l + 1` in the notation of the original
  paper). A whole number between 1 and `nrow(x) - 1`.

- transform:

  `NULL` (distances on the raw scale) or a function applied to the
  series before the distances are computed, for example `sqrt` or
  `function(z) log(z + 0.05)`. It affects only the matching; forecasts
  are always averages of the untransformed series.

## Value

A symmetric numeric matrix with `nrow(x) - window + 1` rows and columns.

## Details

Row and column `i` of the result refer to the window ending at week
`i + window - 1`; the first window ends at week `window`.

## See also

[`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)

## Examples

``` r
D <- window_distance(sim_flu[, "region_1"], window = 5)
dim(D)
#> [1] 776 776
# the window ending at week 100 is at distance zero from itself
D[100 - 4, 100 - 4]
#> [1] 0
```
