# Dengue in the five macro-regions of Brazil

This vignette applies the method of analogues to weekly dengue
notifications in the five macro-regions of Brazil, 2000 to 2025, from
the `denv_region` data set shipped with the package. It follows the same
steps as the influenza vignette: prepare the series, define the weeks to
score, look at one forecast, score real-time forecasts against simple
benchmarks, and explore the settings. Read *Getting started with
epianalogues* first for the basic functions.

Dengue differs from influenza in ways that matter for a method that
forecasts the future from past look-alikes. Transmission never fully
stops in much of the country, so there is a year-round baseline.
Epidemic size has grown strongly over the record. And the 2023/24 season
was far larger than anything seen before, which tests the method’s main
limitation directly.

## Data preparation

`denv_region` is in long format, with one row per region and week. The
package functions need a weeks-by-regions matrix, so the cases and
populations are reshaped and the incidence per 100,000 is recomputed
with
[`aggregate_incidence()`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md).
The national series is the total number of cases divided by the total
population.

\
`dv`` ``<-`` `[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``denv_region``)`\
`regions`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"North"``, ``"Northeast"``, ``"Center-West"``, ``"Southeast"``, ``"South"``)`\
`to_wide`` ``<-`` ``function``(``var``)`` ``{`\
`  `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``regions``, ``function``(``r``)`` ``{`\
`    ``x`` ``<-`` ``dv``[``dv``$``name_region`` ``==`` ``r``, ``]`\
`    ``x``[[``var``]``]``[`[`order`](https://rdrr.io/r/base/order.html)`(``x``$``date``)``]`\
`  ``}``)`\
`}`\
`cases`` ``<-`` ``to_wide``(``"cases"``)`\
`population`` ``<-`` ``to_wide``(``"population"``)`\
`dates`` ``<-`` `[`sort`](https://rdrr.io/r/base/sort.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``dv``$``date``)``)`\
`n`` ``<-`` `[`length`](https://rdrr.io/r/base/length.html)`(``dates``)`\
\
`inc_reg`` ``<-`` `[`aggregate_incidence`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)`(``cases``, ``population``, group ``=`` ``regions``)``[``, ``regions``]`\
`inc_nat`` ``<-`` `[`aggregate_incidence`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)`(``cases``, ``population``)``[``, ``1``]`\
\
`# the recomputed regional incidence matches the column shipped with the data`\
[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.vector`](https://rdrr.io/r/base/vector.html)`(``inc_reg``)``,`\
`          `[`as.vector`](https://rdrr.io/r/base/vector.html)`(``to_wide``(``"incidence"``)``)``, check.attributes ``=`` ``FALSE``)`\
`#> [1] TRUE`\
[`c`](https://rdrr.io/r/base/c.html)`(``weeks ``=`` ``n``, first ``=`` `[`format`](https://rdrr.io/r/base/format.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``dates``)``)``, last ``=`` `[`format`](https://rdrr.io/r/base/format.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(``dates``)``)``)`\
`#>        weeks        first         last `\
`#>       "1357" "2000-01-02" "2025-12-28"`

## Seasons and scored weeks

In Brazil dengue peaks between February and May and is lowest between
August and October, so a season is taken to run from August to July.
Weeks are numbered from the dates (weeks start on Sunday, like Brazilian
epidemiological weeks), and
[`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)
with `start_week = 31` starts each season in late July or early August.
Seasons are labelled by the year in which they start, so season 2023 is
2023/24.

\
`year`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`format`](https://rdrr.io/r/base/format.html)`(``dates``, ``"%Y"``)``)`\
`week`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`format`](https://rdrr.io/r/base/format.html)`(``dates``, ``"%U"``)``)`\
`season`` ``<-`` `[`season_of`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)`(``year``, ``week``, start_week ``=`` ``31``)`\
[`table`](https://rdrr.io/r/base/table.html)`(``season``)``[`[`c`](https://rdrr.io/r/base/c.html)`(``1``:``3``, ``25``:``27``)``]`\
`#> season`\
`#> 1999 2000 2001 2023 2024 2025 `\
`#>   30   53   52   53   52   22`

The first season (January to July 2000) and the last one (August to
December 2025) are incomplete. Both are kept as library data, but
neither is scored.

The influenza vignette called a week *epidemic* when national cases
reached 5% of that season’s peak. Because dengue has a substantial
year-round baseline, that rule marks almost every week of almost every
season as epidemic. Here the threshold is raised to 20% of the seasonal
peak, which still leaves several months per season.

\
`ew`` ``<-`` `[`epidemic_weeks`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``cases``)``, ``season``, threshold ``=`` ``0.2``, pre ``=`` ``4``,`\
`                     exclude ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1999``, ``2025``)``)`\
`ew`\
`#> Epidemic weeks: threshold 20% of seasonal peak, 4 pre-epidemic weeks`\
`#>   738 of 1357 weeks scored (638 epidemic, 100 pre-epidemic)`\
`#> `\
`#>  season   peak peak_week onset  end epidemic_weeks   total`\
`#>    2000  16782        70    53   78             26  269467`\
`#>    2001  40361       114   106  123             18  489453`\
`#>    2002  13968       167   158  181             24  231818`\
`#>    2003   3336       220   188  233             46   69705`\
`#>    2004   4944       279   254  291             38  116820`\
`#>    2005  13593       329   315  339             25  221813`\
`#>    2006  20447       380   367  390             24  341200`\
`#>    2007  37491       431   424  440             17  423841`\
`#>    2008  16216       481   471  493             23  265111`\
`#>    2009  47704       536   522  545             24  865856`\
`#>    2010  37639       588   575  598             24  658136`\
`#>    2011  22008       645   627  653             27  391461`\
`#>    2012  89295       690   680  699             20 1204510`\
`#>    2013  32697       747   734  756             23  471089`\
`#>    2014  86860       797   786  806             21 1313980`\
`#>    2015  75330       843   832  855             24 1209536`\
`#>    2016   6808       899   866  916             51  174960`\
`#>    2017   9053       954   940  970             31  178658`\
`#>    2018  89553      1010   996 1017             22 1262920`\
`#>    2019  52315      1053  1044 1065             22  844194`\
`#>    2020  24222      1110  1098 1124             27  406171`\
`#>    2021  94690      1166  1156 1172             17 1218831`\
`#>    2022  88829      1215  1205 1224             20 1254332`\
`#>    2023 387645      1264  1255 1275             21 5860347`\
`#>    2024  84037      1316  1305 1327             23 1519821`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dates``, ``inc_nat``, type ``=`` ``"n"``, xlab ``=`` ``""``, ylab ``=`` ``"Weekly incidence per 100,000"``,`\
`     main ``=`` ``"Notified dengue, Brazil"``)`\
`r`` ``<-`` `[`rle`](https://rdrr.io/r/base/rle.html)`(``ew``$``scored``)`\
`end`` ``<-`` `[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(``r``$``lengths``)`\
`start`` ``<-`` ``end`` ``-`` ``r``$``lengths`` ``+`` ``1`\
`for`` ``(``i`` ``in`` `[`which`](https://rdrr.io/r/base/which.html)`(``r``$``values``)``)`` ``{`\
`  `[`rect`](https://rdrr.io/r/graphics/rect.html)`(``dates``[``start``[``i``]``]``, ``-``10``, ``dates``[``end``[``i``]``]`` ``+`` ``7``, ``1e4``, col ``=`` ``"#E69F0040"``, border ``=`` ``NA``)`\
`}`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``dates``, ``inc_nat``)`\
[`mtext`](https://rdrr.io/r/graphics/mtext.html)`(``"Shaded: epidemic and pre-epidemic weeks used for scoring"``, cex ``=`` ``0.8``)`

![](dengue-brazil_files/figure-html/fig-data-1.png)

\
`op2`` ``<-`` `[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``1``)``, mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``4``, ``1.5``, ``1``)``, oma ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``0``, ``0``, ``0``)``)`\
`for`` ``(``r`` ``in`` ``regions``)`` ``{`\
`  `[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dates``, ``inc_reg``[``, ``r``]``, type ``=`` ``"l"``, xlab ``=`` ``""``, ylab ``=`` ``"per 100,000"``,`\
`       main ``=`` ``r``, cex.main ``=`` ``0.9``)`\
`}`

![](dengue-brazil_files/figure-html/fig-regions-1.png)

\
[`par`](https://rdrr.io/r/graphics/par.html)`(``op2``)`

The record is dominated by 2023/24. Its national peak was 182.3 per
100,000 per week, about 4 times the highest peak of any earlier season
(44.9). The regions differ a lot. The Center-West had the highest
incidence for most of the record. The South had almost no dengue before
2019 but has had large epidemics since 2020, and the North has a flatter
season that peaks earlier in the year.

## A worked example: the start of the 2023/24 epidemic

Stand in the middle of the upswing of the 2023/24 season and forecast 1
to 8 weeks ahead from the national series, with the paper’s settings
(window of 5 weeks, 3 neighbours) and only data available at the time.

\
`s23`` ``<-`` `[`summary`](https://rdrr.io/r/base/summary.html)`(``ew``)`\
`t_ex`` ``<-`` ``s23``$``onset``[``s23``$``season`` ``==`` ``2023``]`` ``+`` ``4`\
[`format`](https://rdrr.io/r/base/format.html)`(``dates``[``t_ex``]``)`\
`#> [1] "2024-02-11"`\
`f`` ``<-`` `[`analogue_forecast`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)`(``inc_nat``, horizon ``=`` ``1``:``8``, origin ``=`` ``t_ex``, window ``=`` ``5``, v ``=`` ``3``)`\
`nb`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``f``$``neighbours``, ``horizon`` ``==`` ``8``)`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``analogue ``=`` `[`format`](https://rdrr.io/r/base/format.html)`(``dates``[``nb``$``end``]``)``, season ``=`` ``lab``(``season``[``nb``$``end``]``)``,`\
`           distance ``=`` ``nb``$``distance``, weight ``=`` ``nb``$``weight``)`\
`#>     analogue  season distance weight`\
`#> 1 2022-05-01 2021/22     5397  0.349`\
`#> 2 2013-03-17 2012/13     5719  0.330`\
`#> 3 2022-04-24 2021/22     5874  0.321`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``horizon ``=`` ``1``:``8``, forecast ``=`` ``f``$``forecast``[``, ``1``]``, observed ``=`` ``inc_nat``[``t_ex`` ``+`` ``1``:``8``]``)`\
`#>   horizon forecast observed`\
`#> 1       1    87.82      126`\
`#> 2       2    62.06      139`\
`#> 3       3    28.77      150`\
`#> 4       4    23.71      162`\
`#> 5       5    18.24      182`\
`#> 6       6    13.78      160`\
`#> 7       7    11.72      177`\
`#> 8       8     9.84      181`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``f``, history ``=`` ``30``, xlab ``=`` ``"Week index"``, ylab ``=`` ``"Weekly incidence per 100,000"``,`\
`     main ``=`` ``"National forecast made in the 2023/24 upswing"``)`

![](dengue-brazil_files/figure-html/fig-example-1.png)

At this origin incidence had already reached 101.3 per 100,000, more
than twice the peak of any earlier season. No earlier window looks like
this one. The nearest ones come from around the peaks of 2021/22 and
2012/13, among the highest points of the earlier record, and even they
are far away: a squared distance of about 5397 over 5 weeks is an
average difference of about 33 per 100,000 per week. What followed those
windows was the decline after a peak, so the method forecasts a decline:
9.8 at 8 weeks, against 180.9 observed. A forecast is a weighted average
of values already in the library, so it could not have exceeded 101.3
anyway.

## How well does it forecast in real time?

Forecasts are made from every scored week of the seasons 2009/10 to
2024/25, so that the first nine complete seasons serve as the starting
library. As in the influenza vignette, the benchmarks are the naive
forecast (the current value) and a linear autoregressive (AR) model
refitted at every origin, with order chosen by AIC.

\
`origins`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored`` ``&`` ``season`` ``>=`` ``2009`` ``&`` ``season`` ``<=`` ``2024``)`\
`nat`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                         horizon ``=`` ``1``:``10``, library ``=`` ``"prospective"``)`\
`nat`\
`#> Rolling-origin evaluation of analogue forecasts`\
`#>   window: 5 weeks | neighbours: 3 (inverse weights) | library: prospective | joint matching`\
`#>   origins requested: 461 | horizons: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10`\
`#> `\
`#>     method  h   n   cor  rmse  nmse`\
`#>  analogues  1 461 0.972  6.43 0.056`\
`#>  analogues  2 461 0.913 11.29 0.174`\
`#>  analogues  3 461 0.827 15.75 0.338`\
`#>  analogues  4 461 0.711 20.22 0.556`\
`#>  analogues  5 461 0.560 24.79 0.832`\
`#>  analogues  6 461 0.422 27.64 1.032`\
`#>  analogues  7 461 0.297 29.59 1.183`\
`#>  analogues  8 461 0.194 30.72 1.282`\
`#>  analogues  9 461 0.158 30.39 1.274`\
`#>  analogues 10 461 0.137 29.50 1.239`\
`#>      naive  1 461 0.985  4.76 0.031`\
`#>      naive  2 461 0.951  8.52 0.099`\
`#>      naive  3 461 0.903 11.96 0.195`\
`#>      naive  4 461 0.841 15.29 0.318`\
`#>      naive  5 461 0.766 18.56 0.466`\
`#>      naive  6 461 0.684 21.59 0.630`\
`#>      naive  7 461 0.598 24.36 0.802`\
`#>      naive  8 461 0.512 26.83 0.978`\
`#>      naive  9 461 0.429 28.95 1.156`\
`#>      naive 10 461 0.352 30.63 1.336`\
`#>         AR  1 461 0.990  4.75 0.031`\
`#>         AR  2 461 0.968  8.08 0.089`\
`#>         AR  3 461 0.940 10.98 0.164`\
`#>         AR  4 461 0.910 13.65 0.253`\
`#>         AR  5 461 0.872 16.17 0.354`\
`#>         AR  6 461 0.827 18.38 0.456`\
`#>         AR  7 461 0.781 20.27 0.555`\
`#>         AR  8 461 0.737 21.78 0.644`\
`#>         AR  9 461 0.694 22.84 0.719`\
`#>         AR 10 461 0.650 23.45 0.783`

\
`op2`` ``<-`` `[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``, mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``4``, ``2``, ``1``)``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``nat``, metric ``=`` ``"cor"``, main ``=`` ``"Correlation"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``nat``, metric ``=`` ``"rmse"``, main ``=`` ``"RMSE per 100,000"``)`

![](dengue-brazil_files/figure-html/fig-national-1.png)

\
[`par`](https://rdrr.io/r/graphics/par.html)`(``op2``)`

Pooled over all scored weeks, the AR model is the best of the three at
every horizon. At 4 weeks ahead its correlation is 0.91, against 0.84
for the naive forecast and 0.71 for the analogues. At 8 weeks the
figures are 0.74, 0.51 and 0.19. This is a different picture from
influenza, and much of it comes from a single season.

### One season dominates the pooled scores

\
`ev4`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``, horizon ``=`` ``4``)`\
`p`` ``<-`` ``ev4``$``predictions`\
`p``$``season`` ``<-`` ``season``[``p``$``origin``]`\
`by_season`` ``<-`` `[`aggregate`](https://rdrr.io/r/stats/aggregate.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``se ``=`` ``(``observed`` ``-`` ``forecast``)``^``2``)`` ``~`` ``method`` ``+`` ``season``, data ``=`` ``p``,`\
`                       FUN ``=`` ``mean``)`\
`by_season``$``rmse`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``by_season``$``se``)`\
`tab`` ``<-`` `[`reshape`](https://rdrr.io/r/stats/reshape.html)`(``by_season``[`[`c`](https://rdrr.io/r/base/c.html)`(``"method"``, ``"season"``, ``"rmse"``)``]``, idvar ``=`` ``"season"``,`\
`               timevar ``=`` ``"method"``, direction ``=`` ``"wide"``)`\
[`names`](https://rdrr.io/r/base/names.html)`(``tab``)`` ``<-`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"rmse."``, ``""``, `[`names`](https://rdrr.io/r/base/names.html)`(``tab``)``, fixed ``=`` ``TRUE``)`\
`tab``$``season`` ``<-`` ``lab``(``tab``$``season``)`\
`tab`` ``<-`` ``tab``[`[`c`](https://rdrr.io/r/base/c.html)`(``"season"``, ``"analogues"``, ``"AR"``, ``"naive"``)``]`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``tab``)`` ``<-`` ``NULL`\
`tab`\
`#>     season analogues     AR  naive`\
`#> 1  2009/10      6.28  5.421  6.166`\
`#> 2  2010/11      3.28  3.416  4.866`\
`#> 3  2011/12      2.25  1.997  2.739`\
`#> 4  2012/13     15.58 10.969 14.151`\
`#> 5  2013/14      6.19  3.254  4.556`\
`#> 6  2014/15      8.23  9.426 13.057`\
`#> 7  2015/16      8.28  6.307  9.226`\
`#> 8  2016/17      1.67  0.894  0.571`\
`#> 9  2017/18      1.65  0.889  0.890`\
`#> 10 2018/19      7.18  8.656 12.259`\
`#> 11 2019/20      5.11  4.972  6.701`\
`#> 12 2020/21      1.47  1.815  2.624`\
`#> 13 2021/22      8.94 10.988 15.191`\
`#> 14 2022/23      6.51  7.743 12.345`\
`#> 15 2023/24     82.53 52.851 55.429`\
`#> 16 2024/25      5.67  7.055 10.283`

The table gives the 4-week-ahead RMSE in each scored season. The
analogues have a lower error than AR in 7 of the 16 seasons, and lower
than the naive forecast in 10. But the error in 2023/24 is about 5 times
larger than in any other season. That one season accounts for 90% of the
analogues’ total squared error at 4 weeks.

\
`s`` ``<-`` ``2023`\
`idx`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``season`` ``==`` ``s``)`\
`pp`` ``<-`` ``p``[``p``$``season`` ``==`` ``s``, ``]`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dates``[``idx``]``, ``inc_nat``[``idx``]``, type ``=`` ``"l"``, lwd ``=`` ``2``, xlab ``=`` ``""``,`\
`     ylab ``=`` ``"Weekly incidence per 100,000"``,`\
`     ylim ``=`` `[`range`](https://rdrr.io/r/base/range.html)`(``0``, ``inc_nat``[``idx``]``, ``pp``$``forecast``)``,`\
`     main ``=`` ``"2023/24: observed and 4-week-ahead forecasts at the target week"``)`\
`for`` ``(``m`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"analogues"``, ``"AR"``)``)`` ``{`\
`  ``q`` ``<-`` ``pp``[``pp``$``method`` ``==`` ``m``, ``]`\
`  `[`lines`](https://rdrr.io/r/graphics/lines.html)`(``dates``[``q``$``target``]``, ``q``$``forecast``, lwd ``=`` ``2``,`\
`        col ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``analogues ``=`` ``"#0072B2"``, AR ``=`` ``"#D55E00"``)``[[``m``]``]``)`\
`}`\
[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"topleft"``, bty ``=`` ``"n"``, lwd ``=`` ``2``, col ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"black"``, ``"#0072B2"``, ``"#D55E00"``)``,`\
`       legend ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"observed"``, ``"analogues"``, ``"AR"``)``)`

![](dengue-brazil_files/figure-html/fig-2023-1.png)

During the rise the analogue forecasts stay low, and for several weeks
they even fall, because the nearest windows are the peaks of earlier
epidemics, which were followed by declines. The AR model extrapolates
the growth and follows the rise more closely, although it also falls
well short of the peak. Once the season’s own large values are in the
library the analogues can reproduce them: the highest 4-week forecast in
that season is 176.2, against an observed peak of 182.3. By then the
peak has passed, and the forecasts stay high while incidence falls.

Scoring the same origins without 2023/24 gives a different balance:

\
`o2`` ``<-`` ``origins``[``season``[``origins``]`` ``!=`` ``2023``]`\
`nat2`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``o2``, window ``=`` ``5``, v ``=`` ``3``,`\
`                          horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``4``, ``6``, ``8``, ``10``)``)`\
`nat2`\
`#> Rolling-origin evaluation of analogue forecasts`\
`#>   window: 5 weeks | neighbours: 3 (inverse weights) | library: prospective | joint matching`\
`#>   origins requested: 436 | horizons: 1, 2, 4, 6, 8, 10`\
`#> `\
`#>     method  h   n   cor  rmse  nmse`\
`#>  analogues  1 436 0.973  2.74 0.054`\
`#>  analogues  2 436 0.929  4.43 0.141`\
`#>  analogues  4 436 0.848  6.46 0.296`\
`#>  analogues  6 436 0.785  7.85 0.424`\
`#>  analogues  8 436 0.689  9.43 0.594`\
`#>  analogues 10 436 0.583 10.51 0.736`\
`#>      naive  1 436 0.976  2.61 0.049`\
`#>      naive  2 436 0.921  4.71 0.159`\
`#>      naive  4 436 0.748  8.43 0.504`\
`#>      naive  6 436 0.526 11.66 0.935`\
`#>      naive  8 436 0.297 14.32 1.371`\
`#>      naive 10 436 0.105 16.25 1.759`\
`#>         AR  1 436 0.986  2.10 0.031`\
`#>         AR  2 436 0.957  3.63 0.094`\
`#>         AR  4 436 0.878  6.06 0.261`\
`#>         AR  6 436 0.772  8.20 0.463`\
`#>         AR  8 436 0.642 10.05 0.675`\
`#>         AR 10 436 0.518 11.20 0.835`

Without the record season the AR model is still best at 1 to 2 weeks. At
8 weeks, though, the analogues have the highest correlation (0.69
against 0.64 for AR and 0.30 for the naive forecast) and the lowest RMSE
(9.43 against 10.05 and 14.32). In seasons that resemble earlier ones
the method behaves much as it does for influenza. It is the
unprecedented season that it cannot handle.

## Settings

### Distance on the log scale

Epidemic size varies by more than an order of magnitude across seasons,
so it is natural to ask whether matching on the log scale helps, as it
did at 3 to 6 weeks for influenza.

\
`lg`` ``<-`` ``function``(``z``)`` `[`log`](https://rdrr.io/r/base/Log.html)`(``z`` ``+`` ``1``)`\
`nat_log`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                             horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``4``, ``6``, ``8``, ``10``)``, transform ``=`` ``lg``,`\
`                             benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"analogues, log(x + 1)"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``ns``[``ns``$``method`` ``==`` ``"analogues"`` ``&`` ``ns``$``h`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``4``, ``6``, ``8``, ``10``)``, ``]``, ``nat_log``$``scores``)`\
`#>                   method  h   n   cor  rmse   nmse`\
`#> 1              analogues  1 461 0.972  6.43 0.0563`\
`#> 2              analogues  2 461 0.913 11.29 0.1738`\
`#> 4              analogues  4 461 0.711 20.22 0.5557`\
`#> 6              analogues  6 461 0.422 27.64 1.0318`\
`#> 8              analogues  8 461 0.194 30.72 1.2821`\
`#> 10             analogues 10 461 0.137 29.50 1.2392`\
`#> 11 analogues, log(x + 1)  1 461 0.968  6.85 0.0638`\
`#> 21 analogues, log(x + 1)  2 461 0.902 11.93 0.1941`\
`#> 3  analogues, log(x + 1)  4 461 0.664 21.66 0.6380`\
`#> 41 analogues, log(x + 1)  6 461 0.392 28.40 1.0895`\
`#> 5  analogues, log(x + 1)  8 461 0.191 30.87 1.2947`\
`#> 61 analogues, log(x + 1) 10 461 0.143 29.57 1.2450`

Here it does not help. The log distance gives a higher correlation at
only 1 of the 6 horizons, and the differences in both scores are small.
A plausible reason is that the forecast is still an average of
untransformed values from the same library, so it has the same ceiling
whatever scale is used for matching.

### Window length and number of neighbours

\
`tu`` ``<-`` `[`analogue_tune`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)`(``inc_nat``, origins ``=`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored``)``, window ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``:``8``, ``10``, ``12``)``,`\
`                    v ``=`` ``1``:``16``, horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``, library ``=`` ``"cv"``)`\
`tu`\
`#> Grid search for the method of analogues`\
`#>   10 window lengths x 16 neighbour counts x 3 horizons x 2 weightings | library: cv | 738 origins`\
`#> `\
`#> Best cell per horizon and weighting (lowest nmse):`\
`#>  window  v h weights   n  nmse   cor`\
`#>       1 10 1 inverse 738 0.061 0.969`\
`#>       2 16 4 inverse 738 0.655 0.612`\
`#>      12 13 8 inverse 738 0.829 0.430`\
`#>       1  7 1   equal 738 0.051 0.974`\
`#>       1 14 4   equal 738 0.520 0.697`\
`#>      12  9 8   equal 738 0.826 0.435`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``tu``)``    ``# inverse weights; white cross = best cell`

![](dengue-brazil_files/figure-html/fig-grid-1.png)

Under the paper’s cross-validation the picture resembles the influenza
results: a single neighbour is a poor choice, and more neighbours help
at the longer horizons. With a window of 5 weeks, the criterion at 8
weeks ahead is 1.26 with one neighbour, 1.06 with three and 0.85 with
sixteen; values above 1 are worse than forecasting the mean. At 1 week
the best window is a single week, which amounts to little more than
finding past weeks at the same level.

The cross-validation criterion is much worse than the real-time scores
above at short horizons (at 1 week, 0.32 against 0.06 in real time). The
cross-validation library excludes every window overlapping the origin’s
window and horizon, so the weeks just before the origin can never serve
as analogues. In real time they can, and at 1 to 2 weeks ahead they are
usually the closest analogues available. This is also a likely reason
why the real-time forecasts at short horizons are close to the naive
forecast.

A setting chosen this way should be confirmed in real time:

\
`v16`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``o2``, window ``=`` ``5``, v ``=`` ``16``,`\
`                         horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``,`\
`                         label ``=`` ``"analogues, v = 16"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``n2``[``n2``$``method`` ``==`` ``"analogues"`` ``&`` ``n2``$``h`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``, ``]``, ``v16``$``scores``)`\
`#>               method h   n   cor rmse   nmse`\
`#> 1          analogues 1 436 0.973 2.74 0.0537`\
`#> 3          analogues 4 436 0.848 6.46 0.2961`\
`#> 5          analogues 8 436 0.689 9.43 0.5944`\
`#> 11 analogues, v = 16 1 436 0.968 3.01 0.0646`\
`#> 2  analogues, v = 16 4 436 0.868 6.24 0.2764`\
`#> 31 analogues, v = 16 8 436 0.723 9.47 0.5992`

Excluding 2023/24, 16 neighbours instead of 3 raise the correlation at 8
weeks from 0.69 to 0.72 (the RMSE hardly changes) and lower the RMSE at
4 weeks from 6.46 to 6.24, but raise the RMSE at 1 week from 2.74 to
3.01. As for influenza, the best number of neighbours depends on the
horizon.

## From national to regional forecasts

\
`H`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``4``, ``6``, ``8``, ``10``)`\
`reg_joint`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                               horizon ``=`` ``H``, label ``=`` ``"analogues, joint"``)`\
`reg_sep`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                             horizon ``=`` ``H``, joint ``=`` ``FALSE``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``,`\
`                             label ``=`` ``"analogues, region by region"``)`\
`reg`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``reg_joint``$``scores``, ``reg_sep``$``scores``)`\
`reg``[`[`order`](https://rdrr.io/r/base/order.html)`(``reg``$``h``, ``reg``$``method``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``"method"``, ``"h"``, ``"cor"``, ``"rmse"``)``]`\
`#>                         method  h   cor  rmse`\
`#> 1             analogues, joint  1 0.959  8.15`\
`#> 19 analogues, region by region  1 0.965  8.15`\
`#> 13                          AR  1 0.985  6.20`\
`#> 7                        naive  1 0.980  5.93`\
`#> 2             analogues, joint  2 0.873 14.00`\
`#> 20 analogues, region by region  2 0.890 14.34`\
`#> 14                          AR  2 0.960 10.05`\
`#> 8                        naive  2 0.941 10.42`\
`#> 3             analogues, joint  4 0.650 23.91`\
`#> 21 analogues, region by region  4 0.699 24.27`\
`#> 15                          AR  4 0.887 16.48`\
`#> 9                        naive  4 0.820 18.38`\
`#> 4             analogues, joint  6 0.422 31.95`\
`#> 22 analogues, region by region  6 0.519 30.59`\
`#> 16                          AR  6 0.787 21.72`\
`#> 10                       naive  6 0.660 25.52`\
`#> 5             analogues, joint  8 0.285 34.29`\
`#> 23 analogues, region by region  8 0.403 32.39`\
`#> 17                          AR  8 0.673 25.22`\
`#> 11                       naive  8 0.495 31.13`\
`#> 6             analogues, joint 10 0.249 32.34`\
`#> 24 analogues, region by region 10 0.329 31.39`\
`#> 18                          AR 10 0.562 26.72`\
`#> 12                       naive 10 0.352 35.03`

Unlike influenza in Bavaria and Baden-Württemberg, joint matching does
not help here. Matching each region on its own history gives about the
same correlation at 1 week and a higher one from 2 weeks on (0.70
against 0.65 at 4 weeks, 0.40 against 0.28 at 8); the RMSE is similar.
The five macro-regions cover very different climates, from the
equatorial North to the temperate South, and their seasons differ in
timing and shape. Plausibly, a window that matches all five at once is a
compromise that suits none of them well. As nationally, the AR model has
the best regional scores when 2023/24 is included.

## Removing 2023/24 from the library

The 2023/24 season had no analogue in the earlier record. It also became
part of the library for every later forecast, and it may then do harm of
its own: a 2024/25 window that happens to resemble the start of 2023/24
brings that season’s exceptional continuation into the forecast. One
response is to drop the season from the data and keep everything else,
including 2024/25.

Dropping rows joins the end of 2022/23 (late July 2023) directly to the
start of 2024/25 (early August 2024). Windows that straddle the join mix
the two seasons, but both sides are in the off-season, when incidence is
low and flat, so the join is a small discontinuity:

\
`keep`` ``<-`` ``season`` ``!=`` ``2023`\
`inc_nat_k`` ``<-`` ``inc_nat``[``keep``]`\
`inc_reg_k`` ``<-`` ``inc_reg``[``keep``, ``]`\
`season_k`` ``<-`` ``season``[``keep``]`\
`dates_k`` ``<-`` ``dates``[``keep``]`\
`scored_k`` ``<-`` ``ew``$``scored``[``keep``]`\
\
`join`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(`[`diff`](https://rdrr.io/r/base/diff.html)`(``dates_k``)`` ``>`` ``7``)`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``week ``=`` `[`format`](https://rdrr.io/r/base/format.html)`(``dates_k``[``join`` ``+`` ``(``-``1``:``2``)``]``)``, season ``=`` ``lab``(``season_k``[``join`` ``+`` ``(``-``1``:``2``)``]``)``,`\
`           incidence ``=`` ``inc_nat_k``[``join`` ``+`` ``(``-``1``:``2``)``]``)`\
`#>         week  season incidence`\
`#> 1 2023-07-16 2022/23      3.01`\
`#> 2 2023-07-23 2022/23      2.45`\
`#> 3 2024-08-04 2024/25      4.33`\
`#> 4 2024-08-11 2024/25      3.76`

The same scored weeks are then forecast with and without 2023/24 in the
data. In real time (`library = "prospective"`), forecasts made before
August 2023 never see 2023/24 anyway, so only the 2024/25 origins can
change. The comparison therefore focuses on 2024/25, nationally and
region by region.

\
`H`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``4``, ``6``, ``8``, ``10``)`\
`o24`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored`` ``&`` ``season`` ``==`` ``2024``)`\
`o24_k`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``scored_k`` ``&`` ``season_k`` ``==`` ``2024``)`\
\
`with_nat`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``o24``, horizon ``=`` ``H``,`\
`                              label ``=`` ``"with 2023/24"``)`\
`without_nat`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat_k``, origins ``=`` ``o24_k``, horizon ``=`` ``H``,`\
`                                 benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"without 2023/24"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``with_nat``$``scores``, ``without_nat``$``scores``)``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"method"``, ``"h"``, ``"cor"``, ``"rmse"``)``]`\
`#>             method  h    cor  rmse`\
`#> 1     with 2023/24  1  0.963  3.26`\
`#> 2     with 2023/24  2  0.944  4.24`\
`#> 3     with 2023/24  4  0.891  5.67`\
`#> 4     with 2023/24  6  0.862  7.76`\
`#> 5     with 2023/24  8  0.845  9.91`\
`#> 6     with 2023/24 10  0.786 11.63`\
`#> 7            naive  1  0.950  3.37`\
`#> 8            naive  2  0.859  5.69`\
`#> 9            naive  4  0.545 10.28`\
`#> 10           naive  6  0.212 14.23`\
`#> 11           naive  8 -0.092 17.68`\
`#> 12           naive 10 -0.349 20.55`\
`#> 13              AR  1  0.964  2.91`\
`#> 14              AR  2  0.923  4.35`\
`#> 15              AR  4  0.822  7.05`\
`#> 16              AR  6  0.742  9.05`\
`#> 17              AR  8  0.667 10.82`\
`#> 18              AR 10  0.584 12.38`\
`#> 19 without 2023/24  1  0.963  3.26`\
`#> 20 without 2023/24  2  0.944  4.24`\
`#> 21 without 2023/24  4  0.892  5.74`\
`#> 22 without 2023/24  6  0.861  7.94`\
`#> 23 without 2023/24  8  0.853 10.24`\
`#> 24 without 2023/24 10  0.828 12.00`

\
`with_reg`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg``, origins ``=`` ``o24``, horizon ``=`` ``H``, joint ``=`` ``FALSE``,`\
`                              benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"with 2023/24"``)`\
`without_reg`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg_k``, origins ``=`` ``o24_k``, horizon ``=`` ``H``, joint ``=`` ``FALSE``,`\
`                                 benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"without 2023/24"``)`\
`rmse_by_region`` ``<-`` ``function``(``ev``, ``hh``)`` ``{`\
`  ``p`` ``<-`` ``ev``$``predictions``[``ev``$``predictions``$``h`` ``==`` ``hh``, ``]`\
`  `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(`[`tapply`](https://rdrr.io/r/base/tapply.html)`(``(``p``$``observed`` ``-`` ``p``$``forecast``)``^``2``, ``p``$``series``, ``mean``)``)``[``regions``]`\
`}`\
[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``region ``=`` ``regions``,`\
``            `4 weeks, with`  ```=`` ``rmse_by_region``(``with_reg``, ``4``)``,`\
``            `4 weeks, without`  ```=`` ``rmse_by_region``(``without_reg``, ``4``)``,`\
``            `8 weeks, with`  ```=`` ``rmse_by_region``(``with_reg``, ``8``)``,`\
``            `8 weeks, without`  ```=`` ``rmse_by_region``(``without_reg``, ``8``)``,`\
`           check.names ``=`` ``FALSE``, row.names ``=`` ``NULL``)`\
`#>        region 4 weeks, with 4 weeks, without 8 weeks, with 8 weeks, without`\
`#> 1       North         2.233            2.206          3.16             3.16`\
`#> 2   Northeast         0.836            0.837          1.78             1.50`\
`#> 3 Center-West        16.664           16.664         21.34            21.34`\
`#> 4   Southeast        15.332           16.567         31.51            27.87`\
`#> 5       South        27.872           17.369         52.33            18.94`

Nationally, removing the season makes little difference, and not in a
consistent direction. At 8 weeks ahead the RMSE for 2024/25 is 9.91 with
2023/24 in the data and 10.24 without it, while the correlation is 0.84
and 0.85. (In this season the analogues beat both benchmarks from 2
weeks ahead either way.) The reason is that the national 2024/25 windows
rarely matched 2023/24: only 1% of the analogues chosen at 4 weeks ahead
came from that season.

Region by region the picture is different, and it is clearest in the two
regions where 2023/24 was most extreme. In the South, 12% of the
analogues came from 2023/24 (6% in the Southeast), and removing the
season lowers the 8-week RMSE from 52.3 to 18.9 per 100,000. In the
Southeast it falls from 31.5 to 27.9 at 8 weeks, although it rises
slightly at 4 weeks. In the other three regions the scores are unchanged
or almost so.

\
`r`` ``<-`` ``"South"`\
`idx`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``season`` ``==`` ``2024``)`\
`pw`` ``<-`` ``with_reg``$``predictions`\
`pw`` ``<-`` ``pw``[``pw``$``series`` ``==`` ``r`` ``&`` ``pw``$``h`` ``==`` ``8``, ``]`\
`po`` ``<-`` ``without_reg``$``predictions`\
`po`` ``<-`` ``po``[``po``$``series`` ``==`` ``r`` ``&`` ``po``$``h`` ``==`` ``8``, ``]`\
`po``$``target_date`` ``<-`` ``dates_k``[``po``$``target``]`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``dates``[``idx``]``, ``inc_reg``[``idx``, ``r``]``, type ``=`` ``"l"``, lwd ``=`` ``2``, xlab ``=`` ``""``,`\
`     ylab ``=`` ``"Weekly incidence per 100,000"``,`\
`     ylim ``=`` `[`range`](https://rdrr.io/r/base/range.html)`(``0``, ``inc_reg``[``idx``, ``r``]``, ``pw``$``forecast``, ``po``$``forecast``)``,`\
`     main ``=`` ``"South, 2024/25: 8-week-ahead forecasts at the target week"``)`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``dates``[``pw``$``target``]``, ``pw``$``forecast``, lwd ``=`` ``2``, col ``=`` ``"#D55E00"``)`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``po``$``target_date``, ``po``$``forecast``, lwd ``=`` ``2``, col ``=`` ``"#0072B2"``)`\
[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"topleft"``, bty ``=`` ``"n"``, lwd ``=`` ``2``, col ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"black"``, ``"#D55E00"``, ``"#0072B2"``)``,`\
`       legend ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"observed"``, ``"analogues, with 2023/24"``, ``"analogues, without 2023/24"``)``)`

![](dengue-brazil_files/figure-html/fig-south-1.png)

In the South, when windows from 2023/24 are among the analogues, what
followed them in that season is carried into the forecast: with 2023/24
in the library the 8-week forecasts climb to 175.5 per 100,000 in May
and June 2025, when observed incidence was falling; the season’s
observed peak was 42.9. Without 2023/24 the forecasts still overshoot,
to 57.8, but far less.

The cross-validation library uses every season except the one being
forecast, so there removing 2023/24 affects all origins, not only
2024/25. Pooled over the same scored weeks as before (2009/10 to
2024/25, excluding 2023/24 itself):

\
`o_all`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored`` ``&`` ``season`` ``>=`` ``2009`` ``&`` ``season`` ``<=`` ``2024`` ``&`` ``season`` ``!=`` ``2023``)`\
`o_all_k`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``scored_k`` ``&`` ``season_k`` ``>=`` ``2009`` ``&`` ``season_k`` ``<=`` ``2024``)`\
`cv_with`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``o_all``, horizon ``=`` ``H``, library ``=`` ``"cv"``,`\
`                             benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"cv, with 2023/24"``)`\
`cv_without`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat_k``, origins ``=`` ``o_all_k``, horizon ``=`` ``H``, library ``=`` ``"cv"``,`\
`                                benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``"cv, without 2023/24"``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``cv_with``$``scores``, ``cv_without``$``scores``)``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"method"``, ``"h"``, ``"cor"``, ``"rmse"``, ``"nmse"``)``]`\
`#>                 method  h   cor  rmse   nmse`\
`#> 1     cv, with 2023/24  1 0.980  2.37 0.0402`\
`#> 2     cv, with 2023/24  2 0.954  3.57 0.0914`\
`#> 3     cv, with 2023/24  4 0.888  5.53 0.2169`\
`#> 4     cv, with 2023/24  6 0.788  7.54 0.3908`\
`#> 5     cv, with 2023/24  8 0.652  9.60 0.6159`\
`#> 6     cv, with 2023/24 10 0.526 11.40 0.8664`\
`#> 7  cv, without 2023/24  1 0.980  2.37 0.0401`\
`#> 8  cv, without 2023/24  2 0.955  3.55 0.0904`\
`#> 9  cv, without 2023/24  4 0.888  5.52 0.2164`\
`#> 10 cv, without 2023/24  6 0.796  7.40 0.3771`\
`#> 11 cv, without 2023/24  8 0.669  9.27 0.5749`\
`#> 12 cv, without 2023/24 10 0.561 10.42 0.7247`

With the season removed, the cross-validated scores are the same at 1 to
4 weeks and somewhat better from 6 weeks on (at 10 weeks, correlation
0.56 against 0.53, RMSE 10.42 against 11.40). When the library can draw
on all seasons, the exceptional one seems to add more misleading
analogues than useful ones.

So excluding a season with no precedent can improve the forecasts of
later, more ordinary seasons, where that season would otherwise be
picked as an analogue. Here that mattered most for the South and
Southeast in 2024/25, and for the cross-validated scores at long
horizons. It does nothing for the exceptional season itself, which is
still unforecastable. And the decision to drop a season is made with
hindsight. In real time it would be a judgement call about whether an
ongoing season is likely to be representative of future ones, so a
result like this one is best treated as a sensitivity analysis rather
than as a routine step.

## What this example shows

- **The record season is out of reach.** Forecasts are averages of what
  followed earlier windows, so an epidemic much larger than anything in
  the library is under-forecast until its own values enter the library.
  In 2023/24 that was too late to be useful.
- **Pooled scores can hide this.** One season produced most of the
  squared error. Report scores by season as well as pooled.
- **In ordinary seasons the method is competitive at longer horizons.**
  Without 2023/24 it has the best correlation and RMSE at 8 weeks ahead
  nationally, while the AR model is better at 1 to 2 weeks.
- **An unprecedented season can also hurt later forecasts.** Removing
  2023/24 from the data improved the 2024/25 forecasts in the South and
  Southeast, and the cross-validated scores at long horizons, while
  leaving the national real-time scores almost unchanged.
- **Joint regional matching is not automatically better.** It helped for
  11 neighbouring German regions with synchronous epidemics, but not for
  Brazil’s climatically diverse macro-regions.

## Caveats

- The data are notifications of suspected cases, and reporting practice,
  case definitions and population at risk changed over 26 years. Part of
  the growth in incidence may reflect reporting rather than
  transmission.
- Dengue dynamics depend on which serotypes circulate and on population
  immunity, neither of which a window of recent incidence captures.
- The definition of scored weeks (20% of the seasonal peak, August-July
  seasons) is a choice made for this example, and so are the settings
  compared. With 25 complete seasons the library is larger than in the
  influenza example, but conclusions about settings are still
  indicative.

## References

- Viboud C, Boëlle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
  Prediction of the spread of influenza epidemics by the method of
  analogues. *American Journal of Epidemiology* 158(10):996-1006.
  <doi:10.1093/aje/kwg239>
- Data: SINAN-Dengue, Brazilian Ministry of Health, aggregated to
  macro-regions; see
  [`?denv_region`](https://rafalopespx.github.io/epianalogues/reference/denv_region.md).
