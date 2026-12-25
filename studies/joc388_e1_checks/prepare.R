## joc.388 Exp 1: clock checks counted per one-minute interval (minutes 1-4 before each of the five
## required responses). Counts from the authors' tables LAB_tm1 / LAB_tm2 (m1-m20), the ones used in
## the paper. The raw log of block 1 (T_monit1 in LAB_tbpm1.xlsx) is not usable: after the first
## people its checks no longer belong to the right person and minute (coding check, 25 Dec 2026).
## clock-speed group per participant (block-2 file): 1 = faster, 2 = slower, 3 = regular clock
## (labels of the authors' DataAnalysis.Rmd); the paper's Exp 1 compares faster and slower
g <- tapply(aux$b2$Exp.Condition, aux$b2$ID_participant, function(x) stats::na.omit(x)[1])
lab <- c("faster", "slower", "control")
lng <- function(x, b) do.call(rbind, lapply(1:20, function(k) data.frame(ID_participant = x$ID_participant, Block = b,
  PM_TASK = (k - 1) %/% 4 + 1, Minute = paste0("m", (k - 1) %% 4 + 1), checks = as.numeric(x[[paste0("m", k)]]), stringsAsFactors = FALSE)))
data <- rbind(lng(raw, "first"), lng(aux$tm2, "second"))
data$Clock <- unname(lab[g[as.character(data$ID_participant)]])
