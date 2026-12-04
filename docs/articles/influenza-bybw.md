# Influenza in Bavaria and Baden-Württemberg

This vignette applies the method of analogues (Viboud et al. 2003) to
real regional surveillance data and asks, in the spirit of the original
paper, how well it forecasts compared with simple benchmarks, and how
sensitive it is to its settings. Read the *Getting started* vignette
first for the basic functions.

The data are `fluBYBW` from the **surveillance** package: weekly
notified influenza A and B cases in the 140 districts of Bavaria and
Baden-Württemberg, weeks 1 of 2001 to 52 of 2008 (the package indexes 52
weeks per year), from the Robert Koch Institute’s SurvStat database. The
paper had 938 weeks and 18 epidemics; here there are 416 weeks and **8
epidemics**. That is a thin library for a method whose accuracy is
expected to improve with the length of the record, so the conclusions
below are indicative only.

## Data preparation

To mirror the paper’s national plus regional set-up, the 140 districts
are aggregated to the 11 administrative regions (*Regierungsbezirke*,
the first two digits of the district id). Incidence per 100,000 uses the
population at the previous year-end.

\
[`data`](https://rdrr.io/r/utils/data.html)`(``"fluBYBW"``, package ``=`` ``"surveillance"``)`\
`cases`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``fluBYBW``@``observed``)``                   ``# 416 weeks x 140 districts`\
`n`` ``<-`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``cases``)`\
`year`` ``<-`` ``2001`` ``+`` ``(``0``:``(``n`` ``-`` ``1``)``)`` `[`%/%`](https://rdrr.io/r/base/Arithmetic.html)` ``52`\
`week`` ``<-`` ``1`` ``+`` ``(``0``:``(``n`` ``-`` ``1``)``)`` `[`%%`](https://rdrr.io/r/base/Arithmetic.html)` ``52`\
\
`# population: 31 December of 2001..2007; use the previous year-end for each year`\
`pop_cols`` ``<-`` `[`grep`](https://rdrr.io/r/base/grep.html)`(``"^X31_12_"``, `[`names`](https://rdrr.io/r/base/names.html)`(``fluBYBW``@``map``@``data``)``)`\
`pop`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``fluBYBW``@``map``@``data``[``, ``pop_cols``]``)`\
`pop_by_week`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`sapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n``)``, ``function``(``t``)`` ``{`\
`  ``pop``[``, `[`pmin`](https://rdrr.io/r/base/Extremes.html)`(`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``year``[``t``]`` ``-`` ``2001``, ``1``)``, `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``pop``)``)``]`\
`}``)``)``                                                      ``# weeks x districts`\
\
`region_id`` ``<-`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``cases``)``)`` `[`%/%`](https://rdrr.io/r/base/Arithmetic.html)` ``100`\
`region_names`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``` `81`  ```=`` ``"Stuttgart"``` , `82`  ```=`` ``"Karlsruhe"``` , `83`  ```=`` ``"Freiburg"``,`\
``                   `84`  ```=`` ``"Tuebingen"``` , `91`  ```=`` ``"Upper Bavaria"``` , `92`  ```=`` ``"Lower Bavaria"``,`\
``                   `93`  ```=`` ``"Upper Palatinate"``` , `94`  ```=`` ``"Upper Franconia"``,`\
``                   `95`  ```=`` ``"Middle Franconia"``` , `96`  ```=`` ``"Lower Franconia"``` , `97`  ```=`` ``"Swabia"``)`\
\
`inc_reg`` ``<-`` `[`aggregate_incidence`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)`(``cases``, ``pop_by_week``, group ``=`` ``region_id``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``inc_reg``)`` ``<-`` ``region_names``[`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``inc_reg``)``]`\
`inc_nat`` ``<-`` `[`aggregate_incidence`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)`(``cases``, ``pop_by_week``)``[``, ``1``]``   ``# Bavaria + Baden-Wuerttemberg`\
[`dim`](https://rdrr.io/r/base/dim.html)`(``inc_reg``)`\
`#> [1] 416  11`

Scoring is restricted to epidemic and pre-epidemic weeks. The epidemic
of each July-June season runs from the first to the last week in which
national *cases* reach 5% of that season’s peak, and the 4 weeks before
it are pre-epidemic. The incomplete last season (July-December 2008) is
left out because its peak is not observed.

\
`season`` ``<-`` `[`season_of`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)`(``year``, ``week``)`\
`ew`` ``<-`` `[`epidemic_weeks`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``cases``)``, ``season``, threshold ``=`` ``0.05``, pre ``=`` ``4``, exclude ``=`` ``2008``)`\
`ew`\
`#> Epidemic weeks: threshold 5% of seasonal peak, 4 pre-epidemic weeks`\
`#>   140 of 416 weeks scored (109 epidemic, 31 pre-epidemic)`\
`#> `\
`#>  season peak peak_week onset end epidemic_weeks total`\
`#>    2000  121         7     4  13             10   607`\
`#>    2001  111        63    56  71             16   682`\
`#>    2002  489       113   108 118             11  2436`\
`#>    2003  127       163   153 171             19   985`\
`#>    2004  630       217   211 222             12  3678`\
`#>    2005  264       273   265 279             15  1274`\
`#>    2006 1158       321   316 326             11  6075`\
`#>    2007  774       373   366 380             15  5860`

\
`tdec`` ``<-`` ``year`` ``+`` ``(``week`` ``-`` ``1``)`` ``/`` ``52`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``tdec``, ``inc_nat``, type ``=`` ``"n"``, xlab ``=`` ``""``, ylab ``=`` ``"Weekly incidence per 100,000"``,`\
`     main ``=`` ``"Notified influenza, Bavaria + Baden-Württemberg"``)`\
`r`` ``<-`` `[`rle`](https://rdrr.io/r/base/rle.html)`(``ew``$``scored``)`\
`end`` ``<-`` `[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(``r``$``lengths``)`\
`start`` ``<-`` ``end`` ``-`` ``r``$``lengths`` ``+`` ``1`\
`for`` ``(``i`` ``in`` `[`which`](https://rdrr.io/r/base/which.html)`(``r``$``values``)``)`` ``{`\
`  `[`rect`](https://rdrr.io/r/graphics/rect.html)`(``tdec``[``start``[``i``]``]``, ``-``1``, ``tdec``[``end``[``i``]``]`` ``+`` ``1``/``52``, ``1e3``, col ``=`` ``"#E69F0040"``, border ``=`` ``NA``)`\
`}`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``tdec``, ``inc_nat``)`\
[`mtext`](https://rdrr.io/r/graphics/mtext.html)`(``"Shaded: epidemic and pre-epidemic weeks used for scoring"``, cex ``=`` ``0.8``)`

![](influenza-bybw_files/figure-html/fig-data-1.png)

## A worked example

Two weeks into the 2005 epidemic, forecast 4 weeks ahead from a window
of 5 weeks using the 3 nearest analogues and only information available
at the time:

\
`t_ex`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``year`` ``==`` ``2005`` ``&`` ``week`` ``==`` ``5``)`\
`f`` ``<-`` `[`analogue_forecast`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)`(``inc_nat``, horizon ``=`` ``4``, origin ``=`` ``t_ex``, window ``=`` ``5``, v ``=`` ``3``)`\
`nb`` ``<-`` ``f``$``neighbours`\
`nb``$``when`` ``<-`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%d-w%02d"``, ``year``[``nb``$``end``]``, ``week``[``nb``$``end``]``)`\
`nb``[`[`c`](https://rdrr.io/r/base/c.html)`(``"rank"``, ``"when"``, ``"distance"``, ``"weight"``)``]`\
`#>   rank     when distance weight`\
`#> 1    1 2003-w06   0.0468  0.592`\
`#> 2    2 2003-w07   0.1316  0.211`\
`#> 3    3 2001-w06   0.1405  0.197`\
[`c`](https://rdrr.io/r/base/c.html)`(``forecast ``=`` ``f``$``forecast``[``1``, ``1``]``, observed ``=`` ``inc_nat``[``t_ex`` ``+`` ``4``]``)`\
`#> forecast observed `\
`#>     1.43     2.72`

The three analogues are earlier upswings and the forecast is their
weighted average four weeks on. Here it **undershoots**: 1.43 forecast
against 2.72 observed. Four weeks after their own windows the analogues
stood at 1.97, 1.16, 0.10 (weights 0.59, 0.21, 0.20), so the real
epidemic grew faster than any of the three. That spread of neighbouring
futures is a natural, if informal, indication of how uncertain the
forecast is.

\
`rel`` ``<-`` ``-``4``:``4`\
`cols`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"#0072B2"``, ``"#009E73"``, ``"#CC79A7"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``rel``, ``inc_nat``[``t_ex`` ``+`` ``rel``]``, type ``=`` ``"n"``, xlab ``=`` ``"Weeks relative to the end of the window"``,`\
`     ylab ``=`` ``"Weekly incidence per 100,000"``, ylim ``=`` `[`range`](https://rdrr.io/r/base/range.html)`(``inc_nat``[``t_ex`` ``+`` ``rel``]``,`\
`       `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``nb``$``end``, ``function``(``e``)`` ``inc_nat``[``e`` ``+`` ``rel``]``)``)``)`\
`for`` ``(``i`` ``in`` ``1``:``3``)`` `[`lines`](https://rdrr.io/r/graphics/lines.html)`(``rel``, ``inc_nat``[``nb``$``end``[``i``]`` ``+`` ``rel``]``, col ``=`` ``cols``[``i``]``, lwd ``=`` ``2``)`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``rel``[``rel`` ``<=`` ``0``]``, ``inc_nat``[``t_ex`` ``+`` ``rel``[``rel`` ``<=`` ``0``]``]``, lwd ``=`` ``3``)`\
[`lines`](https://rdrr.io/r/graphics/lines.html)`(``rel``[``rel`` ``>=`` ``0``]``, ``inc_nat``[``t_ex`` ``+`` ``rel``[``rel`` ``>=`` ``0``]``]``, lwd ``=`` ``2``, lty ``=`` ``2``)`\
[`points`](https://rdrr.io/r/graphics/points.html)`(``4``, ``f``$``forecast``[``1``, ``1``]``, pch ``=`` ``8``, cex ``=`` ``1.6``)`\
[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"topleft"``, bty ``=`` ``"n"``, lwd ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``3``, ``2``, ``2``, ``2``, ``2``)``, lty ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``1``, ``1``, ``1``)``,`\
`       col ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"black"``, ``"black"``, ``cols``)``,`\
`       legend ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"current window"``, ``"observed continuation"``,`\
`                  `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"analogue %d: %s (weight %.2f)"``, ``1``:``3``, ``nb``$``when``, ``nb``$``weight``)``)``)`

![](influenza-bybw_files/figure-html/fig-example-1.png)

## How well does it forecast?

### Two protocols

The paper’s cross-validation excludes the weeks around the origin from
the library but lets the method use *all other seasons, including later
ones*. That is sensible for tuning, but in real time only the past is
available. We therefore evaluate both:

- **real-time** (`library = "prospective"`): the library at origin *T*
  contains only windows whose outcome was already observed at *T*. The
  first three epidemics (2000/01 to 2002/03) are never scored, to leave
  the library something to work with; scoring uses the epidemic and
  pre-epidemic weeks of 2003/04 to 2007/08.
- **cross-validated** (`library = "cv"`), scored on the *same* origins,
  so the two are directly comparable.

The naive forecast and a linear autoregressive (AR) model are the
benchmarks. The AR model is refitted at every origin on the data up to
that week, with order chosen by AIC (up to 10). The paper’s AR also had
detrending and annual terms, so read the comparison as “analogues versus
a plain AR”.

\
`origins`` ``<-`` ``ew``$``scored`` ``&`` ``season`` ``>=`` ``2003`` ``&`` ``season`` ``<=`` ``2007`\
`origins`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``origins``)`\
`nat_rt`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                            horizon ``=`` ``1``:``10``, library ``=`` ``"prospective"``,`\
`                            label ``=`` ``"analogues (real-time)"``)`\
`nat_cv`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                            horizon ``=`` ``1``:``10``, library ``=`` ``"cv"``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``,`\
`                            label ``=`` ``"analogues (paper-style CV)"``)`\
`nat`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``nat_rt``$``scores``, ``nat_cv``$``scores``)`\
[`length`](https://rdrr.io/r/base/length.html)`(``origins``)`\
`#> [1] 92`

\
`plot_scores`` ``<-`` ``function``(``sc``, ``cols``)`` ``{`\
`  `[`layout`](https://rdrr.io/r/graphics/layout.html)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``3``, ``3``)``, nrow ``=`` ``2``, byrow ``=`` ``TRUE``)``, heights ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``1.2``)``)`\
`  ``op2`` ``<-`` `[`par`](https://rdrr.io/r/graphics/par.html)`(``mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``4``, ``2``, ``1``)``)`\
`  `[`on.exit`](https://rdrr.io/r/base/on.exit.html)`(``{`[`par`](https://rdrr.io/r/graphics/par.html)`(``op2``)``; `[`layout`](https://rdrr.io/r/graphics/layout.html)`(``1``)``}``)`\
`  ``for`` ``(``m`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"cor"``, ``"rmse"``)``)`` ``{`\
`    `[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(`[`range`](https://rdrr.io/r/base/range.html)`(``sc``$``h``)``, `[`range`](https://rdrr.io/r/base/range.html)`(``sc``[[``m``]``]``, na.rm ``=`` ``TRUE``)``, type ``=`` ``"n"``,`\
`         xlab ``=`` ``"Forecast horizon (weeks)"``,`\
`         ylab ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``cor ``=`` ``"Correlation"``, rmse ``=`` ``"RMSE per 100,000"``)``[[``m``]``]``,`\
`         main ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``cor ``=`` ``"Higher is better"``, rmse ``=`` ``"Lower is better"``)``[[``m``]``]``)`\
`    ``for`` ``(``i`` ``in`` `[`seq_along`](https://rdrr.io/r/base/seq.html)`(``cols``)``)`` ``{`\
`      ``d`` ``<-`` ``sc``[``sc``$``method`` ``==`` `[`names`](https://rdrr.io/r/base/names.html)`(``cols``)``[``i``]``, ``]`\
`      `[`lines`](https://rdrr.io/r/graphics/lines.html)`(``d``$``h``, ``d``[[``m``]``]``, col ``=`` ``cols``[``i``]``, lwd ``=`` ``2``, lty ``=`` ``if`` ``(``i`` ``==`` ``2``)`` ``2`` ``else`` ``1``)`\
`      `[`points`](https://rdrr.io/r/graphics/points.html)`(``d``$``h``, ``d``[[``m``]``]``, col ``=`` ``cols``[``i``]``, pch ``=`` ``19``, cex ``=`` ``0.7``)`\
`    ``}`\
`  ``}`\
`  `[`par`](https://rdrr.io/r/graphics/par.html)`(``mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``0``, ``0``, ``0``)``)`\
`  `[`plot.new`](https://rdrr.io/r/graphics/frame.html)`(``)`\
`  `[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"center"``, bty ``=`` ``"n"``, lwd ``=`` ``2``, lty ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``, `[`length`](https://rdrr.io/r/base/length.html)`(``cols``)`` ``-`` ``2``)``)``,`\
`         col ``=`` ``cols``, legend ``=`` `[`names`](https://rdrr.io/r/base/names.html)`(``cols``)``, cex ``=`` ``0.8``, ncol ``=`` ``2``)`\
`}`\
`pal`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"analogues (real-time)"`` ``=`` ``"#0072B2"``, ``"analogues (paper-style CV)"`` ``=`` ``"#56B4E9"``,`\
`         ``"AR"`` ``=`` ``"#D55E00"``, ``"naive"`` ``=`` ``"#7F7F7F"``)`\
`plot_scores``(``nat``, ``pal``)`

![](influenza-bybw_files/figure-html/fig-national-1.png)

\
`tab`` ``<-`` `[`reshape`](https://rdrr.io/r/stats/reshape.html)`(``nat``[``nat``$``h`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``4``, ``6``, ``10``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``"method"``, ``"h"``, ``"cor"``, ``"rmse"``)``]``,`\
`               idvar ``=`` ``"h"``, timevar ``=`` ``"method"``, direction ``=`` ``"wide"``)`\
`tab`` ``<-`` ``tab``[`[`c`](https://rdrr.io/r/base/c.html)`(``"h"``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"cor."``, ``"rmse."``)``, each ``=`` ``4``)``,`\
`                         `[`c`](https://rdrr.io/r/base/c.html)`(``"analogues (real-time)"``, ``"AR"``, ``"naive"``, ``"analogues (paper-style CV)"``)``)``)``]`\
[`names`](https://rdrr.io/r/base/names.html)`(``tab``)`` ``<-`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"analogues \\(real-time\\)"``, ``"rt"``, `[`sub`](https://rdrr.io/r/base/grep.html)`(``"analogues \\(paper-style CV\\)"``, ``"cv"``, `[`names`](https://rdrr.io/r/base/names.html)`(``tab``)``)``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``tab``)`` ``<-`` ``NULL`\
`tab`\
`#>    h cor.rt cor.AR cor.naive cor.cv rmse.rt rmse.AR rmse.naive rmse.cv`\
`#> 1  1  0.893 0.9410     0.913  0.856   0.541   0.438      0.472   0.621`\
`#> 2  2  0.722 0.8205     0.728  0.690   0.845   0.734      0.836   0.844`\
`#> 3  4  0.635 0.5047     0.247  0.502   0.999   1.119      1.393   1.020`\
`#> 4  6  0.607 0.2682    -0.129  0.373   1.072   1.266      1.717   1.134`\
`#> 5 10  0.535 0.0654    -0.308  0.395   0.790   0.899      1.656   0.844`

Three things stand out.

1.  **Short horizons: no advantage for the analogues here.** At 1 week
    the correlation is 0.94 for AR and 0.91 for persistence, against
    0.89 for the analogues. With only 7 other epidemics there are few
    windows close to the current one, and persistence is hard to beat
    when the epidemic curve is smooth. In the paper the analogues beat
    both benchmarks at every horizon from 1 to 10 weeks (for national
    incidence, for example, a correlation of 0.90 against 0.84 for the
    naive forecast at 1 week).
2.  **Longer horizons: the analogues keep their skill, the baselines do
    not.** In correlation the real-time analogues stay ahead of
    persistence from 3 weeks and of the AR model from 4 weeks onwards.
    AR decays (correlation 0.27 at 6 weeks and 0.07 at 10) while the
    analogues hold 0.61 and 0.54. This agrees with the paper: the method
    retains skill because it borrows the *shape* of whole past
    epidemics.
3.  **The paper-style CV is not an upper bound.** At 4 weeks its
    correlation is 0.50 against 0.63 in real time, although its library
    is a superset. Raw-incidence distances match the *size* of epidemics
    as well as their shape, and when the library contains much bigger
    epidemics from the future, the early upswing of a small epidemic can
    sit closest to the early upswing of a big one. This is a plausible
    mechanism, not one we isolated.

### What the method cannot do

Forecasts are averages of values already in the library, so they cannot
exceed the highest incidence seen so far. The table compares, for each
scored season, the observed peak with the highest incidence seen before
the first scored origin of that season and the highest 4-week forecast
made in it.

\
`seasons_rt`` ``<-`` `[`sort`](https://rdrr.io/r/base/sort.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``season``[``origins``]``)``)`\
`env`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``seasons_rt``, ``function``(``s``)`` ``{`\
`  ``Ts`` ``<-`` ``origins``[``season``[``origins``]`` ``==`` ``s`` ``&`` ``origins`` ``+`` ``4`` ``<=`` ``n``]`\
`  ``fc`` ``<-`` `[`vapply`](https://rdrr.io/r/base/lapply.html)`(``Ts``, ``function``(``t``)`` ``{`\
`    `[`analogue_forecast`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)`(``inc_nat``, horizon ``=`` ``4``, origin ``=`` ``t``, window ``=`` ``5``, v ``=`` ``3``)``$``forecast``[``1``, ``1``]`\
`  ``}``, ``0``)`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``season ``=`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%d/%02d"``, ``s``, ``(``s`` ``+`` ``1``)`` `[`%%`](https://rdrr.io/r/base/Arithmetic.html)` ``100``)``,`\
`             observed_peak ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``inc_nat``[``season`` ``==`` ``s``]``)``,`\
`             highest_seen_before ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``inc_nat``[`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(``Ts``)``)``]``)``,`\
`             highest_4wk_forecast ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``fc``)``)`\
`}``)``)`\
`env``[``-``1``]`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``env``[``-``1``]``, ``round``, ``2``)`\
`env`\
`#>    season observed_peak highest_seen_before highest_4wk_forecast`\
`#> 1 2003/04          0.55                2.12                 0.96`\
`#> 2 2004/05          2.72                2.12                 1.43`\
`#> 3 2005/06          1.14                2.72                 2.22`\
`#> 4 2006/07          4.98                2.72                 1.89`\
`#> 5 2007/08          3.33                4.98                 1.96`

In every season the highest 4-week forecast is below the highest
incidence seen before the first scored origin. Epidemics that set a new
record (2004/05 and 2006/07 here) are out of reach by construction. Even
in 2007/08, when the library did contain a larger epidemic (2006/07),
the highest 4-week forecast is far below the peak: averaging over three
neighbours of mixed sizes shrinks forecasts towards the middle of the
library.

## Tuning

The paper chose window length, number of neighbours and weighting by
grid search, minimising the cross-validation criterion `nmse` over all
epidemic and pre-epidemic weeks.
[`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)
does the same on the national series with the paper’s search space
(windows of 1-11 weeks, 1-16 neighbours, inverse-distance or equal
weights), using all scored weeks of all 8 seasons.

\
`tu`` ``<-`` `[`analogue_tune`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)`(``inc_nat``, origins ``=`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored``)``, window ``=`` ``1``:``11``, v ``=`` ``1``:``16``,`\
`                    horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``10``)``, weights ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"inverse"``, ``"equal"``)``, library ``=`` ``"cv"``)`\
`tu`\
`#> Grid search for the method of analogues`\
`#>   11 window lengths x 16 neighbour counts x 3 horizons x 2 weightings | library: cv | 140 origins`\
`#> `\
`#> Best cell per horizon and weighting (lowest nmse):`\
`#>  window  v  h weights   n  nmse   cor`\
`#>       2  7  1 inverse 139 0.227 0.883`\
`#>       7 11  4 inverse 134 0.700 0.560`\
`#>       9 14 10 inverse 132 0.881 0.425`\
`#>       2  5  1   equal 139 0.211 0.893`\
`#>       7  4  4   equal 134 0.712 0.559`\
`#>       7  7 10   equal 134 0.808 0.469`

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``tu``)``    ``# inverse weights; white cross = best cell`

![](influenza-bybw_files/figure-html/fig-grid-1.png)

- **More neighbours than the paper’s 3 are better here.** The best cell
  has 7 to 14 neighbours at every horizon, and the paper’s choice
  (window 5, 3 neighbours) is clearly worse: at 10 weeks its criterion
  is 1.23, worse than forecasting the mean, against 0.88 for the best
  cell. For every window length and horizon, a single neighbour gives
  the highest error of all neighbour counts.
- **The window length matters less.** Apart from 1 week ahead (best
  window 2 weeks), the best windows are 7 to 9 weeks long, and the
  surface is comparatively flat in the window length once it is 4 weeks
  or longer.
- **With 8 seasons, do not over-read the exact optimum.** Picking the
  best cell on the same data used for scoring is optimistic; this is why
  the comparison above used fixed settings.

\
`wide`` ``<-`` `[`merge`](https://rdrr.io/r/base/merge.html)`(``tu``$``grid``[``tu``$``grid``$``weights`` ``==`` ``"inverse"``, ``]``,`\
`              ``tu``$``grid``[``tu``$``grid``$``weights`` ``==`` ``"equal"``, ``]``,`\
`              by ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"window"``, ``"v"``, ``"h"``)``, suffixes ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``".inv"``, ``".eq"``)``)`\
`share_inv`` ``<-`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``wide``$``nmse.inv`` ``<`` ``wide``$``nmse.eq``)`` ``*`` ``100`\
`rel_change`` ``<-`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``(``wide``$``nmse.eq`` ``-`` ``wide``$``nmse.inv``)`` ``/`` ``wide``$``nmse.eq`` ``*`` ``100``)`

**Weighting.** The paper found that inverse-distance weights lowered its
RMSE-based criterion by about 1% on average. In this record inverse
weights were better in only 32% of the 528 grid cells, and the average
relative change in the criterion was -4.1% (positive favours inverse
weights). So no advantage can be claimed for inverse weighting here, and
if anything equal weights did slightly better.

### More neighbours in real time

The grid used the cross-validation library. The same question under the
real-time protocol, at the paper’s window of 5 weeks:

\
`v_res`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``16``, ``function``(``vv``)`` ``{`\
`  ``e`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``vv``,`\
`                         horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``10``)``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``)`\
`  `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``v ``=`` ``vv``, ``e``$``scores``)`\
`}``)``)`\
`op2`` ``<-`` `[`par`](https://rdrr.io/r/graphics/par.html)`(``mfrow ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``, mar ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``4``, ``2``, ``1``)``)`\
`for`` ``(``m`` ``in`` `[`c`](https://rdrr.io/r/base/c.html)`(``"cor"``, ``"rmse"``)``)`` ``{`\
`  `[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(`[`range`](https://rdrr.io/r/base/range.html)`(``v_res``$``v``)``, `[`range`](https://rdrr.io/r/base/range.html)`(``v_res``[[``m``]``]``)``, type ``=`` ``"n"``, xlab ``=`` ``"Number of neighbours v"``,`\
`       ylab ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``cor ``=`` ``"Correlation"``, rmse ``=`` ``"RMSE per 100,000"``)``[[``m``]``]``)`\
`  ``for`` ``(``j`` ``in`` `[`seq_along`](https://rdrr.io/r/base/seq.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``10``)``)``)`` ``{`\
`    ``d`` ``<-`` ``v_res``[``v_res``$``h`` ``==`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``10``)``[``j``]``, ``]`\
`    `[`lines`](https://rdrr.io/r/graphics/lines.html)`(``d``$``v``, ``d``[[``m``]``]``, col ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"#009E73"``, ``"#0072B2"``, ``"#CC79A7"``)``[``j``]``, lwd ``=`` ``2``)`\
`  ``}`\
`}`\
[`legend`](https://rdrr.io/r/graphics/legend.html)`(``"right"``, bty ``=`` ``"n"``, lwd ``=`` ``2``, col ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"#009E73"``, ``"#0072B2"``, ``"#CC79A7"``)``,`\
`       legend ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``10``)``, ``"weeks"``)``, cex ``=`` ``0.8``)`

![](influenza-bybw_files/figure-html/v-sensitivity-1.png)

\
[`par`](https://rdrr.io/r/graphics/par.html)`(``op2``)`

A single neighbour is the worst choice here too (correlation at 10 weeks
0.31 against 0.54 for 3 neighbours). At 4 weeks the correlation keeps
rising with more neighbours, to 0.73 at 12, while the RMSE hardly moves;
at 1 week, more than 2 neighbours changes the correlation little and
slowly raises the error (RMSE 0.55 with 2 neighbours, 0.63 with 16). So
the paper’s 3 neighbours is a conservative choice for this record, and
the 4-week results above, if anything, understate what the method can do
here.

### The distance transformation

Viboud et al. note that incidence counts are probably Poisson-like,
which makes squared Euclidean distance on raw incidence questionable,
and report that log-transformed, exponentially weighted and
chi-square-type distances selected nearly identical neighbours in the
French data. In these data the transformation does change the forecasts.
Comparing raw incidence, square root and log(x + 0.05) at the paper’s
settings in real time:

\
`tfs`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``raw ``=`` ``NULL``, sqrt ``=`` ``sqrt``` , `log(x + 0.05)`  ```=`` ``function``(``z``)`` `[`log`](https://rdrr.io/r/base/Log.html)`(``z`` ``+`` ``0.05``)``)`\
`tf_res`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``tfs``)``, ``function``(``nm``)`` ``{`\
`  ``e`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_nat``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                         horizon ``=`` ``1``:``10``, transform ``=`` ``tfs``[[``nm``]``]``,`\
`                         benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``, label ``=`` ``nm``)`\
`  ``e``$``scores`\
`}``)``)`\
`plot_scores``(``tf_res``, `[`c`](https://rdrr.io/r/base/c.html)`(``raw ``=`` ``"#7F7F7F"``, sqrt ``=`` ``"#E69F00"``` , `log(x + 0.05)`  ```=`` ``"#009E73"``)``)`

![](influenza-bybw_files/figure-html/transforms-1.png)

The log distance gives a higher correlation than raw incidence at 3 to 6
weeks ahead (at 4 weeks: 0.73 against 0.63) and a lower error there
(RMSE 0.91 against 1.00), while it is worse at 1 week and at 8 to 10
weeks. One reading is that, in a record with epidemics of very different
sizes, the log scale makes matching less dominated by the largest values
and more sensitive to the shape of the upswing. The constant 0.05 was
not tuned, and with a library this short this is a hint rather than a
result.

## From national to regional forecasts

The paper’s main extension forecasts every region from a *joint* window:
the distance sums over regions and lags and the same analogues serve
every region. Here that means a window matrix of 11 regions by 5 weeks.
For comparison, the method is also run region by region, together with
the naive and AR benchmarks per region. Scores are averaged over the 11
regions (correlations are computed per region, then averaged).

\
`reg_joint`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                               horizon ``=`` ``1``:``10``, library ``=`` ``"prospective"``,`\
`                               label ``=`` ``"analogues (real-time)"``)`\
`reg_sep`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                             horizon ``=`` ``1``:``10``, joint ``=`` ``FALSE``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``,`\
`                             label ``=`` ``"analogues, region by region (real-time)"``)`\
`reg_cv`` ``<-`` `[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``inc_reg``, origins ``=`` ``origins``, window ``=`` ``5``, v ``=`` ``3``,`\
`                            horizon ``=`` ``1``:``10``, library ``=`` ``"cv"``, benchmarks ``=`` `[`character`](https://rdrr.io/r/base/character.html)`(``0``)``,`\
`                            label ``=`` ``"analogues (paper-style CV)"``)`\
`reg`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(``reg_joint``$``scores``, ``reg_sep``$``scores``, ``reg_cv``$``scores``)`\
`pal2`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``pal``[``1``:``2``]``, ``"analogues, region by region (real-time)"`` ``=`` ``"#009E73"``, ``pal``[``3``:``4``]``)`

\
`plot_scores``(``reg``, ``pal2``[`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``, ``3``, ``4``, ``5``)``]``)`

![](influenza-bybw_files/figure-html/fig-regional-1.png)

Joint matching is ahead in correlation at every horizon, and the gap
widens with the horizon. At 1 and 4 weeks it is modest (correlation 0.82
against 0.78 at 1 week, and 0.43 against 0.42 at 4); at 6 weeks it is
0.42 against 0.34, and at 10 weeks 0.41 against 0.16. Pooling the
regions makes the current state of the epidemic better determined:
eleven noisy windows pointing at the same part of the epidemic curve
identify the analogous weeks more reliably than one does.

Against the benchmarks the pattern is as for the national series: AR and
persistence are about as good as the analogues at 1 to 2 weeks
(correlation 0.84 for AR against 0.82 at 1 week, 0.67 against 0.66 at
2), but AR drops to 0.21 at 5 weeks where the joint analogue forecast
keeps 0.41. In RMSE the joint analogues are below AR from 2 weeks ahead
(0.97 against 1.01 at 2 weeks).

## Caveats

- **Eight seasons is a very small library.** The paper had 18. Treat all
  numbers as indicative; a serious comparison would use a nested scheme
  that tunes only on seasons before the one being forecast.
- **Paper-style cross-validation is a tuning device, not a performance
  estimate.** Whether it is optimistic or pessimistic depends on whether
  the other seasons resemble the one being forecast.
- **Simplifications relative to the paper:** epidemic weeks from a
  5%-of-peak rule instead of a periodic regression; an AR benchmark
  without seasonal terms; incidence from notified cases and year-end
  populations; 52-week years as indexed by the package; Bavaria and
  Baden-Württemberg (11 regions) instead of France (21 regions).

## References

- Viboud C, Boëlle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
  Prediction of the spread of influenza epidemics by the method of
  analogues. *American Journal of Epidemiology* 158(10):996-1006.
  <doi:10.1093/aje/kwg239>
- `fluBYBW` data: Robert Koch-Institut, SurvStat, via the
  **surveillance** package; first analysed in Paul M, Held L (2011),
  *Statistics in Medicine* 30:1118-1136.
