## joc.219 Exp 1: names carry leading spaces; normalise. The random-sequence
## block is the penultimate block; it is compared with the predictable blocks
## right before and after (as in the paper). correct = error == 0.
names(raw) <- gsub("[^A-Za-z0-9]+", "_", trimws(sub("^X[.]", "", names(raw))))
raw$block <- as.integer(raw$block_num)
rb <- max(raw$block) - 1L
d <- raw[raw$block %in% (rb - 1L):(rb + 1L), ]
d$predictability <- ifelse(d$block == rb, "random", "predictable")
d$correct <- as.integer(d$error == 0)
d$item <- trimws(d$stimulus)
d$rt <- as.numeric(d$rt)
print(table(d$block, d$sequence))
data <- d
