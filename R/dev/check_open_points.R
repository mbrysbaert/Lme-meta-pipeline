## check_open_points.R --------------------------------------------------------------
## Points found while writing 2.1 that concern BALANCED designs too. Nothing was
## changed for them (balanced results must stay those of 2.0). Here: are they real?
## Run from the root: Rscript R/dev/check_open_points.R
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
v <- new.env(); sys.source("R/dev/lme_eff_sizes_2.1.R", v); h <- c(-.5, .5)
q <- function(x) suppressMessages(suppressWarnings(x)); ctl <- lmerControl(calc.derivs = FALSE)
run <- function(f, d) q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE))
cat("1. Moments estimate of the participants' variation (model without slope), balanced 2x2,\n   true variation of A: W = 100. Does the effect of B change it? (mean of 60 data sets)\n")
for (b in c(0, 100, 200)) { x <- sapply(1:60, function(i) { set.seed(i); d <- expand.grid(P = 1:40, A = h, B = h, r = 1:10)
  d$y <- rnorm(40, 0, 80)[d$P] + (20 + rnorm(40, 0, 20)[d$P]) * d$A + b * d$B + rnorm(nrow(d), 0, 100); d$P <- factor(d$P)
  o <- run(q(lme4::lmer(y ~ A * B + (1 | P), d, control = ctl)), d); c(o$parts$A[["Wid"]], abs(o$effect_sizes$r[o$effect_sizes$term == "A" & o$effect_sizes$coefficient == "C4"])) })
  cat(sprintf("   effect of B = %3d: W = %5.1f, C4 r = %.3f\n", b, mean(x[1, ]), mean(x[2, ]))) }
cat("2. Items' variation (model without item slope, true variation 0), participants differ in A (SD 60),\n   every participant sees each item k times per cell: how often is item variation 'found' (> 2 SE)?\n")
for (k in c(1, 4)) { x <- sapply(1:100, function(i) { set.seed(i); d <- expand.grid(P = 1:10, I = 1:30, A = h, r = seq_len(k))
  own <- matrix(rnorm(300, 0, 0), 10); d$y <- rnorm(10, 0, 80)[d$P] + (20 + rnorm(10, 0, 60)[d$P]) * d$A + rnorm(30, 0, 20)[d$I] + rnorm(nrow(d), 0, 100)
  d$P <- factor(d$P); d$I <- factor(d$I); o <- run(q(lme4::lmer(y ~ A + (1 + A || P) + (1 | I), d, control = ctl)), d); o$parts$A[["ItW"]] })
  cat(sprintf("   k = %d: in %.0f%% of the data sets, mean ItW = %.2f\n", k, 100 * mean(x > 0), mean(x))) }
cat("3. Binomial route, two between-participants factors G and K, balanced: does the effect of K\n   enter the pool of G? (probability scale)\n")
for (b in c(0, 1.5, 3)) { set.seed(3); d <- data.frame(P = rep(1:200, each = 20)); d$G <- h[1 + (d$P > 100)]; d$K <- h[1 + d$P %% 2]
  d$y <- rbinom(nrow(d), 1, plogis(.4 * d$G + b * d$K + rnorm(200, 0, .5)[d$P])); d$P <- factor(d$P)
  o <- run(q(glmer(y ~ G * K + (1 | P), d, family = binomial, nAGQ = 0)), d); e <- o$effect_sizes
  cat(sprintf("   effect of K = %.1f: T of the participants = %.4f, C3 r of G = %.3f\n", b, o$parts$G[["Tid"]], e$r[e$term == "G" & e$coefficient == "C3"])) }
cat("4. Empty cell (A2B3 missing), additive model: r and p with the rule 'keep the calculation of 2.0'\n")
set.seed(3); d <- expand.grid(P = 1:30, A = h, B = 1:3, r = 1:10); d <- d[!(d$A > 0 & d$B == 3), ]
d$y <- 600 + 40 * d$B + rnorm(30, 0, 60)[d$P] + rnorm(nrow(d), 0, 100); d$P <- factor(d$P); d$B <- factor(d$B); contrasts(d$B) <- contr.sum(3)
f <- q(lme4::lmer(y ~ A + B + (1 | P), d, control = ctl)); o <- run(f, d); e <- o$effect_sizes; e <- e[e$term == "A" & e$coefficient == "C4", ]
cat(sprintf("   true effect of A = 0; coefficient %.1f, difference behind r %.1f; r = %.2f [%.2f, %.2f], p = %.2f\n", fixef(f)[["A"]], o$info$A$diff, e$r, e$ci_low, e$ci_high, e$p))
