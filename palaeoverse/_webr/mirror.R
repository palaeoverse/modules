# Append a {webr} copy of each visible {r} chunk, in a .webr-mirror div.
# mirror.lua keeps only the copies in the webR version and drops them from the
# static one, so both formats share the same (frozen) knitr output.
# `eval: false` chunks become cells that only run on demand; set
# `webr.mirror: false` on a chunk to keep it static in the webR version.
knitr::opts_chunk$set(webr.mirror = TRUE)
knitr::knit_hooks$set(webr.mirror = function(before, options) {
  if (before || !isTRUE(options$webr.mirror) ||
      tolower(options$engine) != "r" || !isTRUE(options$include)) {
    return()
  }
  cell_opts <- c(
    if (isFALSE(options$echo)) "#| echo: false",
    if (isFALSE(options$eval)) "#| autorun: false",
    if (isFALSE(options$warning)) "#| warning: false",
    if (isFALSE(options$message)) "#| message: false"
  )
  paste(c("", "::: {.webr-mirror}", "```{webr}", cell_opts, options$code,
          "```", ":::", ""), collapse = "\n")
})
