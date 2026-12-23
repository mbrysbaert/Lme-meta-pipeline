## joc.477 Study 1: the values that occur in the summary sheets (one per participant)
a <- commandArgs(TRUE)
sh <- grep("^ *Summary", readxl::excel_sheets(a[1]), value = TRUE)
x <- lapply(sh, function(s) suppressMessages(as.data.frame(readxl::read_excel(a[1], sheet = s, col_types = "text"))))
cat(length(sh), "sheets, rows:", table(vapply(x, nrow, 1L)), "\n")
nm <- unique(unlist(lapply(x, names)))
for (n in nm) { v <- unlist(lapply(x, function(d) d[[n]])); tb <- sort(table(v, useNA = "ifany"), decreasing = TRUE)
  cat("[", n, "] in", sum(vapply(x, function(d) n %in% names(d), TRUE)), "sheets,", length(tb), "values:",
      substr(paste(names(tb), tb, sep = " x", collapse = "; "), 1, 330), "\n") }
print(head(x[[1]], 14)); print(head(x[[length(x)]], 5))
