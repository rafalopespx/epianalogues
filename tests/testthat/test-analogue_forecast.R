test_that("inverse-distance weights reproduce Table 1 of Viboud et al. (2003)", {
  # squared distances of the four nearest neighbours printed in the paper
  d <- c(16354, 29173, 100530, 223037)
  wts <- function(k) round((1 / d[1:k]) / sum(1 / d[1:k]), 2)
  expect_equal(wts(2), c(0.64, 0.36))
  expect_equal(wts(3), c(0.58, 0.33, 0.09))
  expect_equal(wts(4), c(0.56, 0.31, 0.09, 0.04))

  # and the package applies the same rule: build a series with known distances
  # between the final window and three earlier windows (window = 1)
  y <- c(0, 10, 0, 20, 0, 40, 0, 0, 0, 2)    # last value 2; earlier values 10, 20, 40...
  f <- analogue_forecast(y, horizon = 1, window = 1, v = 3, library = "cv")
  w <- f$neighbours$weight
  dd <- f$neighbours$distance
  expect_equal(w, (1 / (dd + 1e-6)) / sum(1 / (dd + 1e-6)))
  expect_equal(sum(w), 1)
})

test_that("forecasts agree with a brute-force implementation", {
  Y <- toy_regions(100)
  for (lib in c("prospective", "cv")) {
    for (wt in c("inverse", "equal")) {
      f <- analogue_forecast(Y, horizon = c(1, 3, 6), origin = 70, window = 4,
                             v = 5, weights = wt, library = lib)
      for (h in c(1, 3, 6)) {
        ref <- brute_forecast(Y, origin = 70, h = h, window = 4, v = 5,
                              library = lib, weights = wt)
        expect_equal(unname(f$forecast[as.character(h), ]), unname(ref))
      }
    }
  }
})

test_that("leave-one-season-out matches the brute-force version", {
  Y <- toy_regions(104)
  season <- rep(1:4, each = 26)
  f <- analogue_forecast(Y, horizon = 2, origin = 60, window = 3, v = 4,
                         library = "loso", season = season)
  ref <- brute_forecast(Y, 60, 2, 3, 4, library = "loso", season = season)
  expect_equal(unname(f$forecast[1, ]), unname(ref))
  # no neighbour may come from the origin's own season
  expect_true(all(season[f$neighbours$end] != season[60]))
  expect_error(analogue_forecast(Y, library = "loso"), "season")
  expect_error(analogue_forecast(Y, library = "loso", season = 1:3), "one entry per week")
})

test_that("a real-time forecast uses no information from after the origin", {
  y <- toy_series(120)
  f1 <- analogue_forecast(y, horizon = 1:4, origin = 80, window = 5, v = 3)
  y2 <- y
  y2[85:120] <- y2[85:120] * 100 + 50      # change the future (after origin + max h)
  f2 <- analogue_forecast(y2, horizon = 1:4, origin = 80, window = 5, v = 3)
  expect_equal(f1$forecast, f2$forecast)
  expect_true(all(f1$neighbours$end + f1$neighbours$horizon <= 80))

  # the cross-validation library, by contrast, does use later data
  g1 <- analogue_forecast(y, horizon = 4, origin = 80, library = "cv")
  g2 <- analogue_forecast(y2, horizon = 4, origin = 80, library = "cv")
  expect_false(isTRUE(all.equal(g1$forecast, g2$forecast)))
})

test_that("cross-validation excludes windows overlapping the origin and horizon", {
  y <- toy_series(120)
  f <- analogue_forecast(y, horizon = 3, origin = 60, window = 5, v = 10, library = "cv")
  expect_true(all(abs(f$neighbours$end - 60) > (5 - 1) + 3))
})

test_that("forecasts stay within the range of the library", {
  y <- toy_series(120)
  f <- analogue_forecast(y, horizon = 1:8, v = 3)
  expect_true(all(f$forecast >= min(y)) && all(f$forecast <= max(y)))
})

test_that("one neighbour returns the continuation of the closest window", {
  y <- toy_series(120)
  f <- analogue_forecast(y, horizon = 2, origin = 90, window = 4, v = 1)
  nb <- f$neighbours
  expect_equal(nrow(nb), 1)
  expect_equal(unname(f$forecast[1, 1]), y[nb$end + 2])
  expect_equal(nb$weight, 1)
})

test_that("multi-region forecasts share neighbours and weights", {
  Y <- toy_regions(120)
  f <- analogue_forecast(Y, horizon = 1:3, v = 4)
  expect_equal(dim(f$forecast), c(3, 3))
  expect_equal(colnames(f$forecast), c("a", "b", "c"))
  # neighbour table has no per-region dimension
  expect_equal(nrow(f$neighbours), 3 * 4)
})

test_that("default origin is the last week and as.data.frame is tidy", {
  y <- toy_series(100)
  f <- analogue_forecast(y, horizon = 1:2)
  expect_equal(f$origin, 100)
  df <- as.data.frame(f)
  expect_equal(df$target, c(101, 102))
  expect_equal(names(df), c("origin", "horizon", "target", "series", "forecast"))
  expect_equal(df$forecast, unname(as.vector(f$forecast)))
})

test_that("input errors and warnings are informative", {
  y <- toy_series(50)
  expect_error(analogue_forecast(y, origin = 2, window = 5), "origin")
  expect_error(analogue_forecast(y, origin = 51), "origin")
  expect_error(analogue_forecast(y, horizon = 0), "positive")
  expect_error(analogue_forecast(y, v = c(1, 2)), "single")
  expect_error(analogue_forecast(y, library = "foo"))
  # too few eligible windows -> warning and fewer neighbours
  expect_warning(analogue_forecast(y[1:12], horizon = 1, window = 5, v = 10),
                 "fewer than")
  # no eligible window at all (nothing before the origin has a known outcome)
  expect_warning(f <- analogue_forecast(y, horizon = 1, origin = 5, window = 5),
                 "no eligible")
  expect_true(is.na(f$forecast[1, 1]))
})

test_that("print and plot methods run", {
  y <- toy_regions(100)
  f <- analogue_forecast(y, horizon = 1:4, origin = 80)
  expect_output(print(f), "Method-of-analogues forecast")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  expect_silent(plot(f))
  expect_silent(plot(f, series = "b", history = 10, main = "x"))
  expect_error(plot(f, series = "zzz"), "does not match")
})

test_that("a ts input gives the same forecast as the plain vector", {
  y <- toy_series(100)
  expect_equal(analogue_forecast(stats::ts(y, frequency = 52), 1:3)$forecast,
               analogue_forecast(y, 1:3)$forecast)
})

test_that("window must be shorter than the series and season must be complete", {
  expect_error(analogue_forecast(toy_series(10), window = 10), "smaller than")
  expect_error(analogue_forecast(toy_series(30), library = "loso",
                                 season = c(NA, rep(1, 29))), "missing")
})
