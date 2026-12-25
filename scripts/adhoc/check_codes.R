## Coding check of 25 Dec: counts and means behind effects that went against the prediction (joc.21, 96, 108, 129, 227, 462); downloads its files itself, start it with any address
r2 <- function(x) round(x, 3)
look <- function(path) {
  z <- readBin(path, "raw", 8); sig <- rawToChar(z[z != 0])
  if (startsWith(sig, "PK")) {                                   # joc.96 Exp 2
    d <- as.data.frame(readxl::read_excel(path))
    print(table(d$Probability, d$ProportionTargets, d$Block1TargetDistractor, useNA = "ifany", dnn = c("Probability", "PropTargets", "Block1TD")))
    m <- aggregate(Mean ~ Probability + ProportionTargets + Block1TargetDistractor + GoNoGo, d, function(x) c(mean(x), length(x)), na.action = na.omit); print(m)
    print(aggregate(Mean ~ Probability + Block1TargetDistractor, d, mean))
  } else if (startsWith(sig, "$FL2")) {                          # joc.129 Exp 1
    d <- as.data.frame(haven::zap_labels(haven::read_sav(path)))
    print(table(d$SNo, d$Switch, useNA = "ifany")); print(table(d$Blocktyp, d$Switch, d$Modality, useNA = "ifany"))
    print(table(d$SNo, d$Blocktyp)); print(table(d$F1, d$Fehler)); print(summary(d$rt))
    g <- d[d$Blocktyp %in% 5:6 & d$Trl > 1 & d$Fehler == 0 & d$rt > 100, ]
    print(aggregate(rt ~ Switch + Modality, g, mean)); print(aggregate(rt ~ lag1 + Modality, g, mean)); print(head(d[d$Blocktyp == 5, c("SNo", "Trl", "schema", "Modality", "lag1", "Switch", "rt", "Fehler")], 14))
  } else {
    l <- readLines(path, n = 1)
    if (grepl("study1", l)) {                                    # joc.108
      d <- utils::read.table(path, header = TRUE); e <- (abs(d$err1) + abs(d$err2) + abs(d$err3)) / 3
      print(names(d)); print(r2(tapply(e, d$load, mean))); print(table(table(d$sub)))
      s <- tapply(e, list(d$sub, d$load), mean); print(r2(colMeans(s, na.rm = TRUE)))
      dc <- d[, grep("^dacc", names(d))]; ac <- rowMeans(replace(dc, dc > 1, NA), na.rm = TRUE); print(r2(tapply(ac, d$load, mean, na.rm = TRUE)))
      p <- tapply(ac, d$sub, mean, na.rm = TRUE); print(r2(sort(p)))
      for (cut in c(0, .6, .7, .75, .8, .85, .9)) { k <- names(p)[p >= cut]; ss <- s[k, ]; y <- data.frame(e = c(ss), s = factor(rep(k, ncol(ss))), l = factor(rep(colnames(ss), each = length(k)))); f <- summary(aov(e ~ l + Error(s / l), y))[[2]][[1]]; cat(cut, length(k), r2(colMeans(ss)), "F", r2(f[1, 4]), "p", r2(f[1, 5]), "\n") }
    } else {                                                     # joc.227
      d <- utils::read.csv(path)
      print(table(d$Condition, d$Saliency, d$Validity, useNA = "ifany")); print(table(d$Distance_type, d$Saliency, useNA = "ifany")); print(table(d$val, d$Validity, d$Saliency, useNA = "ifany")); print(table(d$sal, d$Saliency, useNA = "ifany"))
      q <- d[d$Saliency %in% c("Salient", "NonSalient"), ]; q$n <- ave(seq_len(nrow(q)), q$participant, FUN = length); print(table(table(q$participant)))
      q$known <- !is.na(q$sal); print(aggregate(RT_Trials ~ Validity + Saliency + known, q[q$ACC_trials == 1 & q$RT_Trials > 200 & q$RT_Trials < 3000, ], function(x) c(mean(x), length(x)))); print(aggregate(ACC_trials ~ Validity + Saliency + known, q, mean))
      print(head(q, 12)); print(sapply(q, function(x) sum(is.na(x) | x == "")))
    }
  }
  
}
u <- c(joc96_e2 = "https://osf.io/download/k3z5p/", joc108_e1a = "https://osf.io/download/m4hbs/", joc108_e1b = "https://osf.io/download/8sxdg/", joc108_e2a = "https://osf.io/download/qr627/",
       joc108_e2b = "https://osf.io/download/vmkg2/", joc129_e1 = "https://osf.io/download/5faa604ad1894f01c268bd1f/?view_only=9c3f52cfc43d471688f45422d73cacbd",
       joc227_e1 = "https://osf.io/download/6ndm5/", joc227_e2 = "https://osf.io/download/g9h2b/")
for (n in names(u)) { cat("\n########", n, "\n"); f <- tempfile(); try({ utils::download.file(u[[n]], f, mode = "wb", quiet = TRUE); look(f) }) }
for (n in c("wb86a", "3b")) {
  cat("\n######## joc21", n, "\n"); try({ f <- tempfile()
  utils::download.file(if (n == "3b") "https://osf.io/download/8wcyn/" else "https://osf.io/download/wb86a/", f, mode = "wb", quiet = TRUE)
  d <- utils::read.table(f, col.names = c("id", "trial", "order", "condition", "probe", "SOA", "sp_test", "sp_origin", "tone", "RT", "correct"))
  print(table(d$condition, d$probe, dnn = c("condition", "probe"))); print(aggregate(RT ~ probe + condition, d[d$correct == 1, ], mean)); print(aggregate(correct ~ probe + condition, d, mean)) }) }
cat("\n######## joc462 Exp 2\n"); try({ f <- tempfile(); utils::download.file("https://osf.io/download/7ybp3/", f, mode = "wb", quiet = TRUE); d <- utils::read.csv(f)
  print(names(d)); print(table(d$PrioStatus, d$PrioType, d$Time)); print(table(d$PrioStatus, d$Suffix, d$PrioType)); print(aggregate(ACC ~ PrioStatus + Suffix + PrioType, d, mean)); print(head(d, 4)) })
