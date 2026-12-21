# Runs in the reader's browser at the top of each webR page.
# palaeoverse imports h3jsr, whose V8 dependency cannot run in webR, so a stub
# h3jsr (see h3jsr-stub/) is put first on the library path before loading it.
webr::install("palaeoverse")
dir.create("stub-lib", showWarnings = FALSE)
untar("_webr/h3jsr-stub.tar.gz", exdir = "stub-lib", tar = "internal")
.libPaths(c(normalizePath("stub-lib"), .libPaths()))
library(palaeoverse)
