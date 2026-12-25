## run_experiment.R ------------------------------------------------------------
## Runs the analyses of one experiment from its spec.yaml, following
## docs/protocol.md: standard exclusions, deviation coding, a Gaussian model
## plus a route-specific model where the dependent variable calls for one,
## the fixed random-effects fallback rule, and lme_eff_sizes on each fit.
##
## Usage (from the repository root):
##   source("R/run_experiment.R")
##   run_experiment("studies/<id>")            # skips if nothing changed
##   run_experiment("studies/<id>", force = TRUE)
##
## Writes into the study folder:
##   fit_gaussian.rds, es_gaussian.rds   (always)
##   fit_route.rds, es_route.rds         (accuracy: glmer; ordinal: clmm; rt: lmer on -1000/RT)
##   results.csv                          (focal effects, all coefficients)
##   run_info.json                        (cache key, versions, exclusions,
##                                         random structure used, flags)
## -----------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(lme4)
  library(yaml)
  library(jsonlite)
  library(digest)
})

RUNNER_VERSION <- "0.4.0"  # reader options added 14 Dec without a version bump: results unchanged, no reruns
.repo_root <- function() {
  d <- normalizePath(getwd())
  while (!file.exists(file.path(d, "R", "lme_eff_sizes.R")) && dirname(d) != d) d <- dirname(d)
  d
}
if (!exists("lme_eff_sizes")) source(file.path(.repo_root(), "R", "lme_eff_sizes.R"))

`%||%` <- function(a, b) if (is.null(a)) b else a

## 0/1 from logical, numeric or text columns (True/False, yes/no, correct/...)
as_num01 <- function(x) {
  if (is.logical(x) || is.numeric(x)) return(as.numeric(x))
  y <- tolower(trimws(as.character(x)))
  out <- suppressWarnings(as.numeric(y))
  out[y %in% c("true", "t", "yes", "y", "correct", "hit")] <- 1
  out[y %in% c("false", "f", "no", "n", "incorrect", "error", "wrong")] <- 0
  out
}
NA_STRINGS <- c("", "NA", "nan", "NaN", "None", "null", "NULL")

## ---- reading the data ---------------------------------------------------------
## the separator of a text table: the one given, else the most frequent of
## comma, semicolon and tab in the first lines
guess_sep <- function(path, given, encoding = NULL) {
  if (!is.null(given)) return(given)
  con <- file(path, encoding = encoding %||% "")
  l <- readLines(con, n = 8, warn = FALSE); close(con)
  n <- sapply(c(",", ";", "\t"), function(s) sum(lengths(regmatches(l, gregexpr(s, l, fixed = TRUE)))))
  names(n)[which.max(n)]
}

read_study_data <- function(path, reader = list()) {
  type <- reader$type %||% tolower(tools::file_ext(path))
  d <- switch(type,
    csv  = , tsv  = , txt = {
      ## reader$skip: lines before the header (E-Prime exports: 2);
      ## reader$quote: '' when a text column holds stray quotation marks (joc.255 pilot)
      ## reader$header: FALSE for files without one, then reader$col_names names the columns
      x <- utils::read.table(path, sep = reader$sep %||% guess_sep(path, NULL, reader$encoding),
                             header = reader$header %||% TRUE, skip = reader$skip %||% 0,
                             quote = reader$quote %||% "\"", comment.char = "", fill = TRUE,
                             stringsAsFactors = FALSE, fileEncoding = reader$encoding %||% "",
                             dec = reader$dec %||% ".", check.names = FALSE,
                             na.strings = reader$na %||% NA_STRINGS)
      if (!is.null(reader$col_names)) names(x)[seq_along(reader$col_names)] <- unlist(reader$col_names)
      x
    },
    xlsx = , xls = if (is.null(reader$sheets)) as.data.frame(readxl::read_excel(path, sheet = reader$sheet %||% 1)) else {
      ## reader$sheets: a regular expression; every matching sheet (e.g. one per participant), stacked;
      ## all cells as text; the sheet name goes into .sheet; nameless columns are ...3 etc. (joc.477)
      sh <- grep(reader$sheets, readxl::excel_sheets(path), value = TRUE)
      if (!length(sh)) stop("no sheet matches ", reader$sheets)
      stack_tables(lapply(sh, function(s) {
        x <- as.data.frame(suppressMessages(readxl::read_excel(path, sheet = s, col_types = "text")))
        x$.sheet <- rep(s, nrow(x)); x }))
    },
    sav  = as.data.frame(haven::zap_labels(haven::read_sav(path))),
    rds  = {
      x <- readRDS(path)
      ## authors' fitted lme4 model: use its trial-level model frame (joc.261)
      if (inherits(x, "mixed") || (is.list(x) && !is.null(x$full_model))) x <- x$full_model  # afex::mixed
      if (inherits(x, "merMod")) x <- stats::model.frame(x)
      as.data.frame(x)
    },
    rdata = , rda = {
      e <- new.env(); nm <- load(path, envir = e)
      obj <- if (!is.null(reader$object)) e[[reader$object]] else
        Filter(is.data.frame, mget(nm, envir = e))[[1]]
      as.data.frame(obj)
    },
    mat = {
      ## Matlab file with one vector per trial variable: reader$vars names them (R.matlab turns _ into .);
      ## shorter vectors are filled with NA, single values repeated
      ## or, without reader$vars, one trial matrix (rows = trials): the largest numeric matrix in the file,
      ## also when it is inside a struct; columns V1, V2, ... (joc.523)
      m <- R.matlab::readMat(path)
      if (is.null(reader$vars)) {
        flat <- function(x) if (is.list(x)) unlist(lapply(x, flat), recursive = FALSE) else list(x)
        mm <- Filter(function(x) is.numeric(x) && length(dim(x)) == 2L, flat(m))
        x <- as.data.frame(mm[[which.max(lengths(mm))]]); names(x) <- paste0("V", seq_along(x))
        return(x)
      }
      v <- lapply(unlist(reader$vars), function(n) as.vector(m[[n]]))
      len <- max(lengths(v))
      as.data.frame(stats::setNames(lapply(v, function(x) if (length(x) == 1L) rep(x, len) else c(x, rep(NA, len - length(x)))),
                                    unlist(reader$vars)))
    },
    zip = {
      ## every member matching reader$member (a regular expression), stacked
      tmp <- tempfile(); dir.create(tmp)
      utils::unzip(path, exdir = tmp)
      fl <- list.files(tmp, recursive = TRUE, full.names = TRUE)
      fl <- fl[grepl(reader$member %||% "\\.(csv|tsv|txt|xlsx)$", fl)]
      if (!length(fl)) stop("no zip member matches ", reader$member)
      sub <- reader; sub$type <- reader$member_type
      stack_tables(lapply(fl, function(f) { x <- read_study_data(f, sub); x$.source <- basename(f); x }))
    },
    stop("unsupported data format: ", type))
  as.data.frame(d)
}

## rows of several tables stacked; columns missing from a table are NA
stack_tables <- function(tabs) {
  ## columns without a name (a tab or comma at the end of every line) are dropped
  tabs <- lapply(tabs, function(x) x[, !is.na(names(x)) & nzchar(names(x)), drop = FALSE])
  cols <- unique(unlist(lapply(tabs, names)))
  do.call(rbind, lapply(tabs, function(x) {
    for (c in setdiff(cols, names(x))) x[[c]] <- NA
    x[, cols, drop = FALSE]
  }))
}

## ---- standard exclusions (protocol: Data preparation) ------------------------
apply_exclusions <- function(d, spec, acc_all = NULL) {
  ## Protocol rule (13 Dec 2026):
  ## - accuracy as the outcome: no participant cut-off;
  ## - RT as the outcome: participants at or below the accuracy limit are
  ##   removed (only people not doing the task), errors and RTs outside
  ##   200-3000 ms are removed trial by trial, and the accuracy of the
  ##   retained participants is recorded as a flag for the meta-analysis.
  ## RT upper limit (14 Dec 2026): max(rt_max, 2.5 x the median correct RT of
  ## the analysed trials), rt_max = 3000 ms by default: fixed for fast tasks,
  ## relative for slow ones (e.g. arithmetic estimation).
  log <- list(rows_in = nrow(d), participants_in = length(unique(d$participant)))
  rule <- spec$exclusions %||% list()
  if (!isFALSE(rule$standard) && identical(spec$dv_type, "rt")) {
    if ("accuracy" %in% names(d)) {
      acc <- if (!is.null(acc_all)) acc_all else tapply(d$accuracy, d$participant, mean, na.rm = TRUE)
      ## 23 Dec 2026: participants need chance + 40% of the distance to perfect (70 / 60 / 55% for 2 / 3 / 4
      ## options); no RT analysis at all where the median participant is at or below chance + 50% of it
      ch <- rule$chance %||% 0.5; cut <- ch + 0.4 * (1 - ch) + 1e-9
      if (stats::median(acc, na.rm = TRUE) <= ch + 0.5 * (1 - ch) + 1e-9)
        stop(sprintf("task too difficult for an RT analysis (median accuracy %.3f, chance %.2f): analyse accuracy only and remove this spec", stats::median(acc, na.rm = TRUE), ch))
      if (isTRUE(getOption("acc_survey"))) options(acc_last = list(acc = as.numeric(acc), chance = rule$chance %||% 0.5))
      low <- names(acc)[!is.na(acc) & acc <= cut]
      log$accuracy_cutoff <- round(cut, 4); log$accuracy_median <- round(stats::median(acc, na.rm = TRUE), 4)
      log$participants_low_accuracy <- length(low)
      d <- d[!(as.character(d$participant) %in% low), , drop = FALSE]
      log$accuracy_retained <- round(mean(d$accuracy, na.rm = TRUE), 4)
      log$error_trials <- sum(d$accuracy == 0, na.rm = TRUE)
      d <- d[!is.na(d$accuracy) & d$accuracy == 1, , drop = FALSE]
    }
    ## RT lower limit in force (22 Dec 2026): max(rt_min, median / 6); rt_min = 200, or 100 where the response is known before
    ## the stimulus. The final outlier rule is chosen once, when all data are collected (author, 24 Dec 2026); candidate:
    ## options(rt_lower_rule = "24 Dec") = max(100, median / 4), used by scripts/limit_effect.R only
    cand <- identical(getOption("rt_lower_rule"), "24 Dec")
    lo <- if (cand) 100 else rule$rt_min %||% 200
    med <- stats::median(d$dv[!is.na(d$dv) & d$dv >= lo])
    hi <- max(rule$rt_max %||% 3000, 2.5 * med, na.rm = TRUE)
    lo <- max(lo, med / (if (cand) 4 else 6), na.rm = TRUE)
    log$rt_median_correct <- round(med, 1); log$rt_max_used <- round(hi, 1); log$rt_min_used <- round(lo, 1)
    log$rt_below_min <- sum(d$dv < lo, na.rm = TRUE)
    out <- d$dv < lo | d$dv > hi
    log$rt_outside_range <- sum(out, na.rm = TRUE)
    d <- d[!out, , drop = FALSE]
  }
  d <- d[!is.na(d$dv), , drop = FALSE]
  log$rows_out <- nrow(d); log$participants_out <- length(unique(d$participant))
  list(data = d, log = log)
}

## ---- coding (protocol: deviation coding, predicted-higher level = +0.5) -----
code_factors <- function(d, factors) {
  for (f in factors) {
    lev <- as.character(f$levels %||% sort(unique(d[[f$name]])))
    d[[f$name]] <- factor(as.character(d[[f$name]]), levels = lev)
    if (anyNA(d[[f$name]]))
      stop("factor ", f$name, ": values not among the listed levels")
    contrasts(d[[f$name]]) <- if (length(lev) == 2L) matrix(c(-0.5, 0.5), 2,
      dimnames = list(lev, lev[2])) else contr.sum(length(lev))
  }
  d
}

## does a factor vary within the units of grouping column g?
varies_within <- function(d, f, g) {
  if (is.null(g) || !(g %in% names(d))) return(FALSE)
  any(tapply(d[[f]], d[[g]], function(z) length(unique(z)) > 1L))
}

## all terms of the full factorial (highest order last)
all_terms <- function(fn) {
  tt <- attr(stats::terms(stats::as.formula(paste("~", paste(fn, collapse = "*")))),
             "term.labels")
  tt[order(lengths(strsplit(tt, ":", fixed = TRUE)))]
}

## numeric random-effect columns for a set of terms (so that || truly
## drops correlations); names re_<term>_<k>
re_columns <- function(d, terms, fixed_formula) {
  X <- stats::model.matrix(fixed_formula, d)
  asg <- attr(X, "assign")
  tl <- attr(stats::terms(fixed_formula), "term.labels")
  cols <- list()
  for (t in terms) {
    j <- which(tl == t); idx <- which(asg == j)
    nm <- paste0("re_", gsub(":", "_x_", t), "_", seq_along(idx))
    for (k in seq_along(idx)) d[[nm[k]]] <- X[, idx[k]]
    cols[[t]] <- nm
  }
  list(data = d, cols = cols)
}

re_part <- function(group, cols, terms, uncorrelated) {
  v <- unlist(cols[terms])
  if (!length(v)) return(paste0("(1 | ", group, ")"))
  paste0("(1 + ", paste(v, collapse = " + "), if (uncorrelated) " || " else " | ",
         group, ")")
}

## the fixed fallback sequence of random structures (protocol: Analysis).
## Terms are dropped by order (all terms of the highest order at once), item
## slopes before participant slopes, and the participants' non-focal slopes
## before their focal ones. With many slope columns the correlated model is
## skipped (it rarely converges and is slow to fail).
re_sequence <- function(p_terms, i_terms, has_item, focal, n_cols = 0) {
  ord <- function(t) lengths(strsplit(t, ":", fixed = TRUE))
  seqs <- list()
  if (n_cols <= 8) seqs[[1]] <- list(p = p_terms, i = i_terms, unc = FALSE)
  seqs[[length(seqs) + 1L]] <- list(p = p_terms, i = i_terms, unc = TRUE)
  i_left <- i_terms
  while (length(i_left)) {
    i_left <- i_left[ord(i_left) < max(ord(i_left))]
    seqs[[length(seqs) + 1L]] <- list(p = p_terms, i = i_left, unc = TRUE)
  }
  p_left <- p_terms
  for (grp in list(setdiff(p_terms, focal), intersect(p_terms, focal))) {
    while (length(intersect(p_left, grp))) {
      g <- intersect(p_left, grp)
      p_left <- setdiff(p_left, g[ord(g) == max(ord(g))])
      seqs[[length(seqs) + 1L]] <- list(p = p_left, i = character(0), unc = TRUE)
    }
  }
  seqs
}

fit_ok <- function(fit) {
  msgs <- fit@optinfo$conv$lme4$messages
  is.null(msgs) && !lme4::isSingular(fit)
}

fit_with_fallback <- function(d, dv, fixed_rhs, p_terms, i_terms, has_item, focal,
                              family = c("gaussian", "binomial"), cols,
                              fit_limit = 1200) {
  family <- match.arg(family)
  n_cols <- length(unlist(cols[unique(c(p_terms, i_terms))]))
  seqs <- re_sequence(p_terms, i_terms, has_item, focal, n_cols)
  tried <- character(0); last <- NULL; last_err <- ""
  for (s in seqs) {
    re <- re_part("participant", cols, s$p, s$unc)
    if (has_item) {
      ## the factor with more levels first: lme4 orders its blocks by number
      ## of levels, and lme_eff_sizes 2.0 (.es2_extract) assumes that the
      ## formula order and lme4's order agree
      ri <- re_part("item", cols, s$i, s$unc)
      re <- if (nlevels(d$item) > nlevels(d$participant)) paste(ri, "+", re) else paste(re, "+", ri)
    }
    fo <- stats::as.formula(paste(dv, "~", fixed_rhs, "+", re))
    key <- paste(deparse(fo, width.cutoff = 500L), collapse = "")
    if (key %in% tried) next
    tried <- c(tried, key)
    ## a fit that takes longer than the limit counts as failed
    setTimeLimit(elapsed = fit_limit, transient = TRUE)
    on.exit(setTimeLimit(elapsed = Inf), add = TRUE)
    fit <- tryCatch(suppressMessages(suppressWarnings(
      if (family == "gaussian") lmer(fo, data = d, REML = TRUE,
        control = lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5)))
      else glmer(fo, data = d, family = binomial,
        control = glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))))),
      error = function(e) { last_err <<- conditionMessage(e); NULL })
    setTimeLimit(elapsed = Inf)
    if (is.null(fit)) next
    last <- list(fit = fit, formula = key, step = length(tried), ok = fit_ok(fit))
    if (last$ok) return(last)
  }
  if (!is.null(last)) last$note <- "no structure converged without a singular fit; the last one was kept"
  if (is.null(last)) return(structure(list(), error = last_err))
  last
}

## focal rows of an lme_eff_sizes result (term matched as a set of factors)
focal_rows <- function(es, focal_terms, analysis) {
  E <- es$effect_sizes
  key <- function(t) paste(sort(strsplit(t, ":", fixed = TRUE)[[1]]), collapse = ":")
  E$key <- vapply(E$term, key, "")
  out <- E[E$key %in% vapply(focal_terms, key, ""), , drop = FALSE]
  if (!nrow(out)) return(NULL)
  out$analysis <- analysis
  out$key <- NULL
  out
}

## ---- main -------------------------------------------------------------------
## mode = "check": only says whether the cached result is valid ("skipped") or not ("stale").
## mode = "dry":   reads, prepares, filters, excludes and codes the data, fits no mixed model, writes
##                 nothing; returns a list for scripts/dryrun.R (22 Dec). Neither touches the cache key.
run_experiment <- function(study_dir, force = FALSE, quiet = TRUE, mode = c("run", "check", "dry")) {
  mode <- match.arg(mode)
  root <- .repo_root()
  spec_file <- file.path(study_dir, "spec.yaml")
  spec <- yaml::read_yaml(spec_file)
  ## one data file (data$file) or several to be stacked (data$files)
  data_files <- if (!is.null(spec$data$files))
    file.path(study_dir, vapply(spec$data$files, function(f) f$file, "")) else
    file.path(study_dir, spec$data$file)
  miss <- data_files[!file.exists(data_files)]
  if (length(miss)) stop("data file not found: ", paste(miss, collapse = ", "))
  data_file <- data_files[1]

  key_parts <- list(
    data = if (length(data_files) == 1L) digest::digest(file = data_file, algo = "sha256") else
      unname(vapply(data_files, digest::digest, "", file = TRUE, algo = "sha256")),
    spec = digest::digest(file = spec_file, algo = "sha256"),
    lme_eff_sizes = digest::digest(file = file.path(root, "R", "lme_eff_sizes.R"), algo = "sha256"),
    runner = RUNNER_VERSION)
  if (identical(spec$dv_type, "rt"))  # RT rule of 14 Dec: RT analyses rerun once, others keep their key
    key_parts$rt_rule <- "max(rt_max, 2.5 x median correct RT)"
  if (identical(spec$dv_type, "rt"))  # 17 Dec (user): -1000/RT route added; RT analyses rerun once
    key_parts$rt_route <- "inverse: -1000/RT (ms)"
  if (!is.null(spec$data$prepare))   # added only when used, so other keys are unchanged
    key_parts$prepare <- digest::digest(file = file.path(study_dir, spec$data$prepare), algo = "sha256")
  ## data$aux: further tables that only the prepare script reads (as aux[["name"]])
  aux_files <- if (!is.null(spec$data$aux))
    stats::setNames(file.path(study_dir, vapply(spec$data$aux, function(f) f$file, "")),
                    vapply(spec$data$aux, function(f) f$name %||% basename(f$file), "")) else character(0)
  if (length(aux_files)) {
    miss <- aux_files[!file.exists(aux_files)]
    if (length(miss)) stop("aux file not found: ", paste(miss, collapse = ", "))
    key_parts$aux <- unname(vapply(aux_files, digest::digest, "", file = TRUE, algo = "sha256"))
  }
  cache_key <- digest::digest(key_parts, algo = "sha256")
  info_file <- file.path(study_dir, "run_info.json")
  if (!force && mode != "dry" && file.exists(info_file)) {
    old <- jsonlite::read_json(info_file)
    if (identical(old$cache_key, cache_key) && isTRUE(old$status == "ok")) {
      if (!quiet) message(spec$id, ": unchanged, skipped")
      return(invisible("skipped"))
    }
  }

  if (mode == "check") return(invisible("stale"))

  info <- list(id = spec$id, cache_key = cache_key, runner = RUNNER_VERSION,
               lme_eff_sizes = "Version 2.0", date = format(Sys.time(), "%Y-%m-%d %H:%M"),
               R = R.version.string,
               packages = lapply(c(lme4 = "lme4", lmerTest = "lmerTest", ordinal = "ordinal"),
                 function(p) tryCatch(as.character(utils::packageVersion(p)), error = function(e) NA)),
               data_sha256 = unname(vapply(data_files, digest::digest, "", file = TRUE, algo = "sha256")),
               status = "error")

  .stage <- "start"; .where <- character(0); .diag <- list()
  set_stage <- function(x) .stage <<- x
  res <- tryCatch(withCallingHandlers({
    raw <- if (length(data_files) == 1L) read_study_data(data_file, spec$data$reader %||% list()) else
      stack_tables(lapply(data_files, function(f) {
        x <- read_study_data(f, spec$data$reader %||% list()); x$.source <- basename(f); x }))
    ## derived columns (e.g. a condition coded from a stimulus value), then
    ## the row filter; both are R expressions evaluated within the data
    .diag$rows_read <- nrow(raw)
    ## data$prepare: an R script in the study folder, adapted from the authors'
    ## own preparation code, that receives `raw` and leaves the trial table in
    ## `data` (used where conditions must be rebuilt as the authors did)
    if (!is.null(spec$data$prepare)) {
      set_stage("prepare script")
      pe <- new.env(parent = globalenv()); pe$raw <- raw
      ## by position: several aux tables may come from the same zip with different readers
      pe$aux <- stats::setNames(lapply(seq_along(aux_files), function(k)
        read_study_data(aux_files[[k]], spec$data$aux[[k]]$reader %||% list())), names(aux_files))
      sys.source(file.path(study_dir, spec$data$prepare), envir = pe)
      raw <- as.data.frame(pe$data)
      .diag$rows_prepared <- nrow(raw)
    }
    .diag$columns <- utils::head(names(raw), 60)
    for (dv in spec$data$derive %||% list())
      raw[[dv$name]] <- with(raw, eval(parse(text = dv$expr)))
    ## participant accuracy for the exclusion rule: over all trials of the
    ## task, before any row filter (the rule is about doing the task at all)
    ## (exclusions$accuracy_over: "task", the default, or "analysed" where the
    ## unfiltered file also holds rows that are not trials, e.g. instructions)
    acc_all <- if (!is.null(spec$columns$accuracy) && !isFALSE(spec$exclusions$standard) &&
                   !identical(spec$exclusions$accuracy_over, "analysed"))
      tapply(as_num01(raw[[spec$columns$accuracy]]), as.character(raw[[spec$columns$participant]]),
             mean, na.rm = TRUE) else NULL
    if (!is.null(spec$data$filter)) {
      keep <- with(raw, eval(parse(text = spec$data$filter)))
      raw <- raw[!is.na(keep) & keep, , drop = FALSE]
    }
    .diag$rows_after_filter <- nrow(raw)
    cm <- spec$columns
    for (cc in unlist(cm)) if (!(cc %in% names(raw))) stop("column not found in the data: ", cc)
    .diag$dv_values <- utils::head(unique(as.character(raw[[cm$dv]])), 6)
    d <- data.frame(participant = factor(raw[[cm$participant]]),
                    dv = if (identical(spec$dv_type, "accuracy")) as_num01(raw[[cm$dv]]) else
                      suppressWarnings(as.numeric(as.character(raw[[cm$dv]]))))
    has_item <- !is.null(cm$item)
    if (has_item) d$item <- factor(raw[[cm$item]])
    if (!is.null(cm$accuracy)) d$accuracy <- as_num01(raw[[cm$accuracy]])
    if (identical(spec$dv_type, "rt") && identical(spec$rt_unit, "s")) d$dv <- d$dv * 1000
    fn <- vapply(spec$factors, function(f) f$name, "")
    for (f in spec$factors) d[[f$name]] <- raw[[f$column %||% f$name]]
    cv <- vapply(spec$covariates %||% list(), function(c) c$name, "")
    for (c in spec$covariates %||% list()) d[[c$name]] <- as.numeric(raw[[c$column %||% c$name]])

    set_stage("exclusions and coding")
    .diag$dv_missing <- sum(is.na(d$dv))
    ex <- apply_exclusions(d, spec, acc_all); d <- ex$data
    .diag$rows_after_exclusions <- nrow(d)
    d <- code_factors(d, spec$factors)
    d$participant <- droplevels(d$participant)
    if (has_item) d$item <- droplevels(d$item)

    terms <- all_terms(fn)
    fixed_rhs <- paste(c(paste(fn, collapse = " * "), cv), collapse = " + ")
    fixed_formula <- stats::as.formula(paste("~", paste(fn, collapse = " * ")))
    wp <- fn[vapply(fn, function(f) varies_within(d, f, "participant"), TRUE)]
    wi <- if (has_item) fn[vapply(fn, function(f) varies_within(d, f, "item"), TRUE)] else character(0)
    in_set <- function(t, s) all(strsplit(t, ":", fixed = TRUE)[[1]] %in% s)
    p_terms <- terms[vapply(terms, in_set, TRUE, s = wp)]
    i_terms <- terms[vapply(terms, in_set, TRUE, s = wi)]
    ## per-paper exception, logged in the protocol's decision log: start without item slopes
    ## (joc.284, user 18 Dec: the maximal model exceeded the 100-minute cap per experiment)
    if (identical(spec$random_start, "no_item_slopes")) i_terms <- character(0)
    ## identifiability (rule of 18 Dec): a random slope needs replicated observations within the
    ## grouping unit x cell; with exactly one observation per participant (item) and cell of the
    ## term's factors, the slope is confounded with the trial-level noise (in glmer the variance
    ## explodes; joc.307). Such slopes are never part of the maximal structure.
    replicated <- function(t, g) {
      fs <- strsplit(t, ":", fixed = TRUE)[[1]]
      any(table(interaction(d[c(g, fs)], drop = TRUE)) > 1)
    }
    unrep_p <- p_terms[!vapply(p_terms, replicated, TRUE, g = "participant")]
    unrep_i <- if (length(i_terms)) i_terms[!vapply(i_terms, replicated, TRUE, g = "item")] else character(0)
    p_terms <- setdiff(p_terms, unrep_p); i_terms <- setdiff(i_terms, unrep_i)
    .diag$slopes_unidentified <- paste(c(if (length(unrep_p)) paste0("participant: ", paste(unrep_p, collapse = ", ")),
                                         if (length(unrep_i)) paste0("item: ", paste(unrep_i, collapse = ", "))), collapse = "; ")
    rc <- re_columns(d, unique(c(p_terms, i_terms)), fixed_formula); d <- rc$data
    focal <- vapply(spec$focal, function(f) f$term, "")

    out <- list(); flags <- list()
    if (length(unique(stats::na.omit(d$dv))) < 2)
      stop("the dependent variable has a single value after filtering: check the filter and the dv coding")
    if (mode == "dry") return(list(status = "ok", spec = spec, data = d, factors = fn, log = ex$log, diag = .diag,
                                   within_participants = wp, within_items = wi, focal = focal))
    set_stage("gaussian fit")
    ## Gaussian analysis: always
    g <- fit_with_fallback(d, "dv", fixed_rhs, p_terms, i_terms, has_item, focal,
                           "gaussian", rc$cols)
    if (is.null(g$fit)) stop("no Gaussian model could be fitted: ", attr(g, "error"))
    set_stage("gaussian lme_eff_sizes")
    es_g <- lme_eff_sizes(g$fit, id = "participant", data = d, html = FALSE, quiet = TRUE)
    saveRDS(g$fit, file.path(study_dir, "fit_gaussian.rds"), compress = "xz")
    saveRDS(es_g, file.path(study_dir, "es_gaussian.rds"), compress = "xz")
    out$gaussian <- focal_rows(es_g, focal, "gaussian")
    flags$gaussian <- list(formula = g$formula, fallback_step = g$step, converged = g$ok,
                           note = g$note %||% "")

    ## route-specific analysis
    if (identical(spec$dv_type, "accuracy")) {
      set_stage("glmer fit")
      r <- fit_with_fallback(d, "dv", fixed_rhs, p_terms, i_terms, has_item, focal,
                             "binomial", rc$cols)
      set_stage("glmer lme_eff_sizes")
      if (!is.null(r$fit)) {
        es_r <- lme_eff_sizes(r$fit, id = "participant", data = d, html = FALSE, quiet = TRUE)
        saveRDS(r$fit, file.path(study_dir, "fit_route.rds"), compress = "xz")
        saveRDS(es_r, file.path(study_dir, "es_route.rds"), compress = "xz")
        out$route <- focal_rows(es_r, focal, "route: glmer binomial")
        flags$route <- list(formula = r$formula, fallback_step = r$step, converged = r$ok,
                            note = r$note %||% "")
      }
    } else if (identical(spec$dv_type, "rt")) {
      ## 17 Dec (user): RT also as -1000/RT (responses per second, sign kept so that
      ## slower = higher); same trials, fixed and random structure as the Gaussian model
      d$dv_inv <- -1000 / d$dv
      set_stage("inverse-RT fit")
      r <- fit_with_fallback(d, "dv_inv", fixed_rhs, p_terms, i_terms, has_item, focal,
                             "gaussian", rc$cols)
      set_stage("inverse-RT lme_eff_sizes")
      if (!is.null(r$fit)) {
        es_r <- lme_eff_sizes(r$fit, id = "participant", data = d, html = FALSE, quiet = TRUE)
        saveRDS(r$fit, file.path(study_dir, "fit_route.rds"), compress = "xz")
        saveRDS(es_r, file.path(study_dir, "es_route.rds"), compress = "xz")
        out$route <- focal_rows(es_r, focal, "route: lmer -1000/RT")
        flags$route <- list(formula = r$formula, fallback_step = r$step, converged = r$ok,
                            note = r$note %||% "")
      }
    } else if (identical(spec$dv_type, "ordinal")) {
      d$dv_ord <- factor(d$dv, ordered = TRUE)
      fo <- stats::as.formula(paste("dv_ord ~", fixed_rhs, "+ (1 | participant)",
                                    if (has_item) "+ (1 | item)" else ""))
      ## same model, other optimizer when nlminb stops without converging (joc.499)
      clmm_opt <- "nlminb"
      ## a fit without a covariance matrix of the coefficients (singular Hessian) counts as not converged (joc.59)
      with_vcov <- function(m) {
        b <- names(m$beta)
        ok <- tryCatch(all(is.finite(as.matrix(stats::vcov(m))[b, b])), error = function(e) FALSE)
        if (!isTRUE(ok)) stop("did not converge: no covariance matrix")
        m
      }
      cf <- tryCatch(with_vcov(ordinal::clmm(fo, data = d, link = "logit")), error = function(e) {
        if (!grepl("converge", conditionMessage(e))) stop(e)
        clmm_opt <<- "ucminf"
        tryCatch(with_vcov(ordinal::clmm(fo, data = d, link = "logit",
                               control = ordinal::clmm.control(method = "ucminf"))), error = function(e2) {
          ## third try: nlminb with more iterations and a relative tolerance of 1e-8 instead of 1e-10
          if (!grepl("converge", conditionMessage(e2))) stop(e2)
          clmm_opt <<- "nlminb, iter.max 2000, rel.tol 1e-8"
          tryCatch(with_vcov(ordinal::clmm(fo, data = d, link = "logit",
                                 control = ordinal::clmm.control(method = "nlminb", iter.max = 2000, eval.max = 4000,
                                                                 rel.tol = 1e-8))), error = function(e3) {
            ## no optimizer converges: the Gaussian analysis is kept, the ordinal one is reported as missing
            if (!grepl("converge", conditionMessage(e3))) stop(e3)
            clmm_opt <<- "none converged (nlminb, ucminf, nlminb with rel.tol 1e-8)"
            NULL
          })
        })
      })
      if (!is.null(cf)) {
        es_r <- lme_eff_sizes(cf, id = "participant", data = d, html = FALSE, quiet = TRUE)
        saveRDS(cf, file.path(study_dir, "fit_route.rds"), compress = "xz")
        saveRDS(es_r, file.path(study_dir, "es_route.rds"), compress = "xz")
        out$route <- focal_rows(es_r, focal, "route: clmm logit")
      }
      flags$route <- list(formula = paste(deparse(fo, width.cutoff = 500L), collapse = ""),
                          optimizer = clmm_opt, converged = !is.null(cf),
                          note = if (is.null(cf)) "clmm did not converge: Gaussian analysis only" else "")
    }

    tab <- do.call(rbind, out)
    tab <- cbind(id = spec$id, doi = spec$paper$doi %||% NA, experiment = spec$experiment %||% NA,
                 dv_type = spec$dv_type, n_participants = nlevels(d$participant),
                 n_items = if (has_item) nlevels(d$item) else NA,
                 accuracy_retained = ex$log$accuracy_retained %||% NA, tab)
    utils::write.csv(tab, file.path(study_dir, "results.csv"), row.names = FALSE)
    list(exclusions = ex$log, models = flags, within_participants = wp, within_items = wi,
         slopes_unidentified = .diag$slopes_unidentified, n_rows = nrow(tab))
  }, error = function(e) {
    cl <- sys.calls()
    .where <<- utils::tail(vapply(cl, function(z) paste(deparse(z[[1]])[1], collapse = ""), ""), 8)
  }), error = function(e) list(error = paste0(conditionMessage(e), " [stage: ", .stage, "; in: ",
                                                 paste(.where, collapse = " < "), "]")))

  if (mode == "dry") return(list(status = "error", spec = spec, error = res$error, diag = .diag))
  if (is.null(res$error)) { info$status <- "ok"; info <- c(info, res) } else {
    info$error <- res$error; info$diagnostics <- .diag }
  jsonlite::write_json(info, info_file, auto_unbox = TRUE, pretty = TRUE, null = "null")
  if (!quiet) message(spec$id, ": ", info$status, if (!is.null(info$error)) paste0(" (", info$error, ")") else "")
  invisible(info$status)
}
