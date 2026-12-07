# Rebuild _webr/h3jsr-stub.tar.gz from _webr/h3jsr-stub/ (run from the module folder):
#   Rscript _webr/build-h3jsr-stub.R
out <- file.path(getwd(), "_webr", "h3jsr-stub.tar.gz")
lib <- tempfile("lib")
dir.create(lib)
system2("R", c("CMD", "INSTALL", "--no-test-load", "-l", lib, "_webr/h3jsr-stub"))
# webR is a unix build of R, so record that whatever OS this was built on
meta_path <- file.path(lib, "h3jsr", "Meta", "package.rds")
meta <- readRDS(meta_path)
meta$Built$OStype <- "unix"
saveRDS(meta, meta_path)
owd <- setwd(lib)
tar(out, "h3jsr", compression = "gzip")
setwd(owd)
