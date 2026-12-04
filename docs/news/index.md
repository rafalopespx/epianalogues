# Changelog

## epianalogues 0.1.0

- Initial release.
- [`analogue_forecast()`](https://rafalopespx.github.io/epianalogues/reference/analogue_forecast.md),
  [`analogue_evaluate()`](https://rafalopespx.github.io/epianalogues/reference/analogue_evaluate.md),
  [`analogue_tune()`](https://rafalopespx.github.io/epianalogues/reference/analogue_tune.md)
  implement the method of analogues of Viboud et al. (2003) for one or
  several regions, with real-time (`"prospective"`), leave-window-out
  (`"cv"`) and leave-one-season-out (`"loso"`) libraries.
- [`epidemic_weeks()`](https://rafalopespx.github.io/epianalogues/reference/epidemic_weeks.md),
  [`season_of()`](https://rafalopespx.github.io/epianalogues/reference/season_of.md)
  and
  [`aggregate_incidence()`](https://rafalopespx.github.io/epianalogues/reference/aggregate_incidence.md)
  prepare surveillance data.
- Data sets `sim_flu` (simulated influenza-like illness, 5 regions) and
  `denv_region` (weekly dengue notifications in the 5 macro-regions of
  Brazil, 2000-2025).
- Three vignettes: an introduction on simulated data, influenza in
  Bavaria and Baden-Württemberg, and dengue in Brazil.
