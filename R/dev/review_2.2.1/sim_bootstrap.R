## sim_bootstrap.R: is the bootstrap interval better than the default one in the cases
## for which 2.2.1 recommends it? C4, two levels within participants, 20 trials per
## condition. Default, "t scale" (see sim_flag_interval.R) and bootstrap on the same data.
nrep <- 0L; J0 <- NULL
src <- readLines("R/dev/review_2.2.1/sim_flag_interval.R"); eval(parse(text = src[seq_len(grep("^one <- function", src) - 1L)]))
nb <- 150L; ns <- 99L
cs <- data.frame(N = c(20, 20, 30), k = 20, a = c(0, 30, 0), sW = c(20, 20, .3), bin = c(FALSE, FALSE, TRUE))
f1 <- function(j, i) { cc <- cs[j, ]; set.seed(7e5 * j + i); d <- expand.grid(P = 1:cc$N, A = h, r = 1:cc$k)
  lp <- cc$a * d$A + rnorm(cc$N, 0, if (cc$bin) .6 else 80)[d$P] + rnorm(cc$N, 0, cc$sW)[d$P] * d$A
  d$y <- if (cc$bin) rbinom(nrow(d), 1, plogis(1 + lp)) else 600 + lp + rnorm(nrow(d), 0, 120); d$P <- factor(d$P)
  f <- if (cc$bin) q(glmer(y ~ A + (1 + A || P), d, family = binomial, nAGQ = 0)) else q(lme4::lmer(y ~ A + (1 + A || P), d, control = ctl))
  g <- function(m) { o <- q(v$lme_eff_sizes(f, id = "P", data = d, html = FALSE, quiet = TRUE, plan = FALSE, ci_method = m, nsim = ns)); e <- o$effect_sizes; e[e$coefficient == "C4", ] }
  w <- g("wald"); b <- g("boot"); df <- if (cc$bin) cc$N - 1 else lmerTest::contest(lmerTest::as_lmerModLmerTest(f), c(0, 1), joint = FALSE)[1, "df"]
  n <- new_ci(w$r, w$ci_low, w$ci_high, df); tr <- truth(cc, cc$k)[["r"]]; co <- function(l, u) l <= tr & u >= tr
  data.frame(j = j, flag = w$flag, true = tr, def = co(w$ci_low, w$ci_high), t = co(n[1], n[2]), boot = co(b$ci_low, b$ci_high)) }
G <- expand.grid(i = seq_len(nb), j = seq_len(nrow(cs)))
Z <- parallel::mclapply(seq_len(nrow(G)), function(m) f1(G$j[m], G$i[m]), mc.cores = 2)
ok <- vapply(Z, is.data.frame, TRUE); cat("failed:", sum(!ok), "\n"); if (any(!ok)) print(Z[!ok][[1]]); Z <- do.call(rbind, Z[ok])
Z$flagged <- nzchar(Z$flag)
o1 <- aggregate(cbind(def, t, boot) ~ j, Z, mean); o1 <- cbind(cs[o1$j, c("bin", "N", "a")], true_r = tapply(Z$true, Z$j, mean), o1[-1])
print(o1, row.names = FALSE, digits = 3); o2 <- aggregate(cbind(def, t, boot) ~ flagged + (j > 2), Z, mean); o2$n <- aggregate(def ~ flagged + (j > 2), Z, length)$def; print(o2, digits = 3)
write.csv(o1, "R/dev/review_2.2.1/sim_bootstrap.csv", row.names = FALSE)
