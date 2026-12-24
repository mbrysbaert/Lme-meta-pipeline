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
## T1_ACC is 1 on only 9% of the trials: is it reversed? T2 accuracy per lag and task for both values, per file
for (s in readxl::excel_sheets(a[1])) {
  x <- as.data.frame(readxl::read_excel(a[1], sheet = s, guess_max = 20000)); x <- x[x$practice %in% 0, ]
  cat("\nnames:", paste(grep("RSVP", names(x), value = TRUE, invert = TRUE), collapse = " "), "\n")
  if (!all(c("T1_ACC", "T2_ACC") %in% names(x))) next
  print(aggregate(T2_ACC ~ T1_T2_lag + blockType + T1_ACC, x, function(z) c(mean = mean(z), n = length(z))))
  print(table(side = x$T1side, resp = x$T1_RESP, cresp = x$T1_CRESP))
  z <- x[x$T1_ACC == 0, ]
  m <- aggregate(T2_ACC ~ T1_T2_lag + blockType + Subject, z, mean)
  print(aggregate(T2_ACC ~ T1_T2_lag + blockType, m, mean)); cat("people", length(unique(paste(x$Subject, x$blockType))), "\n")
}
