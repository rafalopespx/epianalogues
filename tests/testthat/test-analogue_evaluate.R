test_that("scores equal a manual computation", {
  Y <- toy_series(120)
  origins <- 60:90
  ev <- analogue_evaluate(Y, origins = origins, window = 4, v = 3,
                          horizon = c(1, 4), benchmarks = character(0))
  for (h in c(1, 4)) {
    pred <- vapply(origins, function(t) brute_forecast(Y, t, h, 4, 3), 0)
    obs <- Y[origins + h]
    s <- ev$scores[ev$scores$h == h, ]
    expect_equal(s$cor, cor(obs, pred))
    expect_equal(s$rmse, sqrt(mean((obs - pred)^2)))
    expect_equal(s$nmse, sum((obs - pred)^2) / sum((obs - mean(obs))^2))
    expect_equal(s$n, length(origins))
  }
})

test_that("naive benchmark forecasts the value at the origin", {
  Y <- toy_series(120)
  origins <- 40:100
  ev <- analogue_evaluate(Y, origins = origins, horizon = 3, benchmarks = "naive")
  p <- ev$predictions
  nv <- p[p$method == "naive", ]
  expect_equal(nv$forecast, Y[nv$origin])
  expect_equal(nv$observed, Y[nv$origin + 3])
  expect_equal(ev$scores$cor[ev$scores$method == "naive"], cor(Y[origins], Y[origins + 3]))
})

test_that("AR benchmark is refitted on data up to the origin only", {
  Y <- toy_series(120)
  ev <- analogue_evaluate(Y, origins = c(50, 80), horizon = c(1, 5), benchmarks = "ar")
  p <- ev$predictions
  for (t in c(50, 80)) {
    fit <- stats::ar(Y[1:t], aic = TRUE, order.max = 10)
    pr <- pmax(as.numeric(stats::predict(fit, n.ahead = 5)$pred), 0)
    got <- p[p$method == "AR" & p$origin == t, ]
    expect_equal(got$forecast[order(got$h)], pr[c(1, 5)])
  }
  # changing the future must not change AR forecasts at an earlier origin
  Y2 <- Y
  Y2[81:120] <- 0
  ev2 <- analogue_evaluate(Y2, origins = 50, horizon = c(1, 5), benchmarks = "ar")
  p2 <- ev2$predictions
  expect_equal(p2$forecast[p2$method == "AR"],
               p$forecast[p$origin == 50 & p$method == "AR"])
})

test_that("origins that cannot be forecast are skipped per horizon", {
  Y <- toy_series(60)
  ev <- analogue_evaluate(Y, origins = c(3, 30, 58), window = 5, horizon = c(1, 5),
                          benchmarks = "naive", library = "cv")
  s <- ev$scores
  expect_equal(s$n[s$method == "analogues" & s$h == 1], 2)   # origin 3 < window, 58 + 1 <= 60 ok
  expect_equal(s$n[s$method == "analogues" & s$h == 5], 1)   # 58 + 5 > 60
})

test_that("joint and per-series matching differ and both match brute force", {
  Y <- toy_regions(100)
  origins <- 60:70
  j <- analogue_evaluate(Y, origins = origins, horizon = 2, benchmarks = character(0))
  s <- analogue_evaluate(Y, origins = origins, horizon = 2, joint = FALSE,
                         benchmarks = character(0))
  pj <- j$predictions
  ps <- s$predictions
  ref_j <- t(vapply(origins, function(t) brute_forecast(Y, t, 2, 5, 3), numeric(3)))
  expect_equal(pj$forecast[pj$series == "b"], unname(ref_j[, 2]))
  ref_s <- vapply(origins, function(t) brute_forecast(Y[, 2, drop = FALSE], t, 2, 5, 3), 0)
  expect_equal(ps$forecast[ps$series == "b"], ref_s)
  expect_false(isTRUE(all.equal(pj$forecast, ps$forecast)))
})

test_that("prospective evaluation never beats information it should not have", {
  # forecasts at origin t must not change if data after t + h change
  Y <- toy_series(120)
  Y2 <- Y
  Y2[96:120] <- 0
  a <- analogue_evaluate(Y, origins = 60:90, horizon = 4, benchmarks = character(0))
  b <- analogue_evaluate(Y2, origins = 60:90, horizon = 4, benchmarks = character(0))
  pa <- a$predictions
  pb <- b$predictions
  early <- pa$target <= 95
  expect_equal(pa$forecast[early], pb$forecast[early])
})

test_that("label, defaults, print, plot and as.data.frame work", {
  Y <- toy_series(100)
  ev <- analogue_evaluate(Y, origins = 50:80, horizon = 1:3, label = "my analogues")
  expect_equal(unique(ev$scores$method), c("my analogues", "naive", "AR"))
  expect_equal(as.data.frame(ev), ev$scores)
  expect_output(print(ev), "Rolling-origin evaluation")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  for (m in c("cor", "rmse", "nmse")) expect_silent(plot(ev, metric = m))
  ev0 <- analogue_evaluate(Y, horizon = 1)   # default origins
  expect_true(ev0$settings$n_origins > 50)
})

test_that("analogue_evaluate validates its input", {
  Y <- toy_series(60)
  expect_error(analogue_evaluate(Y, origins = 100), "exceed")
  expect_error(analogue_evaluate(Y, origins = 59, horizon = 10), "no origin")
  expect_error(analogue_evaluate(Y, benchmarks = "foo"))
  expect_error(analogue_evaluate(Y, label = 1), "single string")
  expect_error(analogue_evaluate(Y, library = "loso"), "season")
})

test_that("origins without an eligible analogue are not scored", {
  Y <- toy_series(60)
  ev <- analogue_evaluate(Y, origins = 5, window = 5, horizon = 1,
                          benchmarks = character(0))
  expect_true(is.na(ev$predictions$forecast))
  expect_equal(ev$scores$n, 0)
  expect_true(is.na(ev$scores$cor))
  expect_output(print(ev), "analogues")

  ev2 <- analogue_evaluate(Y, origins = c(5, 30, 40), window = 5, horizon = 1,
                           benchmarks = character(0))
  expect_equal(ev2$scores$n, 2)
})

test_that("the AR benchmark returns NA when the history is too short", {
  Y <- matrix(toy_series(40))
  out <- ar_forecasts(Y, origins = c(2, 30), hmax = 3, order.max = 10)
  expect_true(all(is.na(out[1, , 1])))
  expect_false(anyNA(out[2, , 1]))
  expect_error(analogue_evaluate(Y[1:5, ], window = 5), "smaller than")
})
