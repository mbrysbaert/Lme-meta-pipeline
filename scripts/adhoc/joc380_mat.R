## joc.380: what is inside the authors' Matlab files? Names, sizes and first values only.
a <- commandArgs(TRUE)
m <- R.matlab::readMat(a[1])
show <- function(x, nm, d = 0) {
  cat(strrep("  ", d), nm, ": ", class(x)[1], " [", paste(dim(x) %||% length(x), collapse = " x "), "]", sep = "")
  if (is.list(x)) {
    cat("\n"); n <- if (is.null(names(x))) (dimnames(x)[[1]] %||% seq_along(x)) else names(x)
    if (d < 5) for (i in seq_len(min(length(x), 60))) show(x[[i]], n[i], d + 1)
  } else cat("  ", paste(utils::head(format(as.vector(x)), 8), collapse = ", "), "\n")
}
`%||%` <- function(x, y) if (is.null(x)) y else x
for (n in names(m)) show(m[[n]], n)
