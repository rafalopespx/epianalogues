test_that("every grid cell equals the corresponding direct evaluation", {
  Y <- toy_regions(120)
  origins <- 40:100
  tu <- analogue_tune(Y, origins = origins, window = c(2, 4), v = c(1, 3, 6),
                      horizon = c(1, 4), weights = c("inverse", "equal"))
  expect_equal(nrow(tu$grid), 2 * 3 * 2 * 2)
  for (i in c(1, 7, 15, 24)) {
    g <- tu$grid[i, ]
    ev <- analogue_evaluate(Y, origins = origins, window = g$window, v = g$v,
                            horizon = g$h, library = "cv", weights = g$weights,
                            benchmarks = character(0))
    expect_equal(g$nmse, ev$scores$nmse)
    expect_equal(g$cor, ev$scores$cor)
  }
})

test_that("best cells are the minima of the grid", {
  Y <- toy_series(120)
  tu <- analogue_tune(Y, origins = 40:100, window = 2:5, v = 1:8, horizon = c(2, 5))
  expect_equal(nrow(tu$best), 2 * 2)     # horizons x weightings
  for (i in seq_len(nrow(tu$best))) {
    b <- tu$best[i, ]
    g <- tu$grid[tu$grid$h == b$h & tu$grid$weights == b$weights, ]
    expect_equal(b$nmse, min(g$nmse))
  }
  s <- summary(tu, digits = 2)
  expect_equal(s$nmse, round(tu$best$nmse, 2))
  expect_output(print(tu), "Grid search")
})

test_that("neighbour counts above the number of eligible windows are capped", {
  Y <- toy_series(30)
  tu <- analogue_tune(Y, origins = 10:25, window = 3, v = c(2, 50), horizon = 1,
                      library = "prospective", weights = "inverse")
  expect_equal(nrow(tu$grid), 2)
  expect_false(anyNA(tu$grid$nmse))
})

test_that("plot.analogue_tune draws and validates", {
  Y <- toy_series(100)
  tu <- analogue_tune(Y, origins = 30:80, window = 2:4, v = 1:5, horizon = c(1, 3))
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  expect_silent(plot(tu))
  expect_silent(plot(tu, weights_plot = "equal"))
  tu1 <- analogue_tune(Y, origins = 30:80, window = 3, v = 2, horizon = 1,
                       weights = "inverse")
  expect_error(plot(tu1, weights_plot = "equal"), "no results")
})

test_that("analogue_tune validates its input", {
  Y <- toy_series(60)
  expect_error(analogue_tune(Y, origins = 100), "exceed")
  expect_error(analogue_tune(Y, origins = 10:20, window = 60), "smaller than")
  expect_error(analogue_tune(Y, origins = 59, horizon = 20, window = 3), "no origin")
  expect_error(analogue_tune(Y, origins = 10:20, library = "loso"), "season")
})

test_that("origins without an eligible analogue are skipped in tuning", {
  Y <- toy_series(60)
  tu <- analogue_tune(Y, origins = c(5, 30, 40), window = 5, v = 2, horizon = 1,
                      library = "prospective", weights = "inverse")
  expect_equal(tu$grid$n, 2)
})
