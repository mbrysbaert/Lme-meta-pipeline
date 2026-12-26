## sim_problem_A.R ------------------------------------------------------------
## Does Version 2.0 of lme_eff_sizes let the other factors of an unbalanced
## design leak into the effect size of a term? (docs/lme_eff_sizes_start.md,
## section 2.) Uses R/lme_eff_sizes.R as it is; changes nothing.
## Run from the root of the repository: Rscript R/dev/sim_problem_A.R [nrep]
## Output: R/dev/out/sim_problem_A_{reps,summary,routes}.csv
## -----------------------------------------------------------------------------
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
source("R/lme_eff_sizes.R")
args <- commandArgs(trailingOnly = TRUE)
nrep <- if (length(args)) as.integer(args[1]) else 100L
dir.create("R/dev/out", showWarnings = FALSE, recursive = TRUE)
quiet_fit <- function(x) suppressMessages(suppressWarnings(x))
ctl <- lmerControl(calc.derivs = FALSE)

## ---- Part 1: 2 x 2 within participants, Gaussian ---------------------------
## A and B coded -.5 / .5. n = trials per participant in A1B1, A1B2, A2B1, A2B2.
## Participants: SD level 80, SD effect of A 20, SD effect of B 20; noise 120.
sim2x2 <- function(n, bA, bB, N = 30) {
  d <- expand.grid(P = factor(seq_len(N)), cell = rep(1:4, n))
  d$A <- c(-.5, -.5, .5, .5)[d$cell]; d$B <- c(-.5, .5, -.5, .5)[d$cell]
  u <- cbind(rnorm(N, 0, 80), rnorm(N, 0, 20), rnorm(N, 0, 20))[as.integer(d$P), ]
  d$y <- 600 + u[, 1] + (bA + u[, 2]) * d$A + (bB + u[, 3]) * d$B + rnorm(nrow(d), 0, 120)
  d
}
cond <- list(
  "balanced, A = 0, B = 50"         = list(n = c(24, 24, 24, 24), bA = 0,  bB = 50),
  "slight (25:23), A = 0, B = 50"   = list(n = c(25, 23, 23, 25), bA = 0,  bB = 50),
  "3:1, A = 0, B = 50"              = list(n = c(36, 12, 12, 36), bA = 0,  bB = 50),
  "3:1, A = 25, B = -50"            = list(n = c(36, 12, 12, 36), bA = 25, bB = -50),
  "3:1, A = 25, B = 0"              = list(n = c(36, 12, 12, 36), bA = 25, bB = 0))
one <- function(cn, i) {
  cc <- cond[[cn]]; set.seed(1000 * match(cn, names(cond)) + i)
  d <- sim2x2(cc$n, cc$bA, cc$bB)
  fit <- quiet_fit(lme4::lmer(y ~ A * B + (1 + A + B || P), d, control = ctl))
  o <- quiet_fit(lme_eff_sizes(fit, id = "P", html = FALSE, quiet = TRUE, plan = FALSE))
  es <- o$effect_sizes; p <- o$parts[["A"]]; b <- fixef(fit)[["A"]]
  g <- function(cf, v) es[es$term == "A" & es$coefficient == cf, v]
  D4 <- p[["W"]] + p[["K4"]]                    # pool of C4 as in 2.0
  data.frame(condition = cn, rep = i, true_A = cc$bA, b = b, diff_2.0 = o$info[["A"]]$diff,
    p = g("C4", "p"), r_C3 = g("C3", "r"), r_C4 = g("C4", "r"),
    ## the same pool, but e from the +-.5 coefficient = equal cell weights
    r_C4_equal = sign(b) * sqrt((b^2 / 4) / (b^2 / 4 + D4)),
    ci_low = g("C4", "ci_low"), ci_high = g("C4", "ci_high"),
    W_2.0 = p[["W"]], W_true = 20^2 / 4)
}
jobs <- expand.grid(i = seq_len(nrep), cn = names(cond), stringsAsFactors = FALSE)
res <- parallel::mclapply(seq_len(nrow(jobs)), function(k) one(jobs$cn[k], jobs$i[k]),
                          mc.cores = max(1L, parallel::detectCores()))
bad <- !vapply(res, is.data.frame, logical(1))
if (any(bad)) { print(res[bad][[1]]); stop(sum(bad), " replications failed") }
res <- do.call(rbind, res)
write.csv(res, "R/dev/out/sim_problem_A_reps.csv", row.names = FALSE)
smry <- do.call(rbind, lapply(names(cond), function(cn) {
  s <- res[res$condition == cn, ]; w <- s$ci_high - s$ci_low
  data.frame(condition = cn, true_A = s$true_A[1], mean_b = mean(s$b),
    mean_diff_2.0 = mean(s$diff_2.0), leak = mean(s$diff_2.0 - s$b),
    p_below_.05 = mean(s$p < .05), median_abs_r_C4 = median(abs(s$r_C4)),
    median_abs_r_C4_equal = median(abs(s$r_C4_equal)),
    median_width_ci = median(w), max_width_ci = max(w),
    share_width_above_1 = mean(w > 1), mean_W_2.0 = mean(s$W_2.0), true_W = s$W_true[1])
}))
write.csv(smry, "R/dev/out/sim_problem_A_summary.csv", row.names = FALSE)
cat("Part 1:", nrep, "data sets per condition, 30 participants, 96 trials each\n")
print(cbind(smry[1], round(smry[-1], 3)), row.names = FALSE)

## ---- Part 2: the other places in the code, one data set each -----------------
## A has no effect at all; B has a large one and is not balanced over A.
rt <- list(); set.seed(1)
add <- function(where, b, p, coef, r, lo, hi) rt[[length(rt) + 1L]] <<-
  data.frame(where = where, coefficient = coef, b = b, p = p, r = r, ci_low = lo, ci_high = hi)
pick <- function(o, term, cf) { e <- o$effect_sizes; e[e$term == term & e$coefficient == cf, ] }

## (a) A between participants, B within or between (as Group x Knowledge in joc501)
N <- 200; d <- data.frame(P = factor(rep(seq_len(N), each = 20)))
G <- rep(c(-.5, .5), each = N / 2)
Kn <- c(rep(c(-.5, .5), c(75, 25)), rep(c(-.5, .5), c(25, 75)))
d$A <- G[as.integer(d$P)]; d$B <- Kn[as.integer(d$P)]
d$y <- 600 + 60 * d$B + rnorm(N, 0, 60)[as.integer(d$P)] + rnorm(nrow(d), 0, 120)
f <- quiet_fit(lme4::lmer(y ~ A * B + (1 | P), d, control = ctl))
o <- quiet_fit(lme_eff_sizes(f, id = "P", html = FALSE, quiet = TRUE, plan = FALSE))
x <- pick(o, "A", "C3"); add("A between participants (main loop)", fixef(f)[["A"]], x$p, "C3", x$r, x$ci_low, x$ci_high)

## (b) pairwise comparisons of a three-level factor (.es2_pair)
N <- 40; n3 <- rbind(c(30, 10), c(20, 20), c(10, 30))
cells <- do.call(rbind, lapply(1:3, function(a) data.frame(A = a, B = rep(1:2, n3[a, ]))))
d <- merge(data.frame(P = factor(seq_len(N))), cells)
d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3)
d$B <- ifelse(d$B == 2, .5, -.5)
d$y <- 600 + 60 * d$B + rnorm(N, 0, 80)[as.integer(d$P)] + rnorm(nrow(d), 0, 120)
f <- quiet_fit(lme4::lmer(y ~ A * B + (1 | P), d, control = ctl))
o <- quiet_fit(lme_eff_sizes(f, id = "P", html = FALSE, quiet = TRUE, plan = FALSE))
x <- o$contrasts[o$contrasts$contrast == "A: 3 - 1" & o$contrasts$coefficient == "C4", ]
fe <- fixef(f); add("A: level 3 - level 1 (.es2_pair)", -2 * fe[["A1"]] - fe[["A2"]], x$p, "C4", x$r, x$ci_low, x$ci_high)
## the test that belongs to equal weights
cat("\nPairwise 3 - 1: p with equal cell weights =",
    signif(as.numeric(lmerTest::contest(lmerTest::as_lmerModLmerTest(f),
      c(0, -2, -1, 0, 0, 0)[seq_along(fe)], joint = FALSE)[1, "Pr(>|t|)"]), 3),
    "; p that 2.0 prints =", signif(x$p, 3), "\n")

## (c) binomial, probability scale (.es2_binsim)
d <- sim2x2(c(36, 12, 12, 36), 0, 0, N = 40)
d$y <- rbinom(nrow(d), 1, plogis(1 + 1 * d$B + rnorm(40, 0, .6)[as.integer(d$P)]))
f <- quiet_fit(lme4::glmer(y ~ A * B + (1 + A || P), d, family = binomial, nAGQ = 0))
o <- quiet_fit(lme_eff_sizes(f, id = "P", html = FALSE, quiet = TRUE, plan = FALSE))
x <- pick(o, "A", "C4"); add("binomial, probability scale (.es2_binsim)", fixef(f)[["A"]], x$p, "C4", x$r, x$ci_low, x$ci_high)

## (d) clmm
if (requireNamespace("ordinal", quietly = TRUE)) {
  lat <- 1 * d$B + rnorm(40, 0, .6)[as.integer(d$P)] + rlogis(nrow(d))
  d$resp <- factor(cut(lat, c(-Inf, -1, 0, 1, Inf), labels = FALSE), ordered = TRUE)
  f <- quiet_fit(ordinal::clmm(resp ~ A * B + (1 | P), data = d))
  o <- quiet_fit(lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE))
  x <- pick(o, "A", "C3"); add("clmm", f$beta[["A"]], x$p, "C3", x$r, x$ci_low, x$ci_high)
}
rt <- do.call(rbind, rt)
write.csv(rt, "R/dev/out/sim_problem_A_routes.csv", row.names = FALSE)
cat("\nPart 2: A has no effect; B has one and is not balanced over A (3:1)\n")
print(cbind(rt[1:2], signif(rt[-(1:2)], 3)), row.names = FALSE)
cat("\n"); print(sessionInfo()$R.version$version.string)
cat("lme4", format(packageVersion("lme4")), " lmerTest", format(packageVersion("lmerTest")), "\n")
