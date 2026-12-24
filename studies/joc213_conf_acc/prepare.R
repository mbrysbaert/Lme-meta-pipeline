## joc.213: trial sequences rebuilt as in the authors' scripts: response in n-2 (correct or commission error), change of target and
## response in n-1 (answered correctly), then the same response in n, to the same or the other target letter.
d <- data.frame(id = raw$participant, block = raw$block, bt = raw$blocktrial, seq = raw$condseq, RT = as.numeric(raw$RT) * 1000, err = raw$errtype, err1 = raw$errtype_n1, ord = raw$session * 10000 + raw$trial, ses = raw$session)
d <- d[order(d$id, d$ord), ]
lag1 <- function(x) c(NA, x[-length(x)])
same <- d$id == lag1(d$id)
d$err2 <- ifelse(same, lag1(d$err1), NA); d$seq1 <- ifelse(same, lag1(d$seq), NA)
d <- d[d$block > 1, ]; d$acc <- as.numeric(d$err == 0)
d$use <- d$bt > 2 & d$err2 %in% c(0, 2) & d$seq1 %in% 3 & d$err1 %in% 0 & d$seq %in% 1:2
d$prev <- ifelse(d$err2 %in% 2, "error", "correct"); d$sequence <- ifelse(d$seq == 1, "repeat", "change")
## the authors' participants: at least 10 correct trials without outliers (2.5 SD) in each cell
x <- d[d$use & d$acc == 1, ]; g <- paste(x$id, x$prev, x$sequence)
z <- ave(x$RT, g, FUN = function(v) if (length(v) > 1) (v - mean(v)) / sd(v) else 0); x <- x[abs(z) < 2.5 | is.na(z), ]
n <- table(factor(x$id, unique(d$id)), paste(x$prev, x$sequence)); ok <- rownames(n)[apply(n, 1, min) >= 10 & ncol(n) == 4]
s1 <- d$ses == 1; a1 <- tapply(d$acc[s1], d$id[s1], mean); two <- tapply(d$ses, d$id, max) == 2
ok <- setdiff(intersect(ok, intersect(names(a1)[a1 >= .55], names(two)[two])), c("32", "51", "55"))
d$keep <- as.character(d$id) %in% ok
data <- d
