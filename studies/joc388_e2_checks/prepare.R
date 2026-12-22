## joc.388 Exp 2: clock checks counted per one-minute interval (minutes 1-4 before each required
## response; block 1: two responses, block 2: four). T_monit1 / T_monit2 hold the clock time of a
## check, empty = no check; intervals without a check count 0 (as in the authors' script).
## clock-speed group per participant: 2 = faster, 3 = slower, 4 = regular external clock (the
## control group); 1 = regular, self-regulated, not in the paper (labels of the authors' Rmd)
g <- tapply(raw$Exp.Condition, raw$ID_participant, function(x) stats::na.omit(x)[1])
lab <- c("self", "faster", "slower", "control")
ids <- sort(unique(raw$ID_participant))
cnt <- function(col, b, tasks) {
  z <- expand.grid(ID_participant = ids, PM_TASK = tasks, QUARTERS = 1:4)
  h <- raw[!is.na(raw[[col]]), ]
  n <- table(paste(h$ID_participant, h$PM_TASK, h$QUARTERS))
  z$checks <- as.numeric(n[paste(z$ID_participant, z$PM_TASK, z$QUARTERS)])
  z$checks[is.na(z$checks)] <- 0
  z$Block <- b; z
}
data <- rbind(cnt("T_monit1", "first", 1:2), cnt("T_monit2", "second", 1:4))
data$Clock <- unname(lab[g[as.character(data$ID_participant)]])
data$Minute <- paste0("m", data$QUARTERS)
