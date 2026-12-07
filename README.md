# Epianalogues <img src="man/figures/logo.png" align="right" height="240" alt="epianalogues hex logo" />

<!-- badges: start -->
[![R-CMD-check](https://github.com/rafalopespx/epianalogues/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/rafalopespx/epianalogues/actions/workflows/R-CMD-check.yaml)
[![CRAN status](https://www.r-pkg.org/badges/version/epianalogues)](https://CRAN.R-project.org/package=epianalogues)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

Forecasting epidemic time series with the **method of analogues**, as first applied to
influenza-like illness by Viboud et al. (2003, *American Journal of Epidemiology*
158:996-1006, [doi:10.1093/aje/kwg239](https://doi.org/10.1093/aje/kwg239)).

The current state of an epidemic can be described by the last few weeks of incidence in one
or several regions. The historical weeks whose recent past is most similar (nearest
neighbours in squared Euclidean distance) are located, and the forecast is a weighted
average of what happened after them. No transmission model, seasonal term or
distributional assumption is needed.

## Installation

```r
# from CRAN (once released)
install.packages("epianalogues")

# development version from GitHub
# install.packages("remotes")
remotes::install_github("rafalopespx/epianalogues", build_vignettes = TRUE)
```

Documentation and vignettes: <https://rafalopespx.github.io/epianalogues/>

## Example

```r
library(epianalogues)

regions <- as.matrix(sim_flu[, grep("^region_", names(sim_flu))])

# forecast the next 1-6 weeks in all five regions, matched jointly
analogue_forecast(regions, horizon = 1:6, window = 5, v = 5)

# score real-time forecasts against naive and AR benchmarks
ew <- epidemic_weeks(rowSums(regions), sim_flu$season)
origins <- which(ew$scored & sim_flu$season >= 2005)
analogue_evaluate(regions, origins = origins, horizon = 1:8)

# grid search over window length, number of neighbours and weighting
analogue_tune(regions, origins = which(ew$scored), horizon = c(1, 4, 8))
```

## Functions

| Function | Purpose |
|---|---|
| `analogue_forecast()` | forecast from one origin week, for one or several regions |
| `analogue_evaluate()` | rolling-origin scores (correlation, RMSE, normalised MSE) against naive and AR benchmarks |
| `analogue_tune()` | grid search over window, neighbours, weights and horizons |
| `window_distance()` | the squared-distance matrix used by the engine |
| `epidemic_weeks()`, `season_of()` | define the epidemic and pre-epidemic weeks to be scored |
| `aggregate_incidence()` | district counts to regional or national incidence |
| `sim_flu` | simulated example data (15 seasons, 5 regions) |
| `denv_region` | weekly dengue notifications in Brazil's five macro-regions, 2000-2025, compiled from SINAN-Dengue |

Three **library protocols** decide which historical windows may serve as analogues:
`"prospective"` (real time: only what was known at the origin), `"cv"` (the paper's
leave-window-out cross-validation, which also uses later seasons and is a tuning device rather
than a performance estimate) and `"loso"` (leave-one-season-out).

## Vignettes

* *Getting started with epianalogues* uses the simulated `sim_flu` data.
* *Influenza in Bavaria and Baden-Württemberg* uses real surveillance data from the
  **surveillance** package and compares the method with persistence and an AR model.
* *Dengue in the five macro-regions of Brazil* uses notification data from SINAN-Dengue
  (`denv_region`), compares the method with persistence and an AR model, and shows how it
  fails for an unprecedented epidemic (2023/24) and what removing that season does.

## Limitations

Forecasts are averages of values already in the historical record, so they cannot exceed
its maximum; matching is on the raw scale by default, so it matches the size of an epidemic
as well as its shape; and a short record (the paper had 18 epidemics) is a thin library.
There are no prediction intervals.

## Logo

The hex sticker shows a Lorenz attractor, a nod to Lorenz (1969), who first proposed
forecasting with naturally occurring analogues, with two nearby states on it marked as an
analogue pair. Below it is a rising epidemic curve, the recent window that is matched, and a
forecast with a widening band. It comes in three colour schemes; the light one is the
package's main logo.

<p align="center">
  <img src="man/figures/logo_navy.png" width="30%" alt="epianalogues logo, navy" />
  <img src="man/figures/logo_teal.png" width="30%" alt="epianalogues logo, teal" />
  <img src="man/figures/logo_light.png" width="30%" alt="epianalogues logo, light" />
</p>

SVG versions, plus a three-hex `logo_pyramid`, are in `man/figures/`, and `data-raw/make_logo.py` regenerates all of them.

## References

Viboud C, Boëlle P-Y, Carrat F, Valleron A-J, Flahault A (2003). Prediction of the spread of
influenza epidemics by the method of analogues. *American Journal of Epidemiology*
158(10):996-1006.

Lorenz EN (1969). Atmospheric predictability as revealed by naturally occurring analogues.
*Journal of the Atmospheric Sciences* 26:636-646.
