## test_multidf_boot.R -------------------------------------------------------------
## The built-in interval for R2 (more than 1 df) beside the parametric bootstrap.
## Run from the root: Rscript R/dev/test_multidf_boot.R [nsim]
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
source("R/dev/lme_eff_sizes_2.1.R")
args <- commandArgs(trailingOnly = TRUE); ns <- if (length(args)) as.integer(args[1]) else 500L
q <- function(x) suppressMessages(suppressWarnings(x))
mk <- function(N, M, a, bin = FALSE, seed) { set.seed(seed)
  d <- expand.grid(P = 1:N, I = 1:M, A = 1:3); u <- function(n, s) rnorm(n, 0, s)
  lp <- a * c(-1, 0, 1)[d$A] + u(N, 80)[d$P] + matrix(u(N * 3, 20), N)[cbind(d$P, d$A)] + u(M, 30)[d$I]
  d$y <- if (bin) rbinom(nrow(d), 1, plogis(1 + lp / 100)) else 600 + lp + rnorm(nrow(d), 0, 120)
  d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3); d$a1 <- contr.sum(3)[d$A, 1]; d$a2 <- contr.sum(3)[d$A, 2]
  d$P <- factor(d$P); d$I <- factor(d$I); d }
cs <- list("Gaussian, N = 30, small" = list(30, 20, 8, FALSE, 1), "Gaussian, N = 30, medium" = list(30, 20, 16, FALSE, 2),
           "Gaussian, N = 80, medium" = list(80, 20, 14, FALSE, 3), "binomial, N = 40, medium" = list(40, 30, 35, TRUE, 4))
out <- NULL
for (nm in names(cs)) { z <- cs[[nm]]; d <- mk(z[[1]], z[[2]], z[[3]], z[[4]], z[[5]])
  f <- if (z[[4]]) q(glmer(y ~ A + (1 | P) + (0 + a1 + a2 || P) + (1 | I), d, family = binomial, nAGQ = 0)) else
    q(lme4::lmer(y ~ A + (1 + a1 + a2 | P) + (1 | I), d, control = lmerControl(calc.derivs = FALSE)))
  g <- function(m) q(lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE, ci_method = m, nsim = ns, ncpus = parallel::detectCores()))$effect_sizes
  a <- g("wald"); b <- g("boot"); k <- a$coefficient %in% c("C3", "C4")
  out <- rbind(out, data.frame(case = nm, coefficient = a$coefficient[k], R2 = a$R2[k], R2_adj = a$R2_adj[k], lo = a$ci_low[k], hi = a$ci_high[k], boot_lo = b$ci_low[k], boot_hi = b$ci_high[k]))
}
write.csv(out, "R/dev/out/test_multidf_boot.csv", row.names = FALSE); options(width = 150)
print(cbind(out[1:2], round(out[-(1:2)], 3)), row.names = FALSE)
