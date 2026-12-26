# Point estimates of the z-curve for other selections (26 Dec 2026). Usage: Rscript scripts/zcurve_robustness.R <repository>
suppressMessages(library(zcurve)); O <- file.path(commandArgs(TRUE)[1], "results/meta/")
A <- read.csv(paste0(O, "focal_effects.csv")); D <- read.csv(paste0(O, "zcurve_input.csv")); k <- function(d) paste(d$id, d$focal_term)
G <- A[A$model == "gaussian", ]; m <- match(k(D), k(G)); D$pg <- G$p[m]; D$dv <- G$dv_type[m]; kk <- G$r_vs_p_k[m]; D$fl <- !is.na(kk) & (kk > 2 | kk < .5)
zz <- function(p) qnorm(pmax(p, 1e-300) / 2, lower.tail = FALSE); out <- wt <- NULL
sets <- list("All focal effects" = list(D, "p"), "Gaussian models" = list(D, "pg"), "Without flagged effects" = list(D[!D$fl, ], "p"),
  "RT only" = list(D[D$dv == "rt", ], "p"), "Accuracy only" = list(D[D$dv == "accuracy", ], "p"))
for (n in names(sets)) for (ty in c("main", "interaction")) {
  d <- sets[[n]][[1]]; z <- zz(d[d$type == ty, sets[[n]][[2]]]); f <- suppressWarnings(zcurve(z = z, bootstrap = FALSE))
  out <- rbind(out, data.frame(set = n, type = ty, k = length(z), ODR = mean(z > qnorm(.975)), EDR = unname(f$coefficients["EDR"]), ERR = unname(f$coefficients["ERR"])))
  if (n == "All focal effects") wt <- rbind(wt, data.frame(type = ty, mean = f$fit$mu, weight = round(f$fit$weights, 3), share_over_6 = round(f$fit$prop_high, 3)))
}
write.csv(out, paste0(O, "audit_zcurve_robustness.csv"), row.names = FALSE); write.csv(wt, paste0(O, "audit_zcurve_weights.csv"), row.names = FALSE)
