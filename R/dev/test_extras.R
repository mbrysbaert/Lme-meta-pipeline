## test_extras.R -----------------------------------------------------------------
## Test 3: what is new in 2.1 besides the equal weights: planning of mixed
## interactions (against simulated power), models without standard errors,
## empty cells, slope variance 0, terms with more than 1 df, and the reports.
## Run from the root: Rscript R/dev/test_extras.R [nrep]
## -----------------------------------------------------------------------------
suppressPackageStartupMessages({ library(lme4); library(lmerTest); library(ordinal) })
v20 <- new.env(); v <- new.env()
sys.source("R/lme_eff_sizes.R", v20); sys.source("R/dev/lme_eff_sizes_2.1.R", v)
args <- commandArgs(trailingOnly = TRUE); nrep <- if (length(args)) as.integer(args[1]) else 400L
q <- function(x) suppressMessages(suppressWarnings(x)); h <- c(-.5, .5)
ctl <- lmerControl(calc.derivs = FALSE)
run <- function(f, d, ..., e = v) q(e$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, ...))
ok <- function(what, x) cat(sprintf("%-78s %s\n", what, if (isTRUE(x)) "ok" else "FAILED"))

## ---- 1. planning of a mixed interaction: is the power what is promised? --------
gen <- function(N, bAG = 30, n = 20) {
  d <- expand.grid(P = 1:N, A = h, r = 1:n); d$G <- ifelse(d$P <= N / 2, -.5, .5)
  d$y <- 600 + 30 * d$A + 20 * d$G + bAG * d$A * d$G + rnorm(N, 0, 80)[d$P] + rnorm(N, 0, 30)[d$P] * d$A + rnorm(nrow(d), 0, 120)
  d$P <- factor(d$P); d
}
fitm <- function(d) q(lmerTest::lmer(y ~ A * G + (1 + A || P), d, control = ctl))
set.seed(1); d <- gen(400, 30); f <- fitm(d)
pl <- run(f, d)$plan; x <- pl[pl$effect == "interaction A x G", ]
ok("mixed interaction is planned (2.0 skipped it)", nrow(x) == 1 && !any(run(f, d, e = v20)$plan$effect == "interaction A x G"))
## numbers for the true effect: the formula of the function with the true components
pp <- c(e = 30^2 / 16, Wid = 30^2 / 4, Tid = 0, ItW = 0, ItT = 0, K3 = 0, K4 = 120^2 / 20 / 2, K100 = 0, N = 400, M = NA, k = 20, gate = 0)
r0 <- sqrt(pp[["e"]] / (pp[["e"]] + pp[["Wid"]] + pp[["K4"]]))
cd <- list(label = "AxG", type = "interaction", kind = "within", mixed = TRUE, pp = pp, p = 0,
           row = data.frame(coefficient = "C4", r = r0, ci_low = r0 - 1e-9, ci_high = r0 + 1e-9))
N80 <- v$.es2_plan_one(cd, .95, .80, .01, .05, c(.8, .9), NULL, NULL)$N_80
pw <- mean(unlist(parallel::mclapply(seq_len(nrep), function(i) { set.seed(i); f <- fitm(gen(N80, 30))
  coef(summary(f))["A:G", "Pr(>|t|)"] < .05 }, mc.cores = parallel::detectCores())))
cat(sprintf("   N for 80%% power = %d (total over two groups); simulated power = %.3f (se %.3f)\n", N80, pw, sqrt(pw * (1 - pw) / nrep)))
ok("simulated power within 2.5 standard errors of .80", abs(pw - .8) < 2.5 * sqrt(.16 / nrep) + .005)

## ---- 2. clmm without standard errors ----------------------------------------------
set.seed(2); d <- expand.grid(P = 1:20, A = h, r = 1:6)
d$o <- factor(cut(.8 * d$A + rnorm(20)[d$P] + rlogis(nrow(d)), c(-Inf, -1, 0, 1, Inf), labels = FALSE), ordered = TRUE); d$P <- factor(d$P)
f <- q(clmm(o ~ A + (1 | P), data = d, Hess = FALSE))
o <- run(f, d)
ok("clmm without Hessian: runs, p is NA", all(is.na(o$effect_sizes$p)))
ok("   warning in the notes and the caveats", any(grepl("standard error", o$notes$A)) && any(grepl("standard error", o$caveats)))
msg <- character(0); invisible(capture.output(withCallingHandlers(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE),
  message = function(m) { msg <<- c(msg, conditionMessage(m)); invokeRestart("muffleMessage") })))
ok("   message on the console", any(grepl("standard error", msg)))
f <- q(clmm(o ~ A + (1 | P), data = d)); ok("clmm with Hessian: p present, no such warning", { o <- run(f, d); is.finite(o$effect_sizes$p[1]) && !any(grepl("standard error", unlist(o$notes))) })

## ---- 3. empty cells ----------------------------------------------------------------
set.seed(3); d <- expand.grid(P = 1:30, A = h, B = 1:3, r = 1:10); d <- d[!(d$A > 0 & d$B == 3), ]
d$y <- 600 + 40 * d$B + rnorm(30, 0, 60)[d$P] + rnorm(nrow(d), 0, 100); d$P <- factor(d$P); d$B <- factor(d$B); contrasts(d$B) <- contr.sum(3)
f <- q(lme4::lmer(y ~ A + B + (1 | P), d, control = ctl)); a <- run(f, d, e = v20); b <- run(f, d)
ok("empty cell, additive model: difference behind r = coefficient", abs(b$info$A$diff - fixef(f)[["A"]]) < 1e-9)
z <- function(o) o$effect_sizes[o$effect_sizes$term == "A" & o$effect_sizes$coefficient == "C4", ]
cat(sprintf("   true effect 0, p = %.2f: 2.0 r = %.2f [%.2f, %.2f]; 2.1 r = %.2f [%.2f, %.2f]\n", z(b)$p, z(a)$r, z(a)$ci_low, z(a)$ci_high, z(b)$r, z(b)$ci_low, z(b)$ci_high))
k <- which(b$contrasts$contrast == "B: 3 - 2")[1]; L <- c(0, 0, -1, -2)
ok("   pairwise comparison tests the model's contrast", abs(b$contrasts$p[k] - lmerTest::contest(lmerTest::as_lmerModLmerTest(f), L, joint = FALSE)[1, "Pr(>|t|)"]) < 1e-8)
f <- q(lme4::lmer(y ~ A * B + (1 | P), d, control = ctl)); a <- run(f, d, e = v20); b <- run(f, d)
ok("empty cell, interaction not estimable: r as in 2.0, with a warning", max(abs(a$effect_sizes$r - b$effect_sizes$r)[a$effect_sizes$coefficient %in% c("C1", "C3")], na.rm = TRUE) < .02 && any(grepl("cannot estimate all effects", b$caveats)))
d$acc <- rbinom(nrow(d), 1, plogis(as.integer(d$B) - 1.5)); f <- q(glmer(acc ~ A + B + (1 | P), d, family = binomial, nAGQ = 0)); a <- run(f, d, e = v20); b <- run(f, d)
cat(sprintf("   binomial, true effect 0, p = %.2f: 2.0 C3 r = %.2f; 2.1 C3 r = %.2f\n", b$effect_sizes$p[1], a$effect_sizes$r[3], b$effect_sizes$r[3]))

set.seed(4); d <- expand.grid(P = 1:10, I = 1:30, A = h, r = 1:2); d$y <- rnorm(10)[d$P] + rnorm(10)[d$P] * d$A + rnorm(30)[d$I] + rnorm(nrow(d))
d$P <- factor(d$P); d$I <- factor(d$I); b <- run(q(lme4::lmer(y ~ A + (1 + A || P) + (1 | I), d)), d); a <- run(q(lme4::lmer(y ~ A + (1 | I) + (1 + A || P), d)), d, e = v20)
ok("more items than participants with ||: runs, same as 2.0 with the items first", max(abs(a$effect_sizes$r - b$effect_sizes$r), na.rm = TRUE) < 1e-3)

## ---- 4. slope variance 0, adjusted values, more than 1 df, reports ---------------
set.seed(5); d <- expand.grid(P = 1:30, A = 1:3, B = h, r = 1:10)
d$y <- 600 + c(0, 15, 30)[d$A] + 20 * d$B + rnorm(30, 0, 60)[d$P] + rnorm(nrow(d), 0, 100); d$P <- factor(d$P); d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3)
f <- q(lme4::lmer(y ~ A * B + (1 + B || P), d, control = ctl)); o <- run(f, d); e <- o$effect_sizes
k <- e$term == "A" & e$coefficient %in% c("C3", "C4")
ok("three levels: interval for R2, contains R2, not below 0", all(is.finite(e$ci_low[k])) && all(e$ci_low[k] >= 0 & e$ci_low[k] <= e$R2[k] & e$ci_high[k] >= e$R2[k]))
ok("R2_adj between 0 and R2", all(e$R2_adj >= 0 & e$R2_adj <= e$R2 + 1e-12, na.rm = TRUE))
vb <- o$vc$variance[o$vc$group == "P" & o$vc$term == "B"]
cat("   by-participant variance of B:", signif(vb, 3), " flag:", e$flag[e$term == "B" & e$coefficient == "C4"], "\n")
tm <- tempfile(); w <- tryCatch({ suppressMessages(v$lme_eff_sizes(f, id = "P", data = d, html = tm, quiet = TRUE)); TRUE }, error = function(e) conditionMessage(e))
ok("both HTML reports are written", isTRUE(w) && all(file.size(paste0(tm, c("_report.html", "_expert.html"))) > 5000))
dir.create("R/dev/out", showWarnings = FALSE); file.copy(paste0(tm, "_report.html"), "/tmp/es21_report.html", overwrite = TRUE)
options(width = 160); capture.output(v$print.lme_eff_sizes(o)) |> head(48) |> writeLines()
