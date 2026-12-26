# z-curve 2.0 on ALL focal p values of the reanalysis (author, 26 Dec 2026): main effects and interactions apart.
# Usage: Rscript scripts/zcurve_focal.R <repository> [bootstraps]      needs: zcurve (2.6.0)
# Point estimates use every p value. Intervals: bootstrap over articles (p values of one article are not independent),
# widened by .03 (ERR) and .05 (EDR) as in the package (Bartos & Schimmack, 2022).
# p: route-specific model; Gaussian p for the 3 ordinal effects whose clmm gave no standard error.
suppressMessages(library(zcurve)); library(parallel)
args <- if (exists("zc_args")) zc_args else commandArgs(TRUE); root <- args[1]; B <- if (length(args) > 1) as.integer(args[2]) else 1000L
A <- read.csv(file.path(root, "results/meta/focal_effects.csv"))
key <- function(d) paste(d$id, d$focal_term); prim <- A$primary %in% c("True", "TRUE")
D <- A[prim, ]; G <- A[A$model == "gaussian", ]; no <- is.na(D$p); D$p[no] <- G$p[match(key(D)[no], key(G))]
D$z <- qnorm(pmax(D$p, 1e-300) / 2, lower.tail = FALSE)
groups <- list(main = D$type == "main", interaction = D$type == "interaction",
  interaction_between = D$type == "interaction" & D$design != "within", interaction_within = D$type == "interaction" & D$design == "within")
grid <- seq(0, 6, .02); mu <- 0:6
fit <- function(z, boot = FALSE) {
  f <- zcurve(z = z, bootstrap = FALSE, control = if (boot) list(criterion = 1e-5, max_iter = 1000, fit_reps = 20) else NULL)
  w <- f$fit$weights; P <- pnorm(6 - mu) - pnorm(1.96 - mu) + pnorm(-1.96 - mu) - pnorm(-6 - mu)
  dens <- sapply(grid, function(x) sum(w * (dnorm(x - mu) + dnorm(-x - mu)) / P)) * mean(z > qnorm(.975) & z < 6)
  c(ERR = unname(f$coefficients["ERR"]), EDR = unname(f$coefficients["EDR"]), ODR = mean(z > qnorm(.975)), dens)
}
RNGkind("L'Ecuyer-CMRG"); set.seed(20261226); out <- list(); cur <- list()
for (g in names(groups)) {
  d <- D[groups[[g]], ]; S <- split(d$z, d$paper); e <- fit(d$z)
  b <- do.call(rbind, mclapply(seq_len(B), function(i) tryCatch(fit(unlist(S[sample(length(S), replace = TRUE)]), TRUE), error = function(x) rep(NA, length(e))), mc.cores = 2))
  q <- apply(b, 2, quantile, c(.025, .975), na.rm = TRUE); lo <- d$z > 1.46 & d$z <= 1.96; hi <- d$z > 1.96 & d$z <= 2.46
  out[[g]] <- data.frame(group = g, articles = length(S), effects = nrow(d), significant = sum(d$z > qnorm(.975)), z_over_6 = sum(d$z > 6),
    ODR = e[3], ODR_low = q[1, 3], ODR_high = q[2, 3], EDR = e[2], EDR_low = max(.05, q[1, 2] - .05), EDR_high = min(1, q[2, 2] + .05),
    ERR = e[1], ERR_low = max(.025, q[1, 1] - .03), ERR_high = min(1, q[2, 1] + .03), ODR_minus_EDR_low = quantile(b[, 3] - b[, 2], .025, na.rm = TRUE),
    ODR_minus_EDR_high = quantile(b[, 3] - b[, 2], .975, na.rm = TRUE), just_below = sum(lo), just_above = sum(hi), boot_ok = sum(!is.na(b[, 1])))
  cur[[g]] <- data.frame(group = g, z = grid, density = e[-(1:3)], low = q[1, -(1:3)], high = q[2, -(1:3)])
  print(out[[g]], digits = 3)
}
write.csv(do.call(rbind, out), file.path(root, "results/meta/section8_zcurve.csv"), row.names = FALSE)
write.csv(do.call(rbind, cur), file.path(root, "results/meta/section8_zcurve_curves.csv"), row.names = FALSE)
write.csv(D[, c("paper", "id", "focal_term", "type", "design", "p", "z")], file.path(root, "results/meta/zcurve_input.csv"), row.names = FALSE)
