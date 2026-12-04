## Submission

This is a new submission.

## Test environments

* local macOS (aarch64), R 4.5.0
* Ubuntu 24.04 (x86_64), R 4.3.3
* GitHub Actions: macOS, Windows, Ubuntu (R release, devel, oldrel-1)
* win-builder: R-devel

## R CMD check results

0 errors | 0 warnings | 1 note

* New submission.

## Notes for the CRAN team

* "Viboud" in the Description is the surname of the first author of the cited method paper.
* `sim_flu` is simulated; its generating script is installed in `inst/scripts/`.
* `denv_region` contains aggregated weekly counts of notified dengue cases per Brazilian
  macro-region (no individual-level information), derived from the public SINAN-Dengue system.
* The vignette on influenza uses data from the suggested package `surveillance` and
  exits early with a message if it is not installed.
