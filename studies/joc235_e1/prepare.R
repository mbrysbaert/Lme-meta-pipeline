## joc.235: previous-trial foreperiod (only when trial n-1 is in the file and
## directly precedes trial n in the same block).
raw <- raw[order(raw$Subject, raw$Block, raw$Trial), ]
g <- paste(raw$Subject, raw$Block)
same <- c(FALSE, g[-1] == g[-length(g)] & diff(raw$Trial) == 1)
raw$prevFP <- ifelse(same, c(NA, head(raw$FP, -1)), NA)
data <- raw[!is.na(raw$prevFP), ]
data$FP <- as.character(data$FP); data$prevFP <- as.character(data$prevFP)
