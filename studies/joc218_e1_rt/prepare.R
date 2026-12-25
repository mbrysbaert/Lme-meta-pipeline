## probe trials joined to the prime trial of the same picture and mini-block (the authors sort by picture and take the previous row)
d <- raw[raw$Pres == "SR" & raw$mbprimeprobe %in% c(0, 1), ]
key <- paste(d$.source, d$miniblock, d$picture)
pr <- d[d$mbprimeprobe == 0, ]; kp <- key[d$mbprimeprobe == 0]
pb <- d[d$mbprimeprobe == 1, ]; m <- match(key[d$mbprimeprobe == 1], kp)
pb$primeacc <- pr$acc[m]
pb$delay <- (pb$onset - pr$onset[m]) / 60000
pb$Delay <- as.character(cut(pb$delay, c(-Inf, .999, 2.9, 4.9, 6.9, Inf), labels = c("m0.5", "m1", "m3", "m5", "m7")))
lab <- c("0" = "switch", "1" = "repeat")
pb$Probe <- unname(lab[as.character(pb$catswitch)]); pb$Prime <- unname(lab[as.character(pb$prevcatswitch)])
pb$corr <- as.integer(pb$acc == 1)
data <- pb[!is.na(pb$Probe) & !is.na(pb$Prime) & !is.na(pb$primeacc) & pb$primeacc == 1 & !is.na(pb$delay) & pb$delay > 0 & pb$delay < 9, ]
