## joc.213, Reanalysis 3 (three keys): response in n-1 correct or a commission error, then another target and correct response:
## neutral, or the one that was given by mistake (as in the authors' script)
d <- raw[raw$block > 1, ]
d$ms <- as.numeric(d$RT) * 1000
pc <- tapply(d$acc, d$participant, mean)
d$use <- d$blocktrial > 1 & ((d$errtype_n1 == 0 & d$condseq == 3) | (d$errtype_n1 == 2 & d$condseq %in% 3:4))
d$cond <- ifelse(d$errtype_n1 == 0, "correct_neutral", ifelse(d$condseq == 4, "error_erroneous", "error_neutral"))
n <- table(factor(d$participant, names(pc))[d$use & d$acc == 1], d$cond[d$use & d$acc == 1])
d$keep <- as.character(d$participant) %in% intersect(names(pc)[pc >= .55], rownames(n)[apply(n, 1, min) >= 5])
data <- d
