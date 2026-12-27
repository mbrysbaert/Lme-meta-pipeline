## Latin square: each participant sees an item in one condition only, each item occurs in both conditions.
## optimize_lme calls such a factor "between items" (the check is per participant-item pair) and never tries its item slope.
## True effect 0; item slope SD 40, participant slope SD 0, trial noise SD 100; 40 participants, 40 items. Share of p < .05.
suppressMessages({library(lme4); library(lmerTest)}); set.seed(1); R <- 1000
L <- expand.grid(p = factor(1:40), i = factor(1:40)); L$x <- ifelse((as.integer(L$p) + as.integer(L$i)) %% 2, -.5, .5)
one <- function(s) { L$y <- 600 + rnorm(40, 0, 40)[L$p] + rnorm(40, 0, 30)[L$i] + rnorm(40, 0, s)[L$i] * L$x + rnorm(1600, 0, 100)
  p <- function(f) suppressMessages(suppressWarnings(coef(summary(lmer(f, L)))["x", 5]))
  c(without = p(y ~ x + (1 | p) + (1 | i)), with = p(y ~ x + (1 | p) + (x || i))) }
for (s in c(0, 20, 40)) { z <- replicate(R, one(s)); cat("item slope SD", s, ": p < .05 without item slope", mean(z[1, ] < .05), " with item slope", mean(z[2, ] < .05), "\n") }
