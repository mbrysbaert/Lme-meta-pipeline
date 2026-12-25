## Coding check, group A (25 Dec): counts and means of joc.145, 143, 11, 17, 85, 245, 368; downloads its files itself, start it with any address
options(width = 170); r <- function(x) round(x, 3)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
pm <- function(d, dv, by, id) { s <- aggregate(d[[dv]], d[c(by, id)], mean, na.rm = TRUE); aggregate(list(mean = s$x), s[by], function(x) c(m = mean(x), n = length(x))) }   # mean of participant means
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }

sec("145", { d <- as.data.frame(haven::zap_labels(haven::read_sav(get("https://osf.io/download/4zm3f/"))))
  d$tr <- c("rep", "switch")[d$Aufgabenwiederholung]; d$ex <- c("frequent", "rare")[d$haeufigkeit]; d$ok <- d$Richtigkeit == 1; d <- d[d$Block > 0 & !is.na(d$tr), ]
  print(table(d$tr, d$ex, d$Vorperiode, useNA = "ifany")); g <- d[d$ok & d$RT > 200 & d$RT < 3000, ]
  print(pm(g, "RT", c("tr", "ex"), "Versuchsperson")); print(pm(d, "ok", c("tr", "ex"), "Versuchsperson")); print(table(d$Outlier)); print(pm(d[d$Outlier == 0, ], "RT", c("tr", "ex"), "Versuchsperson")) })

sec("143", { d <- read.csv(get("https://osf.io/download/t9fjx/")); g <- d[d$acc_prev == 1, ]; print(aggregate(acc ~ ord + experiment, g, mean))
  g <- g[g$acc == 1 & g$rt > 200, ]; m <- pm(g, "rt", c("congruency", "congruency_prev", "ord", "experiment"), "subject"); print(m) })

sec("11", { a <- read.csv(get("https://ndownloader.figshare.com/files/10240224")); b <- read.csv(get("https://ndownloader.figshare.com/files/10240227"))
  a$pt <- trimws(a$primetype); a <- a[trimws(a$desc) == "RW", ]; b <- b[trimws(b$targettype) == "RW", ]; b$pt <- trimws(b$primetype)
  print(unique(a[a$target %in% unique(a$target)[1:2], c("pt", "prime", "target")])); print(unique(b[b$target %in% unique(b$target)[1:2], c("pt", "prime", "target")]))
  print(table(a$pt, a$EmbeddedWordPosition)); print(pm(a[a$error == 0, ], "rt", c("pt", "EmbeddedWordPosition"), "ID")); print(pm(a, "error", "pt", "ID"))
  print(pm(b[b$error == 0, ], "rt", "pt", "ID")); print(pm(b, "error", "pt", "ID")); print(table(table(b$ID))); print(table(b$subj, b$list)); e <- tapply(b$error, b$ID, mean); print(r(sort(e, decreasing = TRUE)[1:8]))
  library(lme4); b$pt <- relevel(factor(b$pt), "Unrelated"); g <- b[b$error == 0 & b$rt > 300 & b$rt < 3000 & !(b$ID %in% names(e)[e > .2]), ]; g$inv <- -1000 / g$rt
  m <- lmer(inv ~ pt + scale(TrialOrder) + (1 | ID) + (1 | itemN), g); print(r(summary(m)$coef)); g2 <- g[abs(scale(resid(m))) < 2.5, ]; print(r(summary(update(m, data = g2))$coef)) })

sec("17 Exp 1", { d <- read.csv(get("https://osf.io/download/tg9k7/"), check.names = FALSE); print(names(d)); if (ncol(d) < 5) d <- read.csv2(get("https://osf.io/download/tg9k7/"), check.names = FALSE)
  d$AS <- as.numeric(sub(",", ".", d$AccuracyStrategy)); print(table(d$Trial, is.na(d$AS), dnn = c("Trial", "NA strategy accuracy"))); print(table(d$Trial, d[["outliers(2SD)"]], useNA = "ifany")); print(table(d$Trial, d$Strategy, useNA = "ifany"))
  for (k in grep("Type|type|Repet|Better|Best|Kind|Target", names(d), value = TRUE)) { cat(k, "\n"); print(table(d[[k]], paste(d$Trial, is.na(d$AS)), useNA = "ifany")) }
  t <- d[d$Trial == "Target", ]; print(pm(t[!is.na(t$AS), ], "AS", c("Group", "Condition"), "Subject#")); t0 <- t; t0$AS[is.na(t0$AS)] <- 0; print(pm(t0, "AS", c("Group", "Condition"), "Subject#")); print(head(t[is.na(t$AS), ], 4)) })
sec("17 Exp 2", { d <- read.csv(get("https://osf.io/download/4p6mt/"), check.names = FALSE); if (ncol(d) < 5) d <- read.csv2(get("https://osf.io/download/4p6mt/"), check.names = FALSE)
  d$L <- as.numeric(sub(",", ".", d[["Latency (in ms)"]])); d$o <- d[["outliers(3SD)"]]; d$C <- tolower(d$Condition); d$s <- d[["Subject#"]]
  print(table(d$Condition, d$o, useNA = "ifany")); print(tapply(d$s, paste(d$Group, d$Condition), function(x) length(unique(x)))); print(aggregate(L ~ o, d, function(x) c(mean(x), range(x)))); print(table(d$AccuracyResponse, d$o, useNA = "ifany"))
  print(table(table(d$s))); print(table(d[["Item#"]] == 0)); print(aggregate(L ~ I(d[["Item#"]] == 0), d, mean)); print(sum(is.na(d$L)))
  g <- d[d$o == 1 & d$AccuracyResponse %in% 1, ]; print(pm(g, "L", c("Group", "C", "BestStrategy"), "s")); print(pm(g, "L", c("Group", "C"), "s")); print(pm(d[!is.na(d$AccuracyResponse), ], "AccuracyResponse", c("Group", "C"), "s")); print(quantile(d$L, c(0, .01, .5, .95, .99, 1), na.rm = TRUE)) })

rd <- function(z, pat, sep) { td <- tempfile(); utils::unzip(z, exdir = td); f <- list.files(td, "[.]csv$", recursive = TRUE, full.names = TRUE); f <- f[grepl(pat, f)]
  L <- lapply(f, function(p) { x <- utils::read.csv(p, sep = sep, colClasses = "character"); x$src <- basename(p); x$dir <- basename(dirname(p)); x }); k <- Reduce(intersect, lapply(L, names)); do.call(rbind, lapply(L, `[`, k)) }
sec("85 Exp 1", { d <- rd(get("osf:dy8kf:/Experiment 1/num task data files", ".zip"), "[.]csv$", ";"); d$tid <- d$trial_id; d <- d[suppressWarnings(as.numeric(d$tid)) %in% 10001:9999999, ]; d <- d[substr(d$tid, 4, 4) %in% 1:2, ]
  d$rt <- as.numeric(gsub("[^0-9.-]", "", d$rt)) - 150; a <- as.numeric(substr(d$tid, 5, 5)); b <- as.numeric(substr(d$tid, 6, 6)); print(table(code = substr(d$tid, 3, 3), dif = abs(a - b))); print(table(table(d$src))); print(table(substr(d$tid, 1, 1)))
  d$acc <- (d$exp_responce == "left" & grepl("81", d$key_press)) | (d$exp_responce == "right" & grepl("80", d$key_press)); p <- tapply(d$acc, d$src, mean); print(r(sort(unname(p))[1:6]))
  d$cong <- substr(d$tid, 4, 4); d$dist <- substr(d$tid, 3, 3); d$size <- substr(d$tid, 2, 2); g <- d[d$acc & d$rt > 250 & d$src %in% names(p)[p > .85], ]; print(pm(g, "rt", "cong", "src")); print(pm(g, "rt", "dist", "src")); print(pm(g, "rt", c("cong", "size"), "src"))
  g$pair <- paste(pmin(as.numeric(substr(g$tid, 5, 5)), as.numeric(substr(g$tid, 6, 6))), g$dist); print(pm(g, "rt", "pair", "src")); g$z <- ave(g$rt, g$src, g$cong, g$dist, g$size, FUN = function(x) if (length(x) < 3) 0 else (x - mean(x)) / sd(x))
  for (h in list(g, g[abs(g$z) <= 2, ])) { s <- aggregate(rt ~ dist + src, h, mean); print(t.test(rt ~ dist, s[order(s$src), ], var.equal = TRUE)$estimate); w <- reshape(s, idvar = "src", timevar = "dist", direction = "wide"); print(t.test(w[[2]], w[[3]], paired = TRUE)) } })
sec("85 Exp 2", { d <- rd(get("osf:dy8kf:/Experiment 2", ".zip"), "data files pd[12]/", ","); n <- suppressWarnings(as.numeric(d$trial_id)); d <- d[!is.na(n) & n > 10, ]; d$tar <- as.numeric(d$stimulus); d$pri <- as.numeric(substr(d$trial_id, 1, 1)); d$rt <- as.numeric(d$rt)
  print(table(table(d$src))); print(table(d$pri, d$tar, useNA = "ifany")); print(table(nchar(d$trial_id))); print(table(d$dir, substr(d$src, 1, 1))); print(table(d$pri, substr(d$trial_id, 2, 2)))
  mk <- ifelse(d$dir == "data files pd1", 80, 81); print(table(d$exp_response, d$key_press, d$dir)); d$acc <- d$key_press != "null" & ((d$exp_response == "more") == (suppressWarnings(as.numeric(d$key_press)) == mk)); d$acc[is.na(d$acc)] <- FALSE
  p <- tapply(d$acc, d$src, mean); print(r(sort(unname(p))[1:10])); d$cong <- substr(d$trial_id, 4, 4); print(table(cong = d$cong, same = (d$tar > 5) == (d$pri > 5))); d$sz <- ifelse(d$tar > 5, "above", "below")
  g <- d[d$acc & d$rt > 250 & d$tar != d$pri & d$src %in% names(p)[p > .85], ]; s <- aggregate(rt ~ cong + sz + src, g, median); print(aggregate(rt ~ cong + sz, s, mean)); print(aggregate(rt ~ cong + sz, g, mean)); w <- reshape(transform(s, k = paste0(cong, sz))[c("src", "k", "rt")], idvar = "src", timevar = "k", direction = "wide"); print(t.test((w$rt.2above - w$rt.1above) - (w$rt.2below - w$rt.1below))) })

sec("245", { d <- read.csv(get("https://osf.io/download/yg8bw/")); d <- d[!is.na(d$DFR), ]; print(table(d$exp, d$ro)); print(table(d$exp, paste("cl", d$cl, "ft", d$ft))); d$ft[is.na(d$ft)] <- 0
  print(table(d$ISR, d$exp, useNA = "ifany")); for (e in 1:6) { x <- d[d$exp == e, ]; cat("Exp", e, "\n"); by <- c("cl", if (e < 5) "ro" else "ft"); m <- pm(x, "DFR", by, "id"); m$cond <- pm(x[x$ISR == 1, ], "DFR", by, "id")$mean[, 1]; print(m) }
  x <- d[d$exp == 4 & d$ISR == 1, ]; s <- aggregate(DFR ~ ro + cl + id, x, mean); print(summary(aov(DFR ~ factor(ro) * factor(cl) + Error(factor(id) / (factor(ro) * factor(cl))), s))); print(table(aggregate(DFR ~ ro + cl + id, x, length)$DFR)) })

sec("368 Exp 1", { e <- new.env(); load(get("https://osf.io/download/65112b4fcf3dc9505aad1665/"), e); print(ls(e)); d <- as.data.frame(e[[ls(e)[1]]]); str(d[, setdiff(names(d), c("cueWord", "recalledWord", grep("option", names(d), value = TRUE)))])
  print(table(d$WMload, d$LTMload, d$pairtype, dnn = c("WM", "LTM", "type"), useNA = "ifany")); print(table(set = d$setsize, WM = d$WMload, LTM = d$LTMload)); print(table(table(d$ID))); print(table(as.integer(table(d$ID, paste(d$WMload, d$LTMload)))))
  print(pm(d, "ACC", c("WMload", "LTMload", "pairtype"), "ID")); if ("condition" %in% names(d)) print(table(d$condition, paste("set", d$setsize, "WM", d$WMload, "LTM", d$LTMload))); if ("experiment" %in% names(d)) print(table(d$experiment)) })
