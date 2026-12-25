## mixed blocks only; conditions rebuilt for all 16 people (the authors' condition columns exist for 9 of them only);
## people 4 and 5 stand twice in the file (identical rows)
d <- raw[grepl("MIX", raw$Block), ]
d <- d[!duplicated(d[, c("SNo", "Blk", "Trl")]), ]
d <- d[order(d$SNo, d$Blk, d$Trl), ]
k <- paste(d$SNo, d$Blk); n <- nrow(d); same <- c(FALSE, k[-1] == k[-n])
d$Switch <- ifelse(same, ifelse(d$schema == c("", d$schema[-n]), "repeat", "switch"), NA)
d$Compat <- ifelse(d$Block == "KMIX", "compatible", "incompatible")
d$corr <- as.integer(d$F1 == 2)
data <- d[!is.na(d$Switch), ]
