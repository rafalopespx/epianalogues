# epianalogues 0.1.0

* Initial release.
* `analogue_forecast()`, `analogue_evaluate()`, `analogue_tune()` implement the method of
  analogues of Viboud et al. (2003) for one or several regions, with real-time
  (`"prospective"`), leave-window-out (`"cv"`) and leave-one-season-out (`"loso"`) libraries.
* `epidemic_weeks()`, `season_of()` and `aggregate_incidence()` prepare surveillance data.
* Data sets `sim_flu` (simulated influenza-like illness, 5 regions) and `denv_region`
  (weekly dengue notifications in the 5 macro-regions of Brazil, 2000-2025).
* Three vignettes: an introduction on simulated data, influenza in Bavaria and
  Baden-Württemberg, and dengue in Brazil.
