## Test of optimize_lme on one analysis and one arm (docs/optimize_lme_test.md).
## Usage: Rscript scripts/optimize_lme/run_one.R <study dir> <arm> <function file> <output.json>
## Arms: raw     = the pipeline's own trials and DV, gaussian, no trimming (accuracy: 0/1, and in the same call the binomial model)
##       inverse = the same for -1000/RT
##       default = as a user would call it: all trials incl. errors, automatic trimming and family (RT analyses only)
## The workflow sends the output of this script to the file in CONSOLE_LOG (written line by line, so it survives a killed run).
## Lines with participant ids (accuracy warnings) are never kept: the repository and its artifacts are public.
## Nothing in studies/ is changed. The output is written in steps, so a killed run leaves its last stage behind.
a <- commandArgs(TRUE); dir <- a[1]; arm <- a[2]; fun <- a[3]; out <- a[4]
suppressMessages(source("R/run_experiment.R"))
suppressMessages(source(fun))
id <- basename(dir)
base <- list(study = id, arm = arm, function_sha = substr(digest::digest(file = fun, algo = "sha256"), 1, 12))
put <- function(models, focal = list()) jsonlite::write_json(list(models = models, focal = focal), out, auto_unbox = TRUE, digits = 10, na = "null", null = "null")
put(list(c(base, status = "killed while reading the data")))
limit <- function(expr, min = 25) { setTimeLimit(elapsed = 60 * min, transient = TRUE); on.exit(setTimeLimit()); expr }
quietly <- function(expr) tryCatch(suppressMessages(suppressWarnings(expr)), error = function(e) { setTimeLimit(); structure(list(msg = conditionMessage(e)), class = "failed") })
failed <- function(x) inherits(x, "failed")

## default arm: no exclusions of ours, error trials and trials without RT stay in the data
## (the participants that the pipeline removes for low accuracy are removed here too, so that the trials can be the same)
if (arm == "default") { ref <- run_experiment(dir, mode = "dry")$data; apply_exclusions <- function(d, spec, acc_all = NULL) list(data = d, log = list()) }
dry <- run_experiment(dir, mode = "dry")
if (!identical(dry$status, "ok")) { put(list(c(base, status = "data error", message = substr(dry$error, 1, 400)))); quit(status = 0) }
d <- dry$data; spec <- dry$spec; fn <- dry$factors; info <- jsonlite::read_json(file.path(dir, "run_info.json"))
item <- if ("item" %in% names(d)) "item" else ""
cv <- vapply(spec$covariates %||% list(), function(z) z$name, "")
if (arm == "inverse") { d$dv_inv <- -1000 / d$dv }
dv <- if (arm == "inverse") "dv_inv" else "dv"
if (arm == "default") { d <- d[d$participant %in% unique(ref$participant), ]; d$participant <- droplevels(d$participant)
  if (nzchar(item)) d$item <- droplevels(d$item); d$RT <- d$dv; dv <- "RT" }   # the column title a user would have
is_acc <- identical(spec$dv_type, "accuracy")
dat <- d[c("participant", if (nzchar(item)) item, fn, cv, dv, if (arm == "default" && "accuracy" %in% names(d)) "accuracy")]
if (is_acc) dat$correct01 <- dat$dv
base <- c(base, dv_type = spec$dv_type, n_rows = nrow(d))
put(list(c(base, status = "killed or time limit inside optimize_lme")))

## ---- the call ---------------------------------------------------------------
arg <- list(quote(dat), col_part = "participant", col_item = item, col_dv = dv, factors = fn,
            covariates = if (length(cv)) cv else character(0), cov_cross = FALSE, confirm_call = FALSE,
            bayes_arbiter = FALSE, log_runtime = FALSE, show_progress = FALSE, fit_timeout_min = 20)
if (identical(spec$random_start, "no_item_slopes") && "item_slopes" %in% names(formals(optimize_lme))) arg$item_slopes <- FALSE   # as the pipeline
arg <- c(arg, if (arm == "default") c(list(col_acc = if ("accuracy" %in% names(dat)) "accuracy" else ""),
  ## five analyses with other base limits (e.g. 100 ms): the pipeline's limits are passed on
  if ((spec$exclusions$rt_min %||% 200) != 200 || (spec$exclusions$rt_max %||% 3000) != 3000)
    list(dv_min = info$exclusions$rt_min_used, dv_max = info$exclusions$rt_max_used)) else
  list(col_acc = if (is_acc) "correct01" else "", keep_correct = FALSE, dv_min = NA, dv_max = NA, outlier_rule = "none",
       family_choice = "gaussian", acc_max_error_rate = 0, accuracy_analysis = TRUE, gaussian_companion = "none"))
wd <- getwd(); tmp <- tempfile(); dir.create(tmp); setwd(tmp)
warn <- character(0); where <- character(0); t0 <- Sys.time()
live <- Sys.getenv("CONSOLE_LOG")
if (!nzchar(live)) { con <- file("console.txt", "w"); sink(con) }
call_it <- function(arg) tryCatch(withCallingHandlers(suppressMessages(do.call(optimize_lme, arg)),
    warning = function(w) { warn <<- c(warn, conditionMessage(w)); invokeRestart("muffleWarning") },
    error = function(e) where <<- vapply(sys.calls(), function(z) paste(deparse(z[[1]])[1], collapse = ""), "")),
  error = function(e) structure(list(msg = conditionMessage(e)), class = "failed"))
res <- call_it(arg); retry <- ""
## a factor between the 90% and 10% limits is refused; recorded, then tried again with one limit of 50%, so the fitting is tested too
if (failed(res) && grepl("is ambiguous", res$msg)) { retry <- substr(res$msg, 1, 200); res <- call_it(c(arg, pair_hi = 0.5, pair_lo = 0.5)) }
setTimeLimit(); if (!nzchar(live)) { while (sink.number()) sink(); close(con) }; sec <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
if (nzchar(live)) Sys.sleep(2)   # the last lines pass through grep
log <- readLines(if (nzchar(live)) live else "console.txt", warn = FALSE); log <- log[!grepl("participant\\(s\\)", log)]; fl <- list.files(".")
setwd(wd)
if (!nzchar(live)) writeLines(log, sub("json$", "log", out))
sc <- grep("^Verification:", log, value = TRUE)
note <- unique(grep("NOTE: .*(failed|singular|non-PD|non-positive)|WARNING", log, value = TRUE))
base <- c(base, list(refused_first = retry, seconds = round(sec), n_warnings = length(warn), warnings = substr(paste(utils::head(unique(warn), 3), collapse = " | "), 1, 300),
  self_checks = if (length(sc)) sub("^Verification: (.*) self.*", "\\1", sc[1]) else "", failed_checks = substr(paste(trimws(grep("CHECK\\]", log, value = TRUE)), collapse = " | "), 1, 400),
  stopped_fits = substr(paste(unique(trimws(sub("^ *\\[[0-9:]+\\] *", "", grep("was stopped|stopped at the overall|not started: |Wald tests are reported|second start gave", log, value = TRUE)))), collapse = " | "), 1, 500),
  html = any(grepl("report\\.html$", fl)),
  technical = any(grepl("technical\\.txt$", fl)), notes = substr(paste(trimws(utils::head(note, 4)), collapse = " | "), 1, 500)))
if (failed(res)) {
  refused <- grepl("is ambiguous|fewer than 2 levels|CONTINUOUS variable|trial\\(s\\)|at least 1 factor|No column looks like", res$msg)
  put(list(c(base, status = if (refused) "refused the design" else "error", message = substr(res$msg, 1, 400),
             where = paste(utils::tail(unique(where[!grepl("^(tryCatch|try|doTry|withCalling|suppress|do\\.call|\\.handle|h\\(|function|value)", where)]), 4), collapse = " < "))))
  quit(status = 0)
}
put(list(c(base, status = "killed or time limit in the comparison")))

## ---- comparison with the pipeline ---------------------------------------------
key <- function(t) paste(sort(strsplit(t, ":", fixed = TRUE)[[1]]), collapse = ":")
focal <- vapply(spec$focal, function(f) f$term, "")
## per term: estimate, SE (one-df terms) and p; gaussian: F test, Satterthwaite df on the REML fit; else Wald chi-square
tests <- function(fit, data, binom) {
  tl <- labels(stats::terms(lme4::nobars(stats::formula(fit))))
  full <- stats::model.matrix(lme4::nobars(stats::formula(fit))[-2], data); as0 <- attr(full, "assign"); names(as0) <- colnames(full)
  b <- lme4::fixef(fit); V <- as.matrix(stats::vcov(fit)); an <- NULL; df <- "Wald"
  if (binom && inherits(fit, "glmerMod")) {   # the numerical Hessian can fail (SEs near 0): then the SEs without it
    V0 <- as.matrix(stats::vcov(fit, use.hessian = FALSE)); r <- sqrt(diag(V) / diag(V0))
    if (!all(is.finite(r)) || any(r < .5)) { V <- V0; df <- "Wald, no Hessian" } }
  if (!binom) {
    m <- quietly(limit(lmerTest::lmer(stats::formula(fit), data = data, REML = TRUE,
           control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5), calc.derivs = FALSE))))
    if (!failed(m)) { b <- lme4::fixef(m); V <- as.matrix(stats::vcov(m))
      an <- quietly(limit(as.data.frame(stats::anova(m, type = 3, ddf = "Satterthwaite")))); if (failed(an)) an <- NULL else df <- "Satterthwaite" }
  }
  r <- lapply(focal, function(f) {
    j <- which(vapply(tl, key, "") == key(f)); nm <- intersect(names(as0)[as0 == j], names(b))
    want <- sum(as0 == j)
    if (!length(nm)) return(list(est = NA, se = NA, p = NA, df = "not estimable"))
    W <- tryCatch(as.numeric(t(b[nm]) %*% solve(V[nm, nm, drop = FALSE], b[nm])), error = function(e) NA)
    p <- if (!is.null(an) && tl[j] %in% rownames(an)) an[tl[j], "Pr(>F)"] else stats::pchisq(W, length(nm), lower.tail = FALSE)
    list(est = if (want == 1) unname(b[nm]) else NA, se = if (want == 1) sqrt(V[nm, nm]) else NA, p = p, df = if (length(nm) < want) "part of the term not estimable" else df)
  })
  stats::setNames(r, focal)
}
refit <- function(fo, data, binom, deriv) quietly(limit(if (binom)
    lme4::glmer(fo, data = data, family = stats::binomial(), control = lme4::glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5), calc.derivs = deriv)) else
    lme4::lmer(fo, data = data, REML = FALSE, control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5), calc.derivs = deriv))))
re_txt <- function(f) gsub(" +", " ", paste(vapply(lme4::findbars(f), function(z) paste0("(", paste(deparse(z, 500), collapse = ""), ")"), ""), collapse = " + "))
sum_co <- function(k) (-1)^k   # contr.sum / 2 (+.5, -.5) against our (-.5, +.5): the sign of a k-way term

## a random intercept with variance 0 makes a model singular but changes nothing in the tests; a slope or correlation does
cause <- function(fit) { if (!inherits(fit, "merMod") || !lme4::isSingular(fit)) return("")
  vc <- as.data.frame(lme4::VarCorr(fit)); z <- vc[is.na(vc$var2) & vc$grp != "Residual" & vc$sdcor < 1e-4 * max(stats::sigma(fit), 1e-8), ]
  if (nrow(z) && all(z$var1 == "(Intercept)") && !any(abs(vc$sdcor[!is.na(vc$var2)]) > .995, na.rm = TRUE)) "only a random intercept at 0" else "slope or correlation" }

compare <- function(fit, binom, re_terms, plog, singular, ours) {
  mod <- c(base, list(model = if (binom) "binomial" else if (arm == "default") "default family" else "gaussian",
    n_used = stats::nobs(fit), engine = class(fit)[1], re_optimize = re_txt(stats::formula(fit)), prune_steps = sum(grepl("^(Split|Dropped)", plog)),
    prune_log = substr(paste(plog, collapse = " | "), 1, 600), singular = isTRUE(singular), singular_cause = cause(fit),
    fallback = (if (binom) res$m2$fallback_acc else res$m2$fallback_rt) %||% "", separation = if (binom) res$m2$acc_separation %||% "" else "", acc_start = if (binom) substr(res$m2$acc_start_note %||% "", 1, 200) else ""))
  data <- if (inherits(fit, "glmmTMB")) fit$frame else if (binom) stats::model.frame(fit) else res$m1$data
  for (f in fn) if (!is.null(res$m1$data[[f]])) stats::contrasts(data[[f]]) <- stats::contrasts(res$m1$data[[f]])
  ll <- as.numeric(stats::logLik(fit)); mod$logLik <- ll; mod$npar <- attr(stats::logLik(fit), "df")
  ## same formula from scratch with another optimizer and derivatives: was the optimum reached?
  rf <- refit(stats::formula(fit), data, binom, TRUE)
  if (failed(rf)) { mod$check_refit <- substr(rf$msg, 1, 200); if (inherits(fit, "glmmTMB")) return(list(c(mod, status = "no lme4 model"), list())); rf <- fit } else {
    mod$ll_missed <- as.numeric(stats::logLik(rf)) - ll
    mod$check_refit <- paste(rf@optinfo$conv$lme4$messages, collapse = " | ")
    ## SEs that the function returns against those of the check refit: the ratio farthest from 1
    se <- function(m) { v <- stats::vcov(m); sqrt(diag(as.matrix(if (is.list(v)) v$cond else v))) }
    q <- tryCatch(suppressWarnings(se(fit) / se(rf)), error = function(e) NA)
    mod$se_returned <- if (all(is.finite(q))) unname(q[which.max(abs(log(q)))]) else NA }
  to <- quietly(tests(rf, data, binom)); if (failed(to)) mod$test_error <- to$msg
  slope <- function(txt, f) { parts <- strsplit(f, ":", fixed = TRUE)[[1]]
    any(vapply(re_terms, function(t) t$group == "participant" && any(vapply(t$slopes, key, "") == key(f)), TRUE)) }
  foc <- list(); so <- NULL
  if (!is.null(ours)) {
    mod$re_pipeline <- re_txt(ours$fo); mod$pipeline_converged <- ours$ok
    of <- refit(ours$fo, d, binom, binom)   # binomial: derivatives as in the refit of the function's model, else other SEs
    if (failed(of)) mod$pipeline_refit <- substr(of$msg, 1, 200) else {
      l2 <- stats::logLik(of); mod$ll_pipeline <- as.numeric(l2); mod$npar_pipeline <- attr(l2, "df"); mod$same_n <- stats::nobs(of) == stats::nobs(fit)
      so <- quietly(tests(of, d, binom)); if (failed(so)) { mod$test_error <- so$msg; so <- NULL } }
  }
  st <- if (file.exists(file.path(dir, "results.csv"))) utils::read.csv(file.path(dir, "results.csv")) else NULL
  if (!failed(to)) foc <- lapply(focal, function(f) {
    k <- length(strsplit(f, ":", fixed = TRUE)[[1]]); o <- to[[f]]; s <- so[[f]]
    sp <- function(an) { z <- st$p[vapply(as.character(st$term), key, "") == key(f) & an(st$analysis)]; if (length(z)) z[1] else NA }
    within <- all(strsplit(f, ":", fixed = TRUE)[[1]] %in% unlist(dry$within_participants))
    list(study = id, arm = arm, model = mod$model, term = f, within = within,
         est_optimize = o$est * sum_co(k), se_optimize = o$se, p_optimize = o$p, test = o$df,
         est_pipeline = s$est %||% NA, se_pipeline = s$se %||% NA, p_pipeline = s$p %||% NA,
         p_stored = sp(if (binom || arm == "inverse") function(x) x != "gaussian" else function(x) x == "gaussian"),
         p_stored_inverse = if (arm == "default") sp(function(x) grepl("1000", x)) else NA,
         slope_optimize = slope(NULL, f),
         slope_pipeline = if (is.null(ours)) NA else any(grepl(paste0("re_", gsub(":", "_x_", f), "_[0-9]+.*\\| participant"),
                            vapply(lme4::findbars(ours$fo), function(z) paste(deparse(z, 500), collapse = ""), ""))))
  })
  list(c(mod, status = "ok"), foc)
}
ours_of <- function(m, dv) { v <- info$models[[m]]; if (is.null(v) || is.null(v$formula)) return(NULL)
  list(fo = stats::as.formula(v$formula, env = globalenv()), ok = isTRUE(v$converged)) }
M <- list(); FO <- list()
take <- function(x) { M[[length(M) + 1L]] <<- x[[1]]; FO <<- c(FO, x[[2]]) ; put(M, FO) }
safe <- function(expr, model) { x <- tryCatch(suppressWarnings(expr), error = function(e) { setTimeLimit(); list(c(base, list(model = model, status = "comparison failed", message = substr(conditionMessage(e), 1, 300))), list()) }); take(x) }
safe(compare(res$fit1, FALSE, res$m2$re_terms_rt, res$m2$prune_log_rt, res$m2$singular_rt,
             if (arm == "raw") ours_of("gaussian") else if (arm == "inverse") ours_of("route")), "gaussian")
if (arm == "default") { M[[1]]$family <- if (grepl("^\\.dv_logshift", deparse(stats::formula(res$fit1)[[2]]))) "shifted lognormal" else res$m2$family_rt
  M[[1]]$n_pipeline <- nrow(ref); M[[1]]$n_below_shift <- res$m2$shift$n_dropped %||% 0
  M[[1]]$same_n <- isTRUE(M[[1]]$n_used + M[[1]]$n_below_shift == nrow(ref)); M[[1]]$delta <- res$m2$shift$delta %||% NA; M[[1]]$shift_verdict <- res$m2$shift$verdict %||% ""; put(M, FO) }
if (is_acc || (arm == "default" && !is.null(res$fit3))) {
  if (is.null(res$fit3)) take(list(c(base, list(model = "binomial", status = "no accuracy model", message = substr(res$m1$acc_skip_reason %||% "", 1, 300))), list())) else {
    put(c(M, list(c(base, list(model = "binomial", status = "killed or time limit in the comparison")))), FO)
    safe(compare(res$fit3, TRUE, res$m2$re_terms_acc, res$m2$prune_log_acc %||% character(0), if (inherits(res$fit3, "merMod")) lme4::isSingular(res$fit3) else NA, if (is_acc) ours_of("route")), "binomial")
  }
}
