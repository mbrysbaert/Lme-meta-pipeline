## test_balanced.R -------------------------------------------------------------
## Test 1: in balanced designs (and in designs with a single factor, balanced
## or not) Version 2.1 must give the numbers of Version 2.0.
## Compared: effect_sizes, contrasts, parts and plan (columns of 2.0; rows of
## 2.0). Where 2.1 differs on purpose (header of 2.1, point 6: models without a
## by-participant slope for a term with other factors in the design, and the
## binomial route on the probability scale) the case is marked "changed".
## Run from the root: Rscript R/dev/test_balanced.R
## -----------------------------------------------------------------------------
suppressPackageStartupMessages({ library(lme4); library(lmerTest); library(ordinal) })
v20 <- new.env(); v21 <- new.env()
sys.source("R/lme_eff_sizes.R", v20); sys.source("R/dev/lme_eff_sizes_2.1.R", v21)
q <- function(x) suppressMessages(suppressWarnings(x))
ctl <- lmerControl(calc.derivs = FALSE)
h <- c(-.5, .5)

## ---- data -------------------------------------------------------------------
## participants P, items I; A, B, C within participants; G between participants
mk <- function(N = 24, M = 24, C = FALSE, lev3 = FALSE, seed = 1, reps = 1, lists = FALSE) {
  set.seed(seed)
  d <- expand.grid(P = seq_len(N), I = seq_len(M), A = if (lev3) 1:3 else 1:2, B = 1:2,
                   C = if (C) 1:2 else 1, r = seq_len(reps))
  if (lists)                       # an item in one of the four cells per participant
    d <- d[(d$P + d$I) %% 4 == (d$A - 1) * 2 + d$B - 1, ]
  d$G <- ifelse(d$P <= N / 2, 1, 2)
  a <- if (lev3) c(-20, 0, 25)[d$A] else 25 * h[d$A]
  b <- 60 * h[d$B]; g <- 40 * h[d$G]
  u <- function(n, s) rnorm(n, 0, s)
  d$y <- 600 + a + b + g + 15 * h[d$B] * h[d$G] + 20 * h[pmin(d$A, 2)] * h[d$B] +
    u(N, 80)[d$P] + u(N, 25)[d$P] * h[pmin(d$A, 2)] + u(N, 20)[d$P] * h[d$B] +
    u(M, 30)[d$I] + u(M, 15)[d$I] * h[pmin(d$A, 2)] + rnorm(nrow(d), 0, 110)
  lp <- .8 + .5 * (a + b + g) / 40 + (u(N, .5)[d$P]) + u(M, .3)[d$I]
  d$acc <- rbinom(nrow(d), 1, plogis(lp))
  d$ord <- factor(cut(lp + rlogis(nrow(d)), c(-Inf, 0, 1, 2, Inf), labels = FALSE), ordered = TRUE)
  for (f in c("P", "I", "A", "B", "C", "G")) d[[f]] <- factor(d[[f]])
  for (f in c("A", "B", "C", "G")) if (nlevels(d[[f]]) == 2) {
    contrasts(d[[f]]) <- matrix(h, 2, dimnames = list(NULL, "1"))
    d[[tolower(paste0(f, "n"))]] <- h[as.integer(d[[f]])]
  } else if (nlevels(d[[f]]) == 3) contrasts(d[[f]]) <- contr.sum(3)
  d
}
lm_ <- function(f, d) q(lme4::lmer(f, d, control = ctl))
## cases that point 6 of the header changes (26 Dec 2026, decision of the author)
changed <- c("2x2 within, no slopes (moments)", "2x2x2 within, additive third factor", "2x2 within, slopes P and I",
  "2x2 within, no items, 5 repetitions", "A within x G between", "G between, B within x A within (2x2x2)", "3x2 within, pairwise",
  "Latin square lists (items counterbalanced)", "item seen repeatedly per cell",
  "binomial, probability, 2x2 within", "binomial, probability, A x G", "binomial, probability, 3x2")
full <- function(o) names(Filter(function(i) !isTRUE(i$flags$p_missing), o$info))   # terms with their own slope
cases <- list(
  "2x2 within, slopes P and I" = function() { d <- mk(); list(lm_(y ~ A * B + (1 + an + bn | P) + (1 + an | I), d), d) },
  "2x2 within, no slopes (moments)" = function() { d <- mk(seed = 2); list(lm_(y ~ A * B + (1 | P) + (1 | I), d), d) },
  "2x2 within, no items, 5 repetitions" = function() { d <- mk(M = 5, seed = 3); list(lm_(y ~ A * B + (1 + an | P), d), d) },
  "A within x G between" = function() { d <- mk(seed = 4); list(lm_(y ~ A * G + (1 + an | P) + (1 | I), d), d) },
  "G between, B within x A within (2x2x2)" = function() { d <- mk(seed = 5); list(lm_(y ~ A * B * G + (1 + an + bn || P) + (1 | I), d), d) },
  "2x2x2 within, additive third factor" = function() { d <- mk(M = 10, C = TRUE, seed = 6); list(lm_(y ~ A * B + C + (1 + an | P) + (1 | I), d), d) },
  "3x2 within, pairwise" = function() { d <- mk(lev3 = TRUE, seed = 7); list(lm_(y ~ A * B + (1 + bn | P) + (1 | I), d), d) },
  "Latin square lists (items counterbalanced)" = function() { d <- mk(lists = TRUE, seed = 8); list(lm_(y ~ A * B + (1 + an | P) + (1 | I), d), d) },
  "item seen repeatedly per cell" = function() { d <- mk(M = 12, reps = 2, seed = 9); list(lm_(y ~ A * B + (1 + an | P) + (1 | I), d), d) },
  "one factor within, unequal trials" = function() { d <- mk(seed = 10); d <- d[!(d$A == 2 & as.integer(d$I) %% 3 == as.integer(d$P) %% 3), ]
    list(lm_(y ~ A + (1 + an | P) + (1 | I), d), d) },
  "one factor between, unequal groups" = function() { d <- mk(seed = 11); d <- d[!(as.integer(d$P) %in% 1:5), ]; d$P <- droplevels(d$P)
    list(lm_(y ~ G + (1 | P) + (1 | I), d), d) },
  "one factor, participants with a missing cell" = function() { d <- mk(seed = 12); d <- d[!(d$A == 2 & as.integer(d$P) %in% 1:4), ]
    list(lm_(y ~ A + (1 + an | P) + (1 | I), d), d) },
  "binomial, probability, 2x2 within" = function() { d <- mk(seed = 13); list(q(glmer(acc ~ A * B + (1 + an || P) + (1 | I), d, family = binomial, nAGQ = 0)), d) },
  "binomial, probability, A x G" = function() { d <- mk(seed = 14); list(q(glmer(acc ~ A * G + (1 + an || P) + (1 | I), d, family = binomial, nAGQ = 0)), d) },
  "binomial, log odds, 3x2" = function() { d <- mk(lev3 = TRUE, seed = 15); list(q(glmer(acc ~ A * B + (1 + bn || P) + (1 | I), d, family = binomial, nAGQ = 0)), d, scale = "logodds") },
  "binomial, probability, 3x2" = function() { d <- mk(lev3 = TRUE, seed = 16); list(q(glmer(acc ~ A * B + (1 | P), d, family = binomial, nAGQ = 0)), d) },
  "clmm, 2x2 within" = function() { d <- mk(M = 8, seed = 17); list(q(clmm(ord ~ A * B + (1 | P) + (1 | I), data = d)), d) })

## ---- comparison --------------------------------------------------------------
num <- function(o20, o21, sub = FALSE) {
  if (sub) {                         # only terms whose participants' variation is in the model
    k <- full(o20); cut <- function(o) { o$effect_sizes <- o$effect_sizes[o$effect_sizes$term %in% k, ]; o$parts <- o$parts[k]
      if (!is.null(o$contrasts)) { o$contrasts <- o$contrasts[!grepl("estimated from the data", o$contrasts$note), ]; if (!nrow(o$contrasts)) o$contrasts <- NULL }
      o$plan <- NULL; o }
    if (!is.null(o20$contrasts)) o21$contrasts <- o21$contrasts[!grepl("estimated from the data", o20$contrasts$note), ]
    o20 <- cut(o20); o21 <- cut(o21) }
  dev <- 0; bad <- character(0)
  cmp <- function(a, b, what) {
    na <- is.na(a) != is.na(b)
    if (any(na)) bad <<- c(bad, paste0(what, ": NA pattern (", sum(na), ")"))
    k <- is.finite(a) & is.finite(b)
    if (any(k)) { x <- max(abs(a[k] - b[k]) / pmax(1, abs(a[k]))); dev <<- max(dev, x)
      if (x > 1e-8) bad <<- c(bad, paste0(what, ": ", signif(x, 2))) }
  }
  E <- o20$effect_sizes; e <- o21$effect_sizes
  stopifnot(identical(E$term, e$term), identical(E$coefficient, e$coefficient))
  multi <- is.na(E$r) & is.finite(E$R2)            # terms with more than 1 df: new intervals
  for (v in c("R2", "r", "d", "p", "wald_ratio")) cmp(E[[v]][!multi | v %in% c("R2", "p")], e[[v]][!multi | v %in% c("R2", "p")], v)
  for (v in c("ci_low", "ci_high")) cmp(E[[v]][!multi], e[[v]][!multi], v)
  if (!identical(E$d_as, e$d_as)) bad <- c(bad, "d_as")
  if (!is.null(o20$contrasts)) for (v in names(o20$contrasts)) if (is.numeric(o20$contrasts[[v]]))
    cmp(o20$contrasts[[v]], o21$contrasts[[v]], paste0("contrasts$", v))
  for (t in names(o20$parts)) cmp(o20$parts[[t]], o21$parts[[t]][names(o20$parts[[t]])], paste0("parts ", t))
  P <- o20$plan; p <- o21$plan
  if (!is.null(P)) { k <- match(P$effect, p$effect)
    if (anyNA(k)) bad <- c(bad, "plan: rows missing") else
      for (v in names(P)) if (is.numeric(P[[v]])) cmp(P[[v]], p[[v]][k], paste0("plan$", v)) }
  list(dev = dev, bad = bad)
}
ok <- TRUE; res <- list()
for (nm in names(cases)) {
  x <- cases[[nm]](); sc <- if (is.null(x$scale)) "probability" else x$scale
  run <- function(v) q(v$lme_eff_sizes(x[[1]], id = "P", data = x[[2]], html = FALSE, quiet = TRUE, scale = sc))
  a <- run(v20); b <- run(v21); r <- num(a, b); lab <- "all numbers"
  if (length(r$bad) && nm %in% changed && a$family == "gaussian") { r <- num(a, b, TRUE); lab <- "terms with a slope" }
  if (length(r$bad) && nm %in% changed && a$family == "binomial") {   # intervals (and sign) on the probability scale differ
    for (z in c("a", "b")) { o <- get(z); o$effect_sizes[c("ci_low", "ci_high", "wald_ratio")] <- NA; o$plan <- NULL
      if (!is.null(o$contrasts)) o$contrasts[c("ci_low", "ci_high", "wald_ratio")] <- NA; assign(z, o) }
    r <- num(a, b); lab <- "all but intervals"
    if (nm == "binomial, probability, A x G") {     # G leaves the pools of A: compare G only
      for (z in c("a", "b")) { o <- get(z); o$effect_sizes <- o$effect_sizes[o$effect_sizes$term == "G", ]; o$parts <- o$parts["G"]; assign(z, o) }
      r <- num(a, b); lab <- "between factor" } }
  nt <- sum(!vapply(a$info, function(i) isTRUE(i$flags$p_missing), TRUE)); if (lab == "terms with a slope" && nt == 0) lab <- "(no such term)"
  cat(sprintf("%-46s %-19s largest deviation %8.1e  %s\n", nm, lab, r$dev, if (length(r$bad)) paste("DIFFERENT:", paste(r$bad, collapse = "; ")) else "same"))
  ok <- ok && !length(r$bad)
  res[[nm]] <- data.frame(case = nm, compared = lab, largest_deviation = r$dev, same = !length(r$bad))
}
dir.create("R/dev/out", showWarnings = FALSE)
write.csv(do.call(rbind, res), "R/dev/out/test_balanced.csv", row.names = FALSE)
cat(if (ok) "ALL THE SAME\n" else "NOT ALL THE SAME\n")
