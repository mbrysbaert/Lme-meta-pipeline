## Third step of ol_two_models. Second pilot of optimize_lme, two unexplained accuracy models (28 Dec). Usage (adhoc.yml): no ids are printed.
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
d <- load_study("joc500_e1_acc")
sh <- function(n, f) { vc <- if (inherits(f, "glmmTMB")) VarCorr(f)$cond else VarCorr(f); k <- vc[[1]]; s <- if (length(vc) > 1) c(attr(vc[[1]], "stddev"), attr(vc[[2]], "stddev")) else attr(k, "stddev")
  b <- if (inherits(f, "glmmTMB")) fixef(f)$cond else fixef(f); se <- if (inherits(f, "glmmTMB")) sqrt(diag(vcov(f)$cond)) else hs(f)
  cat(sprintf("%-34s logLik %.4f  SDs %s  cor %s  b(x) %.3f  SE %.3f%s\n", n, logLik(f), paste(signif(s, 4), collapse = ", "), if (length(vc) == 1 && length(s) > 1) sprintf("%.5f", attr(k, "correlation")[1, 2]) else "-", b[2], se[2], if (inherits(f, "merMod")) sprintf("  SE rx %.3f  singular %s", rx(f)[2], isSingular(f)) else sprintf("  pdHess %s", f$sdr$pdHess))) }
cat("cores", parallel::detectCores(), " ", system("grep -m1 'model name' /proc/cpuinfo", intern = TRUE), " BLAS", extSoftVersion()["BLAS"], "\n")
en <- new.env(); suppressMessages(sys.source("R/dev/optimize_lme.R", en))
call1 <- function(z, par, seed) { ow <- setwd(tempdir()); on.exit(setwd(ow)); unlink(list.files(".", "optimize_lme|checkpoint", full.names = TRUE)); z <- z
  capture.output(r <- suppressWarnings(suppressMessages(en$optimize_lme(z, col_part = "participant", col_item = "", col_dv = "dv", factors = "Congruency", covariates = character(0), confirm_call = FALSE, bayes_arbiter = FALSE, log_runtime = FALSE, show_progress = FALSE, col_acc = "correct01", keep_correct = FALSE, dv_min = NA, dv_max = NA, outlier_rule = "none", family_choice = "gaussian", acc_max_error_rate = 0, accuracy_analysis = TRUE, gaussian_companion = "none", USE_PARALLEL = par, cov_cross = FALSE, fit_timeout_min = 20)))) -> tx
  cat("parallel", par, " final:", deparse(formula(r$fit3), 300), "\n"); m <- r$m2$fit_acc_maximal; k <- glmmTMB::VarCorr(m)$cond[[1]]; cat(sprintf("   maximal logLik %.5f cor %.5f pdHess %s\n", logLik(m), attr(k, "correlation")[1, 2], m$sdr$pdHess))
  a <- grep("Pruning the accuracy", tx); cat(paste0("   ", grep("pin|Split|singular|glmer pass|agree|differ", tx[a[1]:length(tx)], value = TRUE)[1:8]), sep = "\n"); invisible(r) }
z <- d[c("participant", "Congruency", "dv")]; z$correct01 <- z$dv
for (i in 1:2) call1(z, "auto"); call1(z, FALSE)
cat("\nother order of the trials\n"); set.seed(1); for (i in 1:3) call1(z[sample(nrow(z)), ], "auto")
cat("\nthe pilot's own script\n"); system("CONSOLE_LOG=/tmp/c.log Rscript scripts/optimize_lme/run_one.R studies/joc500_e1_acc raw R/dev/optimize_lme.R /tmp/o.json > /tmp/c.log 2>&1")
for (m in jsonlite::read_json("/tmp/o.json")$models) cat(m$model, m$status, m$re_optimize, m$logLik, "\n")
l <- readLines("/tmp/c.log"); l <- l[!grepl("participant\\(s\\)", l)]; a <- grep("Pruning the accuracy", l); if (length(a)) cat(grep("pin|Split|singular|glmer|pruning|Drop|NOTE", l[a[1]:length(l)], value = TRUE)[1:25], sep = "\n")
