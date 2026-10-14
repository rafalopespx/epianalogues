# Simulated weekly influenza-like-illness incidence for 5 regions, 15 seasons.
# Run from the package root:  Rscript inst/scripts/sim_flu.R
#
# Each July-June season has one epidemic wave whose size, timing and speed vary
# from season to season. Regions share the wave but differ in size and by up to
# a week or two in timing, and weekly counts are noisy (negative binomial
# around the expected number of cases). Nothing here is real surveillance data.

set.seed(20260101)

n_seasons <- 15L
first_season <- 2000L                    # season 2000 = week 27 of 2000 .. week 26 of 2001
weeks_per_year <- 52L
K <- 5L
pop <- c(2.1e6, 1.4e6, 3.2e6, 0.9e6, 1.8e6)   # inhabitants per region

season_start <- 27L
grid <- expand.grid(week_in_season = seq_len(weeks_per_year), s = seq_len(n_seasons))
grid$season <- first_season + grid$s - 1L
cal <- (season_start - 1L) + grid$week_in_season          # 27 .. 78
grid$year <- grid$season + ifelse(cal > weeks_per_year, 1L, 0L)
grid$week <- ifelse(cal > weeks_per_year, cal - weeks_per_year, cal)

# season-level traits
peak_week   <- rnorm(n_seasons, mean = 32, sd = 4)       # in weeks since season start (~ early Feb)
amplitude   <- exp(rnorm(n_seasons, log(9), 0.55))       # peak weekly incidence per 100,000
width       <- runif(n_seasons, 3.0, 5.0)                # sd of the wave in weeks (rising side)
skew        <- runif(n_seasons, 1.1, 1.6)                # slower decline than rise
background  <- 0.25                                      # per 100,000 per week

# region-level traits per season
reg_size <- matrix(exp(rnorm(n_seasons * K, 0, 0.22)), n_seasons, K)
reg_lag  <- matrix(round(rnorm(n_seasons * K, 0, 1.0)), n_seasons, K)
reg_base <- exp(rnorm(K, 0, 0.15))

wave <- function(t, mu, sd, skew) {
  z <- (t - mu) / ifelse(t < mu, sd, sd * skew)
  exp(-0.5 * z^2)
}

inc <- matrix(NA_real_, nrow(grid), K)
for (k in seq_len(K)) {
  mu <- peak_week[grid$s] + reg_lag[cbind(grid$s, k)]
  rate <- background * reg_base[k] +
    amplitude[grid$s] * reg_size[cbind(grid$s, k)] * wave(grid$week_in_season, mu, width[grid$s], skew[grid$s])
  expected <- rate * pop[k] / 1e5
  cases <- rnbinom(nrow(grid), mu = expected, size = 60)
  inc[, k] <- round(cases / pop[k] * 1e5, 3)
}

sim_flu <- data.frame(year = grid$year, week = grid$week, season = grid$season)
for (k in seq_len(K)) sim_flu[[paste0("region_", k)]] <- inc[, k]
rownames(sim_flu) <- NULL

stopifnot(nrow(sim_flu) == n_seasons * weeks_per_year, !anyNA(sim_flu))
save(sim_flu, file = "data/sim_flu.rda", compress = "xz", version = 2)
