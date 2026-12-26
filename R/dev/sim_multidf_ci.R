## sim_multidf_ci.R -------------------------------------------------------------
## Which interval for R2 of a term with more than 1 df? Coverage of three
## candidates, before one is built into 2.1 (start document, section 3).
##   F       noncentral F of the Satterthwaite test; the pool taken as known
##   F+pool  the same, plus the uncertainty of the variance pool (as in the
##           Wald intervals of terms with 1 df; combined by squares)
##   X+pool  noncentral chi-square plus the uncertainty of the pool
## Run from the root: Rscript R/dev/sim_multidf_ci.R [nrep]
## -----------------------------------------------------------------------------
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
v <- new.env(); sys.source("R/dev/lme_eff_sizes_2.1.R", v)
args <- commandArgs(trailingOnly = TRUE); nrep <- if (length(args)) as.integer(args[1]) else 300L
q <- function(x) suppressMessages(suppressWarnings(x))
ncl <- function(F, d1, d2, a = .025) {           # limits of the noncentrality
  cdf <- if (is.finite(d2)) function(l) pf(F, d1, d2, ncp = l) else function(l) pchisq(F * d1, d1, ncp = l)
  sol <- function(target) { if (cdf(0) <= target) return(0)
    up <- F * d1 + 10; while (cdf(up) > target) up <- up * 1.5
    uniroot(function(l) cdf(l) - target, c(0, up), tol = 1e-8)$root }
  c(sol(1 - a), sol(a))
}
s <- 120; tau <- 20; n <- 20; pat <- c(-1, 0, 1)
gen <- function(N, amp, btw) {
  if (btw) { d <- expand.grid(P = 1:N, r = 1:n); d$A <- (d$P - 1) %% 3 + 1; dv <- 0 } else {
    d <- expand.grid(P = 1:N, A = 1:3, r = 1:n); dv <- matrix(rnorm(N * 3, 0, tau), N)[cbind(d$P, d$A)] }
  d$y <- 600 + amp * pat[d$A] + rnorm(N, 0, 80)[d$P] + dv + rnorm(nrow(d), 0, s)
  d$P <- factor(d$P); d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3)
  d$a1 <- contr.sum(3)[d$A, 1]; d$a2 <- contr.sum(3)[d$A, 2]; d
}
true <- function(amp, btw, cf) { e <- amp^2 * 2 / 3
  D <- if (btw) 80^2 + s^2 / n else if (cf == "C4") (tau^2 + s^2 / n) * 2 / 3 else 80^2 + tau^2 + s^2 / n
  e / (e + D) }
one <- function(N, amp, btw, i) {
  set.seed(i + 1e4 * N + 1e6 * btw + round(amp * 100)); d <- gen(N, amp, btw)
  f <- q(lme4::lmer(if (btw) y ~ A + (1 | P) else y ~ A + (1 + a1 + a2 | P), d, control = lmerControl(calc.derivs = FALSE)))
  o <- q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE))
  p <- o$parts[["A"]]; e <- p[["e"]]
  ct <- lmerTest::contest(lmerTest::as_lmerModLmerTest(f), cbind(0, diag(2)), joint = TRUE)
  F <- ct[["F value"]]; d2 <- ct[["DenDF"]]
  do.call(rbind, lapply(if (btw) "C3" else c("C3", "C4"), function(cf) {
    R2 <- o$effect_sizes$R2[o$effect_sizes$coefficient == cf]; D <- e * (1 - R2) / R2
    vp <- if (cf == "C3") p[["Tid"]] + p[["K3"]] else p[["Wid"]] + p[["K4"]]
    sp <- 1.96 * e / (e + D)^2 * sqrt(2 * vp^2 / (p[["N"]] - 1))
    lim <- function(l) { x <- e * l / (F * 2); x / (x + D) }
    a <- lim(ncl(F, 2, d2)); b <- lim(ncl(F, 2, Inf)); tr <- true(amp, btw, cf)
    mk <- function(x, pool) c(max(0, R2 - sqrt((R2 - x[1])^2 + pool^2)), min(1, R2 + sqrt(max(0, x[2] - R2)^2 + pool^2)))
    ci <- list(F = c(min(a[1], R2), max(a[2], R2)), `F+pool` = mk(a, sp), `X+pool` = mk(b, sp))
    do.call(rbind, lapply(names(ci), function(m) data.frame(N = N, amp = amp, between = btw, coef = cf, method = m,
      true = tr, R2 = R2, lo = ci[[m]][1], hi = ci[[m]][2], p = ct[["Pr(>F)"]])))
  }))
}
g <- rbind(expand.grid(N = c(21, 60), amp = c(0, 8, 20), btw = FALSE), expand.grid(N = c(60, 150), amp = c(0, 20, 60), btw = TRUE))
out <- NULL
for (k in seq_len(nrow(g))) {
  r <- parallel::mclapply(seq_len(nrep), function(i) one(g$N[k], g$amp[k], g$btw[k], i), mc.cores = parallel::detectCores())
  ok <- vapply(r, is.data.frame, TRUE); if (any(!ok)) print(r[!ok][[1]]); r <- do.call(rbind, r[ok])
  sp <- split(r, list(r$coef, factor(r$method, c("F", "F+pool", "X+pool"))), drop = TRUE)
  out <- rbind(out, do.call(rbind, lapply(sp, function(s) data.frame(design = if (s$between[1]) "between" else "within",
    N = s$N[1], coef = s$coef[1], true_R2 = s$true[1], mean_R2 = mean(s$R2), method = s$method[1],
    coverage = mean(s$lo <= s$true + 1e-12 & s$hi >= s$true), below = mean(s$hi < s$true), above = mean(s$lo > s$true), width = mean(s$hi - s$lo)))))
}
rownames(out) <- NULL; write.csv(out, "R/dev/out/sim_multidf_ci.csv", row.names = FALSE)
options(width = 150); print(cbind(out[1:3], round(out[4:5], 3), out[6], round(out[7:10], 3)), row.names = FALSE)
