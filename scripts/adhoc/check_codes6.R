## Coding check, follow-up of check_codes5: joc.388 (raw log against the authors' table), 77 Exp 2, 250, 261 Exp 1, 350 (item numbers, authors' sample)
options(width = 170); r <- function(x) round(x, 3)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
pm <- function(d, dv, by, id) { s <- aggregate(d[[dv]], d[c(by, id)], mean, na.rm = TRUE); aggregate(list(mean = s$x), s[by], function(x) c(m = mean(x), n = length(x))) }
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
xl <- function(u, ...) as.data.frame(readxl::read_excel(get(u, ".xlsx"), guess_max = 50000, ...))
library(lme4)

sec("388 Exp 1", { t1 <- xl("https://osf.io/download/3rnpv/"); t2 <- xl("https://osf.io/download/gx9hj/"); b1 <- xl("https://osf.io/download/yuw85/"); b2 <- xl("https://osf.io/download/d7rpx/")
  g <- tapply(b2$Exp.Condition, b2$ID_participant, function(x) na.omit(x)[1]); lab <- c("faster", "slower", "control")
  lng <- function(x, b) do.call(rbind, lapply(1:20, function(k) data.frame(id = x$ID_participant, Block = b, min = (k - 1) %% 4 + 1, task = (k - 1) %/% 4 + 1, n = as.numeric(x[[paste0("m", k)]]))))
  a <- rbind(lng(t1, 1), lng(t2, 2)); print(table(is.na(a$n), a$Block)); a$n[is.na(a$n)] <- 0
  cnt <- function(x, col, b) { x <- x[x$PM_TASK %in% 1:5 & x$QUARTERS %in% 1:4, ]; z <- aggregate(list(o = as.numeric(x[[col]])), x[c("ID_participant", "PM_TASK", "QUARTERS")], sum, na.rm = TRUE); names(z) <- c("id", "task", "min", "o"); z$Block <- b; z }
  m <- merge(a, rbind(cnt(b1, "T_monit1", 1), cnt(b2, "T_monit2", 2)), all = TRUE); m$Clock <- lab[g[as.character(m$id)]]
  print(aggregate(cbind(n, o) ~ Block + Clock, m, mean)); print(aggregate(cbind(n, o) ~ min + Block + Clock, m, mean)); print(aggregate(I(n == o) ~ Block + Clock, m, mean)); print(table(diff = m$n - m$o, paste(m$Block, m$Clock)))
  p <- aggregate(cbind(n, o) ~ id + Block + Clock, m, sum); p$d <- p$n - p$o; print(table(cut(abs(p$d), c(-1, 0, 1, 3, 10, 1000)), paste(p$Block, p$Clock))); print(p[abs(p$d) > 5, -1], row.names = FALSE)
  i <- m$id[1]; for (id in unique(m$id[m$Clock == "slower"])[1:2]) { k <- m[m$id == id, ]; k <- k[order(k$Block, k$task, k$min), ]; for (b in 1:2) { cat("table", k$n[k$Block == b], "\nlog  ", k$o[k$Block == b], "\n") } }
  x <- b2[b2$ID_participant == unique(b2$ID_participant)[1], ]; print(names(b2)); print(tapply(x$Time, paste(x$PM_TASK, x$QUARTERS), function(v) range(v))[1:8]); print(table(b2$PM_TASK, b2$QUARTERS, useNA = "ifany")); x$k <- seq_len(nrow(x)); print(x[1:6, c("Trial", "T_monit2", "Time", "Time_std", "QUARTERS", "PM_TASK")])
  t0 <- function(k, v) { s <- aggregate(k[[v]], k[c("id", "Block", "Clock")], mean); w <- reshape(s, idvar = c("id", "Clock"), timevar = "Block", direction = "wide"); w$d <- w$x.2 - w$x.1; q <- t.test(d ~ Clock, w, var.equal = TRUE); print(c(r(q$estimate), F = r(q$statistic^2), p = q$p.value)); w }
  k <- m[m$Clock != "control", ]; t0(k, "n") -> w; t0(k, "o") -> w2; print(r(sort(w2$d))[c(1:4, nrow(w2) - 3:0)]) })

sec("77 Exp 2", { d <- xl("https://osf.io/download/xch6g/", sheet = "exp2"); print(dim(d)); for (n in names(d)) cat(n, "|", class(d[[n]]), "|", length(unique(d[[n]])), "|", head(unique(d[[n]]), 8), "\n"); print(head(d, 4)); print(table(table(d[[1]]))) })

sec("250", { d <- read.csv(get("https://osf.io/download/jzsnu/?view_only=854d125c524a4f7b944576c95c655395"), sep = ";"); if (ncol(d) < 5) d <- read.delim(get("https://osf.io/download/jzsnu/?view_only=854d125c524a4f7b944576c95c655395")); print(names(d)); print(table(d$group, d$training)); print(summary(d$rt)); print(table(table(d$participant)))
  t <- d[d$rt >= 100 & d$rt <= 2500, ]; print(nrow(t)); print(tapply(t$rt, t$training, function(x) c(mean(x), sd(x)))); print(aggregate(rt ~ training + group, t, mean)); print(aggregate(rt ~ training + group, d[d$rt > 200 & d$rt < 3000, ], mean))
  t$tr <- ifelse(t$training == "NO", .5, -.5); t$g21 <- ifelse(t$group == 2, .67, -.33); t$g31 <- ifelse(t$group == 3, .67, -.33); t$l <- log(t$rt)
  a <- lmer(l ~ tr * g21 + tr * g31 + set + (1 + tr + g31 || participant) + (1 + tr || item), t); print(r(summary(a)$coef)); z <- t[abs(scale(resid(a))) < 3, ]; print(nrow(z)); print(r(summary(update(a, data = z))$coef)); print(tapply(z$rt, z$training, mean)); print(aggregate(rt ~ training + group, z, mean))
  q <- d[d$rt > 200 & d$rt < 3000, ]; print(c(below200 = sum(d$rt < 200), above = sum(d$rt > 3000))); q$l <- log(q$rt); q$tr <- ifelse(q$training == "NO", .5, -.5); q$g21 <- ifelse(q$group == 2, .67, -.33); q$g31 <- ifelse(q$group == 3, .67, -.33); print(r(summary(update(a, data = q))$coef)) })

sec("261 Exp 1", { m <- readRDS(get("osf:avfbx:/results/Experiment 1/OnlineAntiEye_EffectDelay_m4_SEC.rds")); if (inherits(m, "mixed")) m <- m$full_model; if (is.list(m) && !isS4(m)) m <- m[[1]]
  print(formula(m)); print(r(summary(m)$coef)); d <- model.frame(m); names(d)[1] <- "y"; d$y <- as.numeric(as.character(d$y)); print(table(d$AECompatibility, d$AEDelay2)); print(pm(d, "y", c("AECompatibility", "AEDelay2"), "Subject")); print(pm(d, "y", "AECompatibility", "Subject")) })
for (e in 1:2) sec(paste("261 script Exp", e), { l <- readLines(get(sprintf("osf:avfbx:/results/Experiment %d/online AntiEye - effect delay.R", e)), warn = FALSE); i <- grep("SaccadeEffectCongruencyFirstSac|_SEC|t.test", l); cat(paste0(i, ": ", substr(l[i], 1, 230)), sep = "\n") })

sec("350", { V <- "?view_only=688e8ce2d84b4088b357e7ba1a5b4192"; a <- xl(paste0("https://osf.io/download/whdyx/", V)); b <- xl(paste0("https://osf.io/download/6ae8f802f078d2f4c7a9557e/", V)); names(a)[20] <- "add"; names(b)[grep("additional", names(b))] <- "add"
  co <- c("subj", "ID", "group", "lexicality", "morphType", "relatedness", "itemN", "rt", "responseaccuracy", "language", "add", "prime", "target"); a <- a[, co]; b <- b[, co]; a$mod <- "online"; b$mod <- "lab"; a$add <- as.character(a$add); a$ID <- as.numeric(a$ID)
  print(tapply(a$subj, a$group, function(x) { u <- sort(unique(x)); c(length(u), range(u), setdiff(seq(min(u), max(u)), u)) })); ub <- unique(b[c("subj", "ID", "group")]); print(tapply(ub$ID, ub$group, function(x) c(range(x), setdiff(seq(min(x), max(x)), x))))
  d <- rbind(a, b); d$group <- sub("online", "", d$group); d$lexicality <- toupper(d$lexicality); d$p <- paste(d$mod, d$subj); w <- d[d$lexicality == "RW", ]
  it <- unique(w[c("mod", "itemN", "target")]); cat("targets per item number, by file and together\n"); print(table(tapply(it$target, paste(it$mod, it$itemN), length))); print(table(tapply(it$target, it$itemN, function(x) length(unique(x))))); ir <- unique(w[c("mod", "relatedness", "itemN", "target")]); print(table(table(paste(ir$mod, ir$target, ir$itemN)))); print(table(tapply(it$itemN, it$target, function(x) length(unique(x)))))
  on <- unique(d[d$mod == "online", c("subj", "group", "language")]); print(on[!on$language %in% c("English", "Mandarin", "Chinese", "Cantonese") | (on$group == "L2" & on$language == "English"), ], row.names = FALSE); ad <- unique(b[c("ID", "group", "add")]); print(ad[!is.na(ad$add), ], row.names = FALSE)
  out <- c(102, 108, 119, 120, 137, 141, 142, 144, 147, 163, 162, 1001, 1002, 1015, 1016, 1017, 1018, 1019, 1024, 1033, 1035, 1042, 1044, 1046, 1048, 1050, 1052, 1054, 1059, 1060, 1064, 1004)
  for (off in c(999, 1000)) { h <- w[w$group == "L1", ]; h$id <- ifelse(h$mod == "online", h$subj + off, h$ID); k <- h[!h$id %in% out, ]; cat("\noffset", off, "people", length(unique(k$p)), "out", length(unique(h$p[h$id %in% out])), "\n"); c1 <- k[k$responseaccuracy == 1, ]; cat("outside 300-3000:", sum(!(c1$rt > 300 & c1$rt < 3000)), "\n"); c1 <- c1[c1$rt > 300 & c1$rt < 3000, ]; print(aggregate(rt ~ relatedness + morphType, c1, function(x) c(mean(x), sd(x)))); print(aggregate(responseaccuracy ~ relatedness + morphType, k, function(x) r(1 - mean(x))))
    c1$inv <- -1000 / c1$rt; m <- lmer(inv ~ relatedness * morphType + (1 + relatedness | p) + (1 | target), c1); z <- c1[abs(scale(resid(m))) < 2.5, ]; cat("trimmed", r(1 - nrow(z) / nrow(c1)), "\n"); print(aggregate(rt ~ relatedness + morphType, z, function(x) c(mean(x), sd(x)))); print(anova(update(m, . ~ relatedness + morphType + (1 + relatedness | p) + (1 | target), data = z, REML = FALSE), update(m, data = z, REML = FALSE))) } })
