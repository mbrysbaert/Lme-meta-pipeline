## one row per person -> one row per rating. CS+ is the first word of the pair of columns when Csplus equals conditorder
## (authors' script 1_DataCleaningRatings / 4_DataAnalyses_Explicit); prefix 2_ and 3_ = later ratings
long <- NULL
for (tm in 1:3) for (k in 1:2) {
  pre <- if (tm == 1) "" else paste0(tm, "_")
  g <- function(m) { j <- which(names(raw) %in% paste0(c("", "X"), pre, m, "_", k)); if (length(j)) as.numeric(raw[[j[1]]]) else NULL }
  if (is.null(g("Liking"))) next
  long <- rbind(long, data.frame(subject = raw$subject, Time = as.character(tm), Liking = g("Liking"), Expect = g("Expect"),
    CSType = ifelse((as.numeric(raw$Csplus) == as.numeric(raw$conditorder)) == (k == 1), "CSplus", "CSmin"),
    Contingency = ifelse(raw$Contingency == 1, "high", "low"), Cooccurrence = ifelse(raw$Cooccurrence == 1, "eight", "four")))
}
data <- long
