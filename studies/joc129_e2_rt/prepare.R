## frequency-manipulated mixed blocks (160 trials); switch = other stimulus modality than on the previous trial
d <- raw[order(raw$vp, raw$block, raw$trial), ]
k <- paste(d$vp, d$block); d <- d[ave(d$trial, k, FUN = length) > 100, ]
k <- paste(d$vp, d$block); n <- nrow(d); same <- c(FALSE, k[-1] == k[-n])
d$Switch <- ifelse(same, ifelse(d$stimtype == c("", d$stimtype[-n]), "repeat", "switch"), NA)
d$Compat <- ifelse(d$compatible == 1, "compatible", "incompatible")
d$Frequency <- ifelse(ave(rep(1, n), k, d$stimtype, FUN = length) > 80, "frequent", "infrequent")
data <- d[!is.na(d$Switch), ]
