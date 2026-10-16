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

#' Weekly dengue notifications for all 5 macro regions of Brazil
#' 
#' A dataset comprising weekly notifications of dengue diagnosed cases in all 5 regions of Brazil
#' The dataset comprises notificaitons from 2000 to 2025 gathered together from the raw notifications from SINAN-Dengue notification system.
#' SINAN-Dengue is the Brazilian national notification system for any suspected dengue cases, which after is there notified is tested for denv, chikv, and zikv.
#' The dataset comprises 26 years of weekly notifications, grouped for all the 5 macro regions of Brazil. 
#' Also, the dataset comprise yearly estimates of population within each macro region of Brazil.
#' Which is used to calculate incidence rate. The dataset do **NOT** contatin any individual level information
#' 
#' @format A data frame with 6785 rows (26 seasons, or years of 52-53 weeks) and 6 variables:
#' \describe{
#'  \item{`name_region`}{Name of each of the 5 Brazil's macro regions: "North", "Northeast", "Center-West", "Southeast", and "South";}
#'  \item{`date`}{Date of first day of epiweek in Date format;}
#'  \item{`cases`}{Cases counts;}
#'  \item{`year`}{calendar year of the week;}
#'  \item{`population`}{yearly population estimates;}
#'  \item{`incidence`}{estimated incidence rate (cases per 100k pop.);}
#' }
#' @source SINAN-Dengue: https://portalsinan.saude.gov.br/sinan-dengue-chikungunya
#' @examples
#' head(denv_region)
#' plot(x = denv_region$date, y = denv_region$cases, type = "l", xlab = "Date\n(Weeks)", 
#' ylab = "Total Number of Cases", col = "steelblue")
"denv_region"