## test_2.3.R: 2.3 against 2.1, and the changes 7-9 of the header. Run from the root: Rscript R/dev/test_2.3.R
src <- readLines("R/dev/test_balanced.R"); a <- grep("^v20 <- new.env", src); src[a] <- "v20 <- new.env(); v21 <- new.env()"
src <- sub('sys.source("R/lme_eff_sizes.R", v20); sys.source("R/dev/lme_eff_sizes_2.1.R", v21)', 'sys.source("R/dev/lme_eff_sizes_2.1.R", v20); sys.source("R/dev/lme_eff_sizes_2.3.R", v21)', src, fixed = TRUE)
eval(parse(text = src[seq_len(grep("^num <- function", src) - 1L)]))
ok <- function(what, x) cat(sprintf("%-88s %s\n", what, if (isTRUE(x)) "ok" else "FAILED"))
run <- function(v, f, d, ...) q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, ...))
mx <- 0; con <- 0; nn <- 0
for (nm in names(cases)) { x <- cases[[nm]](); a <- run(v20, x[[1]], x[[2]]); b <- run(v21, x[[1]], x[[2]])
  for (w in c("effect_sizes", "contrasts")) if (!is.null(a[[w]])) { for (k in c("r", "R2", "d", "p", "R2_adj")) mx <- max(mx, abs(a[[w]][[k]] - b[[w]][[k]]), na.rm = TRUE)
    stopifnot(identical(is.na(a[[w]]$r), is.na(b[[w]]$r)))
    s <- b[[w]][is.finite(b[[w]]$r) & is.finite(b[[w]]$ci_low), ]; if (any(s$ci_low >= s$r | s$ci_high <= s$r)) stop("interval without r"); ex <- s$ci_low > 0 | s$ci_high < 0; nn <- nn + nrow(s); con <- con + sum(ex & s$p > .05) } }
ok(paste0("17 designs: r, R2, d, p, R2_adj as in 2.1 (largest difference ", signif(mx, 2), ")"), mx < 1e-8)
ok(paste0("no interval excludes 0 while p > .05 (", con, " of ", nn, " intervals)"), con == 0)
## empty cells: the rule depends on the design only
mk0 <- function(a, i, B = c(0, 5, 10)) { set.seed(i); d <- expand.grid(P = 1:30, A = h, B = 1:3, r = 1:10); d <- d[!(d$A > 0 & d$B == 3), ]
  d$y <- 600 + a * d$A + B[d$B] + rnorm(30, 0, 60)[d$P] + rnorm(nrow(d), 0, 100); d$P <- factor(d$P); d$B <- factor(d$B); contrasts(d$B) <- contr.sum(3); d }
z <- sapply(c(0, 20, 60, 150), function(a) mean(sapply(1:20, function(i) { d <- mk0(a, i); e <- run(v21, q(lme4::lmer(y ~ A * B + (1 | P), d)), d, plan = FALSE)$effect_sizes; is.na(e$r[e$term == "A" & e$coefficient == "C3"]) })))
ok(paste("empty cell, not estimable: r left out, whatever the size of the effect:", paste(z, collapse = " ")), all(z == 1))
d <- mk0(20, 1); o <- run(v21, q(lme4::lmer(y ~ A * B + (1 | P), d)), d); ct <- o$contrasts
ok("   simple effects of A at B = 1 and 2 (no other factor) are given", all(is.finite(ct$r[grepl("^A: .*at B = [12]", ct$contrast) & ct$coefficient == "C3"])))
ok("   pairwise comparison B: 2 - 1 (A balanced) given, B: 3 - 1 not", is.finite(ct$r[ct$contrast == "B: 2 - 1" & ct$coefficient == "C3"]) && is.na(ct$r[ct$contrast == "B: 3 - 1" & ct$coefficient == "C3"]))
o <- run(v21, q(lme4::lmer(y ~ A + B + (1 | P), d)), d); ok("   additive model: r given, difference = coefficient", all(is.finite(o$effect_sizes$r[o$effect_sizes$term == "A" & o$effect_sizes$coefficient == "C3"])))
## reports, bootstrap counter, clmm
d <- cases[[1]]()[[2]]; d3 <- expand.grid(P = 1:20, A = 1:3, r = 1:8); set.seed(1); d3$y <- c(0, 20, 40)[d3$A] + rnorm(20, 0, 50)[d3$P] + rnorm(nrow(d3), 0, 80); d3$P <- factor(d3$P); d3$A <- factor(d3$A); contrasts(d3$A) <- contr.sum(3)
f3 <- q(lme4::lmer(y ~ A + (1 | P), d3)); tm <- tempfile(); q(v21$lme_eff_sizes(f3, id = "P", data = d3, html = tm, quiet = TRUE))
x <- paste(readLines(paste0(tm, "_expert.html"), warn = FALSE), collapse = "\n"); x <- sub("</script>.*", "", sub(".*<script type='application/json' id='lme_eff_sizes'>", "", x))
ok("expert report without items: valid JSON", jsonlite::validate(x)[1])
ok("bootstrap, first term 2 df: 0 failed", grepl(" 0 failed", run(v21, f3, d3, ci_method = "boot", nsim = 25)$caveats[1]))
x <- cases[["clmm, 2x2 within"]](); o <- run(v21, x[[1]], x[[2]]); ok("clmm: no advice to bootstrap", !any(grepl("bootstrap|\"boot\"", c(o$caveats, v21$.es2_plain_warnings(o)))))
## missing slopes: note, unchanged p, wider interval; slope in the model: nothing changes
x <- cases[["2x2 within, no slopes (moments)"]](); o <- run(v21, x[[1]], x[[2]]); w <- vapply(o$info, function(i) isTRUE(i$flags$ci_wide), TRUE)
ok(paste("no slope: note for the widened terms:", paste(names(w)[w], collapse = ", ")), any(w) && all(vapply(names(w)[w], function(t) any(grepl("trust the interval more than p", o$notes[[t]])), TRUE)) && any(grepl("Trust the interval more", v21$.es2_plain_warnings(o))))
x <- cases[["2x2 within, slopes P and I"]](); o <- run(v21, x[[1]], x[[2]]); a <- o$parts$A
ok("slope of participants and items in the model: df of the interval = df of the test", is.na(a[["add_p"]]) && is.na(a[["add_i"]]) && with(o$effect_sizes[o$effect_sizes$term == "A", ], all(df == ci_df)))
tm <- tempfile(); x <- cases[["binomial, probability, 3x2"]](); q(v21$lme_eff_sizes(x[[1]], id = "P", data = x[[2]], html = tm, quiet = TRUE)); ok("reports, binomial, terms with 2 df without slope", all(file.size(paste0(tm, c("_report.html", "_expert.html"))) > 5000))
d0 <- expand.grid(r = 1:20, A = h, P = 1:20); d0$y <- as.integer(d0$r <= 12 + d0$P %% 5); d0$P <- factor(d0$P)
o <- tryCatch(run(v21, q(glmer(y ~ A + (1 | P), d0, family = binomial)), d0), error = function(e) NULL); e <- o$effect_sizes[o$effect_sizes$coefficient == "C4", ]
ok("binomial effect of exactly 0: no error, interval around 0", !is.null(o) && abs(e$r) < 1e-6 && e$ci_low < 0 && e$ci_high > 0)
x <- cases[["2x2 within, no slopes (moments)"]](); o <- run(v21, x[[1]], x[[2]]); e <- o$effect_sizes[o$effect_sizes$term == "A", ]
ok("p_ci: one value per term, larger than p without slope", max(abs(diff(e$p_ci[3:4]))) < 1e-10 && all(e$p_ci[3:4] >= e$p[3:4]))
x <- cases[["2x2 within, slopes P and I"]](); o <- run(v21, x[[1]], x[[2]]); ok("p_ci = p with the slopes in the model", { e <- o$effect_sizes[o$effect_sizes$term == "A", ]; all(e$p_ci == e$p) })
