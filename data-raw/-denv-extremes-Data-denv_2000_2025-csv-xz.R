## code to prepare `../denv-extremes/Data/denv_2000_2025.csv.xz` dataset goes here

denv_00_25 <- vroom::vroom("../denv-extremes/Data/denv_2000_2025.csv.xz")

usethis::use_data(denv_00_25, overwrite = TRUE, compress = "XZ")
