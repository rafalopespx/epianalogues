test_that("season_of labels July-June seasons", {
  expect_equal(season_of(c(2005, 2005, 2006, 2006), c(26, 27, 1, 26)),
               c(2004L, 2005L, 2005L, 2005L))
  expect_equal(season_of(2005, 40, start_week = 40), 2005L)
  expect_equal(season_of(2005, 39, start_week = 40), 2004L)
  expect_error(season_of(2005:2006, 1), "same length")
  expect_error(season_of(NA, 1), "missing")
})

test_that("epidemic_weeks follows the 5%-of-peak rule", {
  # two seasons of 20 weeks
  x <- c(0, 0, 1, 2, 10, 40, 100, 60, 20, 4, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0,
         0, 0, 0, 0, 0, 2, 20, 50, 30, 6, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0)
  season <- rep(1:2, each = 20)
  ew <- epidemic_weeks(x, season, threshold = 0.05, pre = 2)
  s <- summary(ew)
  # season 1: peak 100, threshold 5 -> weeks 5..9 are >= 5 (10, 40, 100, 60, 20)
  expect_equal(c(s$onset[1], s$end[1]), c(5, 9))
  expect_equal(which(ew$epidemic[1:20]), 5:9)
  expect_equal(which(ew$pre_epidemic[1:20]), 3:4)
  # season 2: peak 50 -> threshold 2.5 -> weeks 27..30 (20, 50, 30, 6)
  expect_equal(c(s$onset[2], s$end[2]), c(27, 30))
  expect_equal(which(ew$pre_epidemic[21:40]) + 20, 25:26)
  expect_equal(ew$scored, ew$epidemic | ew$pre_epidemic)
  expect_equal(s$epidemic_weeks, c(5, 4))
  expect_equal(s$peak, c(100, 50))
  expect_equal(s$total, c(sum(x[1:20]), sum(x[21:40])))
  expect_output(print(ew), "Epidemic weeks")
})

test_that("epidemic_weeks handles edge cases", {
  x <- c(50, 100, 50, rep(0, 7), 0, 0, 5, 20, 5, rep(0, 5))
  season <- c(rep(1, 10), rep(2, 10))
  # epidemic that starts in week 1 -> pre-epidemic weeks cannot precede the series
  ew <- epidemic_weeks(x, season, pre = 4)
  expect_false(any(ew$pre_epidemic[1:8]))
  expect_equal(which(ew$epidemic[1:10]), 1:3)
  # pre-epidemic weeks of season 2 (onset in week 13) may fall in season 1's tail
  expect_equal(which(ew$pre_epidemic), 9:12)
  # excluded seasons and all-zero seasons are skipped
  ew2 <- epidemic_weeks(x, season, exclude = 2)
  expect_false(any(ew2$scored[11:20]))
  ew3 <- epidemic_weeks(c(rep(0, 10), x[11:20]), season)
  expect_equal(nrow(summary(ew3)), 1)
  expect_error(epidemic_weeks(x, season[-1]), "same length")
  expect_error(epidemic_weeks(x, season, threshold = 1.5), "between 0 and 1")
  expect_error(epidemic_weeks(c(x[-1], NA), season), "numeric")
  expect_error(epidemic_weeks(x, season, pre = -1), ">= 0")
  # subsetting keeps a usable data frame
  expect_s3_class(ew[ew$scored, ], "data.frame")
  expect_output(print(ew[ew$scored, ]))
})

test_that("aggregate_incidence reproduces hand calculations", {
  cases <- matrix(c(1, 2, 3, 4, 5, 6, 7, 8), nrow = 2)   # 2 weeks, 4 units
  pop <- c(100, 100, 200, 400)
  grp <- c("b", "a", "a", "b")
  out <- aggregate_incidence(cases, pop, group = grp, per = 1000)
  expect_equal(colnames(out), c("a", "b"))
  expect_equal(out[, "a"], rowSums(cases[, 2:3]) / 300 * 1000)
  expect_equal(out[, "b"], rowSums(cases[, c(1, 4)]) / 500 * 1000)
  nat <- aggregate_incidence(cases, pop, per = 1)
  expect_equal(colnames(nat), "all")
  expect_equal(nat[, 1], rowSums(cases) / 800)
})

test_that("aggregate_incidence accepts time-varying populations and validates", {
  cases <- matrix(1:6, nrow = 3)
  popm <- matrix(c(10, 20, 30, 100, 100, 100), nrow = 3)
  out <- aggregate_incidence(cases, popm, per = 1)
  expect_equal(out[, 1], rowSums(cases) / rowSums(popm))
  expect_error(aggregate_incidence(cases, c(1, 2, 3)), "one value per column")
  expect_error(aggregate_incidence(cases, matrix(1, 2, 2)), "same dimensions")
  expect_error(aggregate_incidence(cases, c(1, 0)), "positive")
  expect_error(aggregate_incidence(cases, c(1, 1), group = "a"), "one label")
  expect_error(aggregate_incidence(matrix(c(1, NA), 1), c(1, 1)), "missing")
  # a plain vector is one unit
  expect_equal(aggregate_incidence(1:3, 100, per = 100)[, 1], 1:3)
})

test_that("sim_flu is well formed", {
  expect_equal(dim(sim_flu), c(780, 8))
  expect_false(anyNA(sim_flu))
  expect_true(all(sim_flu$week %in% 1:52))
  expect_equal(sim_flu$season, season_of(sim_flu$year, sim_flu$week))
  expect_true(all(sim_flu[, grep("^region_", names(sim_flu))] >= 0))
})

test_that("seasons without any cases are skipped and still print", {
  ew <- epidemic_weeks(rep(0, 10), rep(1, 10))
  expect_false(any(ew$scored))
  expect_equal(nrow(summary(ew)), 0)
  expect_output(print(ew))
})

test_that("denv_region is well formed", {
  expect_s3_class(denv_region, "data.frame")
  expect_equal(names(denv_region),
               c("name_region", "date", "cases", "year", "population", "incidence"))
  expect_equal(dim(denv_region), c(6785, 6))
  expect_setequal(unique(denv_region$name_region),
                  c("North", "Northeast", "Center-West", "Southeast", "South"))
  expect_true(all(table(denv_region$date) == 5))
  expect_false(anyNA(denv_region[c("cases", "population", "incidence")]))
})
