## Any workbook: name, size and first columns of every sheet (no data beyond one example row).
a <- commandArgs(TRUE)
for (s in readxl::excel_sheets(a[1])) {
  x <- try(suppressMessages(as.data.frame(readxl::read_excel(a[1], sheet = s, .name_repair = "minimal"))), silent = TRUE)
  if (inherits(x, "try-error")) { cat(s, ": not readable\n"); next }
  cat(sprintf("[%s] %d x %d: %s\n", s, nrow(x), ncol(x), substr(paste(names(x), collapse = " | "), 1, 260)))
  if (nrow(x) > 1000) cat("     e.g.", substr(paste(format(unlist(x[2, ])), collapse = " | "), 1, 260), "\n")
}
