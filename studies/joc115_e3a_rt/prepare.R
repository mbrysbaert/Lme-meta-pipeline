# N-2 task repetition coding (ABA vs CBA), from the task sequence within each
# participant and block; immediate task repetitions (AA) are left out, as is
# usual for N-2 repetition costs. RTs use decimal commas in the file.
d <- raw
d$rt_ms <- as.numeric(sub(",", ".", as.character(d$rt), fixed = TRUE))
d$correct <- 1L - as.integer(d$error)
d <- d[order(d$Subject, d$block, d$trialnr), ]
key <- paste(d$Subject, d$block)
prev1 <- ave(as.character(d$task), key, FUN = function(x) c(NA, head(x, -1)))
prev2 <- ave(as.character(d$task), key, FUN = function(x) c(NA, NA, head(x, -2)))
d$seq <- ifelse(is.na(prev2) | d$task == prev1, NA,
                ifelse(d$task == prev2, "ABA", "CBA"))
data <- d
