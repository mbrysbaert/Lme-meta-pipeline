## Second look (25 Dec): joc.129 Exp 1 participants without condition columns; joc.108 with the authors' trial filter
f <- tempfile(); utils::download.file("https://osf.io/download/5faa604ad1894f01c268bd1f/?view_only=9c3f52cfc43d471688f45422d73cacbd", f, mode = "wb", quiet = TRUE)
d <- as.data.frame(haven::zap_labels(haven::read_sav(f)))
d$row <- seq_len(nrow(d))
print(table(d$SNo, d$Block)); print(table(d$SNo, d$F1, useNA = "ifany")); print(table(d$Block, d$schema)); print(table(d$Fehler, d$F1, d$SNo > 9, useNA = "ifany"))
print(tapply(d$rt, d$SNo, median)); print(table(table(paste(d$SNo, d$Blk)))); print(unique(d[d$SNo %in% c(3, 4, 5, 10), c("SNo", "Blk", "Block")]))
for (s in c(4, 5)) { x <- d[d$SNo == s, ]; h <- split(x, rep(1:2, each = nrow(x) / 2)); cat("SNo", s, "halves identical rt:", mean(h[[1]]$rt == h[[2]]$rt), " rows", range(h[[1]]$row), range(h[[2]]$row), " medians", median(h[[1]]$rt), median(h[[2]]$rt), "\n") }
g <- d[grepl("MIX", d$Block), ]; k <- paste(g$SNo, g$Blk, cumsum(c(1, diff(g$Trl) < 0)))
g$sw <- ifelse(k == c("", head(k, -1)), ifelse(g$schema == c("", head(g$schema, -1)), "rep", "sw"), NA)
print(table(g$sw, g$Switch, useNA = "ifany")); ok <- g[g$F1 == 2 & !is.na(g$sw) & g$rt > 100, ]
print(aggregate(rt ~ sw + Block, ok, mean)); print(aggregate(rt ~ sw + Block, ok[ok$SNo > 9, ], mean))
u <- c(e1a = "m4hbs", e1b = "8sxdg", e2a = "qr627", e2b = "vmkg2")
for (n in names(u)) { utils::download.file(paste0("https://osf.io/download/", u[[n]], "/"), f, mode = "wb", quiet = TRUE); d <- utils::read.table(f, header = TRUE)
  e <- (abs(d$err1) + abs(d$err2) + abs(d$err3)) / 3; dc <- as.matrix(d[, paste0("dacc", 1:6)]); perf <- rowSums(dc == 1 | dc == 8) == 6
  nt <- table(d$sub); comp <- names(nt)[nt >= 120]; cat("\n", n, "trials", nrow(d), "perfect", sum(perf), " people", length(nt), "complete", length(comp), "\n"); print(table(d$load, rowSums(dc == 8)))
  s <- tapply(e[perf], list(d$sub[perf], factor(d$load[perf], 1:3)), mean); s <- s[rownames(s) %in% comp & stats::complete.cases(s), ]
  y <- data.frame(e = c(s), s = factor(rep(rownames(s), 3)), l = factor(rep(1:3, each = nrow(s)))); print(nrow(s)); print(colMeans(s)); print(summary(aov(e ~ l + Error(s / l), y))[[2]]) }
