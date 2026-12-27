## sim_flag_interval.R ------------------------------------------------------------
## (a) Is C4 worse, and its interval too narrow, when 2.2.1 flags the participants'
##     variation as imprecise?  (b) Alternative interval ("t scale"): computed for
##     t = r / sqrt(1 - r^2) with the df of the test, then converted back to r.
## Balanced two-level (or 2 x 2) designs. Run from the root: Rscript ... [nrep]
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
v <- new.env(); sys.source("R/dev/review_2.2.1/lme_eff_sizes_2.2.1.R", v)
if (!exists("nrep")) nrep <- 1000L
q <- function(x) suppressMessages(suppressWarnings(x)); h <- c(-.5, .5); ctl <- lmerControl(calc.derivs = FALSE)
cond <- expand.grid(N = c(20, 40), k = 60, a = c(0, 20), sW = c(10, 25), bin = FALSE)
cond <- rbind(cond, expand.grid(N = c(30, 60), k = 40, a = c(0, .4), sW = .3, bin = TRUE))
truth <- function(cc, K) { if (cc$bin) { set.seed(9); u <- rnorm(4e5, 0, .6); w <- rnorm(4e5, 0, cc$sW)
    p1 <- plogis(1 - cc$a / 2 + u - w / 2); p2 <- plogis(1 + cc$a / 2 + u + w / 2); dl <- p2 - p1; e <- mean(dl)^2 / 4
    if (cc$a == 0) e <- 0; D <- var(dl) / 4 + mean(p1 * (1 - p1) + p2 * (1 - p2)) / K / 4
  } else { e <- cc$a^2 / 4; D <- cc$sW^2 / 4 + 120^2 / K / 2 }
  c(r = sqrt(e / (e + D)), D = D) }
new_ci <- function(r, lo, hi, df) { s <- if (hi < 1) hi - r else r - lo; t <- r / sqrt(1 - r^2); st <- s / 1.959964 / (1 - r^2)^1.5
  x <- t + c(-1, 1) * qt(.975, df) * st; x / sqrt(1 + x^2) }
one <- function(j, i) { cc <- cond[j, ]; set.seed(1e5 * j + i); d <- expand.grid(P = 1:cc$N, A = h, r = 1:cc$k)
  lp <- cc$a * d$A + rnorm(cc$N, 0, if (cc$bin) .6 else 80)[d$P] + rnorm(cc$N, 0, cc$sW)[d$P] * d$A
  d$y <- if (cc$bin) rbinom(nrow(d), 1, plogis(1 + lp)) else 600 + lp + rnorm(nrow(d), 0, 120); d$P <- factor(d$P)
  f <- if (cc$bin) q(glmer(y ~ A + (1 + A || P), d, family = binomial, nAGQ = 0)) else q(lme4::lmer(y ~ A + (1 + A || P), d, control = ctl))
  o <- q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE, gate_cell = 1)); e <- o$effect_sizes; p <- o$parts$A
  df <- if (cc$bin) cc$N - 1 else lmerTest::contest(lmerTest::as_lmerModLmerTest(f), c(0, 1), joint = FALSE)[1, "df"]
  do.call(rbind, lapply(c("C4", "C4_100"), function(cf) { x <- e[e$coefficient == cf, ]; tr <- truth(cc, if (cf == "C4") cc$k else 100); n <- new_ci(x$r, x$ci_low, x$ci_high, df)
    data.frame(j = j, bin = cc$bin, N = cc$N, a = cc$a, sW = cc$sW, coef = cf, flag = if (!nzchar(x$flag)) "none" else if (grepl("variance 0", x$flag)) "zero" else "imprecise",
      true = tr[["r"]], r = x$r, pool = (p[["Wid"]] + p[[if (cf == "C4") "K4" else "K100"]]) / tr[["D"]], p = x$p, lo = x$ci_low, hi = x$ci_high, nlo = n[1], nhi = n[2]) })) }
J <- expand.grid(i = seq_len(nrep), j = seq_len(nrow(cond)))
R <- parallel::mclapply(seq_len(nrow(J)), function(m) one(J$j[m], J$i[m]), mc.cores = 2)
ok <- vapply(R, is.data.frame, TRUE); cat("failed:", sum(!ok), "\n"); if (any(!ok)) print(R[!ok][[1]]); R <- do.call(rbind, R[ok])
S <- function(s) data.frame(n = nrow(s), true_r = mean(s$true), median_r = median(s$r), pool_ratio = median(s$pool), cover_now = mean(s$lo <= s$true & s$hi >= s$true),
  cover_t = mean(s$nlo <= s$true & s$nhi >= s$true), excl0_now = mean(s$lo > 0 | s$hi < 0), excl0_t = mean(s$nlo > 0 | s$nhi < 0), p05 = mean(s$p < .05), width_now = median(s$hi - s$lo), width_t = median(s$nhi - s$nlo))
tab <- function(by) { g <- split(R, R[by], drop = TRUE); x <- do.call(rbind, lapply(g, function(s) cbind(s[1, by, drop = FALSE], S(s)))); rownames(x) <- NULL; x }
A <- tab(c("bin", "coef", "a", "flag")); B <- tab(c("bin", "coef", "N", "a", "sW"))
write.csv(A, "R/dev/review_2.2.1/sim_by_flag.csv", row.names = FALSE); write.csv(B, "R/dev/review_2.2.1/sim_by_condition.csv", row.names = FALSE)
options(width = 190); num <- function(x) { k <- vapply(x, is.numeric, TRUE); x[k] <- round(x[k], 3); x }
print(num(A), row.names = FALSE); print(num(B[B$coef == "C4", ]), row.names = FALSE)
