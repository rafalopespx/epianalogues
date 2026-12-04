# install.packages("magick")
library(magick)

logo <- list.files("man/figures", pattern = "^logo\\.(png|svg)$", full.names = TRUE)[1]
dir.create("pkgdown/favicon", recursive = TRUE, showWarnings = FALSE)

img <- image_read(logo)
img <- image_background(image_trim(img), "none")   # keep transparency

save_png <- function(size, file) {
  image_write(image_resize(img, paste0(size, "x", size)),
              file.path("pkgdown/favicon", file), format = "png")
}
save_png(96,  "favicon-96x96.png")
save_png(180, "apple-touch-icon.png")
save_png(192, "web-app-manifest-192x192.png")
save_png(512, "web-app-manifest-512x512.png")
image_write(image_resize(img, "48x48"), "pkgdown/favicon/favicon.ico", format = "ico")

usethis::use_build_ignore("pkgdown")   # keep the folder out of the CRAN tarball
pkgdown::build_site()
