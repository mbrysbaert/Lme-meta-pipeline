## joc.219 Exp 2: the random-sequence block is the penultimate block, compared
## with the predictable blocks right before and after.
names(raw) <- gsub("[^A-Za-z0-9]+", "_", trimws(sub("^X[.]", "", names(raw))))
raw$block <- as.integer(raw$block)
rb <- max(raw$block) - 1L
d <- raw[raw$block %in% (rb - 1L):(rb + 1L), ]
d$predictability <- ifelse(d$block == rb, "random", "predictable")
d$transition <- trimws(d$trial_transition)
d$correct <- as.integer(trimws(d$accuracy) == "1")
d$participant <- d$Subject_Number
d$item <- trimws(d$word)
print(table(d$transition, d$correct, useNA = "ifany")); print(summary(d$rt))
d$rt <- as.numeric(d$RT)
data <- d[d$transition %in% c("S", "R"), ]
