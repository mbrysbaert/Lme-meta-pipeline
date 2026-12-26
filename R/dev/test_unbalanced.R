## test_unbalanced.R ------------------------------------------------------------
## Test 2: unbalanced designs with known effects. Version 2.0 leaks, 2.1 does not.
## Both versions get the same fitted models.
## Run from the root: Rscript R/dev/test_unbalanced.R [nrep]
## Output: R/dev/out/test_unbalanced_{exact,sim}.csv
## -----------------------------------------------------------------------------
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
v20 <- new.env(); v21 <- new.env()
sys.source("R/lme_eff_sizes.R", v20); sys.source("R/dev/lme_eff_sizes_2.1.R", v21)
args <- commandArgs(trailingOnly = TRUE); nrep <- if (length(args)) as.integer(args[1]) else 200L
q <- function(x) suppressMessages(suppressWarnings(x))
ctl <- lmerControl(calc.derivs = FALSE); h <- c(-.5, .5); nc <- max(1L, parallel::detectCores())
run <- function(v, f, d, ...) q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, ...))

## ---- Part 1: exact checks on one data set each -------------------------------
## the difference behind e must be the coefficient that p tests
set.seed(1); ex <- list()
chk <- function(what, f, d, term, coef = term, mult = 1, contrast = NULL, L = NULL) {
  a <- run(v20, f, d); b <- run(v21, f, d)
  one <- function(o, v) if (is.null(contrast)) data.frame(diff = abs(sqrt(o$parts[[term]][["e"]]) * mult),
      p = o$effect_sizes$p[o$effect_sizes$term == term][1]) else {
    k <- which(o$contrasts$contrast == contrast)[1]
    data.frame(diff = NA, p = o$contrasts$p[k]) }
  p_eq <- if (is.null(L)) NA else as.numeric(lmerTest::contest(lmerTest::as_lmerModLmerTest(f), L, joint = FALSE)[1, "Pr(>|t|)"])
  ex[[length(ex) + 1L]] <<- data.frame(check = what, coefficient = if (is.null(L)) abs(fixef(f)[[coef]]) else abs(sum(L * fixef(f))),
    difference_2.0 = one(a)$diff, difference_2.1 = one(b)$diff, p_equal = if (is.null(L)) one(b)$p else p_eq, p_2.0 = one(a)$p, p_2.1 = one(b)$p)
}
N <- 40
g3 <- expand.grid(P = 1:N, A = 1:2, B = 1:2, C = 1:2, r = 1:12)
g3 <- g3[runif(nrow(g3)) < c(.9, .3, .4, .8, .5, .9, .7, .2)[(g3$A - 1) * 4 + (g3$B - 1) * 2 + g3$C], ]
g3$cov <- rnorm(nrow(g3), 10 + 4 * (g3$A == 2), 3)
for (v in c("A", "B", "C")) g3[[v]] <- h[g3[[v]]]
g3$y <- 600 + 70 * g3$B - 50 * g3$C + 30 * g3$B * g3$C + 6 * g3$cov + rnorm(N, 0, 80)[g3$P] + rnorm(N, 0, 25)[g3$P] * g3$A + rnorm(nrow(g3), 0, 100)
g3$P <- factor(g3$P)
f <- q(lme4::lmer(y ~ A * B * C + (1 + A | P), g3, control = ctl))
chk("2x2x2 within: A", f, g3, "A", mult = 2)
chk("2x2x2 within: A:B", f, g3, "A:B", mult = 4)
f <- q(lme4::lmer(y ~ A * B * C + cov + (1 + A | P), g3, control = ctl))
chk("same with a covariate that differs between the levels of A", f, g3, "A", mult = 2)
g3$cc <- g3$cov - mean(g3$cov)          # the function centres covariates itself; here for the comparison
f <- q(lme4::lmer(y ~ A * B * cc + (1 + A | P), g3, control = ctl))
chk("covariate x factors", f, g3, "A", mult = 2)
g3$A3 <- factor(ifelse(g3$A < 0, 1, ifelse(runif(nrow(g3)) < .5, 2, 3))); contrasts(g3$A3) <- contr.sum(3)
f <- q(lme4::lmer(y ~ A3 * B + (1 | P), g3, control = ctl)); fe <- names(fixef(f))
L <- setNames(numeric(length(fe)), fe); L[c("A31", "A32")] <- c(-2, -1)
chk("pairwise 3 - 1 of a three-level factor", f, g3, "A3", contrast = "A3: 3 - 1", L = L)
g3$fA <- factor(g3$A); g3$fB <- factor(g3$B); g3$fC <- factor(g3$C)
for (v in c("fA", "fB", "fC")) contrasts(g3[[v]]) <- matrix(h, 2, dimnames = list(NULL, "x"))
f <- q(lme4::lmer(y ~ fA * fB * fC + (1 | P), g3, control = ctl)); fe <- names(fixef(f))
L <- setNames(numeric(length(fe)), fe); L["fAx"] <- 1; L["fAx:fBx"] <- .5
chk("simple effect of A at B = 0.5, third factor C", f, g3, "fA:fB", contrast = "fA: 0.5 - -0.5 at fB = 0.5", L = L)
ex <- do.call(rbind, ex)
write.csv(ex, "R/dev/out/test_unbalanced_exact.csv", row.names = FALSE)
print(cbind(ex[1], signif(ex[-1], 4)), row.names = FALSE)

## ---- Part 2: simulation with known effects -------------------------------------
Np <- 30; s2 <- 120^2; Wt <- 20^2 / 4
cond <- list(
  "slight (25:23), A = 0, B = 50" = list(n = c(25, 23, 23, 25), a = 0, b = 50),
  "3:1, A = 0, B = 50"   = list(n = c(36, 12, 12, 36), a = 0, b = 50),
  "3:1, A = 25, B = -50" = list(n = c(36, 12, 12, 36), a = 25, b = -50),
  "3:1, A = 25, B = 50"  = list(n = c(36, 12, 12, 36), a = 25, b = 50),
  "3:1, binomial, A = 0, B = 1" = list(n = c(36, 12, 12, 36), a = 0, b = 1, bin = TRUE),
  "3:1, binomial, A = 0.5, B = -1" = list(n = c(36, 12, 12, 36), a = .5, b = -1, bin = TRUE),
  "balanced, binomial, A = 0, B = 1" = list(n = c(24, 24, 24, 24), a = 0, b = 1, bin = TRUE),
  "between: A = 0, B = 60 (75:25 persons)" = list(btw = TRUE, a = 0, b = 60),
  "between: A = 40, B = -60 (75:25 persons)" = list(btw = TRUE, a = 40, b = -60))
gen <- function(cc) {
  if (isTRUE(cc$btw)) {                        # 100 participants, 20 trials each
    A <- rep(h, each = 50); B <- h[1 + c(rep(0:1, c(37, 13)), rep(0:1, c(13, 37)))]
    d <- data.frame(P = rep(1:100, each = 20)); d$A <- A[d$P]; d$B <- B[d$P]
    d$y <- 600 + cc$a * d$A + cc$b * d$B + rnorm(100, 0, 60)[d$P] + rnorm(2000, 0, 120)
  } else {
    d <- expand.grid(P = 1:Np, cell = rep(1:4, cc$n))
    d$A <- h[c(1, 1, 2, 2)][d$cell]; d$B <- h[c(1, 2, 1, 2)][d$cell]
    if (isTRUE(cc$bin)) d$y <- rbinom(nrow(d), 1, plogis(1 + cc$a * d$A + cc$b * d$B + rnorm(Np, 0, .6)[d$P] + rnorm(Np, 0, .3)[d$P] * d$A)) else
      d$y <- 600 + rnorm(Np, 0, 80)[d$P] + (cc$a + rnorm(Np, 0, 20)[d$P]) * d$A + (cc$b + rnorm(Np, 0, 20)[d$P]) * d$B + rnorm(nrow(d), 0, 120)
  }
  d$P <- factor(d$P); d
}
truth <- function(cc) {                        # population r with equal weights
  if (isTRUE(cc$btw)) { e <- cc$a^2 / 4; return(sign(cc$a) * sqrt(e / (e + 60^2 + 120^2 / 20))) }
  if (isTRUE(cc$bin)) {                        # C4: numerically, many participants
    set.seed(99); M <- 4e5; u <- rnorm(M, 0, .6); v <- rnorm(M, 0, .3)
    p <- sapply(1:4, function(k) plogis(1 + cc$a * h[c(1, 1, 2, 2)][k] + cc$b * h[c(1, 2, 1, 2)][k] + u + v * h[c(1, 1, 2, 2)][k]))
    dl <- (p[, 3] + p[, 4] - p[, 1] - p[, 2]) / 2; e <- mean(dl)^2 / 4
    K <- sum(colMeans(p * (1 - p)) / cc$n) / 16                            # var(contrast noise) / 4
    return(sign(mean(dl)) * sqrt(e / (e + mean((dl - mean(dl))^2) / 4 + K)))
  }
  e <- cc$a^2 / 4; sign(cc$a) * sqrt(e / (e + Wt + s2 * sum(1 / cc$n) / 16))
}
one <- function(cn, i) {
  cc <- cond[[cn]]; set.seed(5000 * match(cn, names(cond)) + i); d <- gen(cc)
  f <- if (isTRUE(cc$btw)) q(lme4::lmer(y ~ A * B + (1 | P), d, control = ctl)) else
    if (isTRUE(cc$bin)) q(glmer(y ~ A * B + (1 + A || P), d, family = binomial, nAGQ = 0)) else
      q(lme4::lmer(y ~ A * B + (1 + A + B || P), d, control = ctl))
  cf <- if (isTRUE(cc$btw)) "C3" else "C4"
  do.call(rbind, lapply(c("2.0", "2.1"), function(v) {
    o <- run(if (v == "2.0") v20 else v21, f, d, plan = FALSE); e <- o$effect_sizes
    e <- e[e$term == "A" & e$coefficient == cf, ]
    data.frame(condition = cn, rep = i, version = v, r = e$r, lo = e$ci_low, hi = e$ci_high, p = e$p)
  }))
}
jobs <- expand.grid(i = seq_len(nrep), cn = names(cond), stringsAsFactors = FALSE)
res <- parallel::mclapply(seq_len(nrow(jobs)), function(k) one(jobs$cn[k], jobs$i[k]), mc.cores = nc)
bad <- !vapply(res, is.data.frame, logical(1)); if (any(bad)) { print(res[bad][[1]]); stop(sum(bad), " failed") }
res <- do.call(rbind, res)
out <- do.call(rbind, lapply(names(cond), function(cn) { tr <- truth(cond[[cn]])
  do.call(rbind, lapply(c("2.0", "2.1"), function(v) { s <- res[res$condition == cn & res$version == v, ]
    data.frame(condition = cn, version = v, true_r = tr, mean_r = mean(s$r), median_abs_r = median(abs(s$r)),
      p_below_.05 = mean(s$p < .05), ci_excludes_0 = mean(s$lo > 0 | s$hi < 0),
      coverage = mean(s$lo <= tr & s$hi >= tr), median_width = median(s$hi - s$lo), width_above_1 = mean(s$hi - s$lo > 1)) })) }))
write.csv(out, "R/dev/out/test_unbalanced_sim.csv", row.names = FALSE)
cat("\n", nrep, "data sets per condition\n"); print(cbind(out[1:2], round(out[-(1:2)], 3)), row.names = FALSE)
