test_that("window_distance matches a direct computation", {
  y <- toy_series(40)
  D <- window_distance(y, window = 3)
  expect_equal(dim(D), c(38, 38))
  expect_true(isSymmetric(D))
  expect_equal(diag(D), rep(0, 38))
  # window ending at week 10 (index 8) vs window ending at week 25 (index 23)
  expect_equal(D[8, 23], sum((y[8:10] - y[23:25])^2))
})

test_that("window_distance sums over regions", {
  Y <- toy_regions(40)
  D <- window_distance(Y, window = 2)
  expect_equal(D[5, 20], sum((Y[5:6, ] - Y[20:21, ])^2))
})

test_that("window = 1 compares single weeks", {
  y <- toy_series(30)
  D <- window_distance(y, window = 1)
  expect_equal(D[3, 9], (y[3] - y[9])^2)
})

test_that("transform is applied before distances", {
  y <- toy_series(30)
  D <- window_distance(y, window = 2, transform = sqrt)
  expect_equal(D[3, 9], sum((sqrt(y[3:4]) - sqrt(y[9:10]))^2))
  expect_error(window_distance(y, 2, transform = "sqrt"), "NULL or a function")
  expect_error(window_distance(y, 2, transform = function(z) rep(Inf, length(z))),
               "finite")
})

test_that("window_distance validates its input", {
  y <- toy_series(30)
  expect_error(window_distance(y, window = 0), "positive")
  expect_error(window_distance(y, window = 2.5), "whole")
  expect_error(window_distance(y, window = 30), "smaller than")
  expect_error(window_distance(c(y[1:5], NA, y[7:30]), 3), "missing")
  expect_error(window_distance("a"), "numeric")
  expect_error(window_distance(c(1, 2)), "at least 3")
})

test_that("window_distance accepts vectors, matrices, data frames and ts", {
  y <- toy_series(30)
  D0 <- window_distance(y, 3)
  expect_equal(window_distance(matrix(y), 3), D0)
  expect_equal(window_distance(data.frame(a = y), 3), D0)
  expect_equal(window_distance(stats::ts(y, frequency = 52), 3), D0)
  expect_error(window_distance(data.frame(a = y, b = "x"), 3), "numeric")
})
