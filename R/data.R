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
