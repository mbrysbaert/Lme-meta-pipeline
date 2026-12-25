## free-choice trials after a correct trial, correct, practice blocks (1, 2, 8, 9) and first trials of blocks removed
d <- raw[order(raw$.source, as.numeric(raw$blockNum), as.numeric(raw$trialNum)), ]
n <- nrow(d); same <- c(FALSE, d$.source[-1] == d$.source[-n] & d$blockNum[-1] == d$blockNum[-n])
d$preverr <- ifelse(same, c(NA, d$error[-n]), NA)
d <- d[!(d$blockNum %in% c(1, 2, 8, 9)) & d$transition %in% c("switch", "repeat") & d$error == 0 & !is.na(d$preverr) & d$preverr == 0, ]
d <- d[d$task == "both", ]
d$switched <- as.integer(d$transition == "switch")
data <- d
