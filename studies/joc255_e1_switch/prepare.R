## mapping from the procedure name of the trial (the ReadMe gives the two block orders the wrong way round for these names)
raw$person <- paste(raw$.source, raw$Subject)   # both files number their 16 people from 1
d <- raw[order(raw$person, raw$BlockNr, raw$TrialNr), ]
b <- paste(d$person, d$BlockNr)
## trials with a real choice: neither task had reached its 50 trials in the block
n1 <- ave(as.integer(d$TaskChoice == 1), b, FUN = cumsum) - (d$TaskChoice == 1)
n2 <- ave(as.integer(d$TaskChoice == 2), b, FUN = cumsum) - (d$TaskChoice == 2)
prevacc <- ave(d$Accuracy, b, FUN = function(x) c(NA, x[-length(x)]))
d$mapping <- ifelse(grepl("Finger", d[["Procedure[Trial]"]]), "finger", "hand")
d$switched <- as.integer(d$TrialTransition)
data <- d[grepl("^ExpProc", d[["Procedure[Trial]"]]) & d$TrialTransition %in% c(0, 1) & n1 < 50 & n2 < 50 & d$Accuracy == 1 & !is.na(prevacc) & prevacc == 1, ]
