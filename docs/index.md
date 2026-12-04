# Epianalogues

Forecasting epidemic time series with the **method of analogues**, as
first applied to influenza-like illness by Viboud et al. (2003,
*American Journal of Epidemiology* 158:996-1006,
[doi:10.1093/aje/kwg239](https://doi.org/10.1093/aje/kwg239)).

The current state of an epidemic can be described by the last few weeks
of incidence in one or several regions. The historical weeks whose
recent past is most similar (nearest neighbours in squared Euclidean
distance) are located, and the forecast is a weighted average of what
happened after them. No transmission model, seasonal term or
distributional assumption is needed.

## Installation

\
`# from CRAN (once released)`\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"epianalogues"``)`\
\
`# development version from GitHub`\
`# install.packages("remotes")`\
`remotes``::`[`install_github`](https://remotes.r-lib.org/reference/install_github.html)`(``"rafalopespx/epianalogues"``, build_vignettes ``=`` ``TRUE``)`

Documentation and vignettes:
<https://rafalopespx.github.io/epianalogues/>

## Example

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`epianalogues`](https://github.com/rafalopespx/epianalogues)`)`\
\
`regions`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``sim_flu``[``, `[`grep`](https://rdrr.io/r/base/grep.html)`(``"^region_"``, `[`names`](https://rdrr.io/r/base/names.html)`(``sim_flu``)``)``]``)`\
\
`# forecast the next 1-6 weeks in all five regions, matched jointly`\
[`analogue_forecast`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md)`(``regions``, horizon ``=`` ``1``:``6``, window ``=`` ``5``, v ``=`` ``5``)`\
\
`# score real-time forecasts against naive and AR benchmarks`\
`ew`` ``<-`` `[`epidemic_weeks`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``regions``)``, ``sim_flu``$``season``)`\
`origins`` ``<-`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored`` ``&`` ``sim_flu``$``season`` ``>=`` ``2005``)`\
[`analogue_evaluate`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md)`(``regions``, origins ``=`` ``origins``, horizon ``=`` ``1``:``8``)`\
\
`# grid search over window length, number of neighbours and weighting`\
[`analogue_tune`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)`(``regions``, origins ``=`` `[`which`](https://rdrr.io/r/base/which.html)`(``ew``$``scored``)``, horizon ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``4``, ``8``)``)`

## Functions

| Function | Purpose |
|----|----|
| [`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md) | forecast from one origin week, for one or several regions |
| [`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md) | rolling-origin scores (correlation, RMSE, normalised MSE) against naive and AR benchmarks |
| [`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md) | grid search over window, neighbours, weights and horizons |
| [`window_distance()`](https://rafalopespx.github.io/epianalogues/reference/window_distance.md) | the squared-distance matrix used by the engine |
| [`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md), [`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md) | define the epidemic and pre-epidemic weeks to be scored |
| [`aggregate_incidence()`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md) | district counts to regional or national incidence |
| `sim_flu` | simulated example data (15 seasons, 5 regions) |
| `denv_region` | weekly dengue notifications in Brazil’s five macro-regions, 2000-2025 |
| `denv_region` | Real-world data compiled from SINAN-Dengue dengue notifications in Brazil |

Three **library protocols** decide which historical windows may serve as
analogues: `"prospective"` (real time: only what was known at the
origin), `"cv"` (the paper’s leave-window-out cross-validation, which
also uses later seasons and is a tuning device rather than a performance
estimate) and `"loso"` (leave-one-season-out).

## Vignettes

- *Getting started with epianalogues* uses the simulated `sim_flu` data.
- *Influenza in Bavaria and Baden-Württemberg* uses real surveillance
  data from the **surveillance** package and compares the method with
  persistence and an AR model.
- *Dengue in the five macro-regions of Brazil* uses notification data
  from SINAN-Dengue (`denv_region`), compares the method with
  persistence and an AR model, and shows how it fails for an
  unprecedented epidemic (2023/24) and what removing that season does.

## Limitations

Forecasts are averages of values already in the historical record, so
they cannot exceed its maximum; matching is on the raw scale by default,
so it matches the size of an epidemic as well as its shape; and a short
record (the paper had 18 epidemics) is a thin library. There are no
prediction intervals.

## Logo

The hex sticker shows a Lorenz attractor, a nod to Lorenz (1969), who
first proposed forecasting with naturally occurring analogues, with two
nearby states on it marked as an analogue pair. Below it is a rising
epidemic curve, the recent window that is matched, and a forecast with a
widening band. It comes in three colour schemes; the navy one is the
package’s main logo.

![epianalogues logo,
navy](reference/figures/logo_navy.png)![epianalogues logo,
teal](reference/figures/logo_teal.png)![epianalogues logo,
light](reference/figures/logo_light.png)

SVG versions (and the three-hex `logo_pyramid` used at the top of this
page) are in `man/figures/`, and `data-raw/make_logo.py` regenerates all
of them.

## References

Viboud C, Boëlle P-Y, Carrat F, Valleron A-J, Flahault A (2003).
Prediction of the spread of influenza epidemics by the method of
analogues. *American Journal of Epidemiology* 158(10):996-1006.

Lorenz EN (1969). Atmospheric predictability as revealed by naturally
occurring analogues. *Journal of the Atmospheric Sciences* 26:636-646.
