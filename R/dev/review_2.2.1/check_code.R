## check_code.R: is 2.2.1 (other agent) sound? Run from the root of the repository.
suppressPackageStartupMessages({ library(lme4); library(lmerTest); library(ordinal) })
v1 <- new.env(); v2 <- new.env(); sys.source("R/dev/lme_eff_sizes_2.1.R", v1)
sys.source("R/dev/review_2.2.1/lme_eff_sizes_2.2.1.R", v2)
q <- function(x) suppressMessages(suppressWarnings(x)); h <- c(-.5, .5)
run <- function(v, f, d, ...) q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, ...))
set.seed(1); d <- expand.grid(P = 1:24, I = 1:12, A = 1:3, B = h)
d$y <- 600 + c(0, 15, 30)[d$A] + 30 * d$B + rnorm(24, 0, 60)[d$P] + rnorm(24, 0, 25)[d$P] * d$B + rnorm(12, 0, 20)[d$I] + rnorm(nrow(d), 0, 100)
d$acc <- rbinom(nrow(d), 1, plogis(1 + .4 * d$B + rnorm(24, 0, .5)[d$P])); d$P <- factor(d$P); d$I <- factor(d$I); d$A <- factor(d$A); contrasts(d$A) <- contr.sum(3)
fi <- q(lme4::lmer(y ~ A * B + (1 + B || P) + (1 | I), d)); fn <- q(lme4::lmer(y ~ A * B + (1 + B || P), d))
fb <- q(glmer(acc ~ A * B + (1 | P), d, family = binomial, nAGQ = 0))
cat("1. Numbers of 2.1 and 2.2.1 (largest difference in r, R2, p, limits):\n")
for (f in list(fi, fn, fb)) { a <- run(v1, f, d); b <- run(v2, f, d); nm <- c("r", "R2", "p", "ci_low", "ci_high")
  cat("   ", max(abs(as.matrix(a$effect_sizes[nm]) - as.matrix(b$effect_sizes[nm])), na.rm = TRUE), max(abs(as.matrix(a$contrasts[nm]) - as.matrix(b$contrasts[nm])), na.rm = TRUE), "\n") }
cat("2. JSON of the expert report, model without items / with items: valid?\n")
for (w in c("v1", "v2")) for (f in list(fn, fi)) { tm <- tempfile(); q(get(w)$lme_eff_sizes(f, id = "P", data = d, html = tm, quiet = TRUE))
  x <- paste(readLines(paste0(tm, "_expert.html"), warn = FALSE), collapse = "\n"); x <- sub("</script>.*", "", sub(".*<script type='application/json' id='lme_eff_sizes'>", "", x))
  cat("   ", if (w == "v1") "2.1  " else "2.2.1", jsonlite::validate(x), regmatches(x, regexpr("\"n_items\":.{0,12}", x)), "\n") }
cat("3. Bootstrap, first term has 2 df: number of failed refits reported (20 refits)\n")
for (w in c("v1", "v2")) { o <- run(get(w), fn, d, ci_method = "boot", nsim = 20, plan = FALSE); cat("   ", if (w == "v1") "2.1  " else "2.2.1", regmatches(o$caveats[1], regexpr("[0-9]+ failed", o$caveats[1])), "\n") }
cat("4. clmm: what does 2.2.1 advise, and does it work?\n")
d$o <- factor(cut(.5 * d$B + rnorm(24)[d$P] + rlogis(nrow(d)), c(-Inf, -1, 0, 1, Inf), labels = FALSE), ordered = TRUE)
fc <- q(clmm(o ~ B + (1 | P), data = d)); o <- run(v2, fc, d); cat("   advice:", substr(sub(".*For reported", "For reported", o$caveats[1]), 1, 90), "\n   result:", tryCatch({ run(v2, fc, d, ci_method = "boot"); "ok" }, error = function(e) conditionMessage(e)), "\n")
cat("5. Empty cell, interaction not estimable: the rule for leaving out r depends on the size of the effect itself\n   (same design, same effect of B; 100 data sets each; share of data sets in which r of A is left out)\n")
for (a in c(0, 20, 60, 150)) { x <- sapply(1:100, function(i) { set.seed(i); d <- expand.grid(P = 1:30, A = h, B = 1:3, r = 1:10); d <- d[!(d$A > 0 & d$B == 3 ), ]
  d$y <- 600 + a * d$A + c(0, 5, 10)[d$B] + rnorm(30, 0, 60)[d$P] + rnorm(nrow(d), 0, 100); d$P <- factor(d$P); d$B <- factor(d$B); contrasts(d$B) <- contr.sum(3)
  o <- run(v2, q(lme4::lmer(y ~ A * B + (1 | P), d)), d, plan = FALSE); is.na(o$effect_sizes$r[o$effect_sizes$term == "A" & o$effect_sizes$coefficient == "C3"]) })
  cat(sprintf("   true effect of A = %3d: r left out in %3.0f%%\n", a, 100 * mean(x))) }
