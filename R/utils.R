is_na <- function(x) {
  if (length(x) != 1L) return(FALSE)
  is.na(x)
}

#' @importFrom utils capture.output
capture_output <- function(expr, ...) {
  file <- rawConnection(raw(0L), open = "w")
  on.exit(close(file))
  capture.output(expr, file = file, ...)
  res <- rawToChar(rawConnectionValue(file))
  unlist(strsplit(res, split = "\n", fixed = TRUE), use.names = FALSE)
}

printf <- function(...) cat(sprintf(...))

