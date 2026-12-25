## Coding check of 25 Dec: counts and means behind effects that went against the prediction (joc.96, 108, 129, 227)
a <- commandArgs(TRUE)
r2 <- function(x) round(x, 3)
z <- readBin(a[1], "raw", 8); sig <- rawToChar(z[z != 0])
if (startsWith(sig, "PK")) {                                   # joc.96 Exp 2
  d <- as.data.frame(readxl::read_excel(a[1]))
  print(table(d$Probability, d$ProportionTargets, d$Block1TargetDistractor, useNA = "ifany", dnn = c("Probability", "PropTargets", "Block1TD")))
  m <- aggregate(Mean ~ Probability + ProportionTargets + Block1TargetDistractor + GoNoGo, d, function(x) c(mean(x), length(x)), na.action = na.omit); print(m)
  print(aggregate(Mean ~ Probability + Block1TargetDistractor, d, mean))
} else if (startsWith(sig, "$FL2")) {                          # joc.129 Exp 1
  d <- as.data.frame(haven::zap_labels(haven::read_sav(a[1])))
  print(table(d$SNo, d$Switch, useNA = "ifany")); print(table(d$Blocktyp, d$Switch, d$Modality, useNA = "ifany"))
  print(table(d$SNo, d$Blocktyp)); print(table(d$F1, d$Fehler)); print(summary(d$rt))
  g <- d[d$Blocktyp %in% 5:6 & d$Trl > 1 & d$Fehler == 0 & d$rt > 100, ]
  print(aggregate(rt ~ Switch + Modality, g, mean)); print(aggregate(rt ~ lag1 + Modality, g, mean)); print(head(d[d$Blocktyp == 5, c("SNo", "Trl", "schema", "Modality", "lag1", "Switch", "rt", "Fehler")], 14))
} else {
  l <- readLines(a[1], n = 1)
  if (grepl("study1", l)) {                                    # joc.108
    d <- utils::read.table(a[1], header = TRUE); e <- (abs(d$err1) + abs(d$err2) + abs(d$err3)) / 3
    print(names(d)); print(r2(tapply(e, d$load, mean))); print(table(table(d$sub)))
    s <- tapply(e, list(d$sub, d$load), mean); print(r2(colMeans(s, na.rm = TRUE)))
    dc <- d[, grep("^dacc", names(d))]; ac <- rowMeans(replace(dc, dc > 1, NA), na.rm = TRUE); print(r2(tapply(ac, d$load, mean, na.rm = TRUE)))
    p <- tapply(ac, d$sub, mean, na.rm = TRUE); print(r2(sort(p)))
    for (cut in c(0, .6, .7, .75, .8, .85, .9)) { k <- names(p)[p >= cut]; ss <- s[k, ]; y <- data.frame(e = c(ss), s = factor(rep(k, ncol(ss))), l = factor(rep(colnames(ss), each = length(k)))); f <- summary(aov(e ~ l + Error(s / l), y))[[2]][[1]]; cat(cut, length(k), r2(colMeans(ss)), "F", r2(f[1, 4]), "p", r2(f[1, 5]), "\n") }
  } else {                                                     # joc.227
    d <- utils::read.csv(a[1])
    print(table(d$Condition, d$Saliency, d$Validity, useNA = "ifany")); print(table(d$Distance_type, d$Saliency, useNA = "ifany")); print(table(d$val, d$Validity, d$Saliency, useNA = "ifany")); print(table(d$sal, d$Saliency, useNA = "ifany"))
    q <- d[d$Saliency %in% c("Salient", "NonSalient"), ]; q$n <- ave(seq_len(nrow(q)), q$participant, FUN = length); print(table(table(q$participant)))
    q$known <- !is.na(q$sal); print(aggregate(RT_Trials ~ Validity + Saliency + known, q[q$ACC_trials == 1 & q$RT_Trials > 200 & q$RT_Trials < 3000, ], function(x) c(mean(x), length(x)))); print(aggregate(ACC_trials ~ Validity + Saliency + known, q, mean))
    print(head(q, 12)); print(sapply(q, function(x) sum(is.na(x) | x == "")))
  }
}
