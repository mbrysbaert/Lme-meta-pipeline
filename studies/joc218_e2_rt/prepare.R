## Exp 2: primes = first 50 trials of a block, probes = last 50 trials, same picture (authors' script)
d <- raw[raw$Pres == "SR", ]
key <- paste(d$.source, d$block, d$picture); isp <- d$mbtrials <= 49
pr <- d[isp, ]; pb <- d[!isp, ]; m <- match(key[!isp], key[isp])
pb$primeacc <- pr$acc[m]; pb$distance <- pb$mbtrials - pr$mbtrials[m]
pb$Delay <- paste0("d", findInterval(pb$distance, seq(0, 80, by = 20)))
lab <- c("0" = "switch", "1" = "repeat")
pb$Probe <- unname(lab[as.character(pb$switch)]); pb$Prime <- unname(lab[as.character(pr$switch[m])])
pb$corr <- as.integer(pb$acc == 1)
data <- pb[!is.na(pb$Probe) & !is.na(pb$Prime) & !is.na(pb$primeacc) & pb$primeacc == 1, ]
