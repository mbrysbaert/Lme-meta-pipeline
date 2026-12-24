## joc.20 Exp 1: which rows are the experimental trials? Counts only.
a <- commandArgs(TRUE)
for (s in readxl::excel_sheets(a[1])) {
  x <- as.data.frame(readxl::read_excel(a[1], sheet = s, guess_max = 20000)); cat("sheet", s, dim(x), "\n")
  print(table(x$blockType, x$practice, useNA = "a")); print(table(x$Block, x$practice, useNA = "a"))
  print(table(x$Subject, x$blockType, useNA = "a")); print(table(x$T1_ACC, x$practice, useNA = "a"))
  print(table(x$blockTitle, x$practice, useNA = "a")); print(table(x$Subject, x$Sex, x$blockType))
  y <- x[x$T1_ACC %in% 1, ]
  print(aggregate(T2_ACC ~ T1_T2_lag + blockType + ifelse(is.na(practice), "NA", practice), y, function(z) c(mean(z), length(z))))
}
