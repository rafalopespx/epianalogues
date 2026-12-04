# Weekly dengue notifications in the five macro-regions of Brazil

Weekly notifications of suspected dengue cases in the five macro-regions
of Brazil from 2000 to 2025, aggregated from the individual
notifications of SINAN-Dengue, the Brazilian national notifiable disease
system for dengue, chikungunya and Zika. Yearly population estimates for
each macro-region are included and used to compute the incidence rate.
The data contain no individual-level information.

## Usage

``` r
denv_region
```

## Format

A data frame with 6785 rows (1357 weeks for each of 5 macro-regions) and
6 variables:

- `name_region`:

  name of the macro-region: "North", "Northeast", "Center-West",
  "Southeast" or "South";

- `date`:

  first day (Sunday) of the epidemiological week, as a `Date`;

- `cases`:

  number of notified suspected dengue cases;

- `year`:

  calendar year of the week;

- `population`:

  yearly population estimate of the macro-region;

- `incidence`:

  weekly incidence per 100,000 inhabitants.

## Source

SINAN-Dengue, Brazilian Ministry of Health,
<https://portalsinan.saude.gov.br/sinan-dengue-chikungunya>.

## Details

Weeks are epidemiological weeks starting on Sunday. Every macro-region
has a row for every week, so the data can be reshaped into a
weeks-by-regions matrix; see
[`vignette("dengue-brazil", package = "epianalogues")`](https://rafalopespx.github.io/epianalogues/articles/dengue-brazil.md).

## Examples

``` r
head(denv_region)
#>   name_region       date cases year population incidence
#> 1 Center-West 2000-01-02   385 2000   12118738  3.176898
#> 2 Center-West 2000-01-09   255 2000   12118738  2.104179
#> 3 Center-West 2000-01-16   215 2000   12118738  1.774112
#> 4 Center-West 2000-01-23   250 2000   12118738  2.062921
#> 5 Center-West 2000-01-30   256 2000   12118738  2.112431
#> 6 Center-West 2000-02-06   210 2000   12118738  1.732854
# national weekly cases
national <- tapply(denv_region$cases, denv_region$date, sum)
plot(as.Date(names(national)), national, type = "l", xlab = "",
     ylab = "Weekly notified cases", col = "steelblue")
```
