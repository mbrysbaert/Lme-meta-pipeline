## authors' selection: every secondary-task response of the trial correct (8 = not presented), at least 120 trials, data at each load
n <- table(raw$sub); d <- raw[raw$sub %in% names(n)[n >= 120], ]
dc <- as.matrix(d[, paste0("dacc", 1:6)]); d <- d[rowSums(dc == 1 | dc == 8) == 6, ]
tb <- table(d$sub, factor(d$load, 1:3)); data <- d[d$sub %in% rownames(tb)[apply(tb, 1, min) > 0], ]
