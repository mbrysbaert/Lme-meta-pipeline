## Second pilot of optimize_lme, two unexplained accuracy models (28 Dec). Usage (adhoc.yml): no ids are printed.
## joc307_seq: returned SE 1558 x the check refit. joc500_e1_acc: correlation dropped in v2.0.4, not in v2.0.3.
options(width = 180); P <- c("lmerTest", "pbkrtest", "glmmTMB", "reformulas", "robustbase", "ordinal", "yaml", "jsonlite", "digest")
install.packages(setdiff(P, rownames(installed.packages())), repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
suppressPackageStartupMessages({library(lme4); library(glmmTMB)})
for (p in c("lme4", "glmmTMB", "TMB", "Matrix", "reformulas")) cat(p, as.character(packageVersion(p)), " "); cat(R.version.string, "\n")
suppressMessages(source("R/run_experiment.R"))
load_study <- function(s) { sp <- yaml::read_yaml(file.path("studies", s, "spec.yaml")); f <- file.path("studies", s, sp$data$file); dir.create(dirname(f), FALSE, TRUE)
  utils::download.file(sp$data$url, f, mode = "wb", quiet = TRUE); x <- run_experiment(file.path("studies", s), mode = "dry"); print(x$status); x$data }
hs <- function(f) sqrt(diag(as.matrix(vcov(f, use.hessian = TRUE)))); rx <- function(f) sqrt(diag(as.matrix(vcov(f, use.hessian = FALSE))))
G <- function(fo, d, opt = "bobyqa", start = NULL) suppressWarnings(suppressMessages(glmer(fo, d, binomial, start = start, control = glmerControl(optimizer = opt, optCtrl = if (opt == "bobyqa") list(maxfun = 2e5) else list(), calc.derivs = TRUE))))
cat("\n######## joc307\n"); d <- load_study("joc307_seq"); d$P <- factor(d$Position); contrasts(d$P) <- contr.sum(nlevels(d$P)); d$O <- factor(d$Order); contrasts(d$O) <- contr.sum(2) / 2
print(with(d, tapply(dv, list(O, P), function(x) sprintf("%d/%d", sum(x), length(x)))))
g <- G(dv ~ P * O + (1 | participant), d); m <- glmmTMB(dv ~ P * O + (1 | participant), d, binomial)
print(round(data.frame(b_glmer = fixef(g), b_tmb = fixef(m)$cond, se_hessian = hs(g), se_rx = rx(g), se_tmb = sqrt(diag(vcov(m)$cond))), 3)); cat("logLik", logLik(g), logLik(m), " pdHess", m$sdr$pdHess, " glmer messages:", unlist(g@optinfo$conv$lme4$messages), "\n")
cat("\n######## joc500\n"); d <- load_study("joc500_e1_acc"); d$x <- ifelse(d$Congruency == "congruent", .5, -.5)
cat("errors", sum(d$dv == 0), "of", nrow(d), " people", nlevels(droplevels(factor(d$participant))), "\n"); print(tapply(d$dv, d$Congruency, function(x) c(errors = sum(x == 0), n = length(x))))
e <- tapply(d$dv == 0, list(d$participant, d$Congruency), sum); cat("errors per person, sorted (incongruent / congruent):", paste(e[order(-rowSums(e)), 1], e[order(-rowSums(e)), 2], sep = "/"), "\n")
sh <- function(n, f) { vc <- if (inherits(f, "glmmTMB")) VarCorr(f)$cond else VarCorr(f); k <- vc[[1]]; s <- if (length(vc) > 1) c(attr(vc[[1]], "stddev"), attr(vc[[2]], "stddev")) else attr(k, "stddev")
  b <- if (inherits(f, "glmmTMB")) fixef(f)$cond else fixef(f); se <- if (inherits(f, "glmmTMB")) sqrt(diag(vcov(f)$cond)) else hs(f)
  cat(sprintf("%-34s logLik %.4f  SDs %s  cor %s  b(x) %.3f  SE %.3f%s\n", n, logLik(f), paste(signif(s, 4), collapse = ", "), if (length(vc) == 1 && length(s) > 1) sprintf("%.5f", attr(k, "correlation")[1, 2]) else "-", b[2], se[2], if (inherits(f, "merMod")) sprintf("  SE rx %.3f  singular %s", rx(f)[2], isSingular(f)) else sprintf("  pdHess %s", f$sdr$pdHess))) }
F1 <- dv ~ x + (x | participant); F0 <- dv ~ x + (1 | participant) + (0 + x | participant)
for (o in c("bobyqa", "Nelder_Mead", "nloptwrap")) { sh(paste("glmer correlated,", o), G(F1, d, o)); sh(paste("glmer uncorrelated,", o), G(F0, d, o)) }
sh("glmmTMB correlated", glmmTMB(F1, d, binomial)); sh("glmmTMB uncorrelated", glmmTMB(F0, d, binomial))
for (n in c("full", "noslope")) { r <- if (n == "full") F1 else dv ~ x + (1 | participant); a <- G(r, d); b <- G(update(r, . ~ . - x), d); cat("LRT of x,", n, ": chi2", round(2 * (logLik(a) - logLik(b)), 3), "p", signif(pchisq(2 * as.numeric(logLik(a) - logLik(b)), 1, lower.tail = FALSE), 3), "\n") }
a <- G(F0, d); b <- G(dv ~ 1 + (1 | participant) + (0 + x | participant), d); cat("LRT of x, uncorrelated : chi2", round(2 * (logLik(a) - logLik(b)), 3), "p", signif(pchisq(2 * as.numeric(logLik(a) - logLik(b)), 1, lower.tail = FALSE), 3), "\n")
cat("\noptimize_lme, both versions\n"); system("git fetch -q --depth=60 origin main")
for (v in c("new", "old")) { fn <- if (v == "new") "R/dev/optimize_lme.R" else { h <- tail(system("git log --format=%H -- R/dev/optimize_lme.R", intern = TRUE), 1); system(paste0("git show ", h, ":R/dev/optimize_lme.R > /tmp/old.R")); "/tmp/old.R" }
  en <- new.env(); suppressMessages(sys.source(fn, en)); cat(v, substr(digest::digest(file = fn, algo = "sha256"), 1, 12), "\n"); z <- d[c("participant", "Congruency", "dv")]; z$correct01 <- z$dv; ow <- setwd(tempdir())
  tx <- capture.output(r <- try(suppressWarnings(suppressMessages(en$optimize_lme(z, col_part = "participant", col_item = "", col_dv = "dv", factors = "Congruency", covariates = character(0), confirm_call = FALSE, bayes_arbiter = FALSE, log_runtime = FALSE, show_progress = FALSE, col_acc = "correct01", keep_correct = FALSE, dv_min = NA, dv_max = NA, outlier_rule = "none", family_choice = "gaussian", acc_max_error_rate = 0, accuracy_analysis = TRUE, gaussian_companion = "none", USE_PARALLEL = FALSE, save_model = FALSE))), silent = TRUE)); setwd(ow)
  if (inherits(r, "try-error")) cat(r) else print(formula(r$fit3)); k <- tx[!grepl("participant\\(s\\)", tx)]; cat(paste0("   ", grep("Prun|prun|pin|Split|glmer|singular|start|errors per|CHECK\\]", k, value = TRUE)), sep = "\n")
  if (!inherits(r, "try-error")) { cat("   acc_start:", r$m2$acc_start_note, "\n   log:", paste(r$m2$prune_log_acc, collapse = " | "), "\n"); for (h in c("fit_acc_maximal", "fit_acc_max", "fit_acc_tmb", "fit_acc")) if (!is.null(r$m2[[h]])) cat("  ", h, class(r$m2[[h]])[1], deparse(formula(r$m2[[h]]), 500), as.numeric(logLik(r$m2[[h]])), "\n") } }
