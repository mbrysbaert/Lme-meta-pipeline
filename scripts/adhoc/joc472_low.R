## joc.472: do very fast answers explain why RT and -1000/RT disagree? Author's question, 22 Dec.
suppressPackageStartupMessages(library(lme4))
a <- commandArgs(TRUE); d <- read.csv(a[1], check.names = FALSE)
d <- d[d$Task_Nr == 4 & !is.na(d$Trial_Id) & !is.na(d[["initial rt"]]), ]
d$rt <- d[["initial rt"]]; d$Lang <- ifelse(substr(d$Block_Name, 1, 2) == "ES", .5, -.5)
m <- median(d$rt[d$rt >= 200]); hi <- max(3000, 2.5 * m); d <- d[d$rt <= hi, ]
cat("median", m, " upper", hi, " n", nrow(d), "\nquantiles:", round(quantile(d$rt, c(0,.01,.025,.05,.1,.25,.5))), "\n")
for (lo in c(200, 1000, m/10, m/6, m/4)) {
  x <- d[d$rt >= lo, ]; dr <- d[d$rt < lo, ]; cat(sprintf("lower %5.0f: removed %d (%.1f%%), foreign %d native %d, from %d people\n", lo, nrow(dr), 100*nrow(dr)/nrow(d), sum(dr$Lang>0), sum(dr$Lang<0), length(unique(dr$exp_subject_id))))
  for (v in c("rt", "inv")) { x$y <- if (v == "rt") x$rt/1000 else -1000/x$rt
    f <- summary(lmer(y ~ Lang + (1 | exp_subject_id) + (1 | Trial_Id), x))$coefficients
    cat(sprintf("   %-4s Language b = %.4f, t = %.2f\n", v, f[2,1], f[2,3])) }
}
