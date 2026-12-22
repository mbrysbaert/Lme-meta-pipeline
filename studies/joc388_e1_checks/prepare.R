## joc.388 Exp 1: clock checks counted per one-minute interval (minutes 1-4 before each of the five
## required responses), the observations that the paper averages per participant, block and minute.
## clock-speed group per participant (block-2 file): 1 = faster, 2 = slower, 3 = regular clock
## (labels of the authors' DataAnalysis.Rmd); the paper's Exp 1 compares faster and slower
g <- tapply(aux$b2$Exp.Condition, aux$b2$ID_participant, function(x) stats::na.omit(x)[1])
lab <- c("faster", "slower", "control")
cnt <- function(x, col, b, tasks) {
  x <- x[x$PM_TASK %in% tasks & x$QUARTERS %in% 1:4, ]
  a <- stats::aggregate(list(checks = as.numeric(x[[col]])), x[c("ID_participant", "PM_TASK", "QUARTERS")], sum, na.rm = TRUE)
  a$Block <- b; a
}
data <- rbind(cnt(raw, "T_monit1", "first", 1:5), cnt(aux$b2, "T_monit2", "second", 1:5))
data$Clock <- unname(lab[g[as.character(data$ID_participant)]])
data$Minute <- paste0("m", data$QUARTERS)
