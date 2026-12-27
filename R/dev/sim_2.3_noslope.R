## sim_2.3_noslope.R: models WITHOUT random slopes although units differ in the effect.
## Coverage of the 95% intervals of 2.1 and 2.3 on the same fits, with known effects.
suppressPackageStartupMessages({ library(lme4); library(lmerTest) }); if (!exists("nrep")) nrep <- 400L
v1 <- new.env(); v3 <- new.env(); sys.source("R/dev/lme_eff_sizes_2.1.R", v1); sys.source("R/dev/lme_eff_sizes_2.3.R", v3)
q <- function(x) suppressMessages(suppressWarnings(x)); h <- c(-.5, .5); ctl <- lmerControl(calc.derivs = FALSE); L <- function(f, d) q(lme4::lmer(f, d, control = ctl))
R_ <- function(e, D) sign(e) * sqrt(abs(e) / (abs(e) + D))
## every design: function(a) -> list(fit, data, term or contrast, true r of the coefficients)
des <- list(
 "no slope, SD 25" = function(a) mk(a, 30, 20, 25), "no slope, SD 50" = function(a) mk(a, 30, 20, 50), "no slope, SD 0" = function(a) mk(a, 30, 20, 0), "no slope, N = 80, SD 25" = function(a) mk(a, 80, 20, 25),
 "no slopes, participants and items (24, 24)" = function(a) { N <- M <- 24; d <- expand.grid(P = 1:N, I = 1:M, A = h); d$y <- rnorm(N, 0, 80)[d$P] + (a + rnorm(N, 0, 30)[d$P] + rnorm(M, 0, 30)[d$I]) * d$A + rnorm(M, 0, 30)[d$I] + rnorm(nrow(d), 0, 120)
   d$P <- factor(d$P); d$I <- factor(d$I); W <- 2 * 30^2 / 4; list(L(y ~ A + (1 | P) + (1 | I), d), d, "A", c(C3 = R_(a^2 / 4, 80^2 + W + 120^2 / M), C4 = R_(a^2 / 4, W + 120^2 / M / 2))) },
 "no slope, pairwise, 3 levels" = function(a) { N <- 24; k <- 20; d <- expand.grid(P = 1:N, A = 1:3, r = 1:k); d$y <- rnorm(N, 0, 80)[d$P] + matrix(rnorm(3 * N, 0, 30), N)[cbind(d$P, d$A)] + c(0, a / 2, a)[d$A] + rnorm(nrow(d), 0, 120); d$P <- factor(d$P); d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3)
   list(L(y ~ A + (1 | P), d), d, "A: 3 - 1", c(C3 = R_(a^2 / 4, 80^2 + 30^2 + 120^2 / k), C4 = R_(a^2 / 4, 30^2 / 2 + 120^2 / k / 2))) },
 "no slope, 3 levels, R2 (2 df)" = function(a) { N <- 24; k <- 20; d <- expand.grid(P = 1:N, A = 1:3, r = 1:k); d$y <- rnorm(N, 0, 80)[d$P] + matrix(rnorm(3 * N, 0, 30), N)[cbind(d$P, d$A)] + c(0, a / 2, a)[d$A] + rnorm(nrow(d), 0, 120); d$P <- factor(d$P); d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3)
   e <- a^2 / 6; list(L(y ~ A + (1 | P), d), d, "A", c(C3 = e / (e + 80^2 + 30^2 + 120^2 / k), C4 = e / (e + (30^2 + 120^2 / k) * 2 / 3))) },
 "no slope, within x between" = function(a) { a <- 2 * a; N <- 30; k <- 20; d <- expand.grid(P = 1:N, A = h, r = 1:k); d$G <- h[1 + d$P %% 2]; d$y <- rnorm(N, 0, 80)[d$P] + (20 + rnorm(N, 0, 30)[d$P]) * d$A + a * d$A * d$G + rnorm(nrow(d), 0, 120); d$P <- factor(d$P)
   list(L(y ~ A * G + (1 | P), d), d, "A:G", c(C4 = R_(a^2 / 16, 30^2 / 4 + 120^2 / k / 2))) },
 "no slope, binomial, N = 30" = function(a) { a <- a / 50; N <- 30; k <- 40; d <- expand.grid(P = 1:N, A = h, r = 1:k); d$y <- rbinom(nrow(d), 1, plogis(1 + rnorm(N, 0, .6)[d$P] + (a + rnorm(N, 0, .5)[d$P]) * d$A)); d$P <- factor(d$P); f <- q(glmer(y ~ A + (1 | P), d, family = binomial, nAGQ = 0))
   s <- .Random.seed; set.seed(9); u <- rnorm(1e5, 0, .6); w <- rnorm(1e5, 0, .5); p1 <- plogis(1 - a / 2 + u - w / 2); p2 <- plogis(1 + a / 2 + u + w / 2); dl <- p2 - p1; assign(".Random.seed", s, globalenv()); K <- mean(p1 * (1 - p1) + p2 * (1 - p2)) / k
   list(f, d, "A", c(C3 = R_(if (a) mean(dl)^2 / 4 else 0, (var(p1) + var(p2)) / 2 + K / 2), C4 = R_(if (a) mean(dl)^2 / 4 else 0, var(dl) / 4 + K / 4))) })
mk <- function(a, N, k, sW) { d <- expand.grid(P = 1:N, A = h, r = 1:k); d$y <- rnorm(N, 0, 80)[d$P] + (a + rnorm(N, 0, sW)[d$P]) * d$A + rnorm(nrow(d), 0, 120); d$P <- factor(d$P)
  list(L(y ~ A + (1 | P), d), d, "A", c(C3 = R_(a^2 / 4, 80^2 + sW^2 / 4 + 120^2 / k), C4 = R_(a^2 / 4, sW^2 / 4 + 120^2 / k / 2))) }
tryQ <- function(x) if (ver_ok(x <- tryCatch(q(x), error = function(e) NULL))) x else NULL; ver_ok <- function(x) !is.null(x)
one <- function(j, a, i) { set.seed(1e4 * j + i + 5e6 * (a > 0)); x <- des[[j]](a); do.call(rbind, lapply(c("2.1", "2.3"), function(ver) {
  o <- tryQ((if (ver == "2.1") v1 else v3)$lme_eff_sizes(x[[1]], id = "P", data = x[[2]], html = FALSE, quiet = TRUE, plan = FALSE)); if (is.null(o)) return(NULL); e <- if (grepl(" - ", x[[3]])) o$contrasts[o$contrasts$contrast == x[[3]], ] else o$effect_sizes[o$effect_sizes$term == x[[3]], ]
  e <- e[match(names(x[[4]]), e$coefficient), ]; data.frame(design = names(des)[j], effect = a > 0, coef = e$coefficient, ver = ver, tr = x[[4]], r = e$r, lo = e$ci_low, hi = e$ci_high, p = e$p, p_ci = if (is.null(e$p_ci)) NA else e$p_ci) })) }
J <- expand.grid(i = seq_len(nrep), a = c(0, 25), j = seq_along(des)); Z <- parallel::mclapply(seq_len(nrow(J)), function(m) try(one(J$j[m], J$a[m], J$i[m]), silent = TRUE), mc.cores = 2)
ok <- vapply(Z, is.data.frame, TRUE); cat("failed:", sum(!ok), "\n"); if (any(!ok)) print(Z[!ok][[1]]); Z <- do.call(rbind, Z[ok])
g <- split(Z, paste(match(Z$design, names(des)), Z$effect, Z$coef)); T <- do.call(rbind, lapply(g, function(s) { f <- function(ver) { x <- s[s$ver == ver, ]; x <- x[is.finite(x$lo), ]; c(mean(x$lo <= x$tr & x$hi >= x$tr), mean(x$lo > 0 | x$hi < 0), median(x$hi - x$lo)) }
  A <- f("2.1"); B <- f("2.3"); data.frame(design = s$design[1], effect = s$effect[1], coef = s$coef[1], n = sum(is.finite(s$lo[s$ver == "2.3"])), true_r = s$tr[1], median_r = median(s$r, na.rm = TRUE), p05 = mean(s$p < .05), p_ci05 = mean(s$p_ci[s$ver == "2.3"] < .05), cover_2.1 = A[1], cover_2.3 = B[1], excl0_2.1 = A[2], excl0_2.3 = B[2], width_2.1 = A[3], width_2.3 = B[3]) }))
write.csv(T, "R/dev/out/sim_2.3_noslope.csv", row.names = FALSE); options(width = 200); k <- vapply(T, is.numeric, TRUE); T[k] <- round(T[k], 3); print(T, row.names = FALSE)
