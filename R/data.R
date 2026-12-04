#' Simulated weekly influenza-like-illness incidence for five regions
#'
#' A synthetic data set used in the examples, tests and the introductory
#' vignette. It has 15 July-June seasons of weekly incidence (per 100,000
#' inhabitants) in five regions of different size. Each season has one epidemic
#' wave whose size, timing and shape vary from season to season; the regions
#' share the wave but differ somewhat in size and by a week or two in timing,
#' and weekly counts are noisy (negative binomial). The first season (2000/01)
#' is the largest in the record, so it is out of range for any method that can
#' only reproduce values it has already seen. **The data are simulated and
#' contain no real surveillance information.** The generating script is installed with the
#' package: `system.file("scripts", "sim_flu.R", package = "epianalogues")`.
#'
#' Weeks are indexed 1 to 52 in every year, as in many surveillance data sets;
#' week 27 starts a season.
#'
#' @format A data frame with 780 rows (15 seasons of 52 weeks) and 8 variables:
#' \describe{
#'   \item{`year`}{calendar year of the week;}
#'   \item{`week`}{week of the year (1-52);}
#'   \item{`season`}{season label, the calendar year in which the season
#'     starts in week 27 (see [season_of()]);}
#'   \item{`region_1`}{simulated weekly incidence per 100,000 inhabitants in region 1;}
#'   \item{`region_2`}{simulated weekly incidence per 100,000 inhabitants in region 2;}
#'   \item{`region_3`}{simulated weekly incidence per 100,000 inhabitants in region 3;}
#'   \item{`region_4`}{simulated weekly incidence per 100,000 inhabitants in region 4;}
#'   \item{`region_5`}{simulated weekly incidence per 100,000 inhabitants in region 5.}
#' }
#' @source Simulated; see `system.file("scripts", "sim_flu.R", package = "epianalogues")`.
#' @examples
#' head(sim_flu)
#' matplot(as.matrix(sim_flu[, grep("^region_", names(sim_flu))]), type = "l",
#'         lty = 1, xlab = "Week", ylab = "Incidence per 100,000")
"sim_flu"

#' Weekly dengue notifications in the five macro-regions of Brazil
#'
#' Weekly notifications of suspected dengue cases in the five macro-regions of
#' Brazil from 2000 to 2025, aggregated from the individual notifications of
#' SINAN-Dengue, the Brazilian national notifiable disease system for dengue,
#' chikungunya and Zika. Yearly population estimates for each macro-region are
#' included and used to compute the incidence rate. The data contain no
#' individual-level information.
#'
#' Weeks are epidemiological weeks starting on Sunday. Every macro-region has a
#' row for every week, so the data can be reshaped into a weeks-by-regions
#' matrix; see `vignette("dengue-brazil", package = "epianalogues")`.
#'
#' @format A data frame with 6785 rows (1357 weeks for each of 5 macro-regions)
#'   and 6 variables:
#' \describe{
#'   \item{`name_region`}{name of the macro-region: "North", "Northeast",
#'     "Center-West", "Southeast" or "South";}
#'   \item{`date`}{first day (Sunday) of the epidemiological week, as a `Date`;}
#'   \item{`cases`}{number of notified suspected dengue cases;}
#'   \item{`year`}{calendar year of the week;}
#'   \item{`population`}{yearly population estimate of the macro-region;}
#'   \item{`incidence`}{weekly incidence per 100,000 inhabitants.}
#' }
#' @source SINAN-Dengue, Brazilian Ministry of Health,
#'   <https://portalsinan.saude.gov.br/sinan-dengue-chikungunya>.
#' @examples
#' head(denv_region)
#' # national weekly cases
#' national <- tapply(denv_region$cases, denv_region$date, sum)
#' plot(as.Date(names(national)), national, type = "l", xlab = "",
#'      ylab = "Weekly notified cases", col = "steelblue")
"denv_region"