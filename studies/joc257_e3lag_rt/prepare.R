## joc.257 Exp 3 lag-2 analysis: keep trials preceded (within the same
## sequence) by two choice trials of the same updating condition, as in the paper.
d <- raw[order(raw$Subject, raw$Sequence, raw$Trial), ]
d <- d[d$isRecall == 0, ]
key <- paste(d$Subject, d$Sequence)
lag1 <- function(x) c(NA, head(x, -1))
same_seq1 <- key == lag1(key)
same_seq2 <- same_seq1 & lag1(same_seq1)
u1 <- lag1(d$Updating); u2 <- lag1(u1)
d$same_run <- !is.na(same_seq2) & same_seq2 & u1 == d$Updating & u2 == d$Updating
d$same_run[is.na(d$same_run)] <- FALSE
data <- d
