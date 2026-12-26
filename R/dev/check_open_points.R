## check_open_points.R --------------------------------------------------------------
## Two weak points of 2.0 that concern BALANCED designs too, and their repair in 2.1
## (decision of the author, 26 Dec 2026). 
## Run from the root: Rscript R/dev/check_open_points.R
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
v <- new.env(); v20 <- new.env(); sys.source("R/lme_eff_sizes.R", v20); sys.source("R/dev/lme_eff_sizes_2.1.R", v); h <- c(-.5, .5)
q <- function(x) suppressMessages(suppressWarnings(x)); ctl <- lmerControl(calc.derivs = FALSE)
run <- function(f, d, v) q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE))
for (ver in c("2.0", "2.1")) { vv <- if (ver == "2.0") v20 else v; cat("\n=== Version", ver, "\n")
cat("1. Moments estimate of the participants' variation (model without slope), balanced 2x2,\n   true variation of A: W = 100. Does the effect of B change it? (mean of 60 data sets)\n")
for (b in c(0, 100, 200)) { x <- sapply(1:60, function(i) { set.seed(i); d <- expand.grid(P = 1:40, A = h, B = h, r = 1:10)
  d$y <- rnorm(40, 0, 80)[d$P] + (20 + rnorm(40, 0, 20)[d$P]) * d$A + b * d$B + rnorm(nrow(d), 0, 100); d$P <- factor(d$P)
  o <- run(q(lme4::lmer(y ~ A * B + (1 | P), d, control = ctl)), d, vv); c(o$parts$A[["Wid"]], abs(o$effect_sizes$r[o$effect_sizes$term == "A" & o$effect_sizes$coefficient == "C4"])) })
  cat(sprintf("   effect of B = %3d: W = %5.1f, C4 r = %.3f\n", b, mean(x[1, ]), mean(x[2, ]))) }
cat("3. Binomial route, two between-participants factors G and K, balanced: does the effect of K\n   enter the pool of G? (probability scale)\n")
for (b in c(0, 1.5, 3)) { set.seed(3); d <- data.frame(P = rep(1:200, each = 20)); d$G <- h[1 + (d$P > 100)]; d$K <- h[1 + d$P %% 2]
  d$y <- rbinom(nrow(d), 1, plogis(.4 * d$G + b * d$K + rnorm(200, 0, .5)[d$P])); d$P <- factor(d$P)
  o <- run(q(glmer(y ~ G * K + (1 | P), d, family = binomial, nAGQ = 0)), d, vv); e <- o$effect_sizes
  cat(sprintf("   effect of K = %.1f: T of the participants = %.4f, C3 r of G = %.3f\n", b, o$parts$G[["Tid"]], e$r[e$term == "G" & e$coefficient == "C3"])) }
}
