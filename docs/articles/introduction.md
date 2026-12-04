# Getting started with epianalogues

## The method in one paragraph

The **method of analogues** (Lorenz 1969; applied to influenza by Viboud
et al. 2003) forecasts an epidemic by looking for its own past. The
current state is described by the last `window` weeks of incidence.
Every earlier window is compared with it by squared Euclidean distance,
and the `v` closest ones, the *analogues*, are kept. The forecast `h`
weeks ahead is the weighted average of what was observed `h` weeks after
each analogue, with weights proportional to the inverse distance. With
several regions the window becomes a weeks-by-regions block, the
distance sums over regions as well as weeks, and the same analogues are
used for every region.

No transmission model, seasonal term or distributional assumption is
involved, which is both its appeal and its limit: a forecast is an
average of values that have already happened, so it can never exceed the
largest value in the historical record.

This vignette uses `sim_flu`, a **simulated** data set shipped with the
package (15 July-June seasons of weekly incidence in five regions), to
walk through the main functions. A second vignette, *Influenza in
Bavaria and Baden-Württemberg*, uses real surveillance data.

\
`regions`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``sim_flu``[``, `[`grep`](https://rdrr.io/r/base/grep.html)`(``"^region_"``, `[`names`](https://rdrr.io/r/base/names.html)`(``sim_flu``)``)``]``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``sim_flu``, ``3``)`\
`#>   year week season region_1 region_2 region_3 region_4 region_5`\
`#> 1 2000   27   2000    0.381    0.286    0.281    0.000    0.278`\
`#> 2 2000   28   2000    0.381    0.429    0.188    0.444    0.222`\
`#> 3 2000   29   2000    0.286    0.214    0.375    0.000    0.167`

## Epidemic weeks and seasons

Forecasts are usually scored only on epidemic and pre-epidemic weeks.
Scoring on the long flat off-season would flatter every method,
including “no change”.
[`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)
labels weeks with their July-June season, and
[`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md)
marks, in every season, the weeks from the first to the last one at
which the series reaches 5% of that season’s peak, plus the four weeks
before.

\
`` # the `season` column of sim_flu was made this way ``\
[`identical`](https://rdrr.io/r/base/identical.html)`(`[`season_of`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)`(``sim_flu``$``year``, ``sim_flu``$``week``)``, ``sim_flu``$``season``)`\
`#> [1] TRUE`

\
`total`` ``<-`` `[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``regions``)``       ``# any aggregate series can define the epidemic weeks`\
`ew`` ``<-`` `[`epidemic_weeks`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md)`(``total``, ``sim_flu``$``season``)`\
`ew`\
`#> Epidemic weeks: threshold 5% of seasonal peak, 4 pre-epidemic weeks`\
`#>   528 of 780 weeks scored (469 epidemic, 60 pre-epidemic)`\
`#> `\
`#>  season  peak peak_week onset end epidemic_weeks total`\
`#>    2000 175.5        30    21  39             19  1579`\
`#>    2001  54.9        87    76 100             25   669`\
`#>    2002  28.8       129   108 155             48   363`\
`#>    2003 124.9       183   172 196             25  1601`\
`#>    2004  52.4       240   229 254             26   682`\
`#>    2005  23.3       287   261 311             51   296`\
`#>    2006  28.8       339   315 353             39   362`\
`#>    2007 111.4       394   387 404             18   978`\
`#>    2008  32.9       457   417 468             52   386`\
`#>    2009  64.0       502   491 514             24   744`\
`#>    2010 110.9       552   543 565             23  1229`\
`#>    2011  44.6       601   591 614             24   547`\
`#>    2012  49.3       655   647 670             24   593`\
`#>    2013  30.4       710   677 728             52   456`\
`#>    2014  54.4       766   758 776             19   571`

\
`shade`` ``<-`` ``function``(``flag``, ``x`` ``=`` `[`seq_along`](https://rdrr.io/r/base/seq.html)`(``flag``)``, ``col`` ``=`` ``"#E69F0040"``)`` ``{`\
`  ``r`` ``<-`` `[`rle`](https://rdrr.io/r/base/rle.html)`(``flag``)`\
`  ``end`` ``<-`` `[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(``r``$``lengths``)`\
`  ``start`` ``<-`` ``end`` ``-`` ``r``$``lengths`` ``+`` ``1`\
`  ``for`` ``(``i`` ``in`` `[`which`](https://rdrr.io/r/base/which.html)`(``r``$``values``)``)`` ``{`\
`    `[`rect`](https://rdrr.io/r/graphics/rect.html)`(``x``[``start``[``i``]``]`` ``-`` ``0.5``, ``-``1e6``, ``x``[``end``[``i``]``]`` ``+`` ``0.5``, ``1e6``, col ``=`` ``col``, border ``=`` ``NA``)`\
`  ``}`\
`}`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``total``, type ``=`` ``"n"``, xlab ``=`` ``"Week index"``, ylab ``=`` ``"Summed incidence per 100,000"``,`\
`     main ``=`` ``"Simulated series; shaded weeks are scored"``)`\
`shade``(``ew``$``scored``)`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``total``)`

![](introduction_files/figure-html/fig-data-1.png)

## One forecast

[`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)
forecasts from one origin week. With `library = "prospective"` (the
default) only windows whose outcome was already known at the origin can
be analogues, which is what a real-time user has. Here we pretend to
stand four weeks after the onset of the 2012/13 epidemic and forecast
the next six weeks in all five regions at once.

\
`s`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``ew``)`\
`origin`` ``<-`` ``s``$``onset``[``s``$``season`` ``==`` ``2012``]`` ``+`` ``4`\
`f`` ``<-`` `[`analogue_forecast`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)`(``regions``, horizon ``=`` ``1``:``6``, origin ``=`` ``origin``, window ``=`` ``5``, v ``=`` ``5``)`\
`f`\
`#> Method-of-analogues forecast`\
`#>   origin: week 651 of 780 | window: 5 weeks | neighbours: 5 (inverse weights) | library: prospective`\
`#> `\
`#> Forecast by horizon (weeks ahead):`\
`#>   region_1 region_2 region_3 region_4 region_5`\
`#> 1     5.74     4.87     3.77     6.26      7.1`\
`#> 2     7.62     7.93     6.04     9.26     10.6`\
`#> 3    10.78     9.45     7.77    11.91     13.8`\
`#> 4    12.56    11.19    11.27    13.54     17.5`\
`#> 5    17.21    15.53    11.91    16.87     17.6`\
`#> 6    17.15    16.76    13.74    19.46     18.8`

The neighbours that produced the forecast, with their distances and
weights, are kept in the result (for horizon 1 here):

\
[`subset`](https://rdrr.io/r/base/subset.html)`(``f``$``neighbours``, ``horizon`` ``==`` ``1``)`\
`#>   horizon rank end distance weight`\
`#> 1       1    1 545     23.4  0.257`\
`#> 2       1    2 650     28.2  0.213`\
`#> 3       1    3  23     30.0  0.200`\
`#> 4       1    4 546     34.3  0.175`\
`#> 5       1    5 332     38.9  0.154`

and the forecast can be set against what actually happened, for one
region:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``f``, series ``=`` ``"region_3"``, history ``=`` ``30``)`

![](introduction_files/figure-html/fig-forecast-1.png)

\
`obs`` ``<-`` ``regions``[``origin`` ``+`` ``1``:``6``, ``"region_3"``]`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``horizon ``=`` ``1``:``6``, forecast ``=`` ``f``$``forecast``[``, ``"region_3"``]``, observed ``=`` ``obs``)`\
`#>   horizon forecast observed`\
`#> 1       1     3.77     1.81`\
`#> 2       2     6.05     3.94`\
`#> 3       3     7.77     4.06`\
`#> 4       4    11.27     6.19`\
`#> 5       5    11.91     5.53`\
`#> 6       6    13.74     6.88`

In this region the forecast is too high at every horizon. Three of the
five analogue windows (ending in weeks 23, 545 and 546) come from the
2000/01 and 2010/11 epidemics, whose peaks were much higher than that of
2012/13. Distances are computed on raw incidence, so the method matches
the *size* of an epidemic as well as its shape, and a larger epidemic
that looks like the start of the current one pulls the forecast up.

## Scoring forecasts in real time

One origin is an anecdote.
[`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)
repeats the forecast at many origins and scores it against the naive
forecast (“same as now”) and an autoregressive model refitted at every
origin. We score the epidemic and pre-epidemic weeks from 2005/06 on, so
that the first five seasons serve as the starting library.

\
`origins`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored`` ``&`` ``sim_flu``$``season`` ``>=`` ``2005``)`\
`ev`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``regions``, origins ``=`` ``origins``, horizon ``=`` ``1``:``8``,`\
`                        window ``=`` ``5``, v ``=`` ``3``, library ``=`` ``"prospective"``)`\
`ev`\
`#> Rolling-origin evaluation of analogue forecasts`\
`#>   window: 5 weeks | neighbours: 3 (inverse weights) | library: prospective | joint matching`\
`#>   origins requested: 361 | horizons: 1, 2, 3, 4, 5, 6, 7, 8`\
`#> `\
`#>     method h   n   cor rmse  nmse`\
`#>  analogues 1 361 0.938 1.67 0.129`\
`#>  analogues 2 361 0.893 2.25 0.234`\
`#>  analogues 3 361 0.848 2.72 0.345`\
`#>  analogues 4 361 0.799 3.20 0.477`\
`#>  analogues 5 360 0.741 3.75 0.649`\
`#>  analogues 6 359 0.680 4.31 0.855`\
`#>  analogues 7 358 0.616 4.83 1.066`\
`#>  analogues 8 357 0.565 5.23 1.245`\
`#>      naive 1 361 0.944 1.54 0.111`\
`#>      naive 2 361 0.881 2.26 0.238`\
`#>      naive 3 361 0.786 3.03 0.428`\
`#>      naive 4 361 0.661 3.82 0.677`\
`#>      naive 5 360 0.522 4.54 0.955`\
`#>      naive 6 359 0.379 5.19 1.238`\
`#>      naive 7 358 0.240 5.75 1.510`\
`#>      naive 8 357 0.119 6.20 1.749`\
`#>         AR 1 361 0.955 1.37 0.087`\
`#>         AR 2 361 0.929 1.72 0.138`\
`#>         AR 3 361 0.888 2.14 0.213`\
`#>         AR 4 361 0.822 2.64 0.325`\
`#>         AR 5 360 0.739 3.14 0.457`\
`#>         AR 6 359 0.638 3.60 0.597`\
`#>         AR 7 358 0.525 3.99 0.727`\
`#>         AR 8 357 0.415 4.27 0.831`

Three scores are reported. `cor` is the correlation between forecast and
observed values (per region, then averaged), `rmse` is in incidence
units, and `nmse` is the normalised squared error of the original paper:
0 is perfect and 1 is no better than predicting the mean of the scored
weeks.

\
`op2`` ``<-`` `[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``, mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``4``, ``2``, ``1``)``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ev``, metric ``=`` ``"cor"``, main ``=`` ``"Correlation"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``ev``, metric ``=`` ``"nmse"``, main ``=`` ``"Normalised squared error"``)`

![](introduction_files/figure-html/fig-eval-1.png)

\
[`par`](https://rdrr.io/r/graphics/par.html)`(``op2``)`

In this simulation the autoregressive benchmark is hard to beat: at one
week ahead its normalised error is 0.09 against 0.13 for the analogues,
and at four weeks 0.32 against 0.48. The analogue forecast with 3
neighbours does pull ahead of the naive forecast from three weeks (0.48
vs 0.68 at four weeks). The simulated waves are smooth and regular,
which a linear model extrapolates well. The vignette on real data shows
a different balance, so treat this as a demonstration of the tools, not
as a ranking of methods.

## Choosing the window and the number of neighbours

[`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)
evaluates a grid of window lengths, neighbour counts and weightings, as
the original paper did, and reports the normalised error of each cell.
By default it uses the paper’s cross-validation library
(`library = "cv"`), which lets every other week, including later ones,
serve as an analogue.

\
`tu`` ``<-`` `[`analogue_tune`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)`(``regions``, origins ``=`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored``)``,`\
`                    window ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``5``, ``7``, ``9``, ``11``)``, v ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``3``, ``5``, ``8``, ``12``, ``16``)``,`\
`                    horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``tu``)`\
`#>   window  v h weights   n  nmse   cor`\
`#> 1      2  5 1 inverse 528 0.157 0.920`\
`#> 2      7 16 4 inverse 528 0.354 0.811`\
`#> 3     11 16 8 inverse 524 0.654 0.597`\
`#> 4      2  5 1   equal 528 0.160 0.919`\
`#> 5      7 16 4   equal 528 0.357 0.813`\
`#> 6     11 16 8   equal 524 0.647 0.602`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``tu``)``    ``# white cross: best cell for each horizon`

![](introduction_files/figure-html/fig-tune-1.png)

Two cautions apply. The cell with the lowest error is chosen and scored
on the same weeks, so its score is optimistic. And several best cells
sit at the edge of the grid (16 neighbours at 4 and 8 weeks, the longest
window at 8 weeks), so the grid may be too small. Still, the table shows
a clear direction: a single neighbour is clearly worse than several. At
four weeks ahead with a window of 5 weeks, the normalised error is 0.55
with one neighbour, 0.39 with three and 0.37 with eight.

A tuned setting should be confirmed in real time:

\
`ev8`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``regions``, origins ``=`` ``origins``, horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``,`\
`                         window ``=`` ``5``, v ``=`` ``8``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``,`\
`                         label ``=`` ``"analogues, v = 8"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``ev``$``scores``[``ev``$``scores``$``h`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``, ``]``, ``ev8``$``scores``)`\
`#>              method h   n   cor rmse   nmse`\
`#> 1         analogues 1 361 0.938 1.67 0.1293`\
`#> 4         analogues 4 361 0.799 3.20 0.4771`\
`#> 8         analogues 8 357 0.565 5.23 1.2449`\
`#> 9             naive 1 361 0.944 1.54 0.1109`\
`#> 12            naive 4 361 0.661 3.82 0.6770`\
`#> 16            naive 8 357 0.119 6.20 1.7488`\
`#> 17               AR 1 361 0.955 1.37 0.0871`\
`#> 20               AR 4 361 0.822 2.64 0.3250`\
`#> 24               AR 8 357 0.415 4.27 0.8308`\
`#> 11 analogues, v = 8 1 361 0.936 1.68 0.1314`\
`#> 2  analogues, v = 8 4 361 0.829 2.78 0.3590`\
`#> 3  analogues, v = 8 8 357 0.614 4.25 0.8219`

More neighbours also help in real time: the normalised error at eight
weeks falls from 1.24 to 0.82, about the level of the autoregressive
benchmark (0.83), and at four weeks from 0.48 to 0.36. At one week it
makes no useful difference (0.129 to 0.131).

## Real-time versus cross-validated libraries

The cross-validation library is convenient for tuning, but it is not
what a forecaster experiences, because it borrows seasons from the
future. Evaluating the same origins with both shows how much that
matters. In this simulation the cross-validated library gives better
scores at 4 and 8 weeks, plausibly because it has more seasons to draw
analogues from, but worse scores at 1 week. At short horizons the
real-time library can use the weeks just before the origin, which the
cross-validated library excludes by construction because they overlap
the origin’s window and horizon.

\
`ev_cv`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``regions``, origins ``=`` ``origins``, horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``,`\
`                           window ``=`` ``5``, v ``=`` ``3``, library ``=`` ``"cv"``,`\
`                           benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"analogues (cv)"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``ev``$``scores``[``ev``$``scores``$``method`` ``==`` ``"analogues"`` ``&`` ``ev``$``scores``$``h`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``, ``]``,`\
`      ``ev_cv``$``scores``)`\
`#>            method h   n   cor rmse  nmse`\
`#> 1       analogues 1 361 0.938 1.67 0.129`\
`#> 4       analogues 4 361 0.799 3.20 0.477`\
`#> 8       analogues 8 357 0.565 5.23 1.245`\
`#> 11 analogues (cv) 1 361 0.902 2.10 0.206`\
`#> 2  analogues (cv) 4 361 0.800 3.04 0.428`\
`#> 3  analogues (cv) 8 357 0.588 4.62 0.970`

The third protocol, `library = "loso"`, leaves out only the season of
the origin and needs a `season` vector.

## Joint or per-series matching

With several regions, `joint = TRUE` (the default) matches windows on
all regions at once and uses the same analogues for every region;
`joint = FALSE` matches each region on its own history.

\
`ev_sep`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``regions``, origins ``=`` ``origins``, horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``,`\
`                            window ``=`` ``5``, v ``=`` ``3``, joint ``=`` ``FALSE``,`\
`                            benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"analogues, per series"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``ev``$``scores``[``ev``$``scores``$``method`` ``==`` ``"analogues"`` ``&`` ``ev``$``scores``$``h`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``, ``]``,`\
`      ``ev_sep``$``scores``)`\
`#>                   method h   n   cor rmse  nmse`\
`#> 1              analogues 1 361 0.938 1.67 0.129`\
`#> 4              analogues 4 361 0.799 3.20 0.477`\
`#> 8              analogues 8 357 0.565 5.23 1.245`\
`#> 11 analogues, per series 1 361 0.941 1.61 0.120`\
`#> 2  analogues, per series 4 361 0.835 2.85 0.377`\
`#> 3  analogues, per series 8 357 0.569 4.64 0.979`

Which is better depends on the data. In this simulation every region
has, in each season, a size and a lag of up to a week or two that the
other regions do not share (see the script
`system.file("scripts", "sim_flu.R", package = "epianalogues")`), and
matching each series on its own history gives lower errors at 4 and 8
weeks. In the real-data vignette joint matching is better at longer
horizons.

## Using your own data

Any numeric weeks-by-regions matrix will do. Typical preparation from
district-level counts:

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`\
`cases`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rpois`](https://rdrr.io/r/stats/Poisson.html)`(``20`` ``*`` ``4``, ``20``)``, nrow ``=`` ``20``, ncol ``=`` ``4``)``  ``# 20 weeks, 4 districts`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``cases``)`` ``<-`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"district_"``, ``1``:``4``)`\
`population`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1.2e5``, ``3.5e5``, ``8e4``, ``2.2e5``)`\
`region`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"north"``, ``"north"``, ``"south"``, ``"south"``)`\
\
`inc`` ``<-`` `[`aggregate_incidence`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)`(``cases``, ``population``, group ``=`` ``region``, per ``=`` ``1e5``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``inc``, ``3``)`\
`#>      north south`\
`#> [1,]  7.87  14.0`\
`#> [2,]  7.66  15.0`\
`#> [3,] 10.00  11.7`

For a real series, label each week with its season with
`season_of(year, week)`, define the scored weeks with
[`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md),
and choose the settings with
[`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md).
Then score them in real time with
`analogue_evaluate(library = "prospective")` before trusting
[`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)
for the coming weeks.

## Things to keep in mind

- **A short record is a thin library.** The paper used 18 epidemics;
  with fewer than a handful, expect noisy conclusions and weak forecasts
  for epidemics unlike anything seen.
- **Records cannot be broken.** Forecasts are averages of past values
  and never exceed the historical maximum.
- **Matching is on the raw scale by default**, so it matches the *size*
  of the epidemic as well as its shape. Pass a `transform` (for example
  `sqrt` or `function(z) log(z + 0.05)`) to match on another scale;
  forecasts are still averages of the untransformed series.
- **Weekly series must be complete.** Missing values are not allowed
  because windows with gaps cannot be compared.
- **There is no uncertainty interval.** The spread of the neighbours’
  futures, available in `f$neighbours` together with `f$data`, is an
  informal indicator of uncertainty only.

## References

- Viboud C, Boëlle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
  Prediction of the spread of influenza epidemics by the method of
  analogues. *American Journal of Epidemiology* 158(10):996-1006.
  <doi:10.1093/aje/kwg239>
- Lorenz EN (1969). Atmospheric predictability as revealed by naturally
  occurring analogues. *Journal of the Atmospheric Sciences* 26:636-646.
