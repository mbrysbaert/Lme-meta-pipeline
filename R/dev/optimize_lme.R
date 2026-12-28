## ============================================================================
##  optimize_lme : automatic LME analysis for psycholinguistic long-format data
##  v2.0.5 (2026-12-28), after the second JoC pilot
##
##  v2.0.5 REPAIRS: (1) time limits are enforced: a fit in a parallel batch
##    that runs 25% over fit_timeout_min is stopped, and the likelihood-ratio
##    fits are stopped at stage3_deadline_min (Wald tests are then reported);
##    (2) the accuracy model has fallbacks, as the RT model had (it was skipped
##    when its maximal fit failed), and half of the time that is left after the
##    maximal fits is kept for it; (3) conditions with only correct or only
##    wrong answers are reported: log-odds estimates and SEs mean nothing there;
##    (4) an accuracy fit on the boundary gets a second start before anything is
##    pruned; (5) the self-check accepts a glmmTMB accuracy model.
##
##  v2.0.4 (2026-12-28), after the JoC pilot of v2.0.3
##
##  v2.0.4 REPAIRS: (1) an undefined (NaN) correlation no longer stops the
##    pruning silently; (2) no random slope with one trial per unit and cell;
##    (3) "within items" is judged per item over all participants; (4) SEs of
##    the final accuracy model use the Hessian, checked against glmmTMB;
##    (5) the overall time limit also covers the accuracy LRTs, and a block
##    with more (co)variances than units starts without correlations; (6) a
##    singular lmer fit is continued with bobyqa; (7) a random intercept with
##    variance 0 is reported as harmless; (8) overall limit 60 minutes; when the
##    maximal fits fail, the first fallback has no item slopes (also available
##    from the start: item_slopes = FALSE); (9) a factor is within participants
##    (items) as soon as some of them see more than one level, no 10/90% limits.
##
##  v2.0.3 OUTLIERS: the RT limits scale with the speed of the task, by the
##    rule of the JoC reanalysis with lme_eff_sizes (docs/protocol.md there):
##      lower limit = max(200, median / 6), upper limit = max(3000, 2.5 x median),
##    with the median taken over the correct trials of at least 200 ms. For
##    typical tasks these are the old limits 200-3000; slow tasks get
##    wider ones. outlier_rule = "median" (new default) applies these limits
##    and nothing else; "adjbox" adds the adjusted boxplot per participant
##    (the default until v2.0.2). The limits used to be applied only when the median
##    was 450-1000 ms, so that slow and very fast tasks got none. New
##    argument dv_is_rt = "auto" / TRUE / FALSE: "auto" also accepts other
##    medians (100-30000) if the column title looks like an RT or there is
##    an accuracy column. Scores that are not RTs keep all their values.
##
##  v2.0.2 FEATURE: conditional BIS arbitration pointer in report.html and
##    technical.txt. When the RT and accuracy analyses of a factorial
##    condition term do not point in the same direction (both significant
##    but opposite directions = a speed-accuracy trade-off, or only one
##    channel significant), the reports now say so per term and give the
##    exact R code to run the optimize_BIS companion on the same data
##    (source("optimize_BIS.R"); res2 <- optimize_BIS(a, ol = res);
##    bis_report(res2)). The pointer uses the same trigger logic as
##    optimize_BIS (agree / agree_null / conflict_tradeoff /
##    conflict_divergent, per-term unadjusted alpha = .05, accuracy p
##    from the LRT where available). When all terms agree, the pointer is
##    suppressed entirely: no needless burden. The companion's GATE is
##    also previewed with the same thresholds (overall error rate
##    2.5-20%, at least 5 trials in the thinnest participant-condition
##    cell, computed on all answered trials): a conflicting design that
##    qualifies gets the full pointer with the code; a conflicting
##    design that does NOT qualify gets a different section that says
##    so (with the reason) and tells the user to report the separate
##    analyses instead - no suggestion of a BIS run the companion
##    would refuse.
##
##  v2.0.1 BUGFIX: single-factor designs crashed. The v1 guard "at
##    least 2 predictor columns" survived in optimize_lme_read and fired
##    AFTER the confirmation prompt, although v2.0's detection stage
##    had already dropped the restriction (its own guard is
##    length(factors) < 1, rejecting only covariates-only designs).
##    The stale stop is removed; nothing else changed.
##
##  v2.0 (2026-12-13)
##
##  v2.0 groups all changes made since v1.0 (published 2026-11-17) and
##  supersedes the entire v1 line. Main differences from v1.0:
##
##    1. RT FAMILY: the SHIFTED LOGNORMAL replaces the shifted gamma as the
##       automatic family for skewed RTs (it fits RT data better). It is a
##       gaussian LMM on log(RT - delta), so all lmer machinery (pruning,
##       type 3 tables, effect sizes) applies, and condition means and
##       effects are reported back in ms (delta-method CIs; the log-scale
##       tests and coefficients move to a review section). delta comes
##       from the MEAN-SD RULE with its parametric audit (shared block
##       sla-1.0), is profiled on the RT-scale likelihood (Jacobian
##       included), and the final model is refitted over the delta grid so
##       the report shows how much the ms effects and the effect sizes
##       move. family_choice = "gamma_shift" keeps the shifted gamma
##       (with a NOTE recommending the lognormal).
##    2. STANDARDIZED EFFECT SIZES: aligned with lme_eff_sizes VERSION 2.0
##       (Brysbaert, 2026, Zenodo). Each term is a SINGLE-EFFECT measure
##       (its own denominators only, so no coefficient depends on which
##       other predictors are in the model); the design cells are weighted
##       equally; random-slope variances enter the variance pools scaled
##       by the design variance of their predictor (tau^2 * var(x), as in
##       Brysbaert & Debeer, 2025); C3/C4 come from the SHARED c34
##       ENGINE, identical to lme_eff_sizes (C4 generalizes over
##       participants AND items, sample sizes removed, full covariance
##       matrices, missing random slopes estimated by the method of
##       moments with a NOTE); accuracy effect sizes are on the
##       PROBABILITY scale; covariate terms get C1 only; every term's
##       pools (e, T, W, T3, K3, K4, K100) are printed in technical.txt
##       so the numbers can be checked against lme_eff_sizes. Only the
##       shifted-gamma family keeps optimize_lme's older (pre-v2)
##       computation (lme_eff_sizes 2.0 does not support it), with a NOTE
##       saying so.
##    3. DESIGNS: SINGLE-FACTOR designs are supported (v1 required at
##       least 2 predictors; a one-factor crossed design is not a
##       t-test - it needs both by-participant and by-item random
##       effects). Designs WITHOUT AN ITEM FACTOR are supported
##       (col_item = "": random effects by participant only, effect
##       sizes that generalize over participants), and are also
##       AUTO-DETECTED when no leftover column looks like an item.
##    4. COLUMN AUTO-DETECTION reordered and made content-based: roles are
##       resolved participant -> accuracy -> DV -> factors -> item /
##       covariates, so the DV and the factors can no longer be stolen by
##       the item detection (v1 grabbed the first non-participant column
##       when the title match failed). The item column is resolved LAST,
##       from the leftover columns; ambiguous numeric leftovers are
##       ASKED at the very start (item id / covariate / not in the
##       analysis; ENTER = the recommendation; non-interactive sessions
##       keep the old semantics, with a NOTE).
##    5. NO AUTOMATIC REUSE OF PREVIOUS FITS: fit checkpoints are OPT-IN
##       (use_checkpoints = FALSE by default; v1 silently reused any
##       compatible checkpoint file). Every run refits from scratch, so a
##       re-used previous analysis can never be mistaken for a fresh one;
##       the checkpoint file (stamped with a data checksum and the
##       program version) is read and written only when use_checkpoints =
##       TRUE (then: resume after an interruption, with loud console and
##       report notes). The result rds is only WRITTEN; reload it manually
##       with readRDS().
##    6. BAYESIAN ARBITER: engine choice, bayes_backend = "rstan"
##       (robust, default) / "stanli" (fast: brms' precompiled-runtime
##       backend, no C++ toolchain, no local compilation; needs the
##       separate stanli package >= 0.25.0 plus its one-time runtime, and
##       falls back to rstan with a NOTE if unavailable). The ask-dialog
##       offers the engine choice when stanli is installed; the engine
##       and the arbiter notes are printed in technical.txt and recorded
##       in the reproduction settings; cache files get an engine suffix
##       so cached fits are never reused across engines.
##    7. KENWARD-ROGER "AUTO" (v1 defaulted to TRUE): the type 3
##       lmerTest table is always fitted for gaussian DVs, with
##       Kenward-Roger df below kr_max_n = 2000 trials (KR memory grows
##       with the square of the number of trials; v1 could hang for
##       hours) and Satterthwaite df above (with a console NOTE); TRUE
##       forces KR at any size (WARNING above kr_max_n), FALSE skips the
##       refit (Wald z in the main tables). KR df are defined only for
##       REML fits, so when KR df are selected the type 3 table comes
##       from an REML refit of the pruned model (the primary models are
##       ML for the LRT comparisons), with a note in both reports.
##    8. GAUSSIAN COMPANION (RT): gaussian_companion = "inverse"
##       (default; the pruned RT structure refitted as a plain gaussian
##       LMM on 1000/RT, a speed scale where higher = faster) / "log"
##       (log(DV - delta)) / "none". Reported in the Robustness section
##       with its own type 3 table and an approximate significance
##       comparison with the primary model, and saved as res$fit_gaussian
##       (a fit lme_eff_sizes() reads). It never replaces the primary
##       model; accuracy stays binomial.
##    9. ACCURACY: all selection fits (maximal, zero-correlation,
##       pruning, likelihood-ratio tests) run on glmmTMB (15-85x faster
##       than glmer, same estimates; the final pruned model is refitted
##       with lme4::glmer for the report and lme_eff_sizes()); the
##       analysis ASKS when the error rate is 2.5-5% (near the ceiling;
##       accuracy_analysis = "ask" / TRUE / FALSE; below 2.5% it is
##       skipped as before); layperson reporting in % correct with
##       differences in percentage points; trial noise on the logit
##       scale (pi^2/3; v1 inflated the values).
##   10. FITTING ROBUSTNESS: singular-fit detection with lme4's own
##       tolerance (v1 declared some singular maximal fits
##       non-singular); pinned SDs judged relative to the trial-level
##       SD; rank-deficient covariance matrices detected and pruned; a
##       pinned contrast column in an uncorrelated term is dropped on
##       its own (v1 dropped the whole slope); the COVARIANCE-matrix
##       format of newer glmmTMB VarCorr() handled; new fit_timeout_min
##       (hard time limit per fit) and report_sig_digits options.
##   11. REPORTS: a FINAL MODEL block (family one-liner + formula + "in
##       words") at the top of report.html and technical.txt; plain-
##       language shift-audit verdicts; shortened layperson lists in
##       report.html (all detail in technical.txt); the Brysbaert (2026)
##       reference for the effect sizes; df-aware wording throughout.
##   12. POST-HOC DIFFERENCE TABLES: simultaneous (familywise) CIs. The
##       per-comparison 95% CIs of a family of comparisons understate the
##       familywise error, so the difference tables also carry
##       Bonferroni-widened intervals per family (all contrasts / all
##       pairs of one factor; interactions form their own family; m = 1
##       keeps the ordinary 95% CI). report.html shows the simultaneous
##       interval (an interval crossing 0 is honestly non-significant);
##       technical.txt prints both intervals. No p values are added -
##       the intervals carry the inference.
##
##  WHAT IT DOES
##  Fits and compares linear mixed models for crossed participant x item
##  experiments (RT and accuracy), starting from a raw long-format data file.
##  The program:
##    - detects the design (participant, item, factors, covariates) and the
##      within/between status of every factor, and prints an eye-check of the
##      input (levels, ranges) before anything is fitted
##    - fits the MAXIMAL model justified by the design (random intercepts and
##      slopes), prunes it by likelihood-ratio tests, and compares the maximal
##      vs pruned vs zero-correlation variants effect by effect, with STABLE /
##      SENSITIVE verdicts guarded by an SE-materiality criterion
##    - models skewed RTs with a shifted LOGNORMAL (means and effects
##      reported back in ms), the shifted gamma (family_choice =
##      "gamma_shift") or gaussian, and accuracy with a binomial GLMM (with
##      an error-ceiling skip for near-floor data)
##    - can arbitrate SENSITIVE effects with a Bayesian brms/Stan refit of the
##      maximal structure (bayes_arbiter = "ask" / TRUE / FALSE), on rstan
##      (robust) or stanli (fast)
##    - reports paste-ready manuscript sentences, post-hoc condition means,
##      standardized effect sizes at both the TRIAL level (r total, r
##      within-participants) and the PERSON level (r person total / person
##      within: the observation-level variance removed, i.e. the d_av / d_z
##      analog for cell means of many trials), covariate partial-effect
##      figures (with a file-size guard), a power / precision reading,
##      report.html + technical.txt, and a saved rds with everything needed
##      for extraction
##    - big-data robustness: OPT-IN fit checkpoints (use_checkpoints = TRUE),
##      a stage-3 time limit, a runtime calibration log, and measured time
##      estimates
##    - confirms the fully resolved call before anything is fitted
##
##  TYPICAL CALLS
##    res <- optimize_lme("MyData.xlsx")
##    res <- optimize_lme("MyData.xlsx", factors = c("Prime", "Case"),
##                        covariates = c("Rating"))
##  The DV is assumed to be the LAST column, or the second-to-last when the
##  last column is an accuracy score. See the arguments below for the full
##  list; everything is also documented in the technical.txt written per run.
##
##  SCOPE (deliberate limitations, by design, fail LOUDLY not silently):
##  - designs are CROSSED participant x item experiments (the psycholinguistic
##    long format), or PARTICIPANTS-ONLY designs (col_item = ""); nested /
##    extra grouping factors (blocks, classrooms, sites) are NOT supported
##    and must be analyzed with a manual lmer script
##  - single-factor designs ARE supported (v2): a one-factor crossed design
##    is not a plain t-test - it needs the by-participant AND by-item
##    random-effects structure, which is exactly what this program fits;
##    covariates-only designs (no factor at all) are not
##  - a factor is called within (items or participants) when >= 90% of pairs
##    see both levels and between when <= 10%; anything in between stops with
##    an "ambiguous" error (recode the design or set factors explicitly)
##  - incomplete designs (empty design cells) make fixed effects rank
##    deficient: the post-hoc means are then computed from the estimable
##    columns only, with a NOTE naming the dropped columns
##
## ===========================================================================

## ------------------------- SCRIPT DIRECTORY CAPTURE --------------------------
## When this file is loaded with an explicit source("path") (or RStudio's
## Source button, which also calls source()), the path is present in the
## source() call frame and can be captured HERE, at load time. It is stored
## in the global variable ol_self_dir and used by the runtime log
## (runtime_log_file = "auto"): the log then lives next to THIS script, one
## per machine/installation, as intended. When the script is pasted into the
## console or run as a selection (no source() call), ol_self_dir stays NA
## and the log falls back to the data file's directory.
ol_self_dir <- local({
  d <- NA_character_
  ok <- try({
    cls <- sys.calls()
    for (i in rev(seq_along(cls))) {
      cc <- cls[[i]]
      if (!is.call(cc) || length(cc) < 2) next
      fn <- cc[[1]]
      if (!identical(fn, as.name("source")) &&
          !identical(fn, as.name("sys.source"))) next
      f <- suppressWarnings(try(
        as.character(eval(cc[[2]], envir = sys.frame(i))), silent = TRUE))
      if (inherits(f, "try-error") || length(f) != 1L || is.na(f) || !nzchar(f))
        f <- suppressWarnings(as.character(eval(cc[[2]], envir = globalenv())))
      if (length(f) == 1L && !is.na(f) && nzchar(f)) {
        f <- normalizePath(f, winslash = "/", mustWork = FALSE)
        d <- dirname(f)
        break
      }
    }
  }, silent = TRUE)
  d
})
if (!is.na(ol_self_dir))
  cat("Script directory detected:", ol_self_dir,
      "(the runtime log will be kept there)\n")

## ===== BEGIN SHARED C3/C4 ENGINE (c34-1.0) ==================================
## This block is IDENTICAL in optimize_lme and lme_eff_sizes.R (check:
## .c34_version and the md5 of the block). Change it in both files or not
## at all.
##
## Person-level coefficients C3 and C4, generalized over participants AND
## items, for every term built from factor cells (two-level contrasts,
## multi-level factors, interactions; any coding that sums to zero).
##
## Definitions (x-score plane, all quantities in units of the analysis
## scale; Q = pi-weighted projection onto the term's ANOVA pattern, i.e.
## the term's columns after the margins of its own lower-order terms and
## the intercept; mu_c = fitted cell means; z_c = cell means of a random
## effect's design columns; S_g = full covariance matrix of grouping g):
##   e      = mu' Q mu                       (the term's effect variance)
##   P4_g   = the error stratum of g, as in the F1 / F2 ANOVAs: the units'
##            variation on the part W of the term that varies within g
##            (sum_cc' Q^W_cc' z_c' S_g z_c' within each block of cells
##            that shares units); W empty (the term is between g): the
##            units' level variance sum_c pi_c z_c' S_g z_c
##   P3_g   = sum_c pi_c z_c' S_g z_c        (variance of a cell mean over
##                                            the units of g, cell-averaged)
##   K4     = sum_c Q_cc mean_p(v_pc), the mean over the participants
##            observed in cell c
##   K3     = mean over participants of the mean over their cells of v_pc
##   v_pc   = (trial noise at the participant's cell mean + non-cancelling
##            item noise) / n_pc
##   C4     = e / (e + P4_participant + sum_items P4 + K4)
##   C3     = e / (e + P3_participant + sum_items P3 + K3)
##   C4_100 = as C4 with v_pc at 100 trials per cell
## C4 is then the population partial eta^2 of the combined by-participants
## and by-items analysis: the effect against the sum of its F1 and F2
## error terms, with the sample sizes taken out (they only change the
## precision, not the effect size). For a factor that varies within g the
## g slopes on it count, for a factor that is between g the g intercept.
## Other fixed effects that are constant within g (e.g. item covariates,
## other between-item factors) are ADDED BACK to the g-level variance
## (marginal logic), so a term's C3/C4 do not change when such predictors
## are added to or removed from the model.
.c34_version <- "c34-1.0"

.c34_pinv <- function(M) {
  s <- svd(M)
  dmax <- if (length(s$d)) max(s$d) else 0
  if (!(dmax > 0)) return(matrix(0, ncol(M), nrow(M)))
  k <- s$d > dmax * 1e-10
  s$v[, k, drop = FALSE] %*% (t(s$u[, k, drop = FALSE]) / s$d[k])
}

.c34_wproj <- function(A, w) {
  K <- length(w)
  if (is.null(A) || ncol(A) == 0L) return(matrix(0, K, K))
  H <- A %*% .c34_pinv(crossprod(A, A * w)) %*% t(A)
  sweep(H, 2L, w, "*")
}

## one grouping factor: merge all random terms of the same factor into one
## block-diagonal covariance (terms of one factor written separately, e.g.
## by the || operator or zero-correlation splits, are independent)
.c34_groups_build <- function(vc_list, cnms_list, gnames, flist, X, mf,
                              Ztl = NULL) {
  n <- nrow(X)
  out <- list()
  for (gi in seq_along(cnms_list)) {
    g <- gnames[gi]
    ## glmmTMB names split terms of one factor "participant.1", ...
    if (is.null(flist[[g]]) && (is.null(mf) || !(g %in% names(mf))))
      g <- sub("\\.[0-9]+$", "", g)
    S <- as.matrix(vc_list[[gi]])
    nm <- cnms_list[[gi]]
    Z <- matrix(NA_real_, n, length(nm))
    for (k in seq_along(nm)) {
      cn <- nm[k]
      z <- NULL
      if (identical(cn, "(Intercept)")) z <- rep(1, n)
      else if (cn %in% colnames(X)) z <- as.numeric(X[, cn])
      else if (!is.null(mf) && cn %in% names(mf) && is.numeric(mf[[cn]]) &&
               length(mf[[cn]]) == n) z <- as.numeric(mf[[cn]])
      else if (!is.null(Ztl)) {
        zn <- c(paste(g, cn, sep = "."), paste(g, cn))
        zn <- zn[zn %in% names(Ztl)]
        if (length(zn)) {
          zz <- Ztl[[zn[1L]]]
          z <- as.numeric(Matrix::colSums(zz))
        }
      }
      if (is.null(z) || length(z) != n) z <- rep(NA_real_, n)
      Z[, k] <- z
    }
    colnames(Z) <- nm
    dimnames(S) <- list(nm, nm)
    if (is.null(out[[g]])) {
      fg <- flist[[g]]
      if (is.null(fg) && !is.null(mf) && g %in% names(mf)) fg <- mf[[g]]
      out[[g]] <- list(name = g, f = droplevels(factor(fg)), S = S, Z = Z)
    } else {
      o <- out[[g]]
      q1 <- ncol(o$S); q2 <- ncol(S)
      SS <- matrix(0, q1 + q2, q1 + q2)
      SS[seq_len(q1), seq_len(q1)] <- o$S
      SS[q1 + seq_len(q2), q1 + seq_len(q2)] <- S
      nmc <- c(colnames(o$Z), nm)
      dimnames(SS) <- list(nmc, nmc)
      o$S <- SS
      o$Z <- cbind(o$Z, Z)
      colnames(o$Z) <- nmc
      out[[g]] <- o
    }
  }
  ## which fixed column (if any) each random column reproduces: matched by
  ## VALUES, so renamed copies (e.g. optimize_lme's .rc_ columns of
  ## zero-correlation splits) are recognized as slopes on that column
  for (g in names(out)) {
    o <- out[[g]]
    o$xmap <- vapply(seq_len(ncol(o$Z)), function(k) {
      z <- o$Z[, k]
      if (anyNA(z)) return(NA_character_)
      if (identical(colnames(o$Z)[k], "(Intercept)")) return("(Intercept)")
      for (j in colnames(X)) {
        xj <- as.numeric(X[, j])
        if (max(abs(z - xj)) <= 1e-8 * max(1, max(abs(xj))))
          return(j)
      }
      NA_character_
    }, character(1))
    out[[g]] <- o
  }
  out
}

## random-effect pieces of a fitted lmer/glmer/glmmTMB model, in the shape
## .c34_groups_build() needs (glmmTMB VarCorr may return correlation or
## covariance matrices depending on the version; normalized here)
.c34_re_from_fit <- function(fit, X, mf) {
  if (inherits(fit, "merMod")) {
    vcl <- lme4::VarCorr(fit)
    cnms <- lme4::getME(fit, "cnms")
    gn <- names(cnms)
    vc <- lapply(seq_along(cnms), function(i) as.matrix(vcl[[i]]))
    return(.c34_groups_build(vc, cnms, gn, lme4::getME(fit, "flist"), X,
                             mf, lme4::getME(fit, "Ztlist")))
  }
  vcl <- glmmTMB::VarCorr(fit)
  if (is.list(vcl) && !is.null(vcl$cond)) vcl <- vcl$cond
  vc <- lapply(seq_along(vcl), function(i) {
    m <- as.matrix(vcl[[i]])
    sdv <- attr(vcl[[i]], "stddev")
    if (!is.null(sdv) && length(m) > 1L && all(abs(diag(m) - 1) < 1e-8))
      m <- outer(as.numeric(sdv), as.numeric(sdv)) * m
    else if (!is.null(sdv) && length(m) == 1L &&
             abs(m[1, 1] - sdv[1]^2) > 1e-6 * max(abs(m[1, 1]), sdv[1]^2, 1e-8))
      m <- matrix(sdv[1]^2)
    nmv <- if (!is.null(sdv) && !is.null(names(sdv))) names(sdv) else colnames(m)
    dimnames(m) <- list(nmv, nmv)
    m
  })
  cnms <- lapply(vc, colnames)
  gn <- names(vcl)
  gn <- ifelse(gn %in% names(fit$frame), gn, sub("\\.[0-9]+$", "", gn))
  fl <- lapply(unique(gn), function(g) droplevels(factor(fit$frame[[g]])))
  names(fl) <- unique(gn)
  .c34_groups_build(vc, cnms, gn, fl, X, if (is.null(mf)) fit$frame else mf)
}

## per-trial item variance that does NOT cancel in a participant's cell
## means: items that occur in several cells of the term, but that a given
## participant saw in only one of them (counterbalanced lists,
## randomized assignment). For each non-participant grouping: its
## intercept variance x the share of trials on such items.
.c34_item_noise <- function(cell, pf, groups, id) {
  tot <- 0
  for (g in setdiff(names(groups), id)) {
    G <- groups[[g]]
    ic <- which(colnames(G$Z) == "(Intercept)")
    if (!length(ic)) next
    vi <- sum(diag(G$S)[ic])
    if (!(vi > 0)) next
    fg <- G$f
    nlev <- tapply(cell, fg, function(z) length(unique(z)))
    wi <- names(nlev)[!is.na(nlev) & nlev >= 2L]
    if (!length(wi)) next
    sel <- as.character(fg) %in% wi
    if (!any(sel)) next
    key <- paste(as.integer(pf[sel]), as.integer(fg[sel]))
    seen <- tapply(cell[sel], key, function(z) length(unique(z)))
    one <- seen[key] == 1L
    tot <- tot + vi * mean(sel) * mean(one)
  }
  tot
}

## fixed-effect contribution of the OTHER terms that are constant within
## the units of a grouping factor (added back to that grouping's level
## variance). terms_cols: named list term -> fixed columns; skip: the
## target term and its margins
.c34_addback <- function(X, beta, terms_cols, skip, f, rows) {
  h <- rep(0, sum(rows))
  any_t <- FALSE
  fr <- droplevels(f[rows])
  for (t in setdiff(names(terms_cols), skip)) {
    cc <- terms_cols[[t]]
    if (!length(cc)) next
    v <- as.numeric(X[rows, cc, drop = FALSE] %*% beta[cc])
    rg <- tapply(v, fr, function(z) max(z) - min(z))
    if (all(is.na(rg) | rg <= 1e-10 * max(1, max(abs(v))))) {
      h <- h + v
      any_t <- TRUE
    }
  }
  if (any_t) h else NULL
}

## connected blocks of cells that share units (ov > 0)
.c34_blocks <- function(ov) {
  K <- nrow(ov); b <- rep(NA_integer_, K); k <- 0L
  for (i in seq_len(K)) {
    if (!is.na(b[i])) next
    k <- k + 1L; todo <- i
    while (length(todo)) {
      j <- todo[1L]; todo <- todo[-1L]
      if (!is.na(b[j])) next
      b[j] <- k
      todo <- c(todo, which(ov[j, ] > 0 & is.na(b)))
    }
  }
  b
}

## The engine for one term (or one simple-effect slice).
##   X, beta     : fixed design and slopes on the analysis scale
##   cols        : the term's own columns; margins: its lower-order columns
##   rows        : logical, the rows to use (a slice: one moderator level)
##   groups      : .c34_groups_build() output; id: participant grouping
##   fitted      : per-row fitted means on the noise scale (NULL = constant)
##   noise_fun   : per-trial noise variance at a cell mean m
##   addback     : named list grouping -> per-row vector over `rows` (or NULL)
.c34_term <- function(X, beta, cols, margins, rows, groups, id,
                      fitted = NULL, noise_fun, addback = NULL,
                      strata = NULL, ref_trials = 100) {
  r <- which(rows)
  kc <- unique(c(cols, margins))
  key <- do.call(paste, c(lapply(kc, function(cc)
    format(round(as.numeric(X[r, cc]), 10))), list(sep = "|")))
  cell <- match(key, unique(key))
  K <- max(cell)
  if (K < 2L) return(NULL)
  pis <- tabulate(cell, K) / length(cell)
  cm <- function(v) as.vector(rowsum(as.numeric(v), cell, reorder = TRUE)) /
    tabulate(cell, K)
  Bc <- if (length(margins))
    cbind(1, vapply(margins, function(m) cm(X[r, m]), numeric(K)))
  else matrix(1, K, 1L)
  Bc <- matrix(Bc, K)
  Zc2 <- matrix(vapply(cols, function(cc) cm(X[r, cc]), numeric(K)), K)
  P2 <- .c34_wproj(cbind(Bc, Zc2), pis) - .c34_wproj(Bc, pis)
  Q <- t(P2) %*% (pis * P2)
  okb <- !is.na(beta)
  mu <- cm(as.numeric(X[r, okb, drop = FALSE] %*% beta[okb]))
  e <- as.numeric(t(mu) %*% Q %*% mu)
  P4 <- P3 <- numeric(0)
  ptype <- character(0)
  qd_by <- list()
  for (g in names(groups)) {
    G <- groups[[g]]
    if (anyNA(G$Z[r, ])) next
    Zc <- matrix(apply(G$Z[r, , drop = FALSE], 2L, cm), K)
    fu <- G$f[r]
    U <- lapply(seq_len(K), function(c) unique(as.integer(fu[cell == c])))
    ov <- matrix(0, K, K)
    for (a in seq_len(K)) for (b in seq_len(K))
      ov[a, b] <- sum(U[[a]] %in% U[[b]]) / sqrt(length(U[[a]]) * length(U[[b]]))
    C <- (Zc %*% G$S %*% t(Zc)) * ov
    h <- addback[[g]]
    if (!is.null(h)) {
      hu <- tapply(h, droplevels(fu), mean)
      ## pooled within-cell variance of the unit-level values
      vh <- sum(vapply(seq_len(K), function(c) {
        hh <- hu[as.character(unique(fu[cell == c]))]
        hh <- hh[!is.na(hh)]
        if (length(hh) < 2L) 0 else pis[c] * mean((hh - mean(hh))^2)
      }, numeric(1)))
      C <- C + vh * ov
    }
    ## error stratum of g (the F1 / F2 ANOVA rule): the units' variation
    ## on the part W of the term that varies within g, computed within
    ## each block of cells that shares units; W empty (the term is
    ## between g) -> the units' level variance itself
    st <- strata[[g]]
    if (is.null(st)) {
      P4[g] <- sum(Q * C)
      qd_by[[g]] <- diag(Q)
      ptype[g] <- "within"
    } else {
      blk <- .c34_blocks(ov)
      tot <- 0
      qdg <- numeric(K)
      for (bb in unique(blk)) {
        cb <- which(blk == bb)
        pb <- sum(pis[cb]); w <- pis[cb] / pb
        if (!length(st$wcols)) {
          tot <- tot + pb * sum(w * diag(C)[cb])
          qdg[cb] <- pb * w
        } else {
          cmb <- function(v) cm(v)[cb]
          Bb <- if (length(st$wmargins))
            cbind(1, vapply(st$wmargins, function(m) cmb(X[r, m]),
                            numeric(length(cb)))) else matrix(1, length(cb), 1L)
          Bb <- matrix(Bb, length(cb))
          Wb <- matrix(vapply(st$wcols, function(m) cmb(X[r, m]),
                              numeric(length(cb))), length(cb))
          Pb <- .c34_wproj(cbind(Bb, Wb), w) - .c34_wproj(Bb, w)
          Qb <- t(Pb) %*% (w * Pb)
          tot <- tot + pb * sum(Qb * C[cb, cb, drop = FALSE])
          qdg[cb] <- pb * diag(Qb)
        }
      }
      P4[g] <- tot
      qd_by[[g]] <- qdg
      ptype[g] <- if (!length(st$wcols)) "between" else
        if (setequal(st$wcols, cols) && length(unique(blk)) == 1L) "within"
        else "mixed"
    }
    P3[g] <- sum(pis * diag(C))
  }
  ## kept trial noise of the participants' cell means
  K4 <- K3 <- K100 <- NA_real_
  ncomp <- npres <- 0L
  n2 <- 0L
  trials <- rep(NA_real_, K); cell_tot <- rep(NA_real_, K)
  itm <- 0
  if (!is.na(id) && !is.null(groups[[id]])) {
    pf <- droplevels(groups[[id]]$f[r])
    np <- nlevels(pf)
    itm <- .c34_item_noise(cell, pf, lapply(groups, function(G) {
      G$f <- G$f[r]; G }), id)
    npc <- matrix(tabulate((as.integer(pf) - 1L) * K + cell, np * K),
                  np, K, byrow = TRUE)
    tpc <- matrix(NA_real_, np, K)
    if (is.null(fitted)) {
      tpc[] <- noise_fun(NA_real_)
    } else {
      sm <- matrix(0, np, K)
      idx <- (as.integer(pf) - 1L) * K + cell
      s1 <- tabulate(idx, np * K)
      sv <- as.vector(rowsum(fitted[r], factor(idx, levels = seq_len(np * K))))
      mpc <- matrix(sv / pmax(s1, 1L), np, K, byrow = TRUE)
      tpc[] <- noise_fun(mpc)
    }
    tpc <- tpc + itm
    vpc <- tpc / npc
    vpc[npc == 0L] <- NA_real_
    qd <- if (!is.null(qd_by[[id]])) qd_by[[id]] else diag(Q)
    comp <- which(rowSums(npc > 0L) == K)
    pres <- which(rowSums(npc > 0L) > 0L)
    ncomp <- length(comp); npres <- length(pres)
    n2 <- sum(rowSums(npc > 0L) >= 2L)
    ## noise of the pattern: each cell's noise averaged over the units
    ## present in that cell (no zero-filling of missing cells, and terms
    ## that are partly between participants are covered too)
    tpc[npc == 0L] <- NA_real_
    if (npres > 0L) {
      K4 <- sum(qd * colMeans(vpc, na.rm = TRUE))
      K100 <- sum(qd * colMeans(tpc, na.rm = TRUE)) / ref_trials
      K3 <- mean(rowMeans(vpc[pres, , drop = FALSE], na.rm = TRUE))
      trials <- vapply(seq_len(K), function(c) {
        z <- npc[, c]; z <- z[z > 0L]; if (length(z)) mean(z) else NA_real_
      }, numeric(1))
      cell_tot <- colSums(npc)
    }
  }
  list(e = e, K = K, pis = pis, cell = cell, Q = Q, P4 = P4, P3 = P3,
       ptype = ptype,
       K4 = K4, K3 = K3, K100 = K100, item_noise = itm,
       n_complete = ncomp, n_present = npres,
       n_multi = n2,
       trials = trials, cell_tot = cell_tot)
}

## which random effects a term needs in grouping g: the slopes on the
## part of the term that varies within g (all its columns), or the
## intercept when the term is entirely between g. varies: logical per
## token; cols_of(tokens) -> fixed columns of that (sub)term or NULL
.c34_needed <- function(tokens, varies, cols_of) {
  W <- tokens[varies]
  if (!length(W)) return("(Intercept)")
  cc <- cols_of(W)
  if (is.null(cc) || !length(cc)) return(NA_character_)
  cc
}

.c34_has <- function(G, need) {
  if (is.null(G)) return(FALSE)
  if (anyNA(need)) return(FALSE)
  all(need %in% G$xmap)
}

## status of the random effects a term needs in grouping G: "all", "part"
## (some contrast columns pruned at their boundary estimate of 0 in an
## uncorrelated model: the value is computed, with a note), "none" (NA)
.c34_has_status <- function(G, need) {
  if (is.null(G) || anyNA(need)) return("none")
  k <- sum(need %in% G$xmap)
  if (k == length(need)) "all" else if (k > 0L) "part" else "none"
}

## assemble the coefficients from an engine result
.c34_coefs <- function(res, id) {
  if (is.null(res)) return(NULL)
  it <- setdiff(names(res$P4), id)
  p4 <- if (!is.na(id) && id %in% names(res$P4)) res$P4[[id]] else 0
  p3 <- if (!is.na(id) && id %in% names(res$P3)) res$P3[[id]] else 0
  i4 <- sum(res$P4[it]); i3 <- sum(res$P3[it])
  e <- res$e
  dv <- function(a) if (is.finite(a) && a > 0) e / a else NA_real_
  list(e = e, part4 = p4, part3 = p3, item4 = i4, item3 = i3,
       R2_3 = dv(e + p3 + i3 + res$K3),
       R2_4 = dv(e + p4 + i4 + res$K4),
       R2_100 = dv(e + p4 + i4 + res$K100),
       R2_4_part = dv(e + p4 + res$K4),
       reliability = if (isTRUE(p4 + res$K4 > 0)) p4 / (p4 + res$K4)
                     else NA_real_,
       reliability100 = if (isTRUE(p4 + res$K100 > 0)) p4 / (p4 + res$K100)
                        else NA_real_)
}
## ===== END SHARED C3/C4 ENGINE ===============================================

## ===== BEGIN EFFECT-SIZE ENGINE (es-2.0) =====================================
## Ported from lme_eff_sizes VERSION 2.0 (2026-12-12). optimize_lme and
## lme_eff_sizes are separate programs, but they must not contradict each
## other: this block implements the SAME coefficient computation as
## lme_eff_sizes 2.0, so both programs give the same numbers on the same
## fitted model (for the gaussian and binomial families; the shifted gamma
## keeps the c34 block above, because lme_eff_sizes 2.0 does not support
## shifted-gamma models).
##
## The 2 x 2 scheme (see lme_eff_sizes 2.0's header):
##                     WITH THE PARTICIPANTS'         WITHIN
##                     OVERALL LEVEL                  (only the units' variation
##                                                     in this effect)
##   trial level       C1 = e/(e + T + s2)            C2 = e/(e + W + s2)
##   cell means        C3 = e/(e + T3 + K3)           C4 = e/(e + W + K4)
##                                                     C4_100: C4 with K at
##                                                     100 trials per cell
##   e   effect variance of the term, on the plane of the design's cells,
##       every cell weighted equally (trial imbalance does not change e)
##   T   sum over ALL random factors (participants AND items) of the
##       variance of a unit's cell mean (its level plus its slopes),
##       cell-averaged
##   W   sum over all random factors of the term's ERROR STRATUM for that
##       factor (the F1 / F2 rule): the units' slopes on the part of the
##       term that varies within the factor; the units' level variance
##       when the term is a property of the units; the projection within
##       blocks of cells sharing units for mixed terms
##   T3  the participants' part of T plus the items' error strata: item
##       intercepts enter only as noise (K3, counterbalanced lists) or as
##       error term (a property of the items), not at all when they cancel
##   s2  trial noise of one observation (sigma^2; the mean Bernoulli
##       variance on the probability scale for accuracy)
##   K3  trial noise left in a participant's cell mean, averaged over cells
##   K4  the same, projected on the term's pattern (the noise of the
##       participant's contrast); each participant's own counts, plus the
##       item noise that does not cancel (counterbalanced lists)
## Two rules: (1) single-effect: no other fixed effect enters any
## denominator, so no coefficient depends on what else is in the design;
## (2) a random factor's level variance leaves the WITHIN column only
## when the term varies within that factor.
## Missing random slopes are estimated from the data by the method of
## moments (the observed contrasts minus their expected noise, floored at
## 0); the item-side estimate is used only when it exceeds twice its
## standard error. NO latent (fully disattenuated) values are computed.

## --- helpers (verbatim from lme_eff_sizes 2.0) ------------------------------
.es2_popvar <- function(x) mean((x - mean(x))^2)
## group sums over groups 1..L, keeping empty groups (rowsum() drops them)
.es2_rs <- function(x, idx, L) {
  out <- matrix(0, L, 1)
  r <- rowsum(as.numeric(x), as.integer(idx), reorder = TRUE)
  out[as.integer(rownames(r)), 1] <- r[, 1]
  out
}
## equal-weight projection onto the pattern of `cols` after `base`
.es2_Q <- function(base, cols) {
  K <- nrow(cols); w <- rep(1 / K, K)
  P <- .c34_wproj(cbind(base, cols), w) - .c34_wproj(base, w)
  t(P) %*% (w * P)
}
## per-trial item variance that does NOT cancel in a participant's cell
## means (items seen by a participant in only one cell of the term) --
## the rule of lme_eff_sizes 1.1 (same as .c34_item_noise above)
.es2_item_noise <- function(cell, pf, groups, id) {
  tot <- 0
  for (g in setdiff(names(groups), id)) {
    G <- groups[[g]]
    ic <- which(colnames(G$Z) == "(Intercept)")
    if (!length(ic)) next
    vi <- sum(diag(G$S)[ic]); if (!(vi > 0)) next
    nlev <- tapply(cell, G$f, function(z) length(unique(z)))
    wi <- names(nlev)[!is.na(nlev) & nlev >= 2L]
    if (!length(wi)) next
    sel <- as.character(G$f) %in% wi
    key <- paste(as.integer(pf[sel]), as.integer(G$f[sel]))
    seen <- tapply(cell[sel], key, function(z) length(unique(z)))
    tot <- tot + vi * mean(sel) * mean(seen[key] == 1L)
  }
  tot
}
## binomial probability-scale simulation of the participants' part
.es2_binsim <- function(m, groups, id, cell, K, Q, ptype, blk_info,
                        ref_trials, seed = 1, target = 20000) {
  G <- groups[[id]]; pf <- G$f; np <- nlevels(pf)
  R <- max(2L, min(50L, ceiling(target / np)))
  eta0 <- as.numeric(m$X[, m$keep, drop = FALSE] %*% m$beta[m$keep])
  S <- G$S; ev <- eigen(S, symmetric = TRUE)
  L <- ev$vectors %*% diag(sqrt(pmax(ev$values, 0)), ncol(S))
  old <- if (exists(".Random.seed", envir = globalenv()))
    get(".Random.seed", envir = globalenv()) else NULL
  on.exit(if (!is.null(old)) assign(".Random.seed", old, envir = globalenv()))
  set.seed(seed)
  idx <- (as.integer(pf) - 1L) * K + cell
  npc <- matrix(tabulate(idx, np * K), np, K, byrow = TRUE)
  M <- V <- list()
  for (r in seq_len(R)) {
    b <- matrix(stats::rnorm(np * ncol(S)), np) %*% t(L)
    eta <- eta0 + rowSums(G$Z * b[as.integer(pf), , drop = FALSE])
    p <- stats::plogis(eta)
    sp <- .es2_rs(p, idx, np * K)
    sv <- .es2_rs(p * (1 - p), idx, np * K)
    nn <- pmax(as.vector(t(npc)), 1L)
    mp <- matrix(as.vector(sp) / nn, np, K, byrow = TRUE)
    vp <- matrix(as.vector(sv) / nn, np, K, byrow = TRUE)
    mp[npc == 0L] <- NA; vp[npc == 0L] <- NA
    M[[r]] <- mp; V[[r]] <- vp
  }
  mp <- do.call(rbind, M); vp <- do.call(rbind, V)
  nn <- do.call(rbind, rep(list(npc), R))
  mu <- colMeans(mp, na.rm = TRUE)
  e <- as.numeric(t(mu) %*% Q %*% mu)
  vc <- vapply(seq_len(K), function(c) {
    z <- mp[, c]; z <- z[!is.na(z)]; mean((z - mean(z))^2) }, numeric(1))
  T <- mean(vc)
  dev <- sweep(mp, 2L, mu)
  if (ptype == "within") {
    ok <- rowSums(is.na(dev)) == 0L
    W <- mean(rowSums((dev[ok, , drop = FALSE] %*% Q) * dev[ok, , drop = FALSE]))
  } else if (ptype == "between") W <- T else {
    W <- 0
    for (bb in unique(blk_info$blk)) {
      cb <- which(blk_info$blk == bb); pb <- length(cb) / K
      d2 <- dev[, cb, drop = FALSE]; ok <- rowSums(is.na(d2)) == 0L
      Kb <- length(cb)
      Qb <- diag(Kb) / Kb - matrix(1 / Kb^2, Kb, Kb)
      W <- W + pb * mean(rowSums((d2[ok, , drop = FALSE] %*% Qb) * d2[ok, , drop = FALSE]))
    }
  }
  k_pc <- vp / nn
  K3 <- mean(rowMeans(k_pc, na.rm = TRUE), na.rm = TRUE)
  list(e = e, mu = mu, T = T, W = W, K3 = K3,
       k_cell = colMeans(k_pc, na.rm = TRUE),
       t_cell = colMeans(vp, na.rm = TRUE),
       s2 = mean(vp, na.rm = TRUE))
}
## shared helpers for the method of moments
.es2_meanproj <- function(Y, Qm) {
  ok <- rowSums(is.na(Y)) == 0L
  if (sum(ok) < 3L) return(NA_real_)
  D <- sweep(Y[ok, , drop = FALSE], 2L, colMeans(Y[ok, , drop = FALSE]))
  mean(rowSums((D %*% Qm) * D))
}
## pooled variance within participant cells, minus the item intercept
## variance it contains (trial noise free of any absorbed slope variance)
.es2_s2within <- function(y, idx, groups, items) {
  mu <- rowsum(y, idx)[as.character(idx), 1] / tabulate(idx)[idx]
  ss <- rowsum((y - mu)^2, idx)[, 1]
  nn <- tabulate(idx)[as.integer(names(ss))]
  s2w <- sum(ss[nn > 1L]) / sum(nn[nn > 1L] - 1L)
  s2w - sum(vapply(items, function(g) {
    G <- groups[[g]]; ic <- colnames(G$Z) == "(Intercept)"
    if (any(ic)) sum(diag(G$S)[ic]) else 0 }, numeric(1)))
}
## method-of-moments estimate of the items' variation in an effect that
## the model lacks (Gaussian route): the variance of the items' observed
## contrasts minus what the model explains and the expected noise of an
## item contrast. Used only when the estimate exceeds twice its SE.
.es2_item_mom <- function(y, fi, cell, K, Q, pf, C_id, s2, Wg_g) {
  fi <- droplevels(fi); ni <- nlevels(fi)
  iix <- (as.integer(fi) - 1L) * K + cell
  mic <- matrix(tabulate(iix, ni * K), ni, K, byrow = TRUE)
  ybi <- matrix(as.vector(.es2_rs(y, iix, ni * K)) /
                  pmax(as.vector(t(mic)), 1L), ni, K, byrow = TRUE)
  ybi[mic == 0L] <- NA
  Wobs <- .es2_meanproj(ybi, Q)
  okr <- rowSums(is.na(ybi)) == 0L
  if (sum(okr) < 3L || !is.finite(Wobs))
    return(list(est = NA_real_, se = NA_real_, add = 0))
  Dv <- sweep(ybi[okr, , drop = FALSE], 2L, colMeans(ybi[okr, , drop = FALSE]))
  qi <- rowSums((Dv %*% Q) * Dv)
  se_W <- stats::sd(qi) / sqrt(length(qi))
  okc <- which(rowSums(mic > 0L) == K)
  Kit <- mean(vapply(okc, function(i) {
    rr <- which(as.integer(fi) == i)
    sets <- lapply(seq_len(K), function(c) unique(as.integer(pf[rr][cell[rr] == c])))
    Cv <- matrix(0, K, K)
    for (a in seq_len(K)) for (b in seq_len(K)) {
      sh <- sum(sets[[a]] %in% sets[[b]])
      Cv[a, b] <- C_id[a, b] * sh / (mic[i, a] * mic[i, b]) +
        if (a == b) s2 / mic[i, a] else 0
    }
    sum(Q * Cv)
  }, numeric(1)))
  est <- Wobs - Wg_g - Kit
  list(est = est, se = se_W, add = if (is.finite(se_W) && est > 2 * se_W) est else 0)
}

## --- the engine for one term (the main path of lme_eff_sizes 2.0) -----------
##   X, beta    : fixed design and slopes on the analysis scale (beta may
##                hold NA for aliased columns; `keep` marks the estimable)
##   cols       : the term's own columns; margins: its lower-order columns
##   toks       : the term's factor tokens; varies(tok, g) and cols_of(W)
##                describe the design (as in lme_eff_sizes 2.0)
##   groups     : .c34_groups_build() output; id: participant grouping
##   y          : the response on the analysis scale (NULL = no MoM)
##   fitted_p   : per-row fitted probabilities (binomial)
##   prob       : binomial probability scale (the participants' part is
##                then simulated from the fitted model)
.es2_term <- function(X, beta, keep, cols, margins, toks, groups, id,
                     varies, cols_of, margins_of, y = NULL,
                     family = "gaussian", fitted_p = NULL, prob = FALSE,
                     sig2 = NA_real_,
                     ref_trials = 100, gate_cell = 1600, gate_pp = 20,
                     sim_target = 20000) {
  items <- setdiff(names(groups), id)
  prob <- family == "binomial" && prob
  ## probability scale: delta-method factor q (average marginal effect);
  ## every log-odds variance component is multiplied by q^2, and the trial
  ## noise of one observation is the Bernoulli variance, on average q
  q <- if (family == "binomial") mean(fitted_p * (1 - fitted_p)) else 1
  cf2 <- if (prob) q^2 else 1
  s2 <- if (prob) q else sig2
  kc <- unique(c(cols, margins))
  key <- do.call(paste, c(lapply(kc, function(cc)
    format(round(as.numeric(X[, cc]), 10))), list(sep = "|")))
  cell <- match(key, unique(key)); K <- max(cell)
  if (K < 2L) return(NULL)
  cnt <- tabulate(cell, K)
  cm <- function(v) as.vector(rowsum(as.numeric(v), cell, reorder = TRUE)) / cnt
  Bc <- matrix(cbind(1, if (length(margins)) vapply(margins, function(mm)
    cm(X[, mm]), numeric(K)) else NULL), K)
  Zc2 <- matrix(vapply(cols, function(cc) cm(X[, cc]), numeric(K)), K)
  Q <- .es2_Q(Bc, Zc2)
  mu <- cm(X[, keep, drop = FALSE] %*% beta[keep])
  e <- cf2 * as.numeric(t(mu) %*% Q %*% mu)

  Tg <- Wg <- numeric(0); typ <- character(0); blk_info <- NULL
  C_id <- NULL; miss_p <- miss_i <- miss_g <- character(0)
  p_added <- NULL; madd <- numeric(0)
  qd_id <- diag(Q)
  for (g in names(groups)) {
    G <- groups[[g]]
    Zc <- matrix(apply(G$Z, 2L, cm), K)
    U <- lapply(seq_len(K), function(c) unique(as.integer(G$f[cell == c])))
    ov <- outer(seq_len(K), seq_len(K), Vectorize(function(a, b)
      sum(U[[a]] %in% U[[b]]) / sqrt(length(U[[a]]) * length(U[[b]]))))
    C <- cf2 * (Zc %*% G$S %*% t(Zc)) * ov
    Tg[g] <- mean(diag(C))
    vw <- vapply(toks, varies, logical(1), g = g)
    W <- toks[vw]
    if (!length(W)) {
      Wg[g] <- Tg[g]; typ[g] <- "between"; need <- "(Intercept)"
      qd <- rep(1 / K, K)
    } else if (all(vw)) {
      Wg[g] <- sum(Q * C); typ[g] <- "within"; need <- cols
      qd <- diag(Q)
    } else {
      wc <- cols_of(W); wm <- if (is.null(wc)) character(0) else margins_of(W)
      typ[g] <- "mixed"; need <- wc
      if (is.null(wc)) { Wg[g] <- NA; need <- NA; qd <- diag(Q) } else {
        blk <- rep(NA_integer_, K); kb <- 0L
        for (i in seq_len(K)) if (is.na(blk[i])) {
          kb <- kb + 1L; todo <- i
          while (length(todo)) { j <- todo[1L]; todo <- todo[-1L]
            if (!is.na(blk[j])) next; blk[j] <- kb
            todo <- c(todo, which(ov[j, ] > 0 & is.na(blk))) }
        }
        tot <- 0; qd <- numeric(K); Qbl <- list()
        for (bb in unique(blk)) {
          cb <- which(blk == bb); pb <- length(cb) / K
          Bb <- matrix(cbind(1, if (length(wm)) vapply(wm, function(mm)
            cm(X[, mm])[cb], numeric(length(cb))) else NULL), length(cb))
          Wb <- matrix(vapply(wc, function(mm) cm(X[, mm])[cb],
                              numeric(length(cb))), length(cb))
          Qb <- .es2_Q(Bb, Wb)
          tot <- tot + pb * sum(Qb * C[cb, cb, drop = FALSE])
          qd[cb] <- pb * diag(Qb)
          Qbl[[length(Qbl) + 1L]] <- list(cb = cb, pb = pb, Qb = Qb)
        }
        Wg[g] <- tot
        if (g == id) blk_info <- list(blk = blk, wc = wc, wm = wm, Qbl = Qbl)
      }
    }
    if (g == id) { qd_id <- qd; C_id <- C }
    if (anyNA(need) || !all(need %in% G$xmap)) {
      lab <- if (identical(need, "(Intercept)")) "random intercept" else
        paste0("random slope for ", paste(W, collapse = ":"))
      if (g == id) miss_p <- c(miss_p, lab) else {
        miss_i <- c(miss_i, paste0(g, " ", lab)); miss_g <- c(miss_g, g) }
    }
  }

  ## binomial, probability scale: the participants' part by SIMULATION
  sim <- NULL
  if (prob) sim <- .es2_binsim(list(X = X, keep = keep, beta = beta),
                               groups, id, cell, K, Q, typ[id],
                               if (typ[id] == "mixed") blk_info else NULL,
                               ref_trials, seed = 1, target = sim_target)
  if (!is.null(sim)) { e <- sim$e; Tg[id] <- sim$T; Wg[id] <- sim$W }

  ## trial noise kept in the participants' cell means
  pf <- groups[[id]]$f; np <- nlevels(pf)
  idx <- (as.integer(pf) - 1L) * K + cell
  npc <- matrix(tabulate(idx, np * K), np, K, byrow = TRUE)
  if (family == "binomial") {
    mp <- matrix(as.vector(.es2_rs(fitted_p, idx, np * K)) /
                   pmax(as.vector(t(npc)), 1L), np, K, byrow = TRUE)
    tpc <- if (prob) mp * (1 - mp) else 1 / pmax(mp * (1 - mp), 1e-6)
  } else tpc <- matrix(s2, np, K)
  itm <- cf2 * .es2_item_noise(cell, pf, groups, id)
  tpc <- tpc + itm
  tpc[npc == 0L] <- NA
  vpc <- tpc / npc; vpc[npc == 0L] <- NA
  pres <- which(rowSums(npc > 0L) > 0L)
  K3 <- mean(rowMeans(vpc[pres, , drop = FALSE], na.rm = TRUE))
  K4 <- sum(qd_id * colMeans(vpc, na.rm = TRUE))
  K100 <- sum(qd_id * colMeans(tpc, na.rm = TRUE)) / ref_trials
  s2_t <- s2
  if (!is.null(sim)) {
    K3 <- sim$K3 + itm * mean(1 / npc[npc > 0L])
    K4 <- sum(qd_id * sim$k_cell) + itm * sum(qd_id * colMeans(
      ifelse(npc > 0L, 1 / npc, NA), na.rm = TRUE))
    K100 <- sum(qd_id * (sim$t_cell + itm)) / ref_trials
    s2_t <- sim$s2
  }
  pp_mean <- vapply(seq_len(K), function(c) mean(npc[npc[, c] > 0L, c]),
                    numeric(1))
  gate <- min(colSums(npc)) >= gate_cell && min(pp_mean) >= gate_pp

  ## ---- method of moments for random slopes the model lacks -------------
  note <- character(0)
  can_mom <- !is.null(y) && (family == "gaussian" || prob)
  if (length(miss_p) && typ[id] != "between" && can_mom) {
    yb <- matrix(as.vector(.es2_rs(y, idx, np * K)) /
                   pmax(as.vector(t(npc)), 1L), np, K, byrow = TRUE)
    yb[npc == 0L] <- NA
    K4m <- K4
    if (family == "gaussian") {
      s2w <- .es2_s2within(y, idx, groups, items)
      if (is.finite(s2w) && s2w > 0)
        K4m <- sum(qd_id * colMeans((s2w + itm) / ifelse(npc > 0L, npc, NA),
                                    na.rm = TRUE))
    }
    Wobs <- if (typ[id] == "within") .es2_meanproj(yb, Q) else
      if (!is.null(blk_info)) sum(vapply(blk_info$Qbl, function(bq)
        bq$pb * .es2_meanproj(yb[, bq$cb, drop = FALSE], bq$Qb),
        numeric(1))) else NA_real_
    if (is.finite(Wobs)) {
      p_added <- max(0, Wobs - Wg[id] - K4m)
      Wg[id] <- Wg[id] + p_added; Tg[id] <- Tg[id] + p_added
      madd[id] <- p_added
      note <- c(note, paste0("the participants' variation in the effect ",
        "was estimated from their observed contrasts (method of moments): ",
        formatC(p_added, format = "g", digits = 3), " added to the pool"))
    }
  } else if (length(miss_p) && typ[id] != "between") {
    note <- c(note, paste0("no participant slope for this term and the ",
      "participants' variation could not be estimated from the data ",
      "(method of moments impossible on this route): C4 and C4_100 are ",
      "not given"))
  }
  imom0 <- FALSE
  for (g in intersect(miss_g, items)) {
    G <- groups[[g]]
    if (!can_mom || family != "gaussian" || typ[g] != "within" ||
        nlevels(G$f) < 10L || is.null(C_id)) next
    im <- .es2_item_mom(y, G$f, cell, K, Q, pf, C_id, s2, Wg[g])
    if (!is.finite(im$est)) next
    Wg[g] <- Wg[g] + im$add; Tg[g] <- Tg[g] + im$add; madd[g] <- im$add
    if (!(im$add > 0)) imom0 <- TRUE
    note <- c(note, if (im$add > 0) paste0(g, "'s variation in the effect ",
      "estimated from the observed item contrasts (method of moments): ",
      formatC(im$add, format = "g", digits = 3), " added to the pool") else
      paste0(g, "'s variation in the effect could not be distinguished ",
        "from noise in the observed item contrasts (method-of-moments ",
        "estimate ", formatC(max(im$est, 0), format = "g", digits = 3),
        ", standard error ", formatC(im$se, format = "g", digits = 3),
        "), so none was added; to include it, fit the model with a by-", g,
        " random slope for this term"))
    miss_i <- miss_i[!startsWith(miss_i, paste0(g, " "))]
    miss_g <- setdiff(miss_g, g)
  }
  i_nomom <- length(intersect(miss_g, items)) > 0
  if (i_nomom)
    note <- c(note, paste0("no slope for this term on ",
      paste(intersect(miss_g, items), collapse = ", "),
      " and the items' variation could not be estimated from the ",
      "data: C4 and C4_100 are not given"))

  Tt <- sum(Tg); Ww <- sum(Wg)
  T3 <- unname(Tg[id]) + sum(Wg[items])
  R2 <- c(e / (e + Tt + s2_t), e / (e + Ww + s2_t),
          e / (e + T3 + K3), e / (e + Ww + K4),
          if (gate) e / (e + Ww + K100) else NA_real_)
  ## C2, C4 and C4_100 remove the participants' overall level; for a
  ## between-participants term that level is the error term, so the
  ## within-participants coefficients are not defined
  if (typ[id] == "between") R2[c(2, 4, 5)] <- NA_real_
  ## a needed random effect is missing and the method of moments could
  ## not estimate it: C4 / C4_100 are withheld (never an inflated bound)
  if (i_nomom || (length(miss_p) && is.null(p_added))) R2[c(4, 5)] <- NA_real_
  list(e = e, R2 = R2, typ = typ, K = K,
       parts = c(e = e, T = Tt, W = Ww, T3 = T3, s2 = s2_t,
                 K3 = K3, K4 = K4, K100 = K100, item_noise = itm,
                 reliability = if (typ[id] == "within" &&
                                    (!length(miss_p) || !is.null(p_added)))
                   unname(Wg[id] / (Wg[id] + K4)) else NA_real_,
                 reliability100 = if (typ[id] == "within" && gate &&
                                        (!length(miss_p) || !is.null(p_added)))
                   unname(Wg[id] / (Wg[id] + K100)) else NA_real_,
                 trials_min = min(pp_mean), trials_max = max(pp_mean),
                 cell_min = min(colSums(npc)),
                 Tid = unname(Tg[id]), Wid = unname(Wg[id]),
                 ItT = sum(Tg[items]), ItW = sum(Wg[items])),
       note = note, ptype = typ[id], gate = gate,
       n_present = length(pres), imom0 = imom0)
}
## ===== END EFFECT-SIZE ENGINE (es-2.0) =======================================

## ===== BEGIN SHARED SHIFT AUDIT (sla-1.0) ===================================
## This block is IDENTICAL in optimize_lme and audit_shift_lognormal.R
## (check: .sla_version and the md5 of the block). Change it in both files
## or not at all.
##
## The shift delta of a shifted-lognormal RT model, by the MEAN-SD RULE:
## across participant x condition cells the SD of the RTs grows linearly
## with the mean (SD = (mean - delta) * sqrt(exp(sigma^2) - 1) for a
## shifted lognormal with constant sigma), so delta is the x-intercept of
## the cell SDs regressed on the cell means. Unlike the minimum RT or the
## profile likelihood (which follow the fastest trials: 0.3% anticipations
## pulled a likelihood estimate from 250 to 128 ms in simulations) a few
## fast outliers cannot move it. Support check: at most 0.5% of the trials
## may lie at or below delta, otherwise the 0.5% quantile is used.
## A parametric bootstrap from the data's own fitted parameters gives the
## bias-corrected delta and the audit verdict (PASS / CAVEAT_* / FAIL_*);
## a participant bootstrap gives a percentile CI. Every non-PASS verdict
## means: delta is a scale calibration only, and the conclusions must rest
## on demonstrated delta-insensitivity (the sensitivity grid).
## Origin: audit_shift_lognormal.R v0.5 (2026-11-27), with the fix of the
## two-sided p-value (upper tail never flagged, see two_sided_p).
.sla_version <- "sla-1.0"

.sla_audit <- function(dat, rt = "rt", participant = "participant",
                           condition = "condition",
                           nsim = 200, seed = 1, B_np = 1000,
                           verbose = TRUE) {

  ## ---------- helpers ------------------------------------------------
  sigma_from_g1 <- function(g) {
    if (!is.finite(g) || g <= 0) return(NA_real_)
    f <- function(s) {
      e <- exp(s * s); (e + 2) * sqrt(e - 1) - g
    }
    if (f(1e-4) > 0 || f(3) < 0) return(NA_real_)
    uniroot(f, c(1e-4, 3))$root
  }
  g1_from_moments <- function(m1, m2, m3) {
    if (!is.finite(m2) || m2 <= 0) return(NA_real_)
    m3 / m2^1.5
  }
  xintercept <- function(m, s) {
    mm <- mean(m); ss <- mean(s)
    vx <- sum((m - mm)^2)
    if (vx <= 0) return(c(NA_real_, NA_real_))
    sl <- sum((m - mm) * (s - ss)) / vx
    if (sl <= 0) return(c(NA_real_, NA_real_))
    c((sl * mm - ss) / sl, sl)
  }
  two_sided_p <- function(obs, null) {
    ## two-sided exceedance of obs in the simulated null. sla-1.0 fix:
    ## v0.5 used min(r, 1 - (r - 1) / n), which is >= r for every r, so
    ## an observation in the UPPER tail always got p = 1 and was never
    ## flagged; now the smaller of the two tail proportions
    null <- null[is.finite(null)]
    n <- length(null)
    if (n < 10 || !is.finite(obs)) return(NA_real_)
    min(1, 2 * min(mean(null <= obs), mean(null >= obs)))
  }

  ## ---------- input & cells -----------------------------------------
  d <- dat[, c(rt, participant, condition)]
  names(d) <- c("rt", "p", "c")
  d$p <- factor(d$p); d$c <- factor(d$c)
  d <- d[is.finite(d$rt), ]

  n_mat <- tapply(d$rt, list(d$p, d$c), length)
  if (is.null(n_mat)) stop("no cells")
  ii <- which(!is.na(n_mat) & n_mat >= 2, arr.ind = TRUE)
  if (nrow(ii) < 20) {
    verdict <- list(code = "FAIL_IDENTIFICATION",
                    msg = paste("only", nrow(ii), "usable cells (>= 2 trials);",
                                "the mean-SD rule needs >= 20"))
    if (verbose) cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
    return(invisible(list(verdict = verdict)))
  }
  P <- nrow(n_mat); J <- ncol(n_mat)
  part_i <- ii[, 1]; cond_j <- ii[, 2]
  n_  <- as.vector(n_mat[ii])
  m_mat <- tapply(d$rt, list(d$p, d$c), mean)
  v_mat <- tapply(d$rt, list(d$p, d$c), var)
  m_ <- as.vector(m_mat[ii])
  v_ <- as.vector(v_mat[ii])
  ncell <- length(n_)
  if (length(unique(part_i)) < 10) {
    verdict <- list(code = "FAIL_IDENTIFICATION",
                    msg = "fewer than 10 participants with usable cells")
    if (verbose) cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
    return(invisible(list(verdict = verdict)))
  }

  ## ---------- 1. identification gate --------------------------------
  F_ratio <- var(m_) / mean(v_ / n_)
  ident_warn <- F_ratio < 2
  if (F_ratio < 1.2) {
    verdict <- list(code = "FAIL_IDENTIFICATION",
      msg = paste0("cell means vary less than within-cell noise ",
                   "(F-ratio ", round(F_ratio, 2), " < 1.2): the x-intercept ",
                   "is noise-driven and delta is not estimable. ",
                   "The rule requires between-participant mean spread."))
    if (verbose) cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
    return(invisible(list(verdict = verdict, F_ratio = F_ratio)))
  }

  ## ---------- 2. mean-SD rule + support + per-condition -------------
  s_ <- sqrt(v_)
  d0 <- xintercept(m_, s_)
  if (is.na(d0[1])) {
    verdict <- list(code = "FAIL_SLOPE",
      msg = "SD does not increase with the mean across cells")
    if (verbose) cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
    return(invisible(list(verdict = verdict, F_ratio = F_ratio)))
  }
  delta_hat <- unname(d0[1]); slope_hat <- unname(d0[2])

  prop_below <- mean(d$rt <= delta_hat)
  delta_fallback <- FALSE
  delta_used <- delta_hat
  if (prop_below > 0.005) {
    delta_used <- unname(quantile(d$rt, 0.005, type = 1))
    delta_fallback <- TRUE
  }
  keep <- d$rt > delta_used
  dd <- d[keep, ]

  cond_int <- rep(NA_real_, J)
  for (j in seq_len(J)) {
    sel <- cond_j == j
    cj <- xintercept(m_[sel], s_[sel])
    cond_int[j] <- cj[1]
  }
  cond_spread <- if (all(is.finite(cond_int)))
    max(cond_int) - min(cond_int) else NA_real_
  cond_flag <- is.finite(cond_spread) && cond_spread > 50

  ## ---------- log-scale cell stats at delta_used ---------------------
  dv <- dd$rt - delta_used
  key <- interaction(dd$p, dd$c, drop = TRUE)
  ## map cells: recompute cell tables on the kept rows
  n2_mat <- tapply(dv, list(dd$p, dd$c), length)
  ii2 <- which(!is.na(n2_mat) & n2_mat >= 2, arr.ind = TRUE)
  ## align: keep the original cell indexing (cells with >= 2 kept trials)
  ## simple approach: rebuild from scratch and reorder to match ii
  ## (participant and condition indices are the same dimensions)
  Lm <- as.vector(tapply(log(dv), list(dd$p, dd$c), mean)[ii2])
  Vw <- as.vector(tapply(log(dv), list(dd$p, dd$c), var)[ii2])
  n2 <- as.vector(n2_mat[ii2])
  ## the two cell sets can differ slightly (kept-row filter); use the
  ## intersection via a key match
  key1 <- paste(ii[, 1], ii[, 2]); key2 <- paste(ii2[, 1], ii2[, 2])
  ## (cells in ii are guaranteed kept rows: rt > delta for all used rows)
  m2_ <- match(key1, key2)
  if (anyNA(m2_)) {
    verdict <- list(code = "FAIL_IDENTIFICATION",
      msg = "cell mismatch between raw and shifted stats")
    if (verbose) cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
    return(invisible(list(verdict = verdict)))
  }
  Lm <- Lm[m2_]; Vw <- Vw[m2_]; n2 <- n2[m2_]

  sigma2 <- sum((n2 - 1) * Vw) / sum(n2 - 1)
  sigma_hat <- sqrt(sigma2)
  grand_Lm <- mean(Lm)
  cond_L <- tapply(Lm, cond_j, mean)            # length J
  u_i <- tapply(Lm - cond_L[cond_j], part_i, mean)
  mu0 <- grand_Lm
  ## reconstruct per-cell eta (participant and condition effects
  ## estimated on the log scale, noise-smoothed).
  ## CONDITION EFFECTS MUST BE CENTERED DEVIATIONS: cond_L holds the
  ## ABSOLUTE per-condition mean (~5.8), so cond_L[cond_j] added on top
  ## of mu0 would DOUBLE-COUNT the grand mean (v0.3 bug: eta_cell came
  ## out at ~2*mu0, simulated cells at ~exp(11.6) ms, and the null delta
  ## exploded to thousands of ms). Fixed in v0.4; verified against a
  ## line-by-line Python clone of the whole pipeline.
  ## as.numeric(): tapply() returns 1-D ARRAYS and indexing an array
  ## yields an array; downstream, array + matrix throws
  ## "non-conformable arrays". All cell vectors must be plain vectors.
  cond_dev <- as.numeric(cond_L) - grand_Lm
  eta_cell <- mu0 + cond_dev[cond_j] +
    as.numeric(u_i[match(part_i, as.integer(names(u_i)))])

  ## condition-specific sigma
  sigma2_cond <- tapply((n2 - 1) * Vw, cond_j, sum) /
    tapply(n2 - 1, cond_j, sum)
  ## participant log-sigma heterogeneity: excess dispersion of
  ## log within-cell SD of log dv (const-sigma noise: 1/(2(n-1)))
  lsd <- 0.5 * log(Vw)
  noise_lsd <- 1 / (2 * (n2 - 1))
  tau_ls2 <- var(lsd) - mean(noise_lsd)
  tau_ls <- sqrt(max(min(tau_ls2, 0.25^2), 0))

  ## ---------- observed audit statistics ------------------------------
  sigma_reg <- sqrt(log(1 + slope_hat^2))
  ## pooled G1 of dv at delta_used (kept trials)
  g1_pool_obs <- g1_from_moments(mean(dv),
                                 mean((dv - mean(dv))^2),
                                 mean((dv - mean(dv))^3))
  sig_pool_obs <- sigma_from_g1(g1_pool_obs)
  ## z-within-participant
  mu_p <- tapply(dv, dd$p, mean)
  sd_p <- tapply(dv, dd$p, sd)
  zp <- (dv - mu_p[as.character(dd$p)]) / sd_p[as.character(dd$p)]
  g1_z_obs <- g1_from_moments(mean(zp), mean(zp^2), mean(zp^3))
  sig_z_obs <- sigma_from_g1(g1_z_obs)
  ratio_pool_obs <- sigma_reg / sig_pool_obs
  ratio_z_obs    <- sigma_reg / sig_z_obs

  ## ---------- parametric bootstrap simulator ------------------------
  ## cells grouped by (condition, cell size) for vectorized draws
  grp_key <- paste(cond_j, n_, sep = "_")
  grp_names <- unique(grp_key)
  groups <- lapply(grp_names, function(g) {
    idx <- which(grp_key == g)
    list(idx = idx, n = n_[idx][1], part = part_i[idx],
         cond = cond_j[idx][1])
  })
  N_trials <- sum(n_)
  part_levels <- sort(unique(part_i))
  part_rowsum <- function(mat, g) {
    ## aggregate cell rows by participant
    rowsum(mat, g)
  }

  sim_once <- function(eta_v, sd_cell, delta_true) {
    ## belt and braces: no tapply arrays may enter the simulator
    eta_v <- as.numeric(eta_v); sd_cell <- as.numeric(sd_cell)
    S1 <- S2 <- S3 <- numeric(ncell)
    filled <- logical(ncell)
    for (g in groups) {
      ng <- length(g$idx)
      nn <- g$n
      Z <- matrix(rnorm(ng * nn), ng, nn)
      X <- eta_v[g$idx] + Z * sd_cell[g$idx]
      Y <- exp(X)
      Y2 <- Y * Y
      S1[g$idx] <- rowSums(Y)
      S2[g$idx] <- rowSums(Y2)
      S3[g$idx] <- rowSums(Y2 * Y)
    }
    ## delta rule on cell (m, s) of rt = delta_true + Y
    m_rt <- delta_true + S1 / n_
    v_rt <- (S2 - S1^2 / n_) / (n_ - 1)
    v_rt <- pmax(v_rt, 0)
    di <- xintercept(m_rt, sqrt(v_rt))
    if (is.na(di[1])) return(rep(NA_real_, 4))
    d_hat <- di[1]
    sig_reg <- sqrt(log(1 + di[2]^2))
    ## pooled G1 of dv = rt - d_hat = Y + (delta_true - d_hat)
    c0 <- delta_true - d_hat
    s1 <- sum(S1); s2 <- sum(S2); s3 <- sum(S3)
    m1 <- s1 / N_trials + c0
    m2m <- s2 / N_trials + 2 * c0 * s1 / N_trials + c0^2
    m3m <- s3 / N_trials + 3 * c0 * s2 / N_trials +
      3 * c0^2 * s1 / N_trials + c0^3
    ## v0.5 fix: g1 needs CENTRAL moments; m2m/m3m above are raw.
    m2c <- m2m - m1^2
    m3c <- m3m - 3 * m1 * m2m + 2 * m1^3
    g1p <- g1_from_moments(m1, m2c, m3c)
    r_pool <- sig_reg / sigma_from_g1(g1p)
    ## z-within-participant (moments per participant from cell sums)
    Sp <- rowsum(cbind(S1, S2, S3, n_), part_i)
    Np <- Sp[, 4]
    mup <- Sp[, 1] / Np + c0
    shift <- c0 - mup
    ## per-participant central power sums of dv
    Cp2 <- Sp[, 2] + 2 * shift * Sp[, 1] + Np * shift^2
    Cp3 <- Sp[, 3] + 3 * shift * Sp[, 2] +
      3 * shift^2 * Sp[, 1] + Np * shift^3
    ## v0.5 fix: STANDARDIZE per participant, sample SD (n - 1) as on
    ## the observed side; v0.4 computed sdp but never divided by it,
    ## so the simulated z was not standardized (G1 is not invariant to
    ## per-participant scaling).
    sdp <- sqrt(pmax(Cp2 / (Np - 1), 1e-12))
    T2 <- sum(Cp2 / sdp^2)
    T3 <- sum(Cp3 / sdp^3)
    g1z <- (T3 / N_trials) / (T2 / N_trials)^1.5
    r_z <- sig_reg / sigma_from_g1(g1z)
    c(d_hat, sig_reg, r_pool, r_z)
  }

  run_scenario <- function(sd_cell, tau_ls_sc = 0, label = "") {
    tryCatch({
      set.seed(seed)
      out <- matrix(NA_real_, nsim, 4)
      sd_use <- sd_cell
      for (b in seq_len(nsim)) {
        if (tau_ls_sc > 0) {
          lsig <- exp(rnorm(P, 0, tau_ls_sc))   # per participant
          sd_use <- rep(sigma_hat * lsig[part_i], length.out = ncell)
        }
        out[b, ] <- sim_once(eta_v = eta_cell, sd_cell = sd_use,
                             delta_true = delta_used)
      }
      if (verbose) {
        cat("  scenario:", label, " delta bias:",
            round(mean(out[, 1], na.rm = TRUE) - delta_used, 1),
            "ms\n")
      }
      out
    }, error = function(e) {
      if (verbose) {
        cat("SIM ERROR in scenario [", label, "]: ",
            conditionMessage(e), "\n", sep = "")
      }
      NULL
    })
  }

  ## scenario 1: constant sigma
  sd_s1 <- rep(sigma_hat, ncell)
  sim1 <- run_scenario(sd_s1, 0, "constant sigma")
  if (is.null(sim1)) {
    if (verbose) {
      cat("(re-running ONE unprotected replicate to surface the error.\n",
          " The function will now stop with the real error; traceback()\n",
          " shows the failing line. Paste both back.)\n", sep = "")
      set.seed(seed)
      sim_once(eta_cell, sd_s1, delta_used)
    }
    verdict <- list(code = "FAIL",
      msg = "parametric calibration failed (simulation error; see above)")
    if (verbose) cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
    return(invisible(list(verdict = verdict, delta = delta_used)))
  }
  delta_null1 <- sim1[, 1]
  delta_bias <- mean(delta_null1, na.rm = TRUE) - delta_used
  delta_bc <- delta_used - delta_bias
  ratio_null1 <- sim1[, 3:4]

  p_pool <- two_sided_p(ratio_pool_obs, ratio_null1[, 1])
  p_z    <- two_sided_p(ratio_z_obs,    ratio_null1[, 2])
  p_min1 <- min(p_pool, p_z, na.rm = TRUE)

  verdict <- NULL
  if (p_min1 >= 0.05) {
    verdict <- list(code = "PASS",
      msg = paste0("both skewness statistics inside the calibrated null ",
                   "(p = ", format(round(p_min1, 3)), "). Shifted lognormal ",
                   "plausible; delta = ", round(delta_used, 1),
                   " ms (bias-corrected ", round(delta_bc, 1), " ms)."))
  } else {
    ## escalation 1: condition-specific sigma
    ## (as.numeric for the same tapply-array reason; note: no rep()
    ## here - sigma2_cond[cond_j] is already per-cell, length ncell)
    sd_s2 <- sqrt(as.numeric(sigma2_cond[cond_j]))
    sim2 <- run_scenario(sd_s2, 0, "condition-specific sigma")
    p2 <- NA_real_
    if (!is.null(sim2)) {
      p_pool2 <- two_sided_p(ratio_pool_obs, sim2[, 3])
      p_z2    <- two_sided_p(ratio_z_obs,    sim2[, 4])
      p2 <- min(p_pool2, p_z2, na.rm = TRUE)
    }
    if (is.finite(p2) && p2 >= 0.05) {
      verdict <- list(code = "CAVEAT_COND_SIGMA",
        msg = paste0("consistent with a lognormal whose sigma differs ",
                     "by condition (p = ", format(round(p2, 3)),
                     "). Delta = scale calibration only; conclusions must ",
                     "rest on demonstrated delta-insensitivity. Report ",
                     "the per-condition intercept spread (",
                     round(cond_spread, 1), " ms)."))
    } else {
      ## escalation 2: participant log-sigma heterogeneity
      sim3 <- NULL
      if (tau_ls > 0.01) {
        sim3 <- run_scenario(sd_s1, tau_ls,
                             "participant sigma heterogeneity")
      }
      p3 <- NA_real_; bias3 <- NA_real_
      if (!is.null(sim3)) {
        p_pool3 <- two_sided_p(ratio_pool_obs, sim3[, 3])
        p_z3    <- two_sided_p(ratio_z_obs,    sim3[, 4])
        p3 <- min(p_pool3, p_z3, na.rm = TRUE)
        bias3 <- mean(sim3[, 1], na.rm = TRUE) - delta_used
      }
      if (is.finite(p3) && p3 >= 0.05 && abs(bias3) <= 25) {
        verdict <- list(code = "CAVEAT_PART_SHAPE",
          msg = paste0("consistent with participant-level shape (sigma) ",
                       "heterogeneity (tau_log_sigma = ", round(tau_ls, 3),
                       "); delta bias under this truth ",
                       round(bias3, 1), " ms. Delta = scale calibration ",
                       "only; conclusions must rest on demonstrated ",
                       "delta-insensitivity."))
      } else if (is.finite(p3) && p3 >= 0.05) {
        verdict <- list(code = "FAIL_SHAPE_HETEROGENEITY",
          msg = paste0("participant-level shape heterogeneity explains the ",
                       "audit but corrupts the rule (delta bias ",
                       round(bias3, 1), " ms under that truth). Do not ",
                       "trust delta."))
      } else {
        verdict <- list(code = "FAIL",
          msg = paste0("no lognormal variant (constant sigma, ",
                       "condition-specific sigma, participant sigma ",
                       "heterogeneity) reproduces the observed skewness ",
                       "(pooled-G1 ratio ", round(ratio_pool_obs, 3),
                       ", z-within ratio ", round(ratio_z_obs, 3),
                       " vs null means ", round(mean(ratio_null1[, 1]), 3),
                       " / ", round(mean(ratio_null1[, 2]), 3),
                       "). Delta = scale calibration only; conclusions ",
                       "must rest on demonstrated delta-insensitivity."))
      }
    }
  }

  ## ---------- nonparametric participant bootstrap --------------------
  np_ci <- c(NA_real_, NA_real_)
  idx_by_part <- split(seq_len(ncell), part_i)
  pnames <- names(idx_by_part)
  set.seed(seed + 1)
  bd <- numeric(B_np)
  for (b in seq_len(B_np)) {
    rows <- unlist(idx_by_part[sample(pnames, replace = TRUE)],
                   use.names = FALSE)
    xi <- xintercept(m_[rows], s_[rows])
    bd[b] <- if (is.na(xi[1])) NA_real_ else xi[1]
  }
  bd <- bd[is.finite(bd)]
  if (length(bd) >= 50) np_ci <- quantile(bd, c(.025, .975))

  ## ---------- report -------------------------------------------------
  if (verbose) {
    cat("\n=== audit_shift_ln ===\n")
    cat("cells:", ncell, " participants:", length(unique(part_i)),
        " conditions:", J, " trials:", nrow(d), "\n")
    cat("identification F-ratio:", round(F_ratio, 1),
        if (ident_warn) " (WARN: weak between-cell mean spread)" else "",
        "\n")
    cat("delta (mean-SD rule):", round(delta_used, 1), "ms",
        if (delta_fallback) "(quantile fallback)" else "", "\n")
    cat("parametric bias estimate:", round(delta_bias, 1),
        "ms -> bias-corrected delta:", round(delta_bc, 1), "ms\n")
    cat("parametric null delta 95%:",
        paste(round(quantile(delta_null1, c(.025, .975), na.rm = TRUE), 1),
              collapse = " - "), "ms\n")
    cat("nonparametric CI:", paste(round(np_ci, 1), collapse = " - "),
        "ms (", length(bd), "draws)\n")
    cat("per-condition intercept spread:",
        if (is.finite(cond_spread)) round(cond_spread, 1) else "NA",
        "ms", if (cond_flag) "(WARN > 50)" else "", "\n")
    cat("sigma_reg:", round(sigma_reg, 3),
        " sigma_skew pooled:", round(sig_pool_obs, 3),
        " z-within:", round(sig_z_obs, 3), "\n")
    cat("ratio pooled-G1:", round(ratio_pool_obs, 3),
        " vs null", paste(round(quantile(ratio_null1[, 1],
          c(.025, .975), na.rm = TRUE), 3), collapse = " - "),
        " (p =", format(round(p_pool, 3)), ")\n")
    cat("ratio z-within:", round(ratio_z_obs, 3),
        " vs null", paste(round(quantile(ratio_null1[, 2],
          c(.025, .975), na.rm = TRUE), 3), collapse = " - "),
        " (p =", format(round(p_z, 3)), ")\n")
    cat("tau_log_sigma (excess cell-SD dispersion):", round(tau_ls, 3),
        "\n")
    cat("VERDICT:", verdict$code, "-", verdict$msg, "\n")
  }

  invisible(list(
    verdict = verdict,
    delta = delta_used, delta_bc = delta_bc,
    delta_bias_est = delta_bias,
    delta_null = delta_null1,
    np_ci = np_ci,
    F_ratio = F_ratio, ident_warn = ident_warn,
    cond_intercepts = cond_int, cond_spread = cond_spread,
    cond_flag = cond_flag, delta_fallback = delta_fallback,
    prop_below = prop_below,
    sigma_reg = sigma_reg, sigma_skew_pooled = sig_pool_obs,
    sigma_skew_z = sig_z_obs,
    ratio_pool = ratio_pool_obs, ratio_z = ratio_z_obs,
    ratio_null = ratio_null1,
    p_pool = p_pool, p_z = p_z,
    sigma_hat = sigma_hat, tau_log_sigma = tau_ls,
    cells = data.frame(part = part_i, cond = cond_j, n = n_,
                       mean = m_, sd = s_)
  ))
}

## the delta to use: the bias-corrected rule estimate if it passes the
## support check (at most 0.5% of the trials at or below it), else the
## rule estimate (which the audit already moved to the 0.5% quantile when
## it failed the check), else 0 (an unshifted lognormal); a negative
## estimate means no shift and gives 0
.sla_select <- function(audit, rt) {
  rt <- rt[is.finite(rt)]
  ok <- function(x) is.finite(x) && mean(rt <= x) <= 0.005
  if (is.null(audit) || is.null(audit$delta))
    return(list(delta = 0, source = "none",
                why = if (is.null(audit)) "the audit failed"
                      else paste0("no rule estimate (", audit$verdict$code, ")")))
  for (nm in c("delta_bc", "delta")) {
    x <- audit[[nm]]
    if (is.null(x) || !is.finite(x)) next
    if (x <= 0) return(list(delta = 0, source = nm,
                            why = paste0("the ", if (nm == "delta_bc")
                              "bias-corrected " else "", "rule estimate (",
                              round(x, 1), " ms) is not above 0: no shift")))
    if (ok(x)) return(list(delta = x, source = nm, why = ""))
  }
  list(delta = 0, source = "none",
       why = "no estimate passed the 0.5% support check")
}

## the delta sensitivity grid (as in pipeline_shift_lognormal): delta,
## the rule estimate and the participant-bootstrap CI; for CAVEAT / FAIL
## verdicts also delta -/+ the parametric bias estimate. Only values that
## pass the support check (<= 0.5% of the trials at or below them) and are
## not negative.
.sla_grid <- function(audit, delta, rt) {
  rt <- rt[is.finite(rt)]
  g <- delta
  if (!is.null(audit) && !is.null(audit$delta)) {
    if (is.finite(audit$delta)) g <- c(g, audit$delta)
    if (!is.null(audit$np_ci) && all(is.finite(audit$np_ci)))
      g <- c(g, audit$np_ci)
    code <- audit$verdict$code
    if ((startsWith(code, "CAVEAT") || startsWith(code, "FAIL")) &&
        is.finite(audit$delta_bias_est))
      g <- c(g, delta + abs(audit$delta_bias_est),
             delta - abs(audit$delta_bias_est))
  }
  g <- pmax(g[is.finite(g)], 0)
  g <- g[vapply(g, function(x) mean(rt <= x) <= 0.005, TRUE)]
  sort(unique(round(c(delta, g), 1)))
}
## ===== END SHARED SHIFT AUDIT ================================================

## ----------------------------- FUNCTION SIGNATURE ---------------------------
## All settings from modules 1-3 are arguments with the same defaults as v0.3.
## Column arguments accept the exact column name, or "auto" to detect it.

optimize_lme <- function(
    data_file,                                # .xlsx / .xls / .csv, set your full path
    sheet_no         = 1,                    # xlsx sheet (name or number); ignored for csv
    ## ---- columns: exact names, or "auto" to detect heuristically ----
    col_part         = "auto",               # participant column
    col_item         = "auto",               # item column ("" = no item factor: participants-only design)
    col_dv           = "auto",               # dependent variable (e.g. RT)
    col_acc          = "auto",               # accuracy column, "auto" or "" if none
    col_A            = "auto",               # factor A (legacy argument, still
    col_B            = "auto",               # accepted; factors = c(...) wins)
    factors          = "auto",               # factor columns: c("F1", "F2", ...),
    # or "auto" to detect them; each
    # factor needs >= 2 levels (any
    # number of levels); a SINGLE factor
    # is allowed when covariates are
    # present. giving factors
    # (or covariates) explicitly means
    # the FULL model: auto-detection is
    # then disabled for the other list
    # too (leftover columns are NOT
    # auto-added as factors/covariates)
    covariates       = "auto",               # continuous IV columns: c("Cov1", ...),
    # "auto" to detect (numeric columns with
    # > 10 distinct values that are neither
    # roles nor factors), character(0) = none.
    # Mean-centered for the fit, original
    # units in the figures; FIXED effects
    # only (no random slopes: item-level
    # covariates have no by-item slope
    # variation, by-participant slopes are
    # rarely used and singular-prone)
    cov_cross        = TRUE,                 # TRUE: cross the covariates with the
    # factor terms (Cov + Cov x F fixed
    # interactions); FALSE: additive
    ask              = TRUE,                 # DEPRECATED: kept for
    # backward compatibility, now
    # ignored. Detection no longer
    # shows pick menus; doubtful
    # cases are resolved automatically
    # (with a NOTE) and reviewed at the
    # confirm_call prompt instead
    confirm_call     = TRUE,                 # after detection, print the full
    # hypothesized call with all
    # RESOLVED values (auto-detected
    # columns filled in) and ask for
    # confirmation before anything is
    # fitted: run (GUI dialog, Enter-
    # like) or stop with the instruction
    # to correct the call and re-run.
    # The dialog cannot consume queued
    # console lines; a console fallback
    # (Enter = run) is used only when no
    # GUI dialog is available. FALSE =
    # never ask (also automatic in
    # non-interactive sessions)
    acc_correct_val  = 1,                    # value coding a correct trial
    keep_correct     = TRUE,                 # FALSE also keeps error trials
    ## ---- DV cleaning (module 1) ----
    dv_is_rt         = "auto",               # is the DV a response time in ms? "auto",
                                             # TRUE or FALSE; decides about the RT limits
    dv_min           = "auto",               # plausibility bounds: "auto" applies the RT
    dv_max           = "auto",               # limits max(200, median/6) and
    # max(3000, 2.5 x median) only when the DV
    # looks like RTs (median inside the window
    # below); any other DV (ratings, scores,
    # ...) gets NO bounds; explicit numbers
    # always win, NA disables a bound
    dv_rt_lo         = 450,                  # the DV counts as RT-like when its
    dv_rt_hi         = 1000,                 # median is at least this and at most this
    outlier_rule     = "median",             # "median" (the limits above, nothing
                                             # else), "adjbox" (adds the adjusted
                                             # boxplot), "fixed" or "none"
    outlier_scope    = "participant",        # adjbox per participant or "global"
    box_coef         = 3.0,                  # adjbox fence multiplier; 3 = conservative,
                                             # minimal trimming (Miller, 2023: aggressive
                                             # exclusion does more harm than good)
    acc_flag_min     = 0.85,                 # flag participants below this fraction correct
    pair_hi          = 0.90,                 # within-items detection threshold
    pair_lo          = 0.10,                 # between-items detection threshold
    typo_level_max   = 5,                    # a factor level with at most this
                                            # many trials is treated as a data
                                            # error and stops the run (0/NA
                                            # disables the check)
    drop_rare_levels = FALSE,                # TRUE: delete rows with rare factor
                                            # levels instead of stopping (each
                                            # drop is reported in the audit)
    ## ---- model family ----
    family_choice    = "auto",               # "auto", "lognormal_shift", "gamma_shift",
                                             # "gaussian", "binomial"; auto: shifted
                                             # LOGNORMAL for skewed RT-like DVs (v2)
    skew_gamma_min   = 0.5,                  # min |skewness| for the auto skewed-RT
                                             # family (shifted lognormal since v2;
                                             # name kept for compatibility)
    ## ---- gamma-shift profiling (module 2) ----
    shift_step       = 25,                   # coarse shift (delta) grid step in ms
    shift_margin     = 5,                    # shift stays at least this far below min RT
    shift_max_candidates = 24,              # cap on coarse-grid points
    shift_refine     = TRUE,                 # second, finer pass around the best shift
    shift_audit_nsim = 200,                  # shifted lognormal: parametric-bootstrap
                                             # draws of the delta audit (mean-SD rule)
    shift_audit_B    = 1000,                 # participant-bootstrap draws (delta CI)
    shift_audit_seed = 1,                    # seed of both bootstraps (reproducible)
    shift_sensitivity = TRUE,                # refit the final RT model over the delta
                                             # grid and report how much the results move
    ## ---- parallel + pruning (module 2) ----
    USE_PARALLEL     = "auto",               # "auto", TRUE, FALSE (profile + model batch)
    PAR_MIN_SEC      = 20,                   # auto: go parallel above this estimated serial time
    singular_tol     = 1e-4,                 # singular-fit tolerance (lme4's own default):
                                             # isSingular() tolerance; an SD below
                                             # this x the trial-level SD counts as
                                             # pinned at 0; a correlation matrix with
                                             # an eigenvalue below it is rank-deficient
    corr_tol         = 0.995,                # |correlation| at or above this counts as pinned
    max_prune_steps  = 12,                   # safety cap on pruning iterations per model
    stable_tol       = 0.10,                 # relative estimate change tolerated for STABLE
    stable_se_frac   = 0.5,                  # a change must ALSO exceed this
                                             # fraction of the (larger) SE to be
                                             # SENSITIVE: near-zero estimates give
                                             # huge percentages on trivial absolute
                                             # changes; 0 disables (old behavior)
    report_zero_corr = TRUE,                 # also fit and report the zero-correlation variant
    gaussian_companion  = "inverse",         # RT only: refit the PRUNED structure as a
                                            # plain gaussian LMM on an easily interpreted
                                            # transformation of the DV, as a companion
                                            # reported in the Robustness section (never
                                            # the primary model). "inverse" (default):
                                            # 1000/DV, the speed scale (higher = faster);
                                            # "log": log(DV - delta), with the primary
                                            # model's shift estimate (plain log(DV) if
                                            # none); "none": skip. Gives the lmerTest
                                            # type 3 table and a fit lme_eff_sizes()
                                            # can process; accuracy stays binomial
    ## ---- report (module 3) ----
    write_report_html   = TRUE,              # report.html next to the data file
    write_technical_txt = TRUE,              # technical.txt for the reviewer/methodologist
    save_model          = TRUE,              # saveRDS the full result (fits incl.)
    # as <data>_optimize_lme.rds; reload
    # with readRDS(), no refit needed
    ## ---- post-hoc condition means (module 3, stage 3) ----
    posthoc_means     = TRUE,                # estimated condition means + Wald 95% CIs,
    # one forest-style figure per effect family
    posthoc_ref_line  = "grand",               # reference line in those figures:
    # "grand" (grand mean), "zero", "none"
    fig_digits          = 2,                 # decimals in report tables (RT)
    use_kenward_roger   = "auto",            # gaussian primary DV only (KR undefined
                                            # for GLMMs). "auto" (default): the type 3
                                            # lmerTest table is always fitted, with
                                            # Kenward-Roger df below kr_max_n trials
                                            # and Satterthwaite df above; TRUE forces
                                            # Kenward-Roger at any size; FALSE skips
                                            # the lmerTest refit entirely (Wald z)
    kr_max_n            = 2000,              # trials above which "auto" uses
                                            # Satterthwaite df instead of Kenward-Roger
                                            # (KR memory grows with the SQUARE of the
                                            # number of trials: 6177 trials took
                                            # > 6 GB and killed the session, and the
                                            # refit once sat > 1.5 h on 13,104
                                            # trials); TRUE overrides it (with a
                                            # warning above this size); Inf = never
                                            # Satterthwaite under "auto"
    report_sig_digits  = 5,                 # NUMBER PRECISION: reported numbers
                                            # are printed with this many
                                            # SIGNIFICANT digits (default 5:
                                            # 4 decimals below 10, 3 below
                                            # 100, and so on; trailing zeros
                                            # trimmed), so a log-transformed
                                            # DV (lgRT ~ 2.7) keeps as much
                                            # relative precision as a DV in
                                            # ms (~550). Set 0 (or NA) for
                                            # the old fixed-decimals output.
    use_lrt_accuracy    = TRUE,              # accuracy: likelihood-ratio drop-one tests
    typ_rt_sizes  = "auto",                # typical effect sizes (DV units) for the RT table;
                                            # "auto" = 5/10/15/20/25/30 for ms-scale DVs,
                                            # 0.05/0.1/0.25/0.5 x SD for other continuous DVs
                                            # (log RT, ratings); or pass c(...) explicitly
    typ_acc_sizes = c(5, 10, 15, 20)         # typical accuracy differences (% points)
    ,
    acc_min_err_per_par = 10,               # accuracy: start from the zero-correlation
                                            # structure when there are fewer errors than
                                            # this per variance-covariance parameter of
                                            # the correlated maximal structure (Inf =
                                            # always zero-correlation, 0 = always maximal)
    acc_max_error_rate = 0.025,             # CEILING SKIP: when the overall error
                                            # rate is below this, the accuracy
                                            # GLMM is skipped (near the response
                                            # floor, log-odds effects reflect
                                            # the ceiling, not the design); the
                                            # skip and its reason are printed
                                            # and written into report.html and
                                            # technical.txt. 0 or NA disables
                                            # the check (always run accuracy)
    accuracy_analysis  = "ask",             # HIGH-ACCURACY ASK ZONE: when the
                                            # overall accuracy is ABOVE 95%
                                            # (error rate below 5%, but above
                                            # the ceiling skip), the accuracy
                                            # GLMM is near the response
                                            # ceiling: the random-effect
                                            # structure is weakly identified
                                            # (often singular) and the accuracy
                                            # fits (maximal + zero-correlation
                                            # + pruning) add substantial run
                                            # time. "ask" (default): an
                                            # interactive question with this
                                            # warning (non-interactive sessions
                                            # get the warning printed and the
                                            # analysis RUNS as before; set
                                            # FALSE to skip in scripts).
                                            # TRUE = always run, no question.
                                            # FALSE = never run. The ceiling
                                            # skip (acc_max_error_rate) always
                                            # wins over both.
    acc_ask_error_rate = 0.05,               # ASK ZONE BOUNDARY: the accuracy
                                            # question (accuracy_analysis =
                                            # "ask") is asked when the overall
                                            # ERROR RATE is below this
                                            # (default 0.05: accuracy above
                                            # 95%). RAISE it (e.g. 0.08 =
                                            # accuracy above 92%) when such
                                            # data still produce a singular,
                                            # unstable accuracy model; the
                                            # question then appears earlier.
                                            # Only relevant with
                                            # accuracy_analysis = "ask"
    item_slopes      = TRUE,                 # v2.0.4: FALSE = start without by-item random
                                            # slopes (very large designs: the exception
                                            # "no_item_slopes" of the JoC protocol).
                                            # Tests can then be too liberal when the
                                            # effect differs between items; flagged
    stage3_deadline_min = 60,                # (v2.0.4: was Inf)
                                            # SOFT TIME LIMIT in minutes for the
                                            # maximal-model batch + all pruning
                                            # refits (counted from the start of
                                            # module 2). Fits already in flight
                                            # run to completion (but at most
                                            # until fit_timeout_min); once the
                                            # deadline passes no NEW fit is
                                            # started: pruning stops at the
                                            # current model, the accuracy model
                                            # is skipped, and the run wraps up
                                            # with a clear note in the console,
                                            # report.html and technical.txt.
                                            # Inf = no limit
    fit_timeout_min    = 30,                 # HARD PER-FIT TIME LIMIT in minutes:
                                            # any SINGLE model fit (maximal,
                                            # batch jobs, pruning refits,
                                            # accuracy model; for the gamma
                                            # family the whole optimizer ladder
                                            # counts as ONE fit) is interrupted
                                            # with a clear error and treated
                                            # like any failed fit, so a hanging
                                            # or extremely slow model cannot
                                            # freeze the run. The limit is
                                            # checked between optimizer
                                            # iterations (every call back into
                                            # R); one uninterrupted C/Fortran
                                            # stretch cannot be cut mid-way.
                                            # Inf (or <= 0) disables the limit;
                                            # RAISE it for really complex
                                            # analyses (large data sets, many
                                            # random effects, gamma family)
    use_checkpoints     = FALSE,            # CHECKPOINTS (opt-in, default
                                            # OFF): when TRUE, every completed
                                            # fit (batch fits and pruning
                                            # steps) is appended to
                                            # <data>_optimize_lme_checkpoints.rds
                                            # next to the data file, and a
                                            # re-run on the same data (same
                                            # file name, row counts, factors,
                                            # family, program version) reuses
                                            # them instead of refitting
                                            # (announced on the console and in
                                            # both reports). Default FALSE:
                                            # every run refits from scratch, so
                                            # no one mistakes a re-used
                                            # previous analysis for a fresh
                                            # one; the saved result rds can
                                            # always be reloaded manually
                                            # with readRDS(). Delete the file
                                            # to discard the checkpoints
    log_runtime         = TRUE,             # RUNTIME LOG: append one csv row of
                                            # measured stage durations per run
                                            # to ol_runtime_log.csv; the log is
                                            # used to calibrate the time
                                            # estimates on later runs of the
                                            # SAME machine (median of
                                            # measured/heuristic over all
                                            # earlier rows of that machine; at
                                            # least 3 rows needed, otherwise
                                            # the default one-point
                                            # calibration stays active).
                                            # FALSE disables both logging and
                                            # calibration
    runtime_log_file    = "auto",           # "auto" = ol_runtime_log.csv next
                                            # to the SCRIPT if its directory
                                            # was captured at source time
                                            # (source("path") or RStudio's
                                            # Source button); fallback: next
                                            # to the data file when the code
                                            # was pasted/run as a selection.
                                            # Or give a full path
    bayes_arbiter     = "ask",             # BAYESIAN ARBITER (brms/Stan):
                                            # when an effect is flagged SENSITIVE,
                                            # refit the MAXIMAL structure with
                                            # weakly informative priors to decide
                                            # between the maximal and pruned
                                            # estimates, and write the verdict
                                            # into both reports and the rds.
                                            # "ask" = GUI dialog with a time
                                            # estimate after the MLE fits
                                            # (non-interactive sessions skip);
                                            # TRUE = run without asking whenever
                                            # something is SENSITIVE; FALSE =
                                            # never run (the reports keep the
                                            # standalone-script advice)
    bayes_backend     = "rstan",            # BAYESIAN ARBITER ENGINE:
                                            # "rstan" (robust, default; needs a
                                            # local C++ toolchain) or "stanli"
                                            # (fast: brms' precompiled-runtime
                                            # backend, no C++ toolchain, no
                                            # local model compilation; needs
                                            # the stanli package >= 0.25.0 and
                                            # its runtime installed once:
                                            # install.packages("stanli",
                                            # repos = "https://seantalts.r-universe.dev")
                                            # then stanli::stanli_install()).
                                            # Unavailable stanli falls back to
                                            # "rstan" with a NOTE
    show_progress = TRUE                     # live progress: an HTML page in
                                            # the RStudio Viewer pane (brms
                                            # style); one console line per stage
                                            # outside RStudio; FALSE = silent
) {
  
  ## ------------------------- DATA FRAME INPUT ---------------------------------
  ## optimize_lme() accepts BOTH a file path ("mydata.xlsx") and a data
  ## frame passed directly: optimize_lme(mydata). For a data frame the
  ## object is used as-is (no file is read, sheet_no is ignored) and all
  ## output files get a name derived from the object name used in the call.
  ol_df_input <- NULL
  if (is.matrix(data_file) || is.data.frame(data_file)) {
    ol_df_input <- as.data.frame(data_file)
    nm <- tryCatch(deparse(substitute(data_file))[1], error = function(e) "")
    nm <- gsub("[^[:alnum:]_.-]+", "_", nm)
    if (!length(nm) || !nzchar(nm)) nm <- "data"
    data_file <- paste0(nm, ".csv")
    message(paste0("NOTE: data frame input '", nm,
                   "' is used directly; no file is read ",
                   "(all output files are named after it)."))
  } else if (!is.character(data_file) || length(data_file) != 1L) {
    stop(paste0("data_file must be a single file path (.xlsx/.xls/.csv) ",
                "or a data frame, e.g. optimize_lme(\"mydata.xlsx\") or ",
                "optimize_lme(mydata)"))
  }
  
  ## ------------------- LOGICAL SWITCHES (robust coercion) --------------------
  ## R's && only accepts a single TRUE/FALSE (or a number): NULL, a string
  ## ("TRUE", "yes", "auto") or a vector stops the run hours later with
  ## "invalid 'x' type in 'x && y'". The report switches are therefore
  ## normalized HERE, once: TRUE/FALSE, 1/0, "TRUE"/"FALSE", "yes"/"no",
  ## "auto" (= TRUE) are accepted; NULL/NA fall back to the default (TRUE)
  ## with a note; anything else stops immediately with a clear message.
  ol_as_flag <- function(x, name, default = TRUE) {
    if (is.null(x) || length(x) == 0L ||
        (length(x) == 1L && is.na(x))) {
      message(sprintf("NOTE: %s was NULL/NA; using the default %s",
                      name, default))
      return(default)
    }
    if (length(x) > 1L)
      stop(sprintf("%s must be a single TRUE or FALSE (got %d values)",
                   name, length(x)))
    if (is.logical(x)) return(x)
    if (is.numeric(x)) return(x != 0)
    if (is.character(x) || is.factor(x)) {
      v <- tolower(trimws(as.character(x)))
      if (v %in% c("true", "t", "yes", "y", "1", "auto", "on")) return(TRUE)
      if (v %in% c("false", "f", "no", "n", "0", "off")) return(FALSE)
    }
    stop(sprintf("%s must be TRUE or FALSE (got %s of class %s)",
                 name, paste(deparse(x), collapse = ""),
                 paste(class(x), collapse = "/")))
  }
  ## v2: use_kenward_roger accepts "auto" (the default), resolved AFTER the
  ## data are read (it depends on the number of modelled trials); TRUE/FALSE
  ## pass through the normal flag check. ol_as_flag maps "auto" to TRUE, so
  ## "auto" must be intercepted BEFORE that call.
  if (is.character(use_kenward_roger) && length(use_kenward_roger) == 1L &&
      tolower(trimws(use_kenward_roger)) == "auto") {
    use_kenward_roger <- "auto"
  } else {
    use_kenward_roger <- ol_as_flag(use_kenward_roger, "use_kenward_roger")
  }
  use_lrt_accuracy  <- ol_as_flag(use_lrt_accuracy,  "use_lrt_accuracy")

  ## ------------------- NUMBER FORMATTING (size-dependent precision) ----------
  ## A log-transformed DV (lgRT ~ 2.7) needs more decimals than a DV in ms
  ## (~550). With report_sig_digits = 5, numbers are printed with 5
  ## SIGNIFICANT digits - i.e. 4 decimals below 10, 3 below 100, 2 below
  ## 1000, and so on - so every scale keeps the same RELATIVE precision and
  ## small numbers keep all their information; trailing zeros are trimmed
  ## (97.9 prints as 97.9, not 97.900). report_sig_digits = 0 restores the
  ## old fixed-decimals behavior everywhere below.
  ol_fmt_num <- function(x, min_digits = 0) {
    sg <- suppressWarnings(as.integer(report_sig_digits))
    if (!isTRUE(sg > 0)) return(NULL)
    fmt1 <- function(v) {
      if (is.na(v)) return("NA")
      d <- if (v == 0) min_digits else
        max(min_digits, sg - 1 - floor(log10(abs(v))))
      s <- formatC(round(v, d), format = "f", digits = d)
      s <- sub("(\\..*?)0+$", "\\1", s)   # trim ALL trailing zeros (lazy .*)
      sub("\\.$", "", s)                 # trim a dangling decimal point
    }
    if (length(x) > 1) vapply(x, fmt1, "") else fmt1(x)
  }
  ol_fmt_on <- function() isTRUE(suppressWarnings(
    as.integer(report_sig_digits)) > 0)
  
  ## --------------------------- PROGRESS DISPLAY ---------------------------------
  ## Live progress (brms-style): a self-refreshing HTML page shown in RStudio's
  ## Viewer pane (RStudio can display local web content from tempdir(); the
  ## page reloads itself every 10 s and each update rewrites it). Outside
  ## RStudio it falls back to one console line per stage. show_progress =
  ## FALSE disables both. It never touches the analysis, only reporting.
  ol_prog <- local({
    t0 <- Sys.time()
    active <- isTRUE(show_progress)
    in_rs <- active &&
      requireNamespace("rstudioapi", quietly = TRUE) &&
      rstudioapi::isAvailable()
    pg_file <- file.path(tempdir(), "optimize_lme_progress.html")
    n_stage <- 0L; labels <- character(0); detail <- "starting"
    shown <- FALSE
    t_marks <- numeric(0)   # Sys.time() when each stage STARTED; used for
                            # the runtime section of technical.txt (the
                            # timestamps are recorded even when the display
                            # itself is off: update() checks active, step()
                            # does not)
    esc <- function(s) {
      s <- gsub("&", "&amp;", s, fixed = TRUE)
      s <- gsub("<", "&lt;", s, fixed = TRUE)
      gsub(">", "&gt;", s, fixed = TRUE)
    }
    fmt_el <- function() {
      ## sprintf %d needs integers, not doubles
      s <- as.integer(difftime(Sys.time(), t0, units = "secs"))
      sprintf("%d:%02d:%02d", s %/% 3600L, (s %/% 60L) %% 60L, s %% 60L)
    }
    write_page <- function() {
      rows <- vapply(seq_along(labels), function(i) {
        mark <- if (i < n_stage) "done" else if (i == n_stage) "run" else "wait"
        pre <- if (mark == "done") "[x] " else if (mark == "run") "[>] " else "[ ] "
        paste0("<li class='", mark, "'>", esc(pre), i, ". ", esc(labels[i]),
               if (i == n_stage) paste0(" &nbsp;--&nbsp; ", esc(detail)) else "",
               "</li>")
      }, character(1))
      html <- paste0(
        "<!DOCTYPE html><html><head><meta charset='utf-8'>",
        "<meta http-equiv='refresh' content='10'>",
        "<title>optimize_lme progress</title>",
        "<style>body{font-family:sans-serif;font-size:13px;margin:12px}",
        "li.run{font-weight:bold}li.wait{color:#999}li.done{color:#062}",
        ".hd{font-size:15px;font-weight:bold;margin-bottom:6px}",
        ".dt{color:#666;margin-top:6px}</style></head><body>",
        "<div class='hd'>optimize_lme: ", esc(basename(data_file)), "</div>",
        "<ol style='padding-left:22px'>", paste(rows, collapse = ""), "</ol>",
        "<div class='dt'>elapsed ", fmt_el(),
        " | this page refreshes every 10 s</div>",
        "</body></html>")
      cat(html, file = pg_file)
    }
    update <- function(console) {
      ## the progress display must NEVER break the analysis: any error
      ## inside it switches it off with one visible warning and the
      ## program continues; only the display stops updating
      if (!active) return(invisible(NULL))
      ok <- try({
        if (in_rs) {
          write_page()
          if (!shown) {
            shown <<- TRUE
            rstudioapi::viewer(pg_file)
          }
        }
        if (console)
          cat(sprintf("[progress] stage %d/%d: %s (%s elapsed)\n",
                      n_stage, length(labels), detail, fmt_el()))
      }, silent = TRUE)
      if (inherits(ok, "try-error")) {
        active <<- FALSE
        warning(sprintf(
          paste0("progress display failed at stage %d and was switched ",
                 "off; the analysis is not affected: ",
                 conditionMessage(attr(ok, "condition"))),
          n_stage))
      }
      invisible(NULL)
    }
    list(
      start = function(labs) {
        labels <<- labs; n_stage <<- 1L; detail <<- labs[1]
        t_marks <<- c(Sys.time()); update(TRUE)
      },
      step = function(i, d = "") {
        n_stage <<- i
        t_marks[i] <<- Sys.time()
        if (i <= length(labels)) detail <<- labels[i]
        if (!is.null(d) && nzchar(d)) detail <<- d
        update(TRUE)
      },
      detail = function(d) { detail <<- d; update(FALSE) },
      done = function() {
        n_stage <<- length(labels)
        detail <<- "done"
        t_marks[length(labels) + 1L] <<- Sys.time()
        update(TRUE)
      },
      times = function() {
        list(labels = labels, t_marks = t_marks, t0 = t0)
      }
    )
  })
  ol_prog_stages <- c(
    "Data audit and filtering (module 1)",
    "RT family diagnosis and shift profiling",
    "Maximal model batch (RT, accuracy, zero-correlation)",
    "Pruning the RT model",
    "Accuracy model, zero-correlation variants, Bayesian arbiter",
    "Type 3 tests (Kenward-Roger/Satterthwaite), post-hoc means and effect sizes",
    "Writing report.html and technical.txt")

  ## --------------------------- FILE READER ------------------------------------
  
  read_long_file <- function(file, sheet_no) {
    if (!is.null(ol_df_input))
      return(ol_df_input)
    if (grepl("\\.xlsx?$", file, ignore.case = TRUE)) {
      if (!requireNamespace("readxl", quietly = TRUE))
        stop("Install the readxl package to read .xlsx files: install.packages('readxl')")
      as.data.frame(readxl::read_excel(file, sheet = sheet_no))
    } else if (grepl("\\.csv$", file, ignore.case = TRUE)) {
      d <- utils::read.csv(file, stringsAsFactors = FALSE)
      if (ncol(d) == 1) d <- utils::read.csv2(file, stringsAsFactors = FALSE)
      if (ncol(d) == 1) d <- utils::read.delim(file, stringsAsFactors = FALSE)
      if (ncol(d) == 1) stop("Could not detect the column separator of the csv file")
      d
    } else {
      stop("Unsupported file type: use .xlsx, .xls or .csv")
    }
  }
  
  ## --------------------------- MAIN FUNCTION ----------------------------------
  
  optimize_lme_read <- function(data_file, sheet_no, col_part, col_item,
                                factors, covariates, col_dv, col_acc, acc_correct_val,
                                keep_correct, dv_min, dv_max, pair_hi, pair_lo,
                                family_choice, skew_gamma_min,
                                outlier_rule, outlier_scope, box_coef,
                                acc_flag_min, typo_level_max, drop_rare_levels,
                                acc_max_error_rate) {
    
    raw <- read_long_file(data_file, sheet_no)
    n_raw <- nrow(raw)
    notes <- c(sprintf("Rows read from '%s': %d", basename(data_file), n_raw))
    
    ## --- 1. column roles ------------------------------------------------------
    if (col_acc != "" && !col_acc %in% names(raw)) {
      message(paste0("NOTE: accuracy column '", col_acc, "' not found; accuracy filter disabled."))
      col_acc <- ""
      keep_correct <- FALSE
    }
    covariates <- covariates[nzchar(as.character(covariates))]
    ## v2.0.1: the v1 "at least 2 predictor columns" stop was removed
    ## here; the ONLY guard now is the detection-stage length(factors) < 1
    ## check (covariates-only designs are rejected there). A single factor
    ## is a valid crossed design (item 24 of the project log).
    if (any(duplicated(factors)))
      stop(sprintf("Duplicated factor column(s): %s",
                   paste(factors[duplicated(factors)], collapse = ", ")))
    if (length(intersect(covariates, factors)))
      stop(sprintf("Column(s) %s are given both as factors and as continuous covariates",
                   paste(intersect(covariates, factors), collapse = ", ")))
    ## Bayesian arbiter input validation; with TRUE the brms
    ## dependency is checked HERE so the run fails before any fitting,
    ## not after 20 minutes of batch models
    if (is.null(bayes_arbiter)) bayes_arbiter <- FALSE
    if (length(bayes_arbiter) != 1L || is.na(bayes_arbiter)) bayes_arbiter <- FALSE
    if (!bayes_arbiter %in% c("ask", TRUE, FALSE))
      stop('bayes_arbiter must be "ask", TRUE, FALSE (or NA = FALSE)')
    if (isTRUE(bayes_arbiter) && !requireNamespace("brms", quietly = TRUE))
      stop(paste0("bayes_arbiter = TRUE needs the brms package (with a working ",
                  "Stan backend); install brms (and rstan or cmdstanr) first, ",
                  "or set bayes_arbiter = FALSE"))
    if (length(bayes_backend) != 1L || is.na(bayes_backend) ||
        !bayes_backend %in% c("rstan", "stanli"))
      stop(paste0('bayes_backend must be "rstan" (robust, default) or ',
                  '"stanli" (fast)'))
    if (identical(bayes_backend, "stanli") &&
        (!requireNamespace("stanli", quietly = TRUE) ||
         utils::packageVersion("stanli") < "0.25.0")) {
      cat(paste0("NOTE: bayes_backend = \"stanli\" requested, but the stanli ",
                 "package (>= 0.25.0, with its precompiled runtime; ",
                 'install.packages("stanli", ',
                 'repos = "https://seantalts.r-universe.dev") then ',
                 "stanli::stanli_install()) is not available: falling back to ",
                 "backend = \"rstan\" (robust).\n"))
      bayes_backend <- "rstan"
    }
    need <- c(col_part, if (nzchar(col_item)) col_item, factors, covariates, col_dv)
    miss <- need[!need %in% names(raw)]
    if (length(miss) > 0)
      stop(paste0("Column(s) not found in the file: ", paste(miss, collapse = ", "),
                  ". Available: ", paste(names(raw), collapse = ", ")))
    
    d <- raw
    d[[col_part]] <- factor(d[[col_part]])
    if (nzchar(col_item)) d[[col_item]] <- factor(d[[col_item]])
    for (fc in factors) d[[fc]] <- factor(d[[fc]])
    for (fc in factors) {
      if (nlevels(d[[fc]]) < 2)
        stop(sprintf("Factor '%s' has fewer than 2 levels", fc))
    }
    lvls <- lapply(factors, function(fc) levels(d[[fc]]))
    names(lvls) <- factors
    
    ## --- typo / rare-level check: a factor level with (almost) no trials is
    ## almost always a data-entry error (a typo that creates an extra level);
    ## it would silently spoil the contrast coding, so the run stops before
    ## fitting (or the rows are dropped if the user opted in)
    if (!is.na(typo_level_max) && typo_level_max > 0) {
      for (fc in factors) {
        tab <- table(d[[fc]])
        rare <- names(tab)[tab <= typo_level_max]
        if (length(rare) > 0) {
          ## do the rare levels look like whitespace/case variants of real ones?
          norm <- function(x) trimws(tolower(as.character(x)))
          near <- vapply(rare, function(rv) {
            okn <- names(tab)[tab > typo_level_max]
            hits <- okn[norm(okn) == norm(rv)]
            if (length(hits)) hits[1] else NA_character_
          }, character(1))
          hint <- if (any(!is.na(near)))
            paste0("; ", paste(sprintf("'%s' looks like a typo of '%s'",
                                      rare[!is.na(near)], near[!is.na(near)]),
                              collapse = ", ")) else ""
          n_rare <- as.integer(sum(tab[rare]))
          if (isTRUE(drop_rare_levels)) {
            d <- d[!(as.character(d[[fc]]) %in% rare), , drop = FALSE]
            d[[col_part]] <- factor(as.character(d[[col_part]]))
            if (nzchar(col_item)) d[[col_item]] <- factor(as.character(d[[col_item]]))
            for (f2 in factors) d[[f2]] <- factor(as.character(d[[f2]]))
            lvls <- lapply(factors, function(f2) levels(d[[f2]]))
            names(lvls) <- factors
            notes <- c(notes, sprintf(paste0("WARNING: dropped %d row(s) in rare level(s) ",
                                             "of factor '%s' (at most %d trial(s) each, ",
                                             "treated as data-entry errors): %s%s"),
                                      n_rare, fc, typo_level_max,
                                      paste(sprintf("%s (%d)", rare, tab[rare]),
                                            collapse = ", "), hint))
          } else {
            stop(sprintf(paste0("Factor '%s' has level(s) with at most %d trial(s): %s%s.\n",
                                "These are almost always data-entry errors (a typo that ",
                                "creates an extra level), and they would spoil the contrast ",
                                "coding of the whole analysis.\n",
                                "Fix the data file and re-run, or set drop_rare_levels = TRUE ",
                                "to delete these rows automatically, or typo_level_max = 0 to ",
                                "disable this check."),
                         fc, typo_level_max,
                         paste(sprintf("%s (%d trial(s))", rare, tab[rare]),
                               collapse = ", "), hint))
          }
        }
      }
    }
    
    ## DV coerced to numeric; flag non-numeric values (blank cells are fine)
    dv_chr <- as.character(raw[[col_dv]])
    dv_num <- suppressWarnings(as.numeric(dv_chr))
    n_nonnum <- sum(!is.na(dv_chr) & is.na(dv_num))
    if (!is.numeric(d[[col_dv]]) || any(is.na(dv_num) & !is.na(dv_chr))) d[[col_dv]] <- dv_num
    if (n_nonnum > 0)
      notes <- c(notes, sprintf("WARNING: %d DV values are not numeric and were set to missing", n_nonnum))
    
    ## continuous covariates: coerced to numeric; non-convertible entries
    ## become missing (counted in the notes)
    for (cv in covariates) {
      cv_chr <- as.character(raw[[cv]])
      cv_num <- suppressWarnings(as.numeric(cv_chr))
      n_cvb <- sum(!is.na(cv_chr) & is.na(cv_num))
      if (!is.numeric(d[[cv]])) d[[cv]] <- cv_num
      if (n_cvb > 0)
        notes <- c(notes, sprintf("WARNING: %d values of covariate '%s' are not numeric and were set to missing",
                                  n_cvb, cv))
    }
    
    n_part <- nlevels(droplevels(d[[col_part]]))
    n_item <- if (nzchar(col_item)) nlevels(droplevels(d[[col_item]])) else NA_integer_
    notes <- c(notes, if (nzchar(col_item))
      sprintf("Participants: %d | Items: %d", n_part, n_item) else
      sprintf("Participants: %d | no item factor (col_item = \"\", participants-only design)", n_part))
    
    ## --- 2. design detection BEFORE filtering (extractor v1.3b lesson) -------
    lvl_per_pair <- function(fcol) {
      m <- tapply(d[[fcol]], list(p = d[[col_part]], i = d[[col_item]]),
                  function(x) length(unique(x)))
      as.matrix(m)
    }
    trials_per_pair <- if (nzchar(col_item))
      tapply(rep(1, nrow(d)), list(p = d[[col_part]], i = d[[col_item]]), sum) else NULL
    
    detect_flag <- function(m, nm) {
      v <- m[!is.na(m)]
      if (length(v) == 0) stop("No participant-item pairs found; check the column roles")
      pct <- mean(v >= 2)
      if (pct >= pair_hi) return(TRUE)
      if (pct <= pair_lo) return(FALSE)
      stop(sprintf("Factor '%s' is ambiguous: %.0f%% of participant-item pairs see both levels (thresholds %.0f%%/%.0f%%)",
                   nm, 100 * pct, 100 * pair_hi, 100 * pair_lo))
    }
    ## v2.0.4: judged per ITEM over all participants, not per participant-item
    ## pair: in a Latin square, or with a between-participants factor, no pair
    ## sees two levels although the item does, and the effect can differ
    ## between items (a missing item slope makes p values too small)
    lvl_per_i <- function(fcol) tapply(d[[fcol]], d[[col_item]], function(x) length(unique(x)))
    within_items <- if (nzchar(col_item)) vapply(factors, function(fc)
      any(lvl_per_i(fc) >= 2, na.rm = TRUE), TRUE) else
      setNames(rep(FALSE, length(factors)), factors)
    names(within_items) <- factors
    
    ## within/between PARTICIPANTS: does each participant see both levels?
    ## (same thresholds; computed on presented trials, before filtering)
    lvl_per_p <- function(fcol) tapply(d[[fcol]], d[[col_part]], function(x) length(unique(x)))
    detect_flag_p <- function(v, nm) {
      if (length(v) == 0) stop("No participants found; check the column roles")
      ## v2.0.4: no threshold (same rule as the JoC pipeline). A few people who
      ## see both levels carry precise within-person contrasts; without their
      ## slope the p values are too small (simulation scripts/optimize_lme/sim_partial_crossing.R)
      k <- sum(v >= 2, na.rm = TRUE); pct <- k / sum(!is.na(v))
      if (k > 0 && pct < pair_hi)
        cat(sprintf(paste0("NOTE: only %d of %d participants (%.0f%%) see more than one level of '%s'; ",
                           "the by-participant slope is included%s\n"),
                    k, sum(!is.na(v)), 100 * pct, nm,
                    if (pct <= pair_lo) paste0(". CHECK whether this is intended (the same person twice, a repeated ",
                      "ID?) and repeat the analysis with one level per person") else ""))
      k > 0
    }
    within_p <- vapply(factors, function(fc)
      detect_flag_p(lvl_per_p(fc), fc), TRUE)
    names(within_p) <- factors
    ## two questions, two flags: cross_p = somebody sees more than one level, so
    ## the model needs the slope; within_p = at least half of the participants
    ## do, so the factor is DESCRIBED (text, effect sizes) as within participants
    cross_p <- within_p
    within_p <- vapply(factors, function(fc) mean(lvl_per_p(fc) >= 2, na.rm = TRUE) >= 0.5, TRUE)
    names(within_p) <- factors
    tp <- if (!is.null(trials_per_pair)) trials_per_pair[!is.na(trials_per_pair)] else NULL
    max_tp <- if (length(tp)) max(tp) else NA_integer_
    
    n_wi <- sum(within_items)
    struct_txt <- if (!nzchar(col_item)) {
      "no item factor (participants-only design)"
    } else if (n_wi == length(factors)) {
      "all factors within items (full crossing)"
    } else if (n_wi == 0) {
      "all factors between items"
    } else {
      paste0("mixed item design: ",
             paste(factors[within_items], collapse = ", "), " within items; ",
             paste(factors[!within_items], collapse = ", "), " between items")
    }
    notes <- c(notes,
               sprintf("Item structure: %s", struct_txt),
               paste0("  ", paste(vapply(factors, function(fc)
                 sprintf("%s: within items = %s, within participants = %s",
                         fc, toupper(as.character(within_items[[fc]])),
                         toupper(as.character(within_p[[fc]]))), character(1)),
                 collapse = " | ")),
               if (length(tp))
                 sprintf("Trials per participant-item pair: min %d, max %d", min(tp), max_tp) else NULL)
    if (!is.na(max_tp) && max_tp > 1)
      notes <- c(notes, sprintf("  (repeated presentations detected: up to %d trials per pair)", max_tp))
    
    ## --- 3. scaled sum contrasts (-.5 / +.5) + coefficient meanings ----------
    ## (scaled sum contrasts: each coefficient equals the RAW effect in DV units,
    ##  no halving for main effects, no quartering for the interaction; same
    ##  philosophy as gamlj / afex set_sum_contrasts; intercept = grand mean)
    for (fc in factors)
      contrasts(d[[fc]]) <- contr.sum(nlevels(d[[fc]])) / nlevels(d[[fc]])
    ## coefficient of contrast column j = nlevels x (mean of level j - grand
    ## mean); for a two-level factor this is exactly the raw difference
    ## mean(level 1) - mean(level 2). (v0.3's note text had these two level
    ## roles swapped; fixed here, the numbers were always correct.)
    con_lines <- character(0)
    for (fc in factors) {
      nl <- length(lvls[[fc]])
      if (nl == 2) {
        con_lines <- c(con_lines, sprintf(
          "  %s: (%s = +0.5, %s = -0.5); coefficient = raw difference (mean %s - mean %s)",
          fc, lvls[[fc]][1], lvls[[fc]][2], lvls[[fc]][1], lvls[[fc]][2]))
      } else {
        con_lines <- c(con_lines, sprintf(
          paste0("  %s (%d levels): %d contrast column(s); column j = %d x ",
                 "(mean of level j - grand mean); the last level (%s) has no ",
                 "own column and is implied by the others"),
          fc, nl, nl - 1, nl, lvls[[fc]][nl]))
        con_lines <- c(con_lines, sprintf("    levels in column order: %s",
                                          paste(lvls[[fc]], collapse = " < ")))
      }
    }
    notes <- c(notes,
               "Scaled sum (deviation) contrasts applied (contr.sum / nlevels):",
               sprintf("  Intercept: unweighted grand mean of the %s cell means",
                       paste(vapply(factors, function(fc) length(lvls[[fc]]), 1L),
                             collapse = " x ")),
               con_lines,
               if (length(factors) >= 2)
                 "  interactions: coefficients are differences of the lower-order differences" else NULL)
    
    ## --- 4. DV / family diagnosis ---------------------------------------------
    ## auto: binary DV -> binomial GLMM; skewed RT-like variable -> SHIFTED
    ## LOGNORMAL (v2; was the shifted gamma in v1): a gaussian LMM on
    ## log(RT - delta), the shift delta absorbing the fixed time needed for
    ## input and output processes (RT = delta + lognormal process, delta <
    ## min RT). In comparisons on RT data the shifted lognormal fitted
    ## better than the shifted gamma; the gamma stays available via
    ## family_choice = "gamma_shift". Symmetric continuous variable ->
    ## gaussian LMM.
    ## diagnosis is computed on the rows that will actually be modeled:
    ## DV present, inside the range bounds, and correct (if filtered)
    keep_diag <- !is.na(dv_num)
    if (!is.na(dv_min)) keep_diag <- keep_diag & dv_num >= dv_min
    if (!is.na(dv_max)) keep_diag <- keep_diag & dv_num <= dv_max
    ## !is.na() added: a missing accuracy value made the
    ## comparison NA, keep_diag picked up NA (logical indexing with NA
    ## returns NA elements), and the median/skewness of the modeled rows
    ## silently became NA (the auto family choice could even crash)
    if (col_acc != "" && keep_correct)
      keep_diag <- keep_diag & !is.na(raw[[col_acc]]) &
        raw[[col_acc]] == acc_correct_val
    dv_ok <- dv_num[keep_diag]
    med <- median(dv_ok)
    sk <- if (length(dv_ok) > 2 && sd(dv_ok) > 0) mean((dv_ok - mean(dv_ok))^3) / sd(dv_ok)^3 else 0
    if (!family_choice %in% c("auto", "lognormal_shift", "gamma_shift",
                              "gaussian", "binomial"))
      stop("family_choice must be one of \"auto\", \"lognormal_shift\", ",
           "\"gamma_shift\", \"gaussian\", \"binomial\"")
    if (family_choice == "auto") {
      if (length(unique(dv_ok)) <= 2) {
        fam <- "binomial"
      } else if (med > 100 && med < 10000 && abs(sk) >= skew_gamma_min) {
        fam <- "lognormal_shift"
      } else {
        fam <- "gaussian"
      }
    } else {
      fam <- family_choice
    }
    fam_txt <- c(
      "binomial" = "binary DV: a binomial GLMM will be fitted (later module)",
      "lognormal_shift" = sprintf(
        "skewed RT-like DV (median %.1f ms, skewness %.2f): a SHIFTED LOGNORMAL model will be fitted (later module): a linear mixed model on log(RT - delta); the shift delta (fixed input/output time) is estimated by profiling and stays below the minimum observed RT; condition means and differences are reported back in ms",
        med, sk),
      "gamma_shift" = sprintf(
        "skewed RT-like DV (median %.1f ms, skewness %.2f): a SHIFTED GAMMA model will be fitted (later module); the shift parameter (fixed input/output time) will be estimated by profiling and stays below the minimum observed RT; the DV remains in ms",
        med, sk),
      "gaussian" = sprintf(
        "continuous, roughly symmetric DV (median %.1f, skewness %.2f): a gaussian LMM will be fitted (later module)",
        med, sk))
    notes <- c(notes, sprintf("DV/family diagnosis (%s): %s",
                              if (family_choice == "auto") "auto" else "user override",
                              fam_txt[[fam]]))
    if (fam == "lognormal_shift" && family_choice == "auto")
      notes <- c(notes, sprintf("  shifted lognormal chosen because |skewness| %.2f >= %.2f; set family_choice = \"gamma_shift\" for the shifted gamma or \"gaussian\" for a gaussian LMM on the raw DV",
                                abs(sk), skew_gamma_min))
    if (fam == "gaussian" && med > 100 && med < 10000 && abs(sk) < skew_gamma_min)
      notes <- c(notes, sprintf("  RT-like variable kept gaussian because |skewness| %.2f < %.2f", abs(sk), skew_gamma_min))
    if (fam == "gaussian" && !(med > 100 && med < 10000) && abs(sk) >= skew_gamma_min)
      notes <- c(notes, sprintf(
        paste0("  gaussian chosen although |skewness| %.2f >= %.2f: the DV is not ",
               "RT-like (median %.2f outside the 100-10000 range), so the shifted ",
               "lognormal option does not apply; set family_choice = \"lognormal_shift\" to force it"),
        abs(sk), skew_gamma_min, med))
    
    ## --- 4b. accuracy analysis plan (secondary DV) ----------------------------
    ## If the file has an accuracy column with variance, an additional binomial
    ## GLMM on accuracy is planned. Error trials are EXCLUDED from the RT/DV
    ## analysis (keep_correct) but INCLUDED here, on all answered trials.
    acc_analysis <- FALSE
    acc_cell <- NULL
    acc_skip_reason <- NULL
    err_rate_all <- NA_real_
    if (col_acc == "") {
      acc_skip_reason <- "no accuracy column in the data file"
      notes <- c(notes, "Accuracy analysis: no accuracy column in the file")
    } else {
      acc_vals <- d[[col_acc]][!is.na(d[[col_acc]])]
      n_err_all <- sum(acc_vals != acc_correct_val)
      err_rate_all <- n_err_all / length(acc_vals)
      if (length(unique(acc_vals)) < 2 || n_err_all == 0) {
        acc_skip_reason <- "no error trials in the data file"
        notes <- c(notes, "Accuracy analysis skipped: no error trials in the file")
      } else if (!is.na(acc_max_error_rate) && acc_max_error_rate > 0 &&
                 err_rate_all < acc_max_error_rate) {
        ## CEILING SKIP: with so few errors, the binomial GLMM estimates the
        ## response floor rather than the design; the analysis is skipped and
        ## the reason is carried into both reports
        acc_skip_reason <- sprintf(
          paste0("the overall error rate is %.1f%%, below the ceiling ",
                 "threshold of %.1f%% (acc_max_error_rate = %.3f); this close ",
                 "to the response floor a binomial GLMM mainly estimates the ",
                 "ceiling, not the effects of the design. Set ",
                 "acc_max_error_rate = 0 to force the accuracy analysis anyway"),
          100 * err_rate_all, 100 * acc_max_error_rate, acc_max_error_rate)
        notes <- c(notes, sprintf(
          paste0("Accuracy analysis SKIPPED: %s. (There were %d error trials, ",
                 "%.1f%% of the %d answered.)"),
          acc_skip_reason, n_err_all, 100 * err_rate_all, length(acc_vals)))
        ## the per-cell error rates are still reported: they document the
        ## ceiling and would be needed to revisit the decision
        acc_ok_rows <- !is.na(d[[col_acc]])
        acc_by_list <- lapply(factors, function(fc) d[[fc]][acc_ok_rows])
        names(acc_by_list) <- factors
        acc_cell <- aggregate((d[[col_acc]][acc_ok_rows] != acc_correct_val) * 1,
                              acc_by_list,
                              function(x) c(pct = 100 * mean(x), n = sum(x)))
        notes <- c(notes, "Error rates by cell (percent, count), reported for documentation only:")
        for (r in seq_len(nrow(acc_cell))) {
          lab <- paste(vapply(factors, function(fc)
            sprintf("%s = %-12s", fc, as.character(acc_cell[[fc]][r])), character(1)),
            collapse = " ")
          notes <- c(notes, sprintf("  %s %5.1f%% (%d)", lab,
                                    acc_cell$x[r, "pct"], acc_cell$x[r, "n"]))
        }
      } else {
        acc_analysis <- TRUE
        notes <- c(notes, sprintf("Accuracy analysis: an additional binomial GLMM on accuracy is planned (%.1f%% errors, %d error trials; error trials are excluded from the %s analysis but kept here)",
                                  100 * n_err_all / length(acc_vals), n_err_all, col_dv))
        acc_ok_rows <- !is.na(d[[col_acc]])
        acc_by_list <- lapply(factors, function(fc) d[[fc]][acc_ok_rows])
        names(acc_by_list) <- factors
        acc_cell <- aggregate((d[[col_acc]][acc_ok_rows] != acc_correct_val) * 1,
                              acc_by_list,
                              function(x) c(pct = 100 * mean(x), n = sum(x)))
        notes <- c(notes, "Error rates by cell (percent, count):")
        for (r in seq_len(nrow(acc_cell))) {
          lab <- paste(vapply(factors, function(fc)
            sprintf("%s = %-12s", fc, as.character(acc_cell[[fc]][r])), character(1)),
            collapse = " ")
          notes <- c(notes, sprintf("  %s %5.1f%% (%d)", lab,
                                    acc_cell$x[r, "pct"], acc_cell$x[r, "n"]))
        }
        if (n_err_all < 50)
          notes <- c(notes, "  WARNING: fewer than 50 error trials; the accuracy GLMM will have little power")
      }
    }
    
    ## --- 5. filters with drop log ---------------------------------------------
    ## --- 5a. participant quality flags (accuracy; computed on ALL answered
    ## trials before any RT-based filtering: RT analyses use correct trials
    ## only, so a participant who barely answered correctly contributes few
    ## and possibly unrepresentative trials. Flagged, NOT removed.)
    if (col_acc != "") {
      acc_ok <- !is.na(d[[col_acc]])
      acc_by_p <- tapply(d[[col_acc]][acc_ok], d[[col_part]][acc_ok],
                         function(x) mean(x == acc_correct_val))
      if (length(acc_by_p) > 0) {
        bad_p <- names(acc_by_p)[acc_by_p < acc_flag_min]
        if (length(bad_p) > 0) {
          notes <- c(notes, sprintf(
            "WARNING: %d participant(s) below %.0f%% correct: %s. Flagged only; decide yourself whether to remove them.",
            length(bad_p), 100 * acc_flag_min,
            paste(sprintf("%s (%.0f%%)", bad_p, 100 * acc_by_p[bad_p]), collapse = ", ")))
        } else {
          notes <- c(notes, sprintf("Participant accuracy check: all participants at or above %.0f%% correct (lowest: %.0f%%)",
                                    100 * acc_flag_min, round(100 * min(acc_by_p))))
        }
      }
    }
    
    ## rows with a missing value in a grouping or factor column
    ## (participant, item, factors) cannot contribute to any model: the
    ## model frame would drop them SILENTLY at fit time, and then every
    ## reported n would be wrong. Drop them here, visibly, with
    ## per-column counts, BEFORE the accuracy copy so both models stay
    ## consistent (empty cells in an xlsx are a realistic source).
    grp_cols <- c(col_part, if (nzchar(col_item)) col_item, factors)
    n_na_grp <- vapply(grp_cols, function(gc) sum(is.na(d[[gc]])), 0L)
    names(n_na_grp) <- grp_cols
    if (any(n_na_grp > 0)) {
      n_start <- nrow(d)
      keep_g <- Reduce(`&`, lapply(grp_cols, function(gc) !is.na(d[[gc]])))
      d <- d[keep_g, , drop = FALSE]
      n_rm_grp <- n_start - nrow(d)
      notes <- c(notes, sprintf(
        paste0("Dropped %d rows with a missing value in a grouping or ",
               "factor column (%s)"),
        n_rm_grp,
        paste(sprintf("%s: %d", names(n_na_grp), n_na_grp)[n_na_grp > 0],
              collapse = ", ")))
    } else n_rm_grp <- 0L

    ## copy for the accuracy analysis (module 2): ALL answered trials, taken
    ## BEFORE any DV filtering. Rationale: error trials often have NO response
    ## time (no key was pressed, or the trial timed out), so filtering on the
    ## DV first would silently delete the very trials the accuracy model needs
    ## (in some datasets ALL error trials have a missing RT).
    d_acc <- if (col_acc != "") {
      keep_acc <- !is.na(d[[col_acc]])
      if (length(covariates))
        keep_acc <- keep_acc &
          Reduce(`&`, lapply(covariates, function(cv) !is.na(d[[cv]])))
      d[keep_acc, c(col_part, if (nzchar(col_item)) col_item, factors, covariates, col_acc), drop = FALSE]
    } else NULL
    if (length(covariates) && !is.null(d_acc))
      notes <- c(notes, sprintf(paste0("Accuracy analysis: %d answered trial(s) with a ",
                                      "missing covariate value excluded there too"),
                                sum(!is.na(d[[col_acc]])) - nrow(d_acc)))
    
    n_start <- nrow(d)
    miss_idx <- is.na(d[[col_dv]])
    ## na.rm = TRUE: the accuracy column may itself contain NAs (trials
    ## flagged as unusable, e.g. voice-key failures); those are not "error
    ## trials with a missing DV" and must not make the count NA.
    n_miss_err <- if (col_acc != "") sum(miss_idx & d[[col_acc]] != acc_correct_val,
                                        na.rm = TRUE) else 0
    d <- d[!miss_idx, , drop = FALSE]
    n_rm_missing <- n_start - nrow(d)
    if (n_rm_missing > 0)
      notes <- c(notes, sprintf("Dropped %d rows with missing DV (%d of them error trials)",
                                n_rm_missing, n_miss_err))
    ## rows with a missing covariate cannot contribute to the model
    if (length(covariates)) {
      n_start <- nrow(d)
      keep_cv <- Reduce(`&`, lapply(covariates, function(cv) !is.na(d[[cv]])))
      d <- d[keep_cv, , drop = FALSE]
      n_rm_cov <- n_start - nrow(d)
      if (n_start - nrow(d) > 0)
        notes <- c(notes, sprintf("Dropped %d rows with a missing covariate value (%s)",
                                  n_start - nrow(d),
                                  paste(covariates, collapse = ", ")))
    }
    ## trial-flow counters: so reports and manuscripts can cite the
    ## exact number of trials lost at EVERY step, not just the boxplot
    n_rm_rng <- 0L; n_rm_err <- 0L; n_rm_cov <- 0L; n_out <- 0L
    n_start <- nrow(d)
    if (!is.na(dv_min) && !is.na(dv_max)) {
      keep <- d[[col_dv]] >= dv_min & d[[col_dv]] <= dv_max
    } else if (!is.na(dv_min)) {
      keep <- d[[col_dv]] >= dv_min
    } else if (!is.na(dv_max)) {
      keep <- d[[col_dv]] <= dv_max
    } else {
      keep <- rep(TRUE, nrow(d))
    }
    d <- d[keep, , drop = FALSE]
    n_rm_rng <- n_start - nrow(d)
    if (!is.na(dv_min) || !is.na(dv_max))
      notes <- c(notes, sprintf("Dropped %d rows outside plausibility range [%s, %s]",
                                n_start - nrow(d), as.character(dv_min), as.character(dv_max)))
    else
      notes <- c(notes, "Plausibility range: no bounds applied (dv_min/dv_max = NA)")
    if (nrow(d) == 0)
      stop(sprintf(paste0("All rows were removed by the plausibility range [%s, %s]. ",
                          "This usually means col_dv = '%s' is not the intended ",
                          "dependent variable (check the auto-detection printout ",
                          "and set col_dv explicitly), or that dv_min/dv_max ",
                          "do not match the DV's scale."),
                   as.character(dv_min), as.character(dv_max), col_dv))
    if (n_miss_err > 0)
      notes <- c(notes, sprintf(
        "NOTE: %d error trial(s) have a missing DV; they are excluded from the %s analysis but INCLUDED in the accuracy analysis",
        n_miss_err, col_dv))
    if (keep_correct && col_acc != "") {
      n_start <- nrow(d)
      ## rows with a MISSING accuracy value are not "incorrect":
      ## they are unusable trials (e.g. voice-key failures). Under the
      ## old code NA == acc_correct_val was NA, and logical subsetting
      ## still dropped the row but counted it as an incorrect trial.
      ## Count and report them separately now.
      acc_na <- is.na(d[[col_acc]])
      n_rm_accna <- sum(acc_na)
      if (n_rm_accna > 0)
        notes <- c(notes, sprintf(
          paste0("NOTE: %d row(s) have a missing accuracy value (unusable ",
                 "trials, e.g. voice-key failures); they cannot enter the ",
                 "accuracy analysis and are dropped from the RT analysis ",
                 "too (keep_correct = TRUE)"), n_rm_accna))
      ## BUG FIX: n_rm_err must be counted BEFORE d is filtered;
      ## the old line ran after the assignment below and compared a
      ## pre-filter-length acc_na with the already-shortened d (the
      ## "longer object length is not a multiple of shorter object length"
      ## warning, and a wrong n_rm_err)
      n_rm_err <- sum(!acc_na & d[[col_acc]] != acc_correct_val)
      d <- d[!acc_na & d[[col_acc]] == acc_correct_val, , drop = FALSE]
      notes <- c(notes, sprintf("Dropped %d rows with accuracy != %s (keep_correct = TRUE)",
                                n_rm_err, as.character(acc_correct_val)))
    } else { n_rm_err <- 0L; n_rm_accna <- 0L }
    
    ## --- 5b. outlier trimming: adjusted boxplot (Hubert & Vandervieren 2008) -
    ## The fixed bounds above only remove absurd values; the real trimming is
    ## skew-adjusted: fences = Q -/+ coef * IQR * exp(a * medcouple), with
    ## a = -4 (lower) / 3 (upper). Symmetric data get classic Tukey fences,
    ## skewed data (RTs) a wider upper fence and a tighter lower one.
    ## Applied to the rows that will be modeled (DV present, in bounds, correct).
    if (fam == "binomial") {
      notes <- c(notes, "Outlier trimming skipped (binary DV has no outliers to trim)")
    } else if (outlier_rule == "adjbox") {
      if (!requireNamespace("robustbase", quietly = TRUE))
        stop("Install the robustbase package for adjusted-boxplot trimming: install.packages('robustbase')")
      groups <- if (outlier_scope == "participant") as.character(d[[col_part]]) else rep("all", nrow(d))
      is_out <- rep(FALSE, nrow(d))
      for (g in unique(groups)) {
        idx <- which(groups == g)
        x <- d[[col_dv]][idx]
        q <- unname(quantile(x, c(0.25, 0.75), na.rm = TRUE))
        iqr <- q[2] - q[1]
        if (iqr <= 0) next
        mc <- robustbase::mc(x)
        lo_f <- q[1] - box_coef * iqr * exp(-4 * mc)
        hi_f <- q[2] + box_coef * iqr * exp(3 * mc)
        is_out[idx] <- x < lo_f | x > hi_f
      }
      n_out <- sum(is_out)
      lo_kept <- min(d[[col_dv]][!is_out]); hi_kept <- max(d[[col_dv]][!is_out])
      notes <- c(notes, sprintf(
        "Adjusted-boxplot trimming (%s, coef %.1f, medcouple-based fences): dropped %d of %d rows (%.1f%%); kept DV range [%.1f, %.1f]",
        if (outlier_scope == "participant") "per participant" else "global",
        box_coef, n_out, nrow(d), 100 * n_out / max(nrow(d), 1), lo_kept, hi_kept))
      if (outlier_scope == "participant" && nlevels(d[[col_part]]) > 1) {
        pct_by_p <- tapply(is_out, d[[col_part]], mean)
        notes <- c(notes, sprintf("  per-participant trimmed fraction: min %.1f%%, median %.1f%%, max %.1f%%",
                                  100 * min(pct_by_p), 100 * median(pct_by_p), 100 * max(pct_by_p)))
      }
      d <- d[!is_out, , drop = FALSE]
    } else if (outlier_rule == "median") {
      notes <- c(notes, "Outlier trimming: only the limits above (outlier_rule = \"median\")")
    } else if (outlier_rule == "fixed") {
      notes <- c(notes, "Outlier trimming: fixed bounds only (outlier_rule = \"fixed\")")
    } else {
      notes <- c(notes, "Outlier trimming disabled (outlier_rule = \"none\")")
    }
    ## re-level after filtering so empty levels do not linger
    d[[col_part]] <- droplevels(d[[col_part]])
    if (nzchar(col_item)) d[[col_item]] <- droplevels(d[[col_item]])
    
    ## continuous covariates: MEAN-CENTERED COPIES (<cov>_c) for the model,
    ## computed on the modeled rows; the original columns stay untouched so
    ## the figures can show the raw scale. The accuracy frame gets the same
    ## centered columns (its rows were already filtered for missing values).
    cov_means <- numeric(0); cov_sds <- numeric(0); cov_c <- character(0)
    if (length(covariates)) {
      for (cv in covariates) {
        cc <- paste0(cv, "_c")
        if (cc %in% names(d))
          stop(sprintf(paste0("Name clash: column '%s' already exists; rename it ",
                              "or pass the covariates explicitly."), cc))
        m_c <- mean(d[[cv]], na.rm = TRUE)
        s_c <- stats::sd(d[[cv]], na.rm = TRUE)
        d[[cc]] <- d[[cv]] - m_c
        cov_means[cv] <- m_c; cov_sds[cv] <- s_c
        cov_c <- c(cov_c, cc)
        notes <- c(notes, sprintf(paste0("Covariate '%s': mean-centered for the fit ",
                                        "(M = %.2f, SD = %.2f); coefficients are per ",
                                        "raw unit, the centered column is '%s'"),
                                 cv, m_c, s_c, cc))
      }
      names(cov_c) <- covariates
      if (!is.null(d_acc))
        for (i in seq_along(covariates))
          d_acc[[cov_c[i]]] <- d_acc[[covariates[i]]] - cov_means[i]
    }
    
    n_kept <- nrow(d)
    pilot_summary <- if (nzchar(col_item))
      sprintf("%d participants, %d items, %d retained trials (from %d rows read)",
              nlevels(d[[col_part]]), nlevels(d[[col_item]]), n_kept, n_raw) else
        sprintf("%d participants, %d retained trials (no item factor; from %d rows read)",
                nlevels(d[[col_part]]), n_kept, n_raw)
    notes <- c(notes, sprintf("Pilot summary: %s", pilot_summary))
    ## one explicit line with the trials lost at EVERY exclusion step,
    ## so a manuscript can cite exact numbers per step (the ms-guidance
    ## section points here)
    steps <- c(sprintf("-%d missing grouping/factor value", n_rm_grp),
               sprintf("-%d missing DV (%d error trials)", n_rm_missing, n_miss_err))
    if (length(covariates)) steps <- c(steps, sprintf("-%d missing covariate", n_rm_cov))
    steps <- c(steps, sprintf("-%d outside [%s, %s]", n_rm_rng,
                              as.character(dv_min), as.character(dv_max)))
    if (keep_correct && col_acc != "") {
      steps <- c(steps, sprintf("-%d incorrect trials", n_rm_err))
      if (n_rm_accna > 0)
        steps <- c(steps, sprintf("-%d missing accuracy value", n_rm_accna))
    }
    if (fam != "binomial" && outlier_rule == "adjbox")
      steps <- c(steps, sprintf("-%d outliers (adjusted boxplot, %.1f%% of the rows entering trimming)",
                                n_out, 100 * n_out / max(nrow(d) + n_out, 1)))
    flow_txt <- paste0("Trial flow (RT analysis): ", n_raw, " rows read ",
                       paste(steps, collapse = " "), " -> ", n_kept,
                       " analyzed (", sprintf("%.1f", 100 * n_kept / max(n_raw, 1)),
                       "% of rows read)")
    notes <- c(notes, flow_txt)
    
    ## --- 6. cell table after filtering ---------------------------------------
    cell_by_list <- lapply(factors, function(fc) d[[fc]])
    names(cell_by_list) <- factors
    agg <- aggregate(d[[col_dv]], cell_by_list,
                     function(x) c(mean = mean(x), sd = sd(x), n = length(x)))
    cell_tab <- agg
    cell_tab$mean <- agg$x[, "mean"]; cell_tab$sd <- agg$x[, "sd"]
    cell_tab$n <- agg$x[, "n"]; cell_tab$x <- NULL
    notes <- c(notes, "Cell means after filtering:")
    for (r in seq_len(nrow(cell_tab))) {
      lab <- paste(vapply(factors, function(fc)
        sprintf("%s = %-12s", fc, as.character(cell_tab[[fc]][r])), character(1)),
        collapse = " ")
      if (ol_fmt_on())
        notes <- c(notes, sprintf("  %s mean %10s  sd %9s  n %d",
                                  lab, ol_fmt_num(cell_tab$mean[r]),
                                  ol_fmt_num(cell_tab$sd[r]), cell_tab$n[r]))
      else
        notes <- c(notes, sprintf("  %s mean %8.1f  sd %7.1f  n %d",
                                  lab, cell_tab$mean[r], cell_tab$sd[r], cell_tab$n[r]))
    }
    if (any(cell_tab$n == 0))
      notes <- c(notes, "WARNING: at least one design cell is empty after filtering")
    
    ## --- console output -------------------------------------------------------
    cat("\n==================== EXECUTION NOTES (optimize_lme v2.0.5) ====================\n")
    cat(paste(notes, collapse = "\n")); cat("\n")
    cat("==============================================================================\n\n")
    
    invisible(list(data = d, audit = notes, pilot_summary = pilot_summary,
                   flow = list(n_raw = n_raw, n_rm_missing = n_rm_missing,
                               n_miss_err = n_miss_err, n_rm_cov = n_rm_cov,
                               n_rm_rng = n_rm_rng, n_rm_err = n_rm_err,
                               n_out = n_out, n_kept = n_kept),
                   n_part = n_part, n_item = n_item,
                   factors = factors, levels = lvls,
                   within_items = within_items, within_p = within_p, cross_p = cross_p,
                   struct_txt = struct_txt, family = fam,
                   data_acc = d_acc,
                   accuracy_analysis = acc_analysis, acc_skip_reason = acc_skip_reason,
                   error_rate_all = err_rate_all,
                   error_table = acc_cell,
                   cell_table = cell_tab, max_trials_per_pair = max_tp,
                   covariates = covariates, cov_means = cov_means,
                   cov_sds = cov_sds, cov_c = cov_c))
  }
  
  ## ------------------------------- RUN ----------------------------------------
  ## Runs with the settings above. Later modules will consume m1$data etc.
  ol_prog$start(ol_prog_stages)
  
  ## --------------------- AUTOMATIC COLUMN DETECTION ---------------------------
  ## Every column argument left "auto" is resolved here; explicit names always
  ## win. Choices are printed. If detection is DOUBTFUL (several plausible
  ## candidates), the automatic choice is used and flagged with a NOTE; the
  ## user reviews the fully resolved call at the confirmation prompt and can
  ## stop to correct it. At least 1 factor is required (2 or
  ## more factors when there are no continuous covariates), each factor with
  ## 2 or more levels. NOTE: a column "looks numeric" when most non-blank entries
  ## convert to numbers (readxl returns a column as text if ANY cell holds
  ## text, e.g. missing values typed as "NA"), and "looks like a DV" when it
  ## also has many distinct values (accuracy codes have very few).
  
  if (any(c(col_part, col_item, col_dv, col_acc, factors, covariates) == "auto")) {
    d_peek <- read_long_file(data_file, sheet_no)
    nm  <- names(d_peek)
    low <- tolower(nm)
    hit <- function(rx) nm[grepl(rx, low)]
    ## share of non-blank entries that convert to numeric (1 for numeric cols)
    conv_rate <- vapply(d_peek, function(x) {
      sx <- as.character(x)
      sx <- sx[!is.na(sx) & sx != ""]
      if (!length(sx)) return(1)
      mean(!is.na(suppressWarnings(as.numeric(sx))))
    }, 1)
    n_uniq <- vapply(d_peek, function(x)
      length(unique(x[!is.na(x) & x != ""])), 1L)
    ## NO interactive pick menus before the confirmation prompt anymore
    ## (they confused users and hid the proper col_*/factors/covariates
    ## input). Doubtful cases are resolved automatically and flagged with a
    ## NOTE; the user reviews the resolved call at the CONFIRMATION prompt
    ol_pick <- function(values, auto) {
      if (length(values) > 1)
        cat(sprintf(paste0("  NOTE: %d candidate columns (%s); using '%s'. ",
                           "Override with the col_* arguments, or stop at the ",
                           "confirmation prompt and correct the call.\n"),
                    length(values), paste(values, collapse = ", "), auto))
      auto
    }
    ## SENTENCE-TITLE GUARD: a column can be NAMED after its content (rating
    ## scales with sentence titles such as "This.word.makes.me.shiver."),
    ## and the loose name regexes below then match words INSIDE a sentence
    ## title. A title of four or more words is natural language, not a
    ## column-role name, so such columns are never auto-detected in a role
    ## (explicit col_* arguments still win, as always).
    ol_sentence_title <- function(x)
      vapply(x, function(nm_)
        length(strsplit(gsub("[^[:alnum:]]+", " ", nm_), " +")[[1]]) >= 4, TRUE)
    cat("Auto-detecting columns (override with col_* arguments if wrong):\n")
    
    if (col_part == "auto") {
      cand <- hit("^(participant|subject|subj|pp|person|observer|pno|p_no|pid)$")
      if (!length(cand)) cand <- hit("participant|subject|subj|observer")
      if (!length(cand)) cand <- nm
      col_part <- ol_pick(cand, cand[1])
      cat("  participant column :", col_part, "\n")
    }
    if (col_acc == "auto") {
      cand <- hit("acc|accuracy|correct|corr|error")
      cand <- cand[!cand %in% col_part]
      if (length(cand))
        cand <- cand[n_uniq[cand] <= 3]      # accuracy codes have very few values
      if (!length(cand)) {
        ## content-based fallback: no title matched. A column that BEHAVES
        ## like an accuracy code: numeric-convertible, at most 3 distinct
        ## values, and (nearly) all values are 0/1
        ## NOTE: a 0/1-CODED FACTOR is balanced (~50/50), an accuracy code
        ## is lopsided (mostly correct); only lopsided codes are accepted
        scored <- nm[!nm %in% col_part]
        bin_frac <- vapply(scored, function(cl) {
          x <- suppressWarnings(as.numeric(as.character(
            d_peek[[cl]][!is.na(d_peek[[cl]]) & as.character(d_peek[[cl]]) != ""])))
          x <- x[!is.na(x)]
          if (!length(x) || n_uniq[cl] > 3) return(0)
          if (!all(x %in% c(0, 1))) return(0)
          tb <- table(x)
          if (length(tb) < 2) return(0)      # constant: no error trials
          max(tb) / length(x)
        }, 1)
        best <- scored[bin_frac == max(bin_frac)]
        if (length(best) && max(bin_frac) >= 0.6) {
          col_acc <- ol_pick(c(best, ""), best[1])
          cat("  NOTE: no accuracy-looking title; using '", col_acc,
              "' (numeric 0/1 code detected by content)\n", sep = "")
        } else col_acc <- ""
      } else if (length(cand) > 1) {
        col_acc <- ol_pick(c(cand, ""), cand[1])
      } else col_acc <- cand[1]
      cat("  accuracy column   :",
          if (nzchar(col_acc)) col_acc else "(none found)", "\n")
    }
    if (col_dv == "auto") {
      ## Rank the non-role columns by how well they BEHAVE like a continuous
      ## DV (numeric-convertible and > 10 distinct values, so accuracy codes,
      ## factors and item/participant ids are excluded); among the plausible
      ## ones prefer a title that hints at RT/time (rt, logrt, latency,
      ## duration, ms), then the most distinct values; ties go to the LAST
      ## column (the traditional last-column heuristic). Explicit col_dv
      ## always wins; the choice is printed so it can be checked.
      cand <- nm[!nm %in% c(col_part, col_acc)]
      plausible <- cand[conv_rate[cand] >= 0.5 & n_uniq[cand] > 10]
      if (!length(plausible)) {
        stop(sprintf(paste0("No column looks like a continuous dependent ",
                            "variable (numeric-convertible, > 10 distinct ",
                            "values) among: %s; set col_dv explicitly."),
                     paste(cand, collapse = ", ")))
      }
      hinted <- plausible[grepl("rt$|_rt$|^rt_|^rt\\b|log|time|latency|durat|ms$",
                                 tolower(plausible))]
      if (length(hinted)) hinted <- hinted[!ol_sentence_title(hinted)]
      pool <- if (length(hinted)) hinted else plausible
      if (!length(hinted)) {
        ## v2: the item column is resolved AFTER the DV, so an item id
        ## column can reach this unhinted pool and win the "most distinct
        ## values" tie-break; untitled item-ish columns are therefore
        ## excluded here (a titled RT-like DV always had precedence)
        pool <- pool[!(grepl("item|word|stim", tolower(pool)) &
                        !ol_sentence_title(pool))]
        if (!length(pool))
          stop(paste0("No column looks like a continuous dependent ",
                      "variable (numeric-convertible, > 10 distinct ",
                      "values) after excluding item-titled columns; ",
                      "set col_dv explicitly."))
      }
      ties <- pool[n_uniq[pool] == max(n_uniq[pool])]
      col_dv <- ties[length(ties)]
      cat("  dependent variable:", col_dv,
          sprintf("(auto-detected among %s; set col_dv to override)\n",
                  paste(cand, collapse = ", ")))
    }
    ## resolve the FACTORS: explicit factors = c(...) wins; then col_A/col_B
    ## (legacy, kept so stage-1 calls still work); else auto-detect
    if (identical(factors, "auto") && (col_A != "auto" || col_B != "auto"))
      factors <- c(col_A, col_B)[c(col_A, col_B) != "auto"]
    ## an explicit predictor list is the FULL model: it disables
    ## auto-detection for the OTHER list as well, so leftover columns
    ## cannot join the design as surprise factors or covariates
    factors_given     <- !identical(factors, "auto")
    covariates_given <- !identical(covariates, "auto")
    if (identical(factors, "auto") && covariates_given) {
      used <- c(col_part, col_dv, col_acc[col_acc != ""], covariates)
      cand <- nm[!nm %in% used & n_uniq >= 2 & n_uniq <= 10]
      cand <- cand[!cand %in% hit("rt|reaction|latency|acc|accuracy|correct|error")]
      cat(sprintf(paste0("  NOTE: covariates were given explicitly, so factor ",
                         "columns are not auto-detected%s. Pass factors = c(...) ",
                         "to add factor(s) as well.\n"),
                  if (length(cand))
                    paste0(" (candidate factor column(s) found: ",
                           paste(cand, collapse = ", "), ")") else ""))
      stop(paste0("The model input was explicit (covariates given), but no ",
                  "factors were given: auto-detection is then disabled, and a ",
                  "covariates-only design is not supported. Pass factors = c(...) ",
                  "as well, or leave both factors and covariates at \"auto\" ",
                  "for full auto-detection."))
    }
    if (identical(factors, "auto")) {
      used  <- c(col_part, col_dv, col_acc[col_acc != ""])
      ## factors: any class, but a SMALL number of distinct values (2-10);
      ## columns named like a DV or accuracy code are never factor candidates
      cand <- nm[!nm %in% used & n_uniq >= 2 & n_uniq <= 10]
      cand <- cand[!cand %in% hit("rt|reaction|latency|acc|accuracy|correct|error")]
      if (length(cand) < 1)
        stop(sprintf(paste0("Auto-detection found %d candidate factor column(s) [%s]. ",
                            "This function needs at least 1 factor column; ",
                            "set factors = c(...) explicitly."),
                     length(cand), paste(cand, collapse = ", ")))
      if (length(cand) == 1) {
        ## a single detected factor is taken automatically; tell the user the
        ## covariates (detected next) will join the design
        factors <- cand
        cat(paste0("  NOTE: single detected factor (", cand,
                   ") selected automatically; continuous IV columns are ",
                   "detected next and join the design as covariates.\n"))
      } else {
        factors <- cand
        cat(sprintf(paste0("  NOTE: %d factor candidates (%s); using all of ",
                           "them. Set factors = c(...) to override.\n"),
                    length(cand), paste(cand, collapse = ", ")))
      }
    }
    cat("  factors           :", paste(factors, collapse = ", "), "\n")
    for (fc in factors)
      if (!is.factor(d_peek[[fc]]) && !is.character(d_peek[[fc]]))
        cat(sprintf(paste0("  NOTE: factor '%s' is numeric-coded; the report will read ",
                           "its levels as '%s'. Recode to text (e.g. repeated/unrelated) ",
                           "in the file for readable labels.\n"),
                    fc, paste(sort(unique(d_peek[[fc]][!is.na(d_peek[[fc]])])),
                              collapse = "', '")))
    for (fc in factors) {
      nlv <- length(unique(d_peek[[fc]][!is.na(d_peek[[fc]])]))
      if (nlv < 2)
        stop(sprintf(paste0("Factor '%s' has fewer than 2 levels. Each factor needs ",
                           "at least 2 levels; check the column roles."), fc))
      ## a factor column that looks CONTINUOUS (many distinct numeric
      ## values: exactly the columns auto-detection would call covariates)
      ## is almost certainly a mis-assignment; stop instead of turning every
      ## value into a factor level (unusable model). Recoding the column to
      ## meaningful text labels confirms that it is truly categorical.
      if (nlv > 10 && conv_rate[fc] >= 0.5)
        stop(sprintf(paste0("Factor '%s' looks like a CONTINUOUS variable ",
                            "(%d distinct numeric values), not a factor: each ",
                            "value would become a factor level and the model ",
                            "would be unusable. Continuous variables belong in ",
                            "covariates = c(\"%s\"). If the column really is ",
                            "categorical, recode it with meaningful text labels ",
                            "and try again."), fc, nlv, fc))
    }
    ## ------------------- ITEM COLUMN (resolved LAST, v2) --------------------
    ## The item column is resolved AFTER participant, accuracy, DV and
    ## factors, from the columns left over, so the DV and the factors can
    ## never be stolen by the item detection (v1 picked the first
    ## non-participant column when no title matched, which could grab a
    ## covariate, a factor or even the DV). Leftovers are split: titled
    ## like an item -> item; character-coded -> item; numeric -> ASKED at
    ## the very start (item id, covariate, or not in the analysis); none
    ## left -> participants-only (col_item = "").
    cov_ask_add   <- character(0)  # numeric leftovers the user called covariates
    item_ask_drop <- character(0)  # numeric leftovers the user excluded
    item_ask_log  <- character(0)  # transcript of the start-of-run answers
    if (col_item == "auto") {
      used <- c(col_part, col_dv, col_acc[col_acc != ""], factors,
                if (covariates_given) covariates)
      left <- nm[!nm %in% used]
      ## sentence-titled columns are content, not roles (rating scales);
      ## they are excluded from every remaining role
      sent_left <- left[ol_sentence_title(left)]
      if (length(sent_left))
        cat(sprintf(paste0("  NOTE: sentence-titled column(s) %s cannot ",
                           "be auto-detected in any role (natural-language ",
                           "titles); pass them explicitly (col_item = / ",
                           "covariates =) if they belong in the analysis.\n"),
                    paste(sent_left, collapse = ", ")))
      left <- setdiff(left, sent_left)
      it_hint <- left[grepl("item|word|stim", tolower(left)) &
                        !ol_sentence_title(left) & n_uniq[left] >= 2]
      chr_left <- left[conv_rate[left] < 0.5 & n_uniq[left] >= 2]
      num_left <- setdiff(left, union(it_hint, chr_left))
      if (length(it_hint)) {
        col_item <- ol_pick(it_hint, it_hint[1])
        cat("  item column       :", col_item, "\n")
      } else if (length(chr_left)) {
        col_item <- ol_pick(chr_left, chr_left[1])
        cat(sprintf(paste0("  item column       : %s (no item-titled ",
                           "column; character-coded leftover used as ",
                           "item)\n"), col_item))
      } else if (!length(num_left)) {
        col_item <- ""
        cat("  item column       : (none - no leftover column looks like an item)\n")
        cat(paste0("  NOTE: participants-only design detected (col_item = \"\"): ",
                   "random effects by participant only, and effect sizes ",
                   "that generalize over participants. Pass ",
                   "col_item = \"...\" if this is wrong.\n"))
      } else {
        ## numeric leftovers are genuinely ambiguous: an item id, a
        ## covariate, or a column that is not part of the analysis. The
        ## user is asked HERE, at the very start (the same pattern as the
        ## accuracy ask), so the answer steers the whole run. ENTER / the
        ## first menu option is the recommendation. Non-interactive
        ## sessions keep the v1 semantics (numeric leftovers join as
        ## covariates), with a NOTE.
        cat("\nNumeric leftover column(s) that could be item ids or covariates:",
            paste(num_left, collapse = ", "), "\n")
        can_cov <- !factors_given && !covariates_given
        opts <- if (can_cov)
          c("Covariate (recommended)", "Item column", "Not in the analysis") else
          c("Item column (recommended)", "Not in the analysis")
        col_item <- ""
        if (!interactive()) {
          cat(paste0("  NOTE: non-interactive session: ", if (can_cov)
            paste0("the numeric leftover column(s) join the design as ",
                   "covariates (as before). ") else
            paste0("the numeric leftover column(s) are not added to the ",
                   "design (an explicit predictor list is the full model). "),
            "Pass col_item = \"...\" if one of them is the item id, or ",
            "col_item = \"\" for a participants-only design.\n"))
          if (can_cov) cov_ask_add <- num_left else item_ask_drop <- num_left
        } else {
          for (cl in num_left) {
            ans <- NA_character_
            if (requireNamespace("tcltk", quietly = TRUE) && capabilities("tcltk")) {
              ans <- tryCatch(
                utils::select.list(
                  opts, title = paste0("Column '", cl,
                                      "': item id or covariate?"),
                  graphics = TRUE),
                error = function(e) NA_character_,
                warning = function(w) NA_character_)
            }
            if (!ans %in% opts) {
              ## console fallback: ENTER = recommended (first option)
              cat(sprintf(paste0("Column '%s': press ENTER for '%s', ",
                                 "or type the number of another option ",
                                 "+ ENTER.\n"), cl, opts[1]))
              for (op in seq_along(opts)) cat(sprintf("  %d. %s\n", op, opts[op]))
              ln <- trimws(readline(""))
              ans <- if (ln %in% as.character(seq_along(opts)))
                opts[as.integer(ln)] else opts[1]
            }
            if (grepl("^Item column", ans)) {
              if (!nzchar(col_item)) {
                col_item <- cl
                item_ask_log <- c(item_ask_log,
                  sprintf("'%s' is the item column (your answer)", cl))
              } else {
                item_ask_drop <- c(item_ask_drop, cl)
                item_ask_log <- c(item_ask_log,
                  sprintf(paste0("'%s' answered 'item', but '%s' is already ",
                                 "the item column; '%s' is not in the ",
                                 "analysis"), cl, col_item, cl))
              }
            } else if (grepl("^Covariate", ans)) {
              cov_ask_add <- c(cov_ask_add, cl)
            } else {
              item_ask_drop <- c(item_ask_drop, cl)
              item_ask_log <- c(item_ask_log,
                sprintf("'%s' is not in the analysis (your answer)", cl))
            }
          }
        }
        cat("  item column       :",
            if (nzchar(col_item)) col_item else "(none - participants-only)",
            "\n")
        if (!nzchar(col_item))
          cat(paste0("  NOTE: participants-only design (col_item = \"\") ",
                     "resulting from the start-of-run answers (the ",
                     "recommended defaults in a non-interactive session); ",
                     "random effects by participant only.\n"))
        for (l in item_ask_log) cat("  NOTE:", l, "\n")
      }
    }
    ## continuous IVs: numeric-convertible columns with many distinct values
    ## that are neither roles nor factors (factor candidates need 2-10
    ## distinct values, so the two candidate sets are disjoint)
    if (identical(covariates, "auto")) {
      if (factors_given) {
        ## factors were given explicitly, so the user entered the
        ## full model: continuous columns are NOT auto-detected anymore
        used <- c(col_part, col_item, col_dv, col_acc[col_acc != ""], factors)
        cand <- nm[!nm %in% used & conv_rate >= 0.5 & n_uniq > 10]
        covariates <- character(0)
        cat(sprintf(paste0("  NOTE: factors were given explicitly, so continuous ",
                           "IV columns are not auto-detected%s. Pass ",
                           "covariates = c(...) to include continuous ",
                           "variable(s).\n"),
                    if (length(cand))
                      paste0(" (candidate column(s) found: ",
                             paste(cand, collapse = ", "), ")") else ""))
      } else {
        used <- c(col_part, col_item, col_dv, col_acc[col_acc != ""], factors)
        cand <- nm[!nm %in% used & conv_rate >= 0.5 & n_uniq > 10]
        ## start-of-run answers (v2): columns the user called covariates
        ## join even below the 10-distinct-values bar; columns the user
        ## excluded never join
        cand <- union(cov_ask_add, cand)
        cand <- cand[!cand %in% item_ask_drop]
        if (length(cand)) {
          covariates <- cand
          if (length(cand) > 1)
            cat(sprintf(paste0("  NOTE: %d continuous IV candidates (%s); using all ",
                               "of them. Set covariates = c(...) to override.\n"),
                        length(cand), paste(cand, collapse = ", ")))
        } else covariates <- character(0)
      }
    } else if (length(covariates) == 1 && !nzchar(covariates)) {
      covariates <- character(0)
    }
    cat("  continuous IVs    :",
        if (length(covariates)) paste(covariates, collapse = ", ") else "(none)",
        "\n")
    for (cv in covariates) {
      if (conv_rate[cv] < 0.5)
        cat(sprintf(paste0("  NOTE: covariate '%s' has non-numeric entries; ",
                           "they will be treated as missing.\n"), cv))
    }
    if (length(factors) < 1)
      stop(paste0("The design needs at least 1 factor (detected: ",
                  length(factors), " factor(s), ", length(covariates),
                  " covariate(s)). Covariates-only designs are not ",
                  "supported. Set factors/covariates explicitly if the ",
                  "detection is wrong."))
    ## one-line design summary so the user sees the covariates are part of
    ## the analysis (single factor: "DV ~ prime * freq")
    cat("  design            :", paste0(col_dv, " ~ ",
        paste(c(factors, covariates), collapse = " * "), "\n"))
    if (length(covariates))
      cat("                     (covariates crossed with the factors;",
          "set cov_cross = FALSE to add them without interactions)\n")
    ## console eye-check: the levels/ranges were otherwise only
    ## in report.html and technical.txt, which are written at the END of the
    ## run; a typo should be visible DURING the run, before the fits start).
    ## Raw rows as read (before any cleaning), so counts may differ slightly
    ## from the modeled counts in the reports; <NA> shows when present.
    cat("  eye-check (raw rows read, before cleaning):\n")
    for (fc in factors) {
      tb <- table(d_peek[[fc]], useNA = "ifany")
      cat(sprintf("    %-12s : %s\n", fc,
                  paste(sprintf("%s (%d)", names(tb), as.integer(tb)),
                        collapse = ", ")))
    }
    for (cv in covariates) {
      x <- suppressWarnings(as.numeric(as.character(d_peek[[cv]])))
      x <- x[!is.na(x)]
      cat(sprintf("    %-12s : range [%s, %s], mean %s, SD %s (%d non-missing)\n",
                  cv,
                  if (length(x)) format(min(x)) else "n/a",
                  if (length(x)) format(max(x)) else "n/a",
                  if (length(x)) format(round(mean(x), 1)) else "n/a",
                  if (length(x) > 1) format(round(stats::sd(x), 1)) else "n/a",
                  length(x)))
    }
    rm(d_peek)
  }
  
  ## ---- resolve the DV plausibility bounds (v2.0.3): "auto" means "apply the
  ## RT limits, but only if the DV looks like RTs". The limits scale with the
  ## median of the correct trials (rule of the JoC reanalysis): lower =
  ## max(200, median / 6), upper = max(3000, 2.5 x median). A median inside
  ## [dv_rt_lo, dv_rt_hi] (450-1000 ms) is enough; outside it RTs and other
  ## scores (area under the curve, tracking error, ...) overlap, so an RT-like
  ## title or an accuracy column is needed too. Anything else (ratings,
  ## number correct, ...) gets NO bounds. Explicit numbers always win.
  if (!outlier_rule %in% c("median", "adjbox", "fixed", "none"))
    stop("outlier_rule must be \"median\", \"adjbox\", \"fixed\" or \"none\"")
  if (identical(dv_min, "auto") || identical(dv_max, "auto")) {
    d_peek <- read_long_file(data_file, sheet_no)
    dv_peek <- suppressWarnings(as.numeric(as.character(d_peek[[col_dv]])))
    ok_peek <- !is.na(dv_peek)
    has_acc <- nzchar(col_acc) && col_acc %in% names(d_peek)
    if (has_acc && isTRUE(keep_correct))
      ok_peek <- ok_peek & !is.na(d_peek[[col_acc]]) &
        d_peek[[col_acc]] == acc_correct_val
    dv_peek <- dv_peek[ok_peek]
    rm(d_peek)
    med_all <- if (length(dv_peek)) stats::median(dv_peek) else NA_real_
    rt_title <- grepl("(^|[^a-z])rts?([^a-z]|$)|[a-z]RT$|^RT|reaction|latenc|response.?time",
                      col_dv) ||
      grepl("^rt|_rt|reaction|latenc|response.?time", tolower(col_dv))
    rt_like <- if (identical(dv_is_rt, "auto"))
      !is.na(med_all) && ((med_all >= dv_rt_lo && med_all <= dv_rt_hi) ||
        (med_all >= 100 && med_all <= 30000 && (rt_title || has_acc)))
    else ol_as_flag(dv_is_rt, "dv_is_rt")
    med_peek <- if (rt_like && any(dv_peek >= 200))
      stats::median(dv_peek[dv_peek >= 200]) else NA_real_
    if (is.na(med_peek)) rt_like <- FALSE
    if (identical(dv_min, "auto"))
      dv_min <- if (rt_like) max(200, med_peek / 6) else NA_real_
    if (identical(dv_max, "auto"))
      dv_max <- if (rt_like) max(3000, 2.5 * med_peek) else NA_real_
    cat(sprintf("DV plausibility bounds: median of '%s' = %s -> the DV %s; bounds %s\n",
                col_dv, if (is.na(med_all)) "unknown" else format(round(med_all, 1)),
                if (rt_like) "is treated as an RT" else "is NOT treated as an RT",
                if (rt_like) sprintf(paste0("[%.1f, %.1f] ms (median rule); set ",
                  "dv_is_rt = FALSE if this is not a response time"), dv_min, dv_max)
                else "disabled (set dv_is_rt = TRUE for RTs in ms, or dv_min/dv_max)"))
  }
  
  ## ------------------ HIGH-ACCURACY ASK ZONE (asked HERE, at the very start) --
  ## Above 95% accuracy the binomial GLMM is near the response ceiling: the
  ## random-effect structure is weakly identified (often singular, effects
  ## unstable under re-parameterization) and the accuracy fits (maximal +
  ## zero-correlation + pruning) add substantial run time. The question is
  ## asked HERE, BEFORE the confirmation prompt and before ANY analysis work,
  ## so the user's answer steers the whole run (module 2 builds the accuracy
  ## batch jobs only when the answer is yes). The error rate is computed from
  ## the raw data (the detection peek when available, a fresh read otherwise),
  ## which is exactly what module 1's audit will also see before cleaning.
  ## The CEILING SKIP (acc_max_error_rate, default 2.5% error) always wins:
  ## when the peek rate is below it, the analysis will be skipped anyway and
  ## no question is asked.
  acc_ask_include <- NULL
  if (identical(accuracy_analysis, "ask") && nzchar(col_acc)) {
    acc_peek_rate <- tryCatch({
      dp <- if (exists("d_peek", inherits = FALSE)) d_peek else
        read_long_file(data_file, sheet_no)
      av <- dp[[col_acc]]
      av <- av[!is.na(av)]
      if (length(av)) mean(av != acc_correct_val) else NA_real_
    }, error = function(e) NA_real_)
    if (!is.na(acc_peek_rate) && acc_peek_rate < acc_ask_error_rate &&
        (is.na(acc_max_error_rate) || acc_max_error_rate <= 0 ||
         acc_peek_rate >= acc_max_error_rate)) {
      cat(sprintf(paste0("\nWARNING: the overall accuracy is %.1f%% (above %g%%). ",
                         "The accuracy analysis is near the response ceiling: ",
                         "the binomial GLMM then estimates the ceiling rather ",
                         "than the design (the random-effect structure is often ",
                         "singular and effects unstable), and the accuracy fits ",
                         "(maximal + zero-correlation + pruning) can add ",
                         "substantial run time.\n"),
                  100 * (1 - acc_peek_rate), 100 * (1 - acc_ask_error_rate)))
      if (interactive()) {
        ans <- NA_character_
        if (requireNamespace("tcltk", quietly = TRUE) && capabilities("tcltk")) {
          ans <- tryCatch(
            utils::select.list(
              c("Skip the accuracy analysis (recommended near the ceiling)",
                "Include the accuracy analysis anyway"),
              title = "Include the accuracy analysis?", graphics = TRUE),
            error = function(e) NA_character_,
            warning = function(w) NA_character_)
        }
        if (identical(ans, "Skip the accuracy analysis (recommended near the ceiling)")) {
          acc_ask_include <- FALSE
          cat("Accuracy analysis will be SKIPPED (your choice); the RT/DV analysis is not affected\n")
        } else if (identical(ans, "Include the accuracy analysis anyway")) {
          acc_ask_include <- TRUE
          cat("Accuracy analysis will be included at your request (near the ceiling; interpret with caution)\n")
        } else {
          ## no GUI dialog available (or it failed): console fallback, same
          ## pattern as the confirmation prompt (ENTER = recommended skip)
          cat("Press ENTER to SKIP the accuracy analysis (recommended), or type 'i' + ENTER to include it anyway.\n")
          ln <- tolower(trimws(readline("")))
          if (identical(ln, "i")) {
            acc_ask_include <- TRUE
            cat("Accuracy analysis will be included at your request (near the ceiling; interpret with caution)\n")
          } else {
            acc_ask_include <- FALSE
            cat("Accuracy analysis will be SKIPPED (your choice); the RT/DV analysis is not affected\n")
          }
        }
      } else {
        cat(paste0("NOTE: non-interactive session: the accuracy analysis RUNS ",
                   "(as before). Set accuracy_analysis = FALSE to skip it in ",
                   "scripts.\n"))
      }
    }
  }
  
  ## -------------------------- CALL CONFIRMATION --------------------------------
  ## Print the analysis as the call the user could have typed, with every
  ## auto-detected value RESOLVED (the user sees exactly what will run),
  ## and ask for confirmation before anything expensive happens. GUI dialog
  ## first (a dialog cannot consume queued console lines, lesson from the
  ## menu() hijack); console Enter fallback only when no dialog is available.
  ## Esc / the stop option stops with the instruction to correct the call.
  if (isTRUE(confirm_call) && interactive()) {
    ## the name the user assigned the result to (res <- optimize_lme(...)),
    ## so the printed call matches their own code; when no assignment is
    ## found, default to res_<data file name> (e.g. res_MyData)
    res_name <- paste0("res_",
                       tools::file_path_sans_ext(basename(data_file)))
    okn <- try({
      for (cl in rev(sys.calls())) {
        if (is.call(cl) && length(cl) >= 3 &&
            (identical(cl[[1]], as.name("<-")) ||
             identical(cl[[1]], as.name("=")))) {
          if (grepl("optimize_lme", paste(deparse(cl[[3]], width.cutoff = 300L),
                                          collapse = ""))) {
            res_name <- paste(deparse(cl[[2]], width.cutoff = 300L), collapse = "")
            break
          }
        }
      }
    }, silent = TRUE)
    q1 <- function(x) if (length(x) == 1) paste0("\"", x, "\"") else
      paste0("c(", paste(paste0("\"", x, "\""), collapse = ", "), ")")
    cc_args <- c(
      paste0("col_part = \"", col_part, "\""),
      paste0("col_item = \"", col_item, "\""),
      paste0("col_dv = \"", col_dv, "\""),
      if (nzchar(col_acc)) paste0("col_acc = \"", col_acc, "\"") else NULL,
      paste0("factors = ", q1(factors)),
      if (length(covariates)) paste0("covariates = ", q1(covariates)) else NULL)
    call_txt <- paste0(res_name, " <- optimize_lme(\"", basename(data_file), "\"",
                       paste(paste0(", ", cc_args), collapse = ""), ")")
    stop_txt <- paste0(
      "Stopped before fitting (you chose stop). Copy the call above, correct it ",
      "(the columns, factors or covariates you want), and run the corrected ",
      "call, e.g.: ", call_txt, " Nothing was fitted and no reports were ",
      "written; the data file was only read for detection.")
    cat("\n==================== CONFIRM THE ANALYSIS ====================\n")
    cat("Hypothesized model call (all detected values resolved):\n\n")
    cat(call_txt, "\n\n")
    ans <- NA_character_
    if (requireNamespace("tcltk", quietly = TRUE) && capabilities("tcltk")) {
      ans <- tryCatch(
        utils::select.list(
          c("Run this analysis", "Stop: I will correct the call and re-run"),
          title = "Proceed with the analysis above?", graphics = TRUE),
        error = function(e) NA_character_, warning = function(w) NA_character_)
    }
    if (identical(ans, "Run this analysis")) {
      cat("Confirmed; running the analysis above...\n")
      cat("==============================================================\n\n")
    } else if (identical(ans, "Stop: I will correct the call and re-run") ||
               (!is.na(ans) && is.character(ans) && !nzchar(ans))) {
      cat("==============================================================\n")
      ## end NICELY instead of stop(): an error throws a
      ## traceback (or a Browse> prompt when options(error = recover)
      ## is set) and IDEs flag the run as crashed; the user made a
      ## deliberate choice, so print the instruction and return cleanly
      cat(stop_txt, "\n\n")
      return(invisible(NULL))
    } else {
      ## no GUI dialog available (or it failed): console fallback. NOTE: a
      ## console prompt is not paste-proof - a queued script line would be
      ## read as the answer; that is why the dialog is tried first
      cat("Press ENTER to run this analysis, or type anything else + ENTER to stop.\n")
      ln <- trimws(readline(""))
      if (!nzchar(ln)) {
        cat("Confirmed; running the analysis above...\n")
        cat("==============================================================\n\n")
      } else {
        cat("==============================================================\n")
        ## same clean exit as the dialog stop option
        cat(stop_txt, "\n\n")
        return(invisible(NULL))
      }
    }
  }
  
  m1 <- optimize_lme_read(data_file, sheet_no, col_part, col_item,
                          factors, covariates, col_dv, col_acc, acc_correct_val,
                          keep_correct, dv_min, dv_max, pair_hi, pair_lo,
                          family_choice, skew_gamma_min,
                          outlier_rule, outlier_scope, box_coef,
                          acc_flag_min, typo_level_max, drop_rare_levels,
                          acc_max_error_rate)
  
  ## --- accuracy_analysis decision ---------------------------------------------
  ## The HIGH-ACCURACY ASK ZONE question was asked at the very start (before
  ## the confirmation prompt; see the acc_ask_include block above). Here the
  ## decision is only APPLIED to module 1's result; the ceiling skip inside
  ## module 1 (acc_max_error_rate) has already been applied and always wins.
  if (identical(accuracy_analysis, FALSE) && isTRUE(m1$accuracy_analysis)) {
    m1$accuracy_analysis <- FALSE
    m1$acc_skip_reason <- "accuracy_analysis = FALSE (user request)"
    cat("Accuracy analysis: skipped (accuracy_analysis = FALSE)\n")
  }
  if (identical(accuracy_analysis, "ask") && isTRUE(m1$accuracy_analysis) &&
      !is.na(m1$error_rate_all) && m1$error_rate_all < acc_ask_error_rate) {
    if (!is.null(acc_ask_include)) {
      ## the question was asked at the very start (raw-data error rate);
      ## apply the user's decision to the cleaned data
      if (isFALSE(acc_ask_include)) {
        m1$accuracy_analysis <- FALSE
        m1$acc_skip_reason <- paste0(
          "user chose to skip the accuracy analysis (overall accuracy ",
          sprintf("%.1f%%, above %g%%)", 100 * (1 - m1$error_rate_all),
                  100 * (1 - acc_ask_error_rate)))
        cat("Accuracy analysis skipped at your request; the RT/DV analysis is not affected\n")
      } else {
        cat("Accuracy analysis included at your request (near the ceiling; interpret with caution)\n")
      }
    } else if (interactive()) {
      ## RARE late fallback: the RAW peek was not in the ask zone but the
      ## CLEANED data are (the audit can concentrate the error mass); ask
      ## now, before any accuracy fit is built in module 2
      cat(sprintf(paste0("\nWARNING: after data cleaning the overall accuracy is ",
                         "%.1f%% (above %g%%). The accuracy analysis is near ",
                         "the response ceiling (weakly identified random ",
                         "effects, often singular) and the accuracy fits add ",
                         "substantial run time.\n"),
                  100 * (1 - m1$error_rate_all),
                  100 * (1 - acc_ask_error_rate)))
      cat("Press ENTER to SKIP the accuracy analysis (recommended), or type 'i' + ENTER to include it anyway.\n")
      ln <- tolower(trimws(readline("")))
      if (identical(ln, "i")) {
        cat("Accuracy analysis included at your request (near the ceiling; interpret with caution)\n")
      } else {
        m1$accuracy_analysis <- FALSE
        m1$acc_skip_reason <- paste0(
          "user chose to skip the accuracy analysis (overall accuracy ",
          sprintf("%.1f%%, above %g%% after data cleaning)",
                  100 * (1 - m1$error_rate_all),
                  100 * (1 - acc_ask_error_rate)))
        cat("Accuracy analysis skipped at your request; the RT/DV analysis is not affected\n")
      }
    } else {
      cat(paste0("NOTE: non-interactive session: the accuracy analysis RUNS ",
                 "(as before). Set accuracy_analysis = FALSE to skip it in ",
                 "scripts.\n"))
    }
  }
  
  cat("Module 1 done. The cleaned data are in m1$data; detection flags and the\n")
  cat("audit are in m1. Next module (v0.2): maximal model fit + pruning.\n")
  
  ## ============================================================================
  ##  MODULE 2 (v0.2): maximal model fit + smart pruning, RT first, then accuracy
  ##  Fit the maximal random structure, then prune ONLY boundary-pinned variance
  ##  components (variance at 0, correlation at +/-1), one component at a time,
  ##  refitting after each step, with a full drop log. The maximal and pruned
  ##  fixed effects are reported side by side with STABLE/SENSITIVE verdicts.
  ##  Speed shortcuts: ML fits with calc.derivs = FALSE; the gamma shift is
  ##  profiled on a coarse grid with cheap random-intercept models (optionally
  ##  in parallel); pruning refits reuse the same data objects.
  ## ============================================================================
  
  ## (module 2 settings moved to the function signature)
  
  suppressPackageStartupMessages(library(lme4))
  if (m1$family == "gamma_shift" || isTRUE(m1$accuracy_analysis))
    suppressPackageStartupMessages(library(glmmTMB))
  
  ## ------------------------- helpers ------------------------------------------
  ## tolerant slope matching. Pin names come from the FIT's own variance table,
  ## and glmmTMB's column naming is NOT stable across model terms (the same
  ## interaction slope appeared as "Repetition1:Case1" in one fit and
  ## "Repetitionrepeated:Case1" in the next), so we never construct the name:
  ## we match part by part; a part matches if it equals the variable name or
  ## starts with it, absorbing contrast suffixes ("1") and level labels
  ## ("repeated"). Requires a UNIQUE match; ambiguity stops pruning honestly.
  ol_slope_matches <- function(vname, s) {
    ## .rc_* contrast columns (used by split/zero-correlation terms) map back
    ## to their token EXACTLY via the ol_rc_map built by ol_add_rc, so no name
    ## surgery is needed (the names contain "_" where the model.matrix names
    ## had ":"); factor-expression columns (correlated terms) are matched by
    ## part-wise prefix as before
    if (grepl("^\\.rc_", vname)) {
      nms <- tryCatch(ol_rc_of(s), error = function(e) character(0))
      return(vname %in% nms)
    }
    vp <- strsplit(vname, ":", fixed = TRUE)[[1]]
    sp <- strsplit(s, ":", fixed = TRUE)[[1]]
    if (length(vp) != length(sp)) return(FALSE)
    all(vp == sp | startsWith(vp, sp))
  }
  
  ## split random-effect blocks get group suffixes (e.g. "Participant.1" after
  ## a correlation split); strip them to find the original group name
  ol_group_base <- function(g) sub("\\.[0-9]+$", "", g)
  
  ol_term_string <- function(t) {
    if (length(t$slopes) == 0) return(sprintf("(1 | %s)", t$group))
    if (isTRUE(t$corr))
      return(sprintf("(%s | %s)", paste(t$slopes, collapse = " + "), t$group))
    ## uncorrelated terms need CONTRAST columns (.rc_*), not the factor names:
    ## (0 + Factor | g) expands to level-named CELL DUMMIES that sum to the
    ## intercept dummy, making (1 | g) + (0 + Factor | g) singular BY
    ## CONSTRUCTION (see the ol_add_rc block in module 2). The .rc_* names are
    ## syntactic, so no backticks are needed (glmmTMB rejects non-syntactic
    ## random-effect names)
    rc <- unlist(lapply(t$slopes, ol_rc_of), use.names = FALSE)
    ## v2: single contrast columns pruned from an uncorrelated term
    rc <- setdiff(rc, t$drop_rc)
    if (length(rc) == 0) return(sprintf("(1 | %s)", t$group))
    ## one block PER SLOPE: glmmTMB estimates the full correlation matrix inside
    ## a multi-column (0 + A + B | g) block, so a single block would silently
    ## keep slope-slope correlations after the split. Separate terms are truly
    ## uncorrelated and each slope is individually droppable. (glmmTMB numbers
    ## the duplicate groups Participant.1, .2, ...; ol_group_base strips them.)
    paste(c(sprintf("(1 | %s)", t$group),
            sprintf("(0 + %s | %s)", rc, t$group)),
          collapse = " + ")
  }
  
  ol_formula <- function(dv, fixed, re_terms) {
    strs <- vapply(re_terms, ol_term_string, character(1))
    as.formula(paste(dv, "~", fixed, "+", paste(strs, collapse = " + ")))
  }
  
  ol_fit_inner <- function(fml, dat, fam) {
    if (fam == "gaussian") {
      f <- lme4::lmer(fml, data = dat, REML = FALSE,
                      control = lme4::lmerControl(calc.derivs = FALSE))
      ## v2.0.4: a singular fit can be a stop before the optimum; continue from
      ## there with bobyqa and keep the better of the two
      if (lme4::isSingular(f, tol = singular_tol) && length(lme4::getME(f, "theta")) > 1) {
        f2 <- try(suppressWarnings(lme4::lmer(fml, data = dat, REML = FALSE,
          start = pmax(lme4::getME(f, "theta"), ifelse(lme4::getME(f, "lower") == 0, 0.05, -Inf)),
          control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5),
                                      calc.derivs = FALSE))), silent = TRUE)
        if (!inherits(f2, "try-error") &&
            as.numeric(logLik(f2)) > as.numeric(logLik(f)) + 1e-6) f <- f2
      }
      return(f)
    }
    ## v2: accuracy models are fitted with glmmTMB (same model, same
    ## Laplace approximation, 15-85x faster than glmer on large random
    ## structures: 14 s instead of 20 min for a maximal accuracy model of
    ## 6552 trials); the FINAL pruned model is refitted once with glmer
    ## ("binomial_glmer") for the report and lme_eff_sizes()
    if (fam == "binomial") {
      f <- suppressWarnings(glmmTMB::glmmTMB(fml, data = dat,
                                             family = stats::binomial()))
      ## v2.0.5: before a fit on the boundary (or with a non-PD Hessian) leads to
      ## pruning, it is started once more from less extreme variances and
      ## correlations. The new fit is used only if it is not singular and its
      ## likelihood is at least as high
      th <- tryCatch(f$fit$par[names(f$fit$par) == "theta"], error = function(e) numeric(0))
      if (length(th) > 1 && ol_is_singular(f)) {
        f2 <- suppressWarnings(try(glmmTMB::glmmTMB(fml, data = dat,
          family = stats::binomial(),
          start = list(theta = unname(pmin(pmax(th, -1), 1)))), silent = TRUE))
        if (inherits(f2, "glmmTMB") && !ol_is_singular(f2) &&
            isTRUE(f2$fit$objective <= f$fit$objective)) {
          cat("  NOTE: a second start gave an accuracy fit that is not singular and at least as likely; it is used\n")
          f <- f2
        }
      }
      return(f)
    }
    if (fam == "binomial_glmer")
      return(lme4::glmer(fml, data = dat, family = stats::binomial(), nAGQ = 1,
                         ## v2: maxfun raised (the default stopped large
                         ## maximal accuracy fits before convergence:
                         ## "maximum number of function evaluations exceeded")
                         control = lme4::glmerControl(optimizer = "bobyqa",
                                                      optCtrl = list(maxfun = 2e5),
                                                      ## v2.0.4: TRUE. Without derivatives vcov() of a glmer
                                                      ## fit ignores the uncertainty of the random-effect
                                                      ## parameters (SEs up to 40% too small)
                                                      calc.derivs = TRUE)))
    ## gamma_shift: glmmTMB. A non-positive-definite Hessian with the default
    ## optimizer is a known glmmTMB difficulty for identity-link Gamma on raw-ms
    ## data, so if the Hessian is non-PD we retry with nlminb, then optim(BFGS),
    ## and keep the first fit with a PD Hessian. If every optimizer fails we
    ## return the default fit and say so honestly (SEs may be unavailable).
    f <- suppressWarnings(try(glmmTMB::glmmTMB(fml, data = dat,
                                               family = stats::Gamma(link = "identity")), silent = TRUE))
    if (inherits(f, "try-error")) return(f)
    if (isTRUE(f$sdr$pdHess)) return(f)
    for (opt in c("nlminb", "optim")) {
      ctl <- if (opt == "nlminb")
        glmmTMB::glmmTMBControl(optimizer = nlminb,
                                optArgs = list(iter.max = 1000, eval.max = 2000))
      else
        glmmTMB::glmmTMBControl(optimizer = optim,
                                optArgs = list(method = "BFGS"))
      f2 <- suppressWarnings(try(glmmTMB::glmmTMB(fml, data = dat,
                                                  family = stats::Gamma(link = "identity"), control = ctl),
                                 silent = TRUE))
      if (inherits(f2, "try-error") || !isTRUE(f2$sdr$pdHess)) next
      cat(sprintf("  NOTE: non-PD Hessian with the default optimizer; a refit with %s fixed it\n", opt))
      return(f2)
    }
    cat("  NOTE: non-PD Hessian persists with all optimizers (default, nlminb, optim BFGS); SEs may be unavailable\n")
    f
  }
  
  ## HARD PER-FIT TIMEOUT wrapper. Every fit goes through ol_fit (maximal fit,
  ## batch jobs, pruning refits, accuracy model), so the limit is enforced
  ## once, here. setTimeLimit is SESSION-WIDE: it must be reset immediately
  ## after the fit (on.exit fires on normal return AND on error), and the
  ## error handler resets it FIRST, because an EXPIRED limit would interrupt
  ## the handler's own R code. For the gamma family the whole optimizer
  ## ladder (default + nlminb + optim) counts as ONE fit against the limit.
  ## In the parallel batch, ol_fit runs INSIDE each worker process, so the
  ## limit travels to the workers by itself.
  ol_fit <- function(fml, dat, fam) {
    if (!is.finite(fit_timeout_min) || fit_timeout_min <= 0)
      return(ol_fit_inner(fml, dat, fam))
    tryCatch({
      setTimeLimit(elapsed = fit_timeout_min * 60, cpu = Inf)
      on.exit(setTimeLimit(), add = TRUE)
      ol_fit_inner(fml, dat, fam)
    }, error = function(e) {
      setTimeLimit()
      if (grepl("time limit", conditionMessage(e), ignore.case = TRUE))
        stop(sprintf(paste0("the fit exceeded fit_timeout_min = %g min ",
                            "(hard per-fit time limit; the limit is checked ",
                            "between optimizer iterations); raise ",
                            "fit_timeout_min or set Inf for really ",
                            "complex analyses"), fit_timeout_min),
             call. = FALSE)
      else stop(e)
    })
  }
  
  ## variance components as a data frame (grp, var1, var2, sdcor), for lme4 and
  ## glmmTMB alike (glmmTMB's VarCorr has no registered as.data.frame method,
  ## so its $cond matrices are unpacked manually: matrix = correlations,
  ## attr "stddev" = the SD vector)
  ol_vc_df <- function(fit) {
    if (inherits(fit, "merMod")) return(as.data.frame(lme4::VarCorr(fit)))
    vcl <- glmmTMB::VarCorr(fit)$cond
    rows <- list()
    for (g in names(vcl)) {
      m <- vcl[[g]]
      sdv <- attr(m, "stddev")
      if (is.null(sdv)) next
      nms <- names(sdv)
      mm <- as.matrix(m)
      ## v2 MATRIX FORMAT: newer glmmTMB returns COVARIANCE matrices
      ## (diag = variances), older versions CORRELATION matrices
      ## (diag = 1); the off-diagonal rows below must be correlations
      ## either way, because ol_pin_from_vc tests them against corr_tol
      is_cov <- ncol(mm) > 1L && any(abs(diag(mm) - 1) >= 1e-8)
      for (i in seq_along(nms)) {
        rows[[length(rows) + 1]] <-
          data.frame(grp = g, var1 = nms[i], var2 = NA_character_, sdcor = sdv[i],
                     stringsAsFactors = FALSE)
        for (j in seq_along(nms)) {
          if (j > i) {
            rc <- if (is_cov) {
              if (mm[i, i] > 0 && mm[j, j] > 0)
                mm[i, j] / sqrt(mm[i, i] * mm[j, j]) else 0
            } else mm[i, j]
            rows[[length(rows) + 1]] <-
              data.frame(grp = g, var1 = nms[i], var2 = nms[j], sdcor = rc,
                         stringsAsFactors = FALSE)
          }
        }
      }
    }
    do.call(rbind, rows)
  }
  ol_empty_vc <- data.frame(grp = character(), var1 = character(),
                            var2 = character(), sdcor = numeric(),
                            issue = character(), stringsAsFactors = FALSE)
  
  ## boundary-pinned components (variances near 0, correlations near 1) from a
  ## grp/var1/var2/sdcor table; separate from ol_pinned so it can be self-tested
  ## v2: a variance counts as pinned when its SD is below singular_tol
  ## RELATIVE to the trial-level SD (ref; the scale lme4's isSingular()
  ## works on), so the check no longer depends on the units of the DV
  ## (an SD of 1e-6 is never reached in ms, but a log-RT model has SDs
  ## around .01)
  ol_pin_from_vc <- function(vc, ref = 1) {
    if (is.null(vc) || nrow(vc) == 0) return(ol_empty_vc)
    vv <- vc[is.na(vc$var2) & vc$var1 != "(Intercept)" &
               vc$sdcor < singular_tol * ref, ]
    vv$issue <- rep("variance pinned at 0", nrow(vv))
    ## v2.0.4: a correlation with a component whose SD is 0 is NaN. It must
    ## count as pinned; the NaN used to become an NA row that matched no
    ## grouping factor, and pruning then stopped without a message
    cc <- vc[!is.na(vc$var2) &
               (is.na(vc$sdcor) | abs(vc$sdcor) >= corr_tol), ]
    cc$issue <- ifelse(is.na(cc$sdcor),
                       "correlation undefined (an SD in this block is 0)",
                       rep("correlation pinned", nrow(cc)))
    rbind(vv[, c("grp", "var1", "var2", "sdcor", "issue")],
          cc[, c("grp", "var1", "var2", "sdcor", "issue")])
  }
  
  ## trial-level reference SD for the relative pin test
  ol_ref_sd <- function(fit) {
    r <- tryCatch({
      if (inherits(fit, "lmerMod")) stats::sigma(fit)
      else if (inherits(fit, "glmerMod")) 1
      else if (identical(tryCatch(stats::family(fit)$family,
                                  error = function(e) ""), "binomial")) 1
      else {
        ph <- ol_std_phi_pin(fit)
        sqrt(ph) * mean(abs(stats::fitted(fit)))
      }
    }, error = function(e) NA_real_)
    if (!is.finite(r) || r <= 0) 1 else r
  }
  ol_std_phi_pin <- function(fit) {
    cand <- c(tryCatch({ p <- fit$fit$par
                         dn <- grep("^disp", names(p), value = TRUE)
                         if (length(dn) == 1) exp(p[dn]) else NA_real_ },
                       error = function(e) NA_real_),
              tryCatch(stats::sigma(fit)^2, error = function(e) NA_real_))
    cand <- cand[is.finite(cand) & cand > 1e-8 & cand < 100]
    if (length(cand)) cand[1] else NA_real_
  }
  ## v2: a RANK-DEFICIENT covariance matrix (no single SD at 0 and no
  ## single correlation at +-1, but some combination of the random effects
  ## has zero variance: the typical singular fit of a large maximal
  ## structure) is reported as a correlation pin of that block, so the
  ## pruning splits the block into uncorrelated parts first (Bates et
  ## al., 2015), after which pinned variances are dropped as usual
  ol_rank_pins <- function(fit) {
    vcl <- tryCatch(if (inherits(fit, "merMod")) lme4::VarCorr(fit)
                    else glmmTMB::VarCorr(fit)$cond, error = function(e) NULL)
    if (is.null(vcl)) return(ol_empty_vc)
    rows <- list()
    for (g in names(vcl)) {
      m <- as.matrix(vcl[[g]])
      if (ncol(m) < 2L) next
      sdv <- sqrt(pmax(diag(m), 0))
      if (all(abs(diag(m) - 1) < 1e-8) && !is.null(attr(vcl[[g]], "stddev")))
        R <- m else {
          if (any(sdv <= 0)) next
          R <- m / outer(sdv, sdv)
        }
      ev <- eigen(R, symmetric = TRUE, only.values = TRUE)$values
      if (min(ev) < singular_tol) {
        Ru <- R; Ru[lower.tri(Ru, diag = TRUE)] <- 0
        k <- which(abs(Ru) == max(abs(Ru)), arr.ind = TRUE)[1, ]
        rows[[length(rows) + 1L]] <- data.frame(
          grp = g, var1 = colnames(m)[k[1]], var2 = colnames(m)[k[2]],
          sdcor = R[k[1], k[2]],
          issue = "correlation pinned (covariance matrix rank-deficient)",
          stringsAsFactors = FALSE)
      }
    }
    if (length(rows)) do.call(rbind, rows) else ol_empty_vc
  }
  ol_pinned <- function(fit) {
    p1 <- ol_pin_from_vc(ol_vc_df(fit), ref = ol_ref_sd(fit))
    p2 <- ol_rank_pins(fit)
    if (nrow(p2)) {
      p2 <- p2[!(p2$grp %in% p1$grp[grepl("correlation", p1$issue)]), ]
      p1 <- rbind(p1, p2)
    }
    p1
  }
  
  ## v2.0.4: grouping factors whose random INTERCEPT has variance 0, if that is
  ## the only reason why the fit is singular (harmless for the tests)
  ol_zero_int <- function(fit) {
    if (!inherits(fit, "merMod") || nrow(ol_pinned(fit)) > 0) return(character(0))
    vc <- ol_vc_df(fit)
    unique(ol_group_base(vc$grp[is.na(vc$var2) & vc$var1 %in% "(Intercept)" &
                                  vc$sdcor < singular_tol * ol_ref_sd(fit)]))
  }

  ## source-time self-test of the empty/mixed branches (fails loudly if the
  ## pin extraction regresses)
  ol_selftest <- function() {
    vc <- data.frame(
      grp = c("P", "P", "P"),
      var1 = c("(Intercept)", "Case1", "Case1"),
      var2 = c(NA_character_, NA_character_, "(Intercept)"),
      sdcor = c(50, 0, 0.998), stringsAsFactors = FALSE)
    r1 <- ol_pin_from_vc(vc)
    r2 <- ol_pin_from_vc(vc[0, ])
    r3 <- ol_pin_from_vc(vc[vc$sdcor > 0.5, ])
    r4 <- ol_pin_from_vc(transform(vc, sdcor = c(0, 50, NaN)))
    if (nrow(r4) != 1 || !identical(r4$grp, "P"))
      stop("Self-test failed in ol_pin_from_vc; an undefined correlation is not reported as a pin")
    if (!identical(dim(r1), c(2L, 5L)) || nrow(r2) != 0 || !identical(dim(r3), c(1L, 5L)))
      stop("Self-test failed in ol_pin_from_vc; pin extraction is broken")
    cat("Self-test passed (pin extraction handles empty and mixed cases)\n")
  }
  ol_selftest()
  
  ol_is_singular <- function(fit) {
    if (inherits(fit, "merMod")) return(lme4::isSingular(fit, tol = singular_tol))
    ## glmmTMB: boundary pins, or a non-positive-definite Hessian (glmmTMB's
    ## equivalent of a singular fit; both call for pruning/inspection)
    if (!isTRUE(fit$sdr$pdHess)) return(TRUE)
    nrow(ol_pinned(fit)) > 0
  }
  
  ## maximal fit, then one-at-a-time pruning of pinned components.
  ## fit_start: a maximal fit computed earlier (e.g. in the parallel batch);
  ## when given, ol_prune skips its own maximal fit and only prunes.
  ## resume (checkpoints): a partially completed pruning state from the
  ## checkpoint file (fit, fit_max, re_terms, plog, n_steps); pruning continues
  ## from it instead of starting over. deadline: stop launching new refits
  ## once reached (the current model is kept, the log says so). ck_save /
  ## ck_key: after every completed pruning step the state is checkpointed, so
  ## an interrupted run loses at most one refit.
  ol_prune <- function(fixed, dv_col, dat, fam, re_terms, label, fit_start = NULL,
                      deadline = NULL, ck_key = NULL, ck_save = NULL,
                      resume = NULL) {
    t0 <- Sys.time()
    if (!is.null(resume)) {
      fit <- resume$fit
      fit_max <- resume$fit_max
      re_terms <- resume$re_terms
      plog <- resume$plog
      n_steps <- resume$n_steps
      pin_prev_sig <- NA_character_
      cat(sprintf("  [%s] resuming pruning from checkpoint: %d step(s) already done\n",
                  format(Sys.time(), "%H:%M:%S"), n_steps))
    } else if (is.null(fit_start)) {
      cat(sprintf("  [%s] fitting the maximal model...\n", format(Sys.time(), "%H:%M:%S")))
      fit <- try(ol_fit(ol_formula(dv_col, fixed, re_terms), dat, fam), silent = TRUE)
      if (inherits(fit, "try-error"))
        stop(sprintf("%s: the MAXIMAL model failed to fit. Check the data and column roles. Error: %s",
                     label, fit))
    } else {
      fit <- fit_start
      cat(sprintf("  [%s] maximal model fitted earlier (parallel batch)\n",
                  format(Sys.time(), "%H:%M:%S")))
      if (inherits(fit, "try-error"))
        stop(sprintf("%s: the MAXIMAL model failed to fit. Check the data and column roles. Error: %s",
                     label, fit))
    }
    if (is.null(resume)) {
      fit_max <- fit
      cat(sprintf("  [%s] maximal fit done in %.1f s",
                  format(Sys.time(), "%H:%M:%S"),
                  as.numeric(difftime(Sys.time(), t0, units = "secs"))))
      if (ol_is_singular(fit)) {
        cat("; singular/convergence problem, pruning...\n")
        if (!inherits(fit, "merMod") && !isTRUE(fit$sdr$pdHess))
          cat("  NOTE: non-positive-definite Hessian in the maximal fit (glmmTMB);\n  pruning pinned components often fixes it\n")
      } else {
        cat("; not singular, no pruning needed\n")
      }
      plog <- character(0)
      n_steps <- 0
      pin_prev_sig <- NA_character_
    }
    while (ol_is_singular(fit) && n_steps < max_prune_steps) {
      if (!is.null(deadline) && (Sys.time() >= deadline || ol_dl$reached())) {
        plog <- c(plog, sprintf(paste0("Time limit reached (stage3_deadline_min, or the share of this model); ",
                                       "pruning stopped after %d step(s), the ",
                                       "current model is kept"), n_steps))
        break
      }
      pin <- ol_pinned(fit)
      if (nrow(pin) == 0) {
        plog <- c(plog, if (length(ol_zero_int(fit)))
          sprintf(paste0("No slope or correlation left to prune. The random intercept of %s has ",
                         "variance 0: lme4 calls the fit singular for that reason, but the ",
                         "fixed effects and their tests are not affected"),
                  paste(ol_zero_int(fit), collapse = " and ")) else
          "No droppable pins left; the remaining convergence problem cannot be fixed by pruning")
        break
      }
      pin_sig <- paste(paste(pin$grp, pin$var1,
                             ifelse(is.na(pin$var2), "", pin$var2),
                             round(pin$sdcor, 8), sep = "/"), collapse = "|")
      cat(sprintf("  [%s] pins: %s\n", format(Sys.time(), "%H:%M:%S"),
                  paste(sprintf("%s [%s, %.3g]", pin$var1, pin$issue, pin$sdcor),
                        collapse = ", ")))
      if (identical(pin_sig, pin_prev_sig)) {
        plog <- c(plog, "Pruning stalled: the same pins reappeared after a refit; keeping the current model")
        break
      }
      pin_prev_sig <- pin_sig
      act <- NULL
      pc <- pin[grepl("correlation", pin$issue), ]
      if (nrow(pc) > 0) {
        g <- ol_group_base(pc$grp[1])
        ti <- which(vapply(re_terms, function(t) identical(t$group, g), logical(1)))
        if (length(ti) == 1 && isTRUE(re_terms[[ti]]$corr) &&
            length(re_terms[[ti]]$slopes) >= 1) {
          act <- if (is.na(pc$sdcor[1]))
            sprintf(paste0("Split (%s | %s) into uncorrelated parts (correlation ",
                           "undefined, because an SD in this block is 0)"),
                    paste(re_terms[[ti]]$slopes, collapse = " + "), g) else
                 sprintf(paste0("Split (%s | %s) into uncorrelated parts (correlation ",
                                if (abs(pc$sdcor[1]) > 1) "non-identifiable, Cholesky-scale value %.3f"
                                else "pinned at %.3f)"),
                         paste(re_terms[[ti]]$slopes, collapse = " + "), g, abs(pc$sdcor[1]))
          re_terms[[ti]]$corr <- FALSE
        }
      }
      if (is.null(act)) {
        pv <- pin[grepl("variance", pin$issue), ]
        if (nrow(pv) == 0) {
          plog <- c(plog, "Pruning stopped: the remaining correlation problem belongs to no block that can be split")
          break
        }
        pv <- pv[order(pv$sdcor), ]
        g <- ol_group_base(pv$grp[1]); vname <- pv$var1[1]
        ti <- which(vapply(re_terms, function(t) identical(t$group, g), logical(1)))
        if (length(ti) == 0) {
          plog <- c(plog, sprintf("Pruning stopped: no random term found for grouping factor '%s'", g))
          break
        }
        ## v2: in an UNCORRELATED term every contrast column is its own
        ## random term, so a pinned column is dropped ON ITS OWN; the other
        ## columns of the same factor's slope stay (v1 dropped the whole
        ## slope, e.g. a by-item pair_type slope whose second contrast
        ## column alone was pinned). Correlated blocks keep the whole-slope
        ## rule below (single columns cannot be removed from them).
        if (!isTRUE(re_terms[[ti]]$corr) && grepl("^\\.rc_", vname)) {
          own <- vapply(re_terms[[ti]]$slopes,
                        function(s) vname %in% ol_rc_of(s), logical(1))
          if (sum(own) == 1L) {
            s_tok <- re_terms[[ti]]$slopes[own]
            dr <- unique(c(re_terms[[ti]]$drop_rc, vname))
            left <- setdiff(ol_rc_of(s_tok), dr)
            if (length(left) == 0L) {
              re_terms[[ti]]$slopes <- re_terms[[ti]]$slopes[!own]
              re_terms[[ti]]$drop_rc <- setdiff(dr, ol_rc_of(s_tok))
              act <- sprintf(paste0("Dropped slope '%s' from the %s random ",
                                    "effects (its last column '%s' pinned ",
                                    "at 0, SD %.4g)"),
                             s_tok, g, vname, pv$sdcor[1])
            } else {
              re_terms[[ti]]$drop_rc <- dr
              act <- sprintf(paste0("Dropped column '%s' of slope '%s' from ",
                                    "the %s random effects (SD %.4g pinned at ",
                                    "0; %d column(s) of this slope kept: in ",
                                    "the uncorrelated model each contrast ",
                                    "column is its own term)"),
                             vname, s_tok, g, pv$sdcor[1], length(left))
            }
          }
        }
        if (is.null(act)) {
        ## all model-matrix columns of this random-effect block, from the fit's
        ## own variance table (a factor with L levels has L-1 slope columns;
        ## lme4/glmmTMB cannot drop individual contrast columns, so a slope
        ## token is droppable only when ALL of its columns are pinned at 0)
        vc_all <- ol_vc_df(fit)
        blk <- vc_all[vc_all$grp %in% pv$grp[1] & is.na(vc_all$var2), ]
        cols_blk <- blk$var1[blk$var1 != "(Intercept)"]
        tok_info <- lapply(re_terms[[ti]]$slopes, function(s) {
          mine <- cols_blk[vapply(cols_blk, function(cn) ol_slope_matches(cn, s), TRUE)]
          list(token = s, cols = mine,
               n_pin = sum(mine %in% pv$var1),
               worst = if (length(mine)) max(blk$sdcor[blk$var1 %in% mine]) else 0)
        })
        droppable <- vapply(tok_info, function(tk)
          length(tk$cols) > 0 && tk$n_pin == length(tk$cols), TRUE)
        if (any(droppable)) {
          ## drop the droppable token with the smallest worst-case SD
          di <- which(droppable)[which.min(vapply(tok_info[droppable],
                                                  function(tk) tk$worst, 1))]
          act <- sprintf("Dropped slope '%s' from the %s random effects (all %d column(s) pinned at 0, max SD %.4g)",
                         re_terms[[ti]]$slopes[di], g, length(tok_info[[di]]$cols),
                         tok_info[[di]]$worst)
        } else {
          ## partial pin: the pinned column maps to exactly one slope, but not
          ## all of that slope's columns are pinned. lme4/glmmTMB cannot drop
          ## individual columns, so the whole slope is the only droppable unit.
          ## This is the validated v0.3/v0.4 rule; it is needed because a split
          ## (0 + A:B | g) term expands to level-named cell columns that get
          ## pinned one at a time
          hit <- vapply(re_terms[[ti]]$slopes,
                        function(s) ol_slope_matches(vname, s), logical(1))
          if (sum(hit) == 1) {
            di <- which(hit)
            act <- sprintf(paste0("Dropped slope '%s' from the %s random effects ",
                                  "(partial pin: column '%s' maps to this slope ",
                                  "alone; %d of %d column(s) pinned at 0, ",
                                  "individual columns cannot be dropped)"),
                           re_terms[[ti]]$slopes[di], g, vname,
                           tok_info[[di]]$n_pin, length(tok_info[[di]]$cols))
          } else {
            plog <- c(plog, sprintf(paste0("Pinned component '%s' in %s cannot ",
                                           "be mapped to a unique slope (%d matches); ",
                                           "pruning stopped"), vname, g, sum(hit)))
            break
          }
        }
        re_terms[[ti]]$slopes <- re_terms[[ti]]$slopes[-di]
        }
      }
      new_fit <- try(ol_fit(ol_formula(dv_col, fixed, re_terms), dat, fam), silent = TRUE)
      if (inherits(new_fit, "try-error")) {
        cd <- attr(new_fit, "condition")
        pmsg <- if (!is.null(cd)) paste(conditionMessage(cd)) else "unknown error"
        plog <- c(plog, sprintf(paste0("Attempt failed (%s) [error: %s]; ",
                                       "pruning stopped, keeping the previous model"),
                                act, pmsg))
        break
      }
      plog <- c(plog, act)
      fit <- new_fit
      n_steps <- n_steps + 1
      cat(sprintf("  [%s] pruning step %d done (%.1f s elapsed): %s\n",
                  format(Sys.time(), "%H:%M:%S"), n_steps,
                  as.numeric(difftime(Sys.time(), t0, units = "secs")), act))
      ol_prog$detail(sprintf("pruning step %d: %s", n_steps, act))
      ## checkpoint the pruning state after every completed step: an
      ## interrupted run loses at most one refit
      if (!is.null(ck_save))
        ck_save(ck_key, list(fit = fit, fit_max = fit_max, re_terms = re_terms,
                             plog = plog, n_steps = n_steps, singular = FALSE,
                             done = FALSE))
    }
    if (ol_is_singular(fit)) {
      if (n_steps >= max_prune_steps) {
        cat(sprintf("  [%s] pruning cap reached (%d steps); keeping the current model\n",
                    format(Sys.time(), "%H:%M:%S"), n_steps))
      } else {
        cat(sprintf("  [%s] pruning stopped before the cap; see the log for the reason\n",
                    format(Sys.time(), "%H:%M:%S")))
      }
    }
    list(fit_max = fit_max, fit = fit, re_terms = re_terms, log = plog,
         singular = ol_is_singular(fit),
         elapsed = as.numeric(difftime(Sys.time(), t0, units = "secs")))
  }
  
  ol_fix_table <- function(fit) {
    co <- tryCatch(summary(fit)$coefficients, error = function(e) NULL)
    ## glmmTMB's summary returns coefficients as a LIST with one matrix per
    ## component ($cond, $disp); unwrap it, otherwise every healthy glmmTMB
    ## fit is mistaken for a malformed one and loses its SEs
    if (is.list(co) && !is.null(co$cond)) co <- co$cond
    ok <- !is.null(co) && !is.null(dim(co)) && ncol(co) >= 2
    if (!ok) {
      ## non-PD Hessian (glmmTMB) suppresses or malforms the coefficient table;
      ## fall back to the point estimates, with SEs marked as unavailable
      fx <- fixef(fit)
      if (is.list(fx)) fx <- fx$cond
      return(data.frame(term = names(fx), estimate = unname(as.numeric(fx)), se = NA_real_))
    }
    data.frame(term = rownames(co), estimate = co[, 1], se = co[, 2])
  }
  
  ol_compare <- function(fit_max, fit_pr) {
    a <- ol_fix_table(fit_max)
    b <- ol_fix_table(fit_pr)
    names(b)[2:3] <- c("estimate_pruned", "se_pruned")
    m <- merge(a, b, by = "term", all = TRUE)
    m$rel_change <- ifelse(m$estimate != 0,
                           (m$estimate_pruned - m$estimate) / abs(m$estimate), NA)
    ## SE materiality guard. A purely relative rule flags
    ## near-zero estimates as SENSITIVE for trivial absolute changes
    ## (e.g. 0.08 vs 0.15 log-odds, both far from significance). A change
    ## is now material only if it also exceeds stable_se_frac times the
    ## LARGER of the two SEs; an SE-based rule is scale-free (ms,
    ## log-odds, %) and a change below half an SE cannot alter any
    ## inferential statement. Unknown SEs fall back to the old rule
    ## (material = TRUE, cautious). stable_se_frac = 0 restores the old purely-relative rule.
    ## BUG FIX: this used m$SE, but ol_fix_table names the maximal
    ## SE column "se" (lowercase, like every other consumer: cmp$se at the
    ## print sites). m$SE was NULL, so ifelse(is.na(NULL), ...) returned
    ## logical(0), which cascaded through se_b/se_ref/material into a
    ## length-0 verdict and crashed "$<-.data.frame(... value = logical(0))
    ## replacement has 0 rows, data has 4" at the FIRST comparison table.
    ## Never caught before: this path had not been run live.
    se_a <- ifelse(is.na(m$se_pruned), m$se, m$se_pruned)
    se_b <- ifelse(is.na(m$se), m$se_pruned, m$se)
    se_ref <- pmax(se_a, se_b)
    abs_chg <- abs(m$estimate_pruned - m$estimate)
    material <- ifelse(is.na(se_ref), TRUE,
                       abs_chg > stable_se_frac * se_ref)
    m$verdict <- ifelse((!is.na(m$rel_change) & abs(m$rel_change) <= stable_tol &
                          sign(m$estimate) == sign(m$estimate_pruned)) |
                         !material, "STABLE", "SENSITIVE")
    m
  }
  
  ## --------------------- gamma shift profiling --------------------------------
  ## Coarse grid, cheap random-intercept gamma models, auto-parallel like the
  ## planners (worker snapshot lesson: all worker inputs are exported by name).
  ## v2: also for the shifted LOGNORMAL (fam_prof = "lognormal"): random-
  ## intercept lmer models on log(RT - delta), compared on the RT scale
  ## (log-likelihood minus the Jacobian sum(log(RT - delta))), so the
  ## candidate deltas are compared on the same data
  ol_profile_shift <- function(dat, dv_col, col_part, col_item,
                               fam_prof = "gamma") {
    prof_errs <- character(0)
    prof_fit <- function(delta) {
      dd <- dat
      dd$.y <- dat[[dv_col]] - delta
      if (any(dd$.y <= 0)) return(NA_real_)
      fml <- as.formula(if (nzchar(col_item))
        sprintf(".y ~ 1 + (1 | %s) + (1 | %s)", col_part, col_item) else
        sprintf(".y ~ 1 + (1 | %s)", col_part))
      if (identical(fam_prof, "lognormal")) {
        dd$.y <- log(dd$.y)
        f <- try(suppressWarnings(lme4::lmer(
          fml, data = dd, REML = FALSE,
          control = lme4::lmerControl(calc.derivs = FALSE))), silent = TRUE)
        if (inherits(f, "try-error")) {
          cd <- attr(f, "condition")
          prof_errs <<- c(prof_errs, sprintf("delta = %g: %s", delta,
                          if (!is.null(cd)) conditionMessage(cd) else "fit failed"))
          return(NA_real_)
        }
        return(as.numeric(logLik(f)) - sum(dd$.y))
      }
      ## explicit start for the identity-link intercept: default initialization
      ## of identity-link gamma models often fails on raw ms-scale data
      f <- try(suppressWarnings(glmmTMB::glmmTMB(
        fml, data = dd, family = stats::Gamma(link = "identity"),
        start = list(beta = c("(Intercept)" = mean(dd$.y))))), silent = TRUE)
      if (inherits(f, "try-error")) {
        cd <- attr(f, "condition")
        prof_errs <<- c(prof_errs,
                        sprintf("delta = %g: %s", delta,
                                if (!is.null(cd)) conditionMessage(cd)
                                else paste(deparse(f), collapse = " ")))
        return(NA_real_)
      }
      as.numeric(logLik(f))
    }
    min_rt <- min(dat[[dv_col]])
    grid <- unique(c(0, seq(0, max(min_rt - shift_margin, 0), by = shift_step)))
    grid <- grid[grid < min_rt - shift_margin + 1e-9]
    if (length(grid) > shift_max_candidates)
      grid <- round(seq(0, max(grid), length.out = shift_max_candidates))
    t0 <- Sys.time()
    pt <- system.time(ll1 <- prof_fit(grid[1]))
    est_serial <- pt[["elapsed"]] * length(grid)
    do_par <- FALSE
    if (isTRUE(USE_PARALLEL)) {
      do_par <- TRUE
    } else if (USE_PARALLEL == "auto" && est_serial > PAR_MIN_SEC) {
      do_par <- TRUE
    }
    if (do_par && parallel::detectCores() > 1) {
      cat(sprintf("  Shift profile: %d candidate values, estimated serial time ~%.0f s -> PARALLEL\n",
                  length(grid), est_serial))
      cl <- parallel::makeCluster(max(1, parallel::detectCores() - 1))
      parallel::clusterExport(cl, c("dat", "dv_col", "col_part", "col_item",
                                    "prof_fit", "fam_prof"), envir = environment())
      parallel::clusterExport(cl, "shift_margin", envir = parent.frame())
      lls <- try(parallel::parLapply(cl, grid, prof_fit), silent = TRUE)
      parallel::stopCluster(cl)
      if (inherits(lls, "try-error")) lls <- lapply(grid, prof_fit)
    } else {
      cat(sprintf("  Shift profile: %d candidate values, estimated serial time ~%.0f s -> SERIAL\n",
                  length(grid), est_serial))
      lls <- lapply(grid, prof_fit)
    }
    ok <- !is.na(unlist(lls))
    if (!any(ok))
      stop(sprintf("All shift-profile fits failed. First error(s): %s. If the shifted model keeps failing, run family_choice = \"gaussian\" and paste the errors back for a proper fix.",
                   paste(utils::head(unique(prof_errs), 2), collapse = " | ")))
    delta <- grid[ok][which.max(unlist(lls)[ok])]
    if (shift_refine && length(grid) > 1) {
      fine <- sort(unique(pmin(pmax(delta + c(-2, -1, 1, 2) * shift_step / 4, 0),
                               min_rt - shift_margin)))
      fine <- fine[fine >= 0 & fine < min_rt - shift_margin + 1e-9]
      if (length(fine) > 0) {
        fll <- vapply(fine, prof_fit, numeric(1))
        fok <- !is.na(fll)
        if (any(fok) && max(fll[fok], na.rm = TRUE) > max(unlist(lls)[ok], na.rm = TRUE))
          delta <- fine[fok][which.max(fll[fok])]
      }
    }
    elapsed <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    list(delta = delta, n_candidates = length(grid), elapsed = elapsed,
         min_rt = min_rt)
  }
  
  ## ------------------------- maximal random structure -------------------------
  ## random-slope tokens for one grouping: main effects of all factors that
  ## vary within the group + their two-way interactions (higher-order random
  ## slopes are almost never estimable and are not attempted)
  ol_slope_set <- function(m1, flag_vec) {
    main <- m1$factors[flag_vec[m1$factors]]
    pairs <- if (length(main) >= 2)
      apply(utils::combn(main, 2), 2, paste, collapse = ":") else NULL
    c(main, pairs)
  }
  
  ol_build_terms <- function(m1, col_part, col_item) {
    ## col_item = "": participants-only design (no item factor); the
    ## participant term alone enters the maximal structure
    ## v2.0.4: a slope needs more than one trial in at least one unit x cell of
    ## its factors; with one trial per cell it cannot be separated from the
    ## trial-level noise (rule of the JoC pipeline). lme4 refuses the correlated
    ## model, but not the zero-correlation variant, which was then used
    one <- function(g, flag) {
      s <- ol_slope_set(m1, flag)
      ok <- vapply(s, function(tk) any(table(interaction(
        m1$data[c(g, strsplit(tk, ":", fixed = TRUE)[[1]])], drop = TRUE)) > 1), TRUE)
      s <- s[ok]
      ## a block with more (co)variances than units starts uncorrelated
      q <- 1 + sum(vapply(s, function(tk) length(tryCatch(ol_rc_of(tk),
             error = function(e) character(0))), 1))
      n_u <- nlevels(droplevels(factor(m1$data[[g]])))
      list(group = g, slopes = s, corr = q * (q + 1) / 2 <= n_u,
           unreplicated = ol_slope_set(m1, flag)[!ok])
    }
    pt <- one(col_part, m1$cross_p)
    if (nzchar(col_item))
      list(pt, one(col_item, if (isTRUE(item_slopes)) m1$within_items else m1$within_items & FALSE)) else
        list(pt)
  }
  
  ol_max_txt <- function(re_terms, col_part, col_item) {
    paste(vapply(re_terms, function(t) {
      if (length(t$slopes) == 0) sprintf("(1 | %s)", t$group)
      else if (isTRUE(t$corr))
        sprintf("(%s | %s)", paste(t$slopes, collapse = " + "), t$group)
      else
        ## a split (uncorrelated) block must NOT print like the
        ## correlated maximal block, or the summary claims "we started
        ## from X and pruned until we reached X"
        sprintf("(%s || %s)", paste(t$slopes, collapse = " + "), t$group)
    }, character(1)), collapse = " + ")
  }
  
  ## fits the same slopes with all correlations set to zero (diagonal terms)
  ol_zero_corr_terms <- function(re_terms) {
    lapply(re_terms, function(t) { t$corr <- FALSE; t })
  }
  
  ol_print_cmp <- function(cmp, digits) {
    for (r in seq_len(nrow(cmp))) {
      if (ol_fmt_on())
        cat(sprintf(paste0("%-24s %12s %10s | %12s %10s | %7.1f%%  %s\n"),
                    cmp$term[r], ol_fmt_num(cmp$estimate[r]),
                    ol_fmt_num(cmp$se[r]), ol_fmt_num(cmp$estimate_pruned[r]),
                    ol_fmt_num(cmp$se_pruned[r]),
                    100 * cmp$rel_change[r], cmp$verdict[r]))
      else
        cat(sprintf(paste0("%-20s %10.", digits, "f %8.", digits, "f | %10.", digits,
                           "f %8.", digits, "f | %7.1f%%  %s\n"),
                    cmp$term[r], cmp$estimate[r], cmp$se[r],
                    cmp$estimate_pruned[r], cmp$se_pruned[r],
                    100 * cmp$rel_change[r], cmp$verdict[r]))
    }
  }
  
  ## ------------------- parallel batch of independent fits ----------------------
  ## The maximal RT, zero-correlation RT, maximal accuracy and zero-correlation
  ## accuracy models are INDEPENDENT of each other, so they are fitted in one
  ## batch: in parallel on several workers when worthwhile (USE_PARALLEL tri-
  ## state, same semantics as the shift profile: "auto" parallelizes whenever
  ## there is more than one job), serially otherwise. Only pruning must wait for
  ## the maximal fits. NOTE: console NOTEs printed inside ol_fit on a worker
  ## (optimizer-fallback messages) are lost in parallel; pruning NOTEs are not.
  ## v2.0.5: gives the jobs to the workers one by one and STOPS a worker whose
  ## fit takes too long. setTimeLimit (in ol_fit) is only checked between
  ## iterations of the optimizer; for large glmmTMB models one iteration can take
  ## many minutes, and four likelihood-ratio fits once ran 55 minutes past the
  ## limit. A stopped fit comes back as a try-error, like any other failed fit
  ol_dispatch <- function(cl, jobs, hard_until = NULL) {
    per_fit <- if (is.finite(fit_timeout_min) && fit_timeout_min > 0)
      fit_timeout_min * 60 * 1.25 else Inf
    until <- if (is.null(hard_until)) Inf else as.numeric(hard_until)
    now <- function() as.numeric(Sys.time())
    pid <- unlist(parallel::clusterCall(cl, Sys.getpid))
    fun <- function(j) try(ol_fit(j$fml, get(j$dat_name), j$fam), silent = TRUE)
    environment(fun) <- globalenv()
    stopped <- function(why) try(stop(why, call. = FALSE), silent = TRUE)
    out <- vector("list", length(jobs)); names(out) <- names(jobs)
    todo <- seq_along(jobs); alive <- seq_along(cl)
    job_of <- rep(NA_integer_, length(cl)); since <- rep(NA_real_, length(cl))
    repeat {
      for (w in alive[is.na(job_of[alive])]) {
        if (!length(todo) || now() >= until) break
        k <- todo[1]; todo <- todo[-1]
        job_of[w] <- k; since[w] <- now()
        parallel:::sendCall(cl[[w]], fun, list(jobs[[k]]))
      }
      busy <- alive[!is.na(job_of[alive])]
      if (!length(busy)) break
      wait <- max(0, min(since[busy] + per_fit, until, now() + 60) - now())
      ready <- socketSelect(lapply(cl[busy], function(x) x$con), FALSE, wait)
      for (w in busy[ready]) {
        r <- parallel:::recvData(cl[[w]])$value
        out[[job_of[w]]] <- if (is.null(r)) stopped("the worker gave no result") else r
        job_of[w] <- NA
      }
      for (w in busy[!ready]) if (now() >= min(since[w] + per_fit, until)) {
        tools::pskill(pid[w], tools::SIGKILL)
        try(close(cl[[w]]$con), silent = TRUE)
        why <- if (now() >= until) "stopped at the overall time limit (stage3_deadline_min)" else
          sprintf("the fit exceeded fit_timeout_min = %g min and was stopped", fit_timeout_min)
        cat(sprintf("  [%s] '%s': %s\n", format(Sys.time(), "%H:%M:%S"),
                    if (is.null(names(jobs))) job_of[w] else names(jobs)[job_of[w]], why))
        out[[job_of[w]]] <- stopped(why)
        job_of[w] <- NA; alive <- setdiff(alive, w)
      }
      if (!length(alive)) break
    }
    for (k in seq_along(out)) if (is.null(out[[k]]))
      out[[k]] <- stopped(if (now() >= until) "not started: the overall time limit (stage3_deadline_min) was reached" else
        "not started: all workers had been stopped")
    out
  }

  ol_run_jobs <- function(jobs, need_glmmTMB, envir = parent.frame(),
                          deadline = NULL, est_fit_sec = NA_real_,
                          hard_until = NULL, own_process = FALSE) {
    ## v2.0.5: hard_until = time at which running fits are stopped;
    ## own_process = TRUE runs even a single fit in a worker, so it can be stopped
    fit_one <- function(j) try(ol_fit(j$fml, get(j$dat_name), j$fam), silent = TRUE)
    if (length(jobs) == 0) return(list())
    if (!is.null(deadline) && ol_dl$reached()) {
      cat("Time limit reached before the batch; no new fit started\n")
      return(list())
    }
    ## one-line wall-time estimate inside the batch message.
    ## est_fit_sec is the (calibrated/refined) per-fit estimate for the
    ## maximal RT fit; the other jobs are usually faster, so the estimate
    ## is conservative (order-of-magnitude, like the NOTE above).
    est_txt <- function(sec) {
      if (is.na(sec) || sec <= 0) return("")
      sprintf("  [%s] Estimated time = %.0f-%.0f min (rough; ~%.0f s per maximal fit)\n",
              format(Sys.time(), "%H:%M:%S"),
              sec * 0.7 / 60, sec * 1.6 / 60, sec)
    }
    do_par <- (isTRUE(USE_PARALLEL) ||
                 (USE_PARALLEL == "auto" && (length(jobs) >= 2 || own_process))) &&
      parallel::detectCores() > 1
    if (do_par) {
      n_w <- max(1, min(length(jobs), parallel::detectCores() - 1))
      t_batch <- Sys.time()
      cat(sprintf("[%s] Fitting %d independent model(s) in parallel (%d workers):\n  %s\n",
                  format(t_batch, "%H:%M:%S"), length(jobs), n_w,
                  paste(names(jobs), collapse = ", ")))
      waves <- max(1L, ceiling(length(jobs) / n_w))
      cat(est_txt(est_fit_sec * waves))
      cl <- parallel::makeCluster(n_w)
      ## export ol_fit and the data frames by name; the worker function itself
      ## is serialized by parLapply (clusterExport only sees GLOBAL objects,
      ## a function defined inside ol_run_jobs cannot be exported, lesson from
      ## the 13th run)
      parallel::clusterExport(cl, unique(c("ol_fit",
                                           vapply(jobs, function(j) j$dat_name, ""))),
                              envir = envir)
      invisible(parallel::clusterEvalQ(cl, {
        suppressPackageStartupMessages(library(lme4)); NULL
      }))
      if (need_glmmTMB)
        invisible(parallel::clusterEvalQ(cl, {
          suppressPackageStartupMessages(library(glmmTMB)); NULL
        }))
      out <- try(ol_dispatch(cl, jobs, hard_until), silent = TRUE)
      try(parallel::stopCluster(cl), silent = TRUE)
      if (inherits(out, "try-error")) {
        cat("Parallel fitting failed; falling back to serial...\n")
        out <- lapply(jobs, fit_one)
      }
      cat(sprintf("  [%s] batch finished in %.0f s\n",
                  format(Sys.time(), "%H:%M:%S"),
                  as.numeric(difftime(Sys.time(), t_batch, units = "secs"))))
    } else {
      t_batch <- Sys.time()
      cat(sprintf("[%s] Fitting %d independent model(s) serially:\n  %s\n",
                  format(t_batch, "%H:%M:%S"), length(jobs),
                  paste(names(jobs), collapse = ", ")))
      cat(est_txt(est_fit_sec * length(jobs)))
      ## serial dispatch checks the deadline between jobs: a fit already in
      ## flight completes, later jobs are not started (parallel mode dispatches
      ## all jobs at once, so there the deadline can only bite before or after)
      out <- list()
      for (k in seq_along(jobs)) {
        if (!is.null(deadline) && ol_dl$reached()) {
          cat(sprintf("Time limit reached: batch job '%s' (and any after it) not started\n",
                      names(jobs)[k]))
          break
        }
        out[[k]] <- fit_one(jobs[[k]])
      }
      cat(sprintf("  [%s] batch finished in %.0f s\n",
                  format(Sys.time(), "%H:%M:%S"),
                  as.numeric(difftime(Sys.time(), t_batch, units = "secs"))))
      names(out) <- names(jobs)[seq_along(out)]
    }
    stats::setNames(out, names(jobs)[match(names(out), names(jobs))])
  }
  
  ## ------------------------------- RUN MODULE 2 -------------------------------
  fixed_str <- paste(factors, collapse = " * ")
  ## continuous covariates (fixed effects only): crossed with the factor
  ## terms (cov_cross = TRUE) or additive. Crossing includes covariate main
  ## effects and every covariate x factor interaction; covariates are also
  ## crossed with each other when there are several (rare, keep covariates
  ## short). The random side stays factor-only: item-level covariates have
  ## no by-item slope variation, and by-participant covariate slopes are
  ## singular-prone; the report states this honestly.
  if (length(m1$covariates)) {
    fixed_str <- if (cov_cross)
      paste(c(factors, m1$cov_c), collapse = " * ")
    else
      paste(fixed_str, "+", paste(m1$cov_c, collapse = " + "))
    cat(sprintf("Continuous covariates in the fixed structure: %s (%s)\n",
                paste(m1$cov_c, collapse = ", "),
                if (cov_cross) "crossed with the factors" else "additive"))
  }
  ## all fixed terms of the full model (mains, interactions, covariate terms),
  ## used by the accuracy likelihood-ratio drop-one tests in module 3;
  ## labels(terms()) yields exactly the "A", "A:B" token format the pruning
  ## and LRT code expects, now including covariate tokens like "Cov_c:Clause1"
  fixed_terms <- labels(stats::terms(stats::as.formula(paste("~", fixed_str))))
  t_all <- Sys.time()
  
  ## --- contrast-coded columns for the uncorrelated (0 + ...) random terms -----
  ## REASON: lme4/glmmTMB expand (0 + Factor | g) to LEVEL-NAMED CELL DUMMIES,
  ## not to the contrasts. For a 2-level factor the two cell dummies sum to the
  ## intercept dummy, so (1 | g) + (0 + Factor | g) is singular BY CONSTRUCTION
  ## (correlations pinned at 1, meaningless slope SDs; for L > 2 there are L
  ## cell columns with the same redundancy). The pruning split and the
  ## zero-correlation variant both build such terms, so they use explicit
  ## contrast columns (.rc_*) here, numerically identical to the columns the
  ## correlated (Factor | g) term uses internally. The names come from
  ## model.matrix itself, so they can never drift from the module-1 coding
  ol_rc_map <- new.env(parent = emptyenv())
  ol_rc_of <- function(token) get(token, envir = ol_rc_map)
  ol_add_rc <- function(d) {
    toks <- c(factors, if (length(factors) > 1)
      apply(utils::combn(factors, 2), 2, paste, collapse = ":") else NULL)
    for (tk in toks) {
      ## IMPORTANT: an interaction-only model.matrix(~A:B) expands to LEVEL-
      ## NAMED CELL DUMMIES (one per level combination), exactly the expansion
      ## glmmTMB applies to (0 + A:B | g); those cells sum to the intercept
      ## dummy and make the term singular BY CONSTRUCTION. The CONTRAST
      ## interaction columns (A1:B1, ...) are obtained from the full formula
      ## ~A + B + A:B by keeping the columns whose names contain ":"
      fcs <- strsplit(tk, ":", fixed = TRUE)[[1]]
      mm0 <- stats::model.matrix(stats::reformulate(c(fcs, tk)), d)
      keep <- if (grepl(":", tk, fixed = TRUE))
        grepl(":", colnames(mm0), fixed = TRUE) else
          colnames(mm0) != "(Intercept)"
      mm <- mm0[, keep, drop = FALSE]
      ## SYNTACTIC names (letters, digits, dots, underscores only): glmmTMB
      ## cannot handle non-syntactic random-effect column names (lme4 can),
      ## so ":" in the model.matrix names becomes "_" and the prefix is ".rc_"
      nms <- paste0(".rc_", gsub(":", "_", colnames(mm), fixed = TRUE))
      if (length(nms) == 0) next
      assign(tk, nms, envir = ol_rc_map)
      for (j in seq_along(nms)) d[[nms[j]]] <- mm[, j]
    }
    d
  }
  m1$data <- ol_add_rc(m1$data)
  if (!is.null(m1$data_acc)) m1$data_acc <- ol_add_rc(m1$data_acc)
  
  ## ---------------- RT (primary DV) ----------------
  ol_prog$step(2L)
  ln_rt <- FALSE
  if (m1$family == "lognormal_shift") {
    ## v2: shifted lognormal = gaussian LMM on log(RT - delta). All lmer
    ## machinery (fits, pruning, F tests, effect sizes) runs as for a
    ## gaussian model (fam_rt = "gaussian"); ln_rt switches the REPORTING
    ## to ms (condition means and differences back-transformed)
    cat("\nRT family: shifted lognormal. Estimating the shift delta (mean-SD rule audit)...\n")
    ## v2: delta by the MEAN-SD RULE with its parametric audit (shared
    ## block sla, identical in audit_shift_lognormal.R): robust to fast
    ## outliers, bias-corrected, 0.5% support check. Cells = participant x
    ## design cell (all factors crossed). The profile likelihood is kept as
    ## a cross-check only (it follows the fastest trials).
    da <- m1$data
    da$.sla_cond <- if (length(factors))
      droplevels(interaction(da[factors], drop = TRUE)) else factor("all")
    sla_txt <- utils::capture.output(
      sla_au <- tryCatch(
        .sla_audit(da, rt = col_dv, participant = col_part,
                   condition = ".sla_cond", nsim = shift_audit_nsim,
                   seed = shift_audit_seed, B_np = shift_audit_B),
        error = function(e) { cat("AUDIT ERROR:", conditionMessage(e), "\n"); NULL }))
    sla_sel <- .sla_select(sla_au, da[[col_dv]])
    sla_ml <- tryCatch(suppressMessages(ol_profile_shift(
      m1$data, col_dv, col_part, col_item, fam_prof = "lognormal"))$delta,
      error = function(e) NA_real_)
    sh <- list(delta = sla_sel$delta, source = sla_sel$source,
               why = sla_sel$why, audit = sla_au, audit_txt = sla_txt,
               verdict = if (is.null(sla_au)) "AUDIT_ERROR" else sla_au$verdict$code,
               verdict_msg = if (is.null(sla_au)) "the audit failed"
                             else sla_au$verdict$msg,
               ml_delta = sla_ml, min_rt = min(m1$data[[col_dv]]),
               grid = .sla_grid(sla_au, sla_sel$delta, m1$data[[col_dv]]),
               n_candidates = NA_integer_, elapsed = NA_real_)
    cat(paste0("  ", sla_txt, collapse = "\n"), "\n")
    ## trials at or below delta (at most 0.5% by the support check) cannot
    ## enter log(RT - delta): they are dropped, and counted in the report
    keep_d <- m1$data[[col_dv]] > sh$delta
    sh$n_dropped <- sum(!keep_d)
    sh$data_all <- m1$data           # before the drop: the grid refits need it
    if (sh$n_dropped > 0) m1$data <- m1$data[keep_d, , drop = FALSE]
    d_rt <- m1$data
    d_rt$.dv_logshift <- log(d_rt[[col_dv]] - sh$delta)
    m1$data$.dv_logshift <- d_rt$.dv_logshift
    fam_rt <- "gaussian"; dv_rt <- ".dv_logshift"; ln_rt <- TRUE
    cat(sprintf(paste0("  Shift delta = %.1f ms (%s; audit verdict %s); ",
                       "profile-likelihood cross-check %.1f ms; %d trial(s) ",
                       "at or below delta dropped; model DV = log(%s - delta)\n"),
                sh$delta, switch(sh$source, delta_bc = "bias-corrected mean-SD rule",
                                 delta = "mean-SD rule", "no shift"),
                sh$verdict, sh$ml_delta, sh$n_dropped, col_dv))
    if (nzchar(sh$why)) cat("  NOTE:", sh$why, "\n")
    ol_prog$detail(sprintf("shift delta = %.1f ms", sh$delta))
  } else if (m1$family == "gamma_shift") {
    cat("\nRT family: shifted gamma. Profiling the shift parameter...\n")
    sh <- ol_profile_shift(m1$data, col_dv, col_part, col_item)
    d_rt <- m1$data
    d_rt$.dv_shifted <- d_rt[[col_dv]] - sh$delta
    ## keep the shifted DV in the SAVED data too, so that res$m1$data
    ## matches the fit (visreg/emmeans on res$fit1 need the DV column)
    m1$data$.dv_shifted <- d_rt$.dv_shifted
    fam_rt <- "gamma_shift"; dv_rt <- ".dv_shifted"
    cat(sprintf("  Shift delta = %.1f ms (min RT %.1f ms, grid of %d candidates, %.1f s)\n",
                sh$delta, sh$min_rt, sh$n_candidates, sh$elapsed))
    ol_prog$detail(sprintf("shift delta = %.1f ms", sh$delta))
  } else if (m1$family == "gaussian") {
    d_rt <- m1$data; fam_rt <- "gaussian"; dv_rt <- col_dv; sh <- NULL
  } else {
    stop("Module 2 fits continuous DVs; accuracy is fitted separately below")
  }
  
  re_terms_rt <- ol_build_terms(m1, col_part, col_item)
  for (t in re_terms_rt) {
    if (identical(t$group, col_item) && !isTRUE(item_slopes) && any(m1$within_items))
      cat("NOTE: started WITHOUT by-item slopes (item_slopes = FALSE); p values can be too small if the effect differs between items\n")
    if (length(t$unreplicated))
      cat(sprintf("NOTE: no by-%s slope for %s: one trial per %s and cell, so the slope cannot be separated from the noise\n",
                  t$group, paste(t$unreplicated, collapse = ", "), t$group))
    if (!t$corr && length(t$slopes))
      cat(sprintf("NOTE: the %s block starts without correlations: more variances and correlations than units\n", t$group))
  }
  if (length(factors) > 2)
    cat("NOTE: more than 2 factors: random slopes include main effects and two-way interactions only (higher-order slopes are rarely estimable)\n")
  cat(sprintf("\nRT maximal model: %s\n  random: %s\n", paste(dv_rt, "~", fixed_str),
              ol_max_txt(re_terms_rt, col_part, col_item)))
  
  ## prepare the accuracy data and random structure (needed for the batch)
  re_terms_acc <- ol_build_terms(m1, col_part, col_item)
  d_acc <- NULL
  acc_start_note <- NULL
  if (isTRUE(m1$accuracy_analysis)) {
    d_acc <- m1$data_acc
    d_acc$.acc <- as.numeric(d_acc[[col_acc]] == acc_correct_val)
    ## v2: STARTING STRUCTURE by information. A correlated maximal
    ## structure has q(q + 1)/2 variance-covariance parameters per grouping
    ## factor (q = intercept + slope columns); with few errors these cannot
    ## be estimated (343 errors against a 6 x 6 participant matrix: 20 min
    ## of fitting, singular in the end). When there are fewer than
    ## acc_min_err_per_par errors per parameter, pruning starts from the
    ## zero-correlation structure (q parameters per factor); pruning still
    ## decides what stays.
    q_of <- function(t) 1 + sum(vapply(t$slopes, function(sl)
      length(tryCatch(ol_rc_of(sl), error = function(e) character(0))), 1))
    n_err_acc <- sum(d_acc$.acc == 0, na.rm = TRUE)
    n_par_corr <- sum(vapply(re_terms_acc, function(t) {
      q <- q_of(t); if (isTRUE(t$corr)) q * (q + 1) / 2 else q }, 1))
    n_par_zc <- sum(vapply(re_terms_acc, q_of, 1))
    if (is.finite(acc_min_err_per_par) && acc_min_err_per_par > 0 &&
        any(vapply(re_terms_acc, function(t) length(t$slopes) > 0, TRUE)) &&
        n_err_acc < acc_min_err_per_par * n_par_corr) {
      re_terms_acc <- ol_zero_corr_terms(re_terms_acc)
      acc_start_note <- sprintf(paste0(
        "The accuracy model started from the zero-correlation structure: %d ",
        "errors are fewer than %g per variance-covariance parameter of the ",
        "correlated maximal structure (%d parameters, %.1f errors per ",
        "parameter); the zero-correlation structure has %d parameters ",
        "(%.1f errors each). Pruning then proceeded as usual (setting: ",
        "acc_min_err_per_par = %g)."),
        n_err_acc, acc_min_err_per_par, as.integer(n_par_corr),
        n_err_acc / n_par_corr, as.integer(n_par_zc), n_err_acc / n_par_zc,
        acc_min_err_per_par)
      cat("NOTE:", acc_start_note, "\n")
    }
    cat(sprintf("Accuracy model: .acc ~ %s\n  random: %s\n",
                fixed_str, ol_max_txt(re_terms_acc, col_part, col_item)))
  }
  
  ## --- stage-3 time limit ------------------------------------------------------
  ## Soft deadline counted from the start of module 2 (t_all). Fits already in
  ## flight always run to completion; the flag only prevents NEW fits from
  ## being started (queued batch jobs, pruning refits, the accuracy model).
  t_deadline <- if (is.finite(stage3_deadline_min))
    t_all + stage3_deadline_min * 60 else NULL
  ol_dl <- local({
    hit <- FALSE
    list(
      reached = function() {
        if (!hit && !is.null(t_deadline) && Sys.time() >= t_deadline) {
          hit <<- TRUE
          cat(sprintf(paste0("NOTE: stage-3 time limit reached (stage3_deadline_min ",
                              "= %g min, counted from the start of module 2); fits ",
                              "already running continue to completion, no new fit ",
                              "will be started\n"), stage3_deadline_min))
        }
        hit
      },
      flag = function() hit
    )
  })
  
  ## --- fit checkpoints --------------------------------------------------------
  ## Every completed fit is appended to a checkpoint file next to the data
  ## file, so an interrupted run (kill, crash, deadline) does not lose its
  ## expensive fits: a re-run on the SAME data (same file name, row counts,
  ## factors, family, fixed structure) reuses them and resumes pruning from
  ## the last completed step. The stamp check makes stale checkpoints from a
  ## changed dataset harmless (they are ignored with a printed note).
  ol_ck <- local({
    ck_path <- file.path(dirname(data_file),
                         paste0(tools::file_path_sans_ext(basename(data_file)),
                                "_optimize_lme_checkpoints.rds"))
    ## v1.0: the stamp carries the program version, so checkpoints from an
    ## older optimize_lme are NEVER silently reused after a code change that
    ## alters model construction (the old file is simply refitted)
    ## v2: the stamp also carries a checksum of the analyzed data (and
    ## the random structure settings), so a corrected value in the data
    ## file with an unchanged row count can no longer reuse stale fits
    ol_md5 <- function(x) {
      if (is.null(x)) return("")
      tf <- tempfile(fileext = ".rds")
      on.exit(unlink(tf), add = TRUE)
      ok <- try(saveRDS(x, tf, compress = FALSE), silent = TRUE)
      if (inherits(ok, "try-error")) return("unhashable")
      unname(tools::md5sum(tf))
    }
    stamp <- list(ver = "v2.0.5", ln = isTRUE(ln_rt),
                  file = basename(data_file), fixed = fixed_str,
                  fam = fam_rt, factors = paste(factors, collapse = "|"),
                  n_rt = nrow(d_rt),
                  n_acc = if (is.null(d_acc)) 0L else nrow(d_acc),
                  md5_rt = ol_md5(as.data.frame(d_rt)),
                  md5_acc = ol_md5(if (is.null(d_acc)) NULL
                                   else as.data.frame(d_acc)),
                  settings = paste(singular_tol, corr_tol, max_prune_steps,
                                   report_zero_corr, item_slopes, sep = "|"))
    fits <- list(); prune <- list()
    loaded_ok <- FALSE
    save_now <- function() {
      ok <- try(saveRDS(list(stamp = stamp, fits = fits, prune = prune,
                             saved = format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
                        ck_path), silent = TRUE)
      if (inherits(ok, "try-error"))
        cat("WARNING: could not write the checkpoint file:", ok, "\n")
      invisible(ok)
    }
    if (isTRUE(use_checkpoints) && file.exists(ck_path)) {
      prev <- try(readRDS(ck_path), silent = TRUE)
      if (!inherits(prev, "try-error") && is.list(prev) && !is.null(prev$stamp) &&
          identical(prev$stamp, stamp)) {
        fits <- prev$fits; prune <- prev$prune; loaded_ok <- TRUE
        cat(sprintf("Checkpoint file found, matching this data: reusing %d batch fit(s)%s\n",
                    length(fits),
                    if (length(prune) > 0)
                      sprintf(" and %d pruning result(s)", length(prune)) else ""))
      } else if (!inherits(prev, "try-error")) {
        cat(paste0("Checkpoint file exists but does not match this data ",
                   "(changed data, rows, factors, family, fixed structure or program version); ",
                   "fitting from scratch\n"))
      } else {
        cat("WARNING: could not read the checkpoint file; fitting from scratch\n")
      }
    }
    ## how much was LOADED from a previous run (as opposed to saved during
    ## this one): reported in both output files so the user cannot mistake
    ## a cached re-run for a fresh analysis
    n_loaded_batch <- length(fits); n_loaded_prune <- length(prune)
    list(
      path = function() ck_path,
      used = function() loaded_ok,
      loaded = function() c(batch = n_loaded_batch, prune = n_loaded_prune),
      counts = function() c(batch = length(fits), prune = length(prune)),
      has_fit = function(nm) {
        f <- fits[[nm]]
        !is.null(f) && !inherits(f, "try-error") &&
          (inherits(f, "merMod") || inherits(f, "glmmTMB"))
      },
      get_fit = function(nm) fits[[nm]],
      add_fit = function(nm, f) {
        if (!is.null(f) && !inherits(f, "try-error")) {
          fits[[nm]] <<- f
          if (isTRUE(use_checkpoints)) save_now()
        }
        invisible(NULL)
      },
      get_prune = function(nm) prune[[nm]],
      set_prune = function(nm, st) {
        prune[[nm]] <<- st
        if (isTRUE(use_checkpoints)) save_now()
        invisible(NULL)
      }
    )
  })
  
  ## --- batch: all independent maximal and zero-correlation fits at once
  ol_prog$step(3L)
  t_batch <- Sys.time()
  jobs <- list(rt_max = list(fml = ol_formula(dv_rt, fixed_str, re_terms_rt),
                             dat_name = "d_rt", fam = fam_rt))
  if (report_zero_corr && any(vapply(re_terms_rt, function(t) isTRUE(t$corr) && length(t$slopes) > 0, TRUE)))
    jobs$rt_zc <- list(fml = ol_formula(dv_rt, fixed_str,
                                        ol_zero_corr_terms(re_terms_rt)),
                       dat_name = "d_rt", fam = fam_rt)
  if (isTRUE(m1$accuracy_analysis)) {
    jobs$acc_max <- list(fml = ol_formula(".acc", fixed_str, re_terms_acc),
                         dat_name = "d_acc", fam = "binomial")
    ## (no separate zero-correlation job when the start already is one)
    if (report_zero_corr && is.null(acc_start_note) &&
        any(vapply(re_terms_acc, function(t) isTRUE(t$corr) && length(t$slopes) > 0, TRUE)))
      jobs$acc_zc <- list(fml = ol_formula(".acc", fixed_str,
                                           ol_zero_corr_terms(re_terms_acc)),
                          dat_name = "d_acc", fam = "binomial")
  }
  ## --- runtime calibration log ------------------------------------------------
  ## One csv row per run with the measured stage durations. Later runs on the
  ## SAME machine calibrate their fit-time estimate from it: the ratio
  ## measured_single_fit / shape (shape = the heuristic cost model without
  ## its constant) is median-aggregated over that machine's rows, but
  ## CLAMPS it to [20, 240] s and ALSO refines the estimate by
  ## nearest-shape scaling (the logged run with the most similar shape
  ## contributes its measured time, scaled by the shape ratio, bounded to
  ## [0.5, 4] x the complexity estimate). Fewer than 3 rows -> the default
  ## one-point calibration (60 s for the reference-shape fit) stays
  ## active. The single-fit time is derived from the
  ## stage-3 wall time: parallel batch -> the slowest fit dominates; serial
  ## -> wall time / number of jobs. Approximations, documented in the row.
  ol_rtlog <- local({
    sd <- if (exists("ol_self_dir", inherits = TRUE) &&
               !is.na(get("ol_self_dir", inherits = TRUE)))
      get("ol_self_dir", inherits = TRUE) else NA_character_
    lf <- if (identical(runtime_log_file, "auto") || !nzchar(runtime_log_file)) {
      if (!is.na(sd)) file.path(sd, "ol_runtime_log.csv")
      else file.path(dirname(data_file), "ol_runtime_log.csv")
    } else runtime_log_file
    lf_note <- if (!identical(runtime_log_file, "auto") &&
                   nzchar(runtime_log_file)) ""
      else if (!is.na(sd)) " (kept next to the optimize_lme script)"
      else paste0(" (script directory unknown, e.g. pasted code; kept ",
                 "next to the data file; source the script with ",
                 "source(\"...\") to keep the log next to it)")
    mach <- paste(Sys.info()[["nodename"]])
    osn <- paste(Sys.info()[["sysname"]])
    ncor <- max(1L, parallel::detectCores())
    calib_c <- 60; calib_n <- 0L
    ## same-machine rows are kept (not just their ratio median) so
    ## the estimate can be refined by NEAREST-SHAPE SCALING (see est_refined).
    calib_rows <- NULL
    if (isTRUE(log_runtime) && file.exists(lf)) {
      prev <- try(utils::read.csv(lf, stringsAsFactors = FALSE), silent = TRUE)
      if (!inherits(prev, "try-error") && nrow(prev) > 0 &&
          all(c("machine", "per_fit_sec", "est_shape_sec") %in% names(prev))) {
        ok <- prev[!is.na(prev$per_fit_sec) & !is.na(prev$est_shape_sec) &
                     prev$per_fit_sec > 0 & prev$est_shape_sec > 0 &
                     prev$machine == mach, , drop = FALSE]
        if (nrow(ok) >= 3) {
          ## the calibrated constant is CLAMPED to [20, 240] s.
          ## A median of measured/shape ratios over a few (small, fast)
          ## runs can collapse (e.g. 3 s), which then underestimates every
          ## larger dataset; the default 60 s came from one validated run
          ## and remains the anchor, so the calibration may only move the
          ## constant within a factor ~3 of it.
          calib_c <- min(max(stats::median(ok$per_fit_sec / ok$est_shape_sec),
                             20), 240)
          calib_n <- nrow(ok)
          calib_rows <- ok
          cat(sprintf(paste0("Runtime log: calibrating the time estimate from ",
                             "%d previous run(s) on this machine (%s); ",
                             "constant %.0f s (clamped to [20, 240]; ",
                             "default 60 s)\n"),
                      calib_n, basename(lf), calib_c))
        }
      }
    }
    if (isTRUE(log_runtime))
      cat(paste0("Runtime log: measured stage times will be appended to '",
                 lf, "'", lf_note, " at the end of the run (same-machine ",
                 "calibration of future time estimates; set log_runtime = ",
                 "FALSE to disable)\n"))
    list(
      path = function() lf,
      machine = function() mach,
      os = function() osn,
      cores = function() ncor,
      calib_c = function() calib_c,
      calib_n = function() calib_n,
      ## refinement by nearest-shape scaling. The constant x
      ## shape estimate assumes the shape model is right; instead of
      ## trusting it, take the logged run(s) with the most similar shape
      ## and scale their MEASURED per-fit time by the shape ratio:
      ## est = per_fit_logged x (shape_new / shape_logged). This anchors
      ## the estimate on what was actually measured closest to the new
      ## dataset's complexity. Median over the 3 nearest runs. NA when
      ## there are no usable rows (the constant x shape estimate stays).
      est_refined = function(shp) {
        if (is.null(calib_rows) || is.na(shp) || shp <= 0) return(NA_real_)
        nn <- calib_rows[order(abs(log(shp / calib_rows$est_shape_sec))), ,
                         drop = FALSE]
        nn <- nn[seq_len(min(3L, nrow(nn))), , drop = FALSE]
        stats::median(nn$per_fit_sec * (shp / nn$est_shape_sec))
      },
      append = function(row) {
        if (!isTRUE(log_runtime)) return(invisible(NULL))
        header <- !file.exists(lf)
        if (!header) {
          ## protect against a different-column file from another version:
          ## move it aside instead of appending garbage
          hn <- try(names(utils::read.csv(lf, nrow = 1L, stringsAsFactors = FALSE)),
                    silent = TRUE)
          if (inherits(hn, "try-error") || !isTRUE(all.equal(hn, names(row)))) {
            file.rename(lf, paste0(lf, ".bak_", format(Sys.time(), "%Y%m%d_%H%M%S")))
            cat("NOTE: the runtime log had a different layout and was moved aside; a new one was started\n")
            header <- TRUE
          }
        }
        utils::write.table(row, lf, append = !header, sep = ",",
                           col.names = header, row.names = FALSE, quote = TRUE)
        invisible(NULL)
      }
    )
  })
  ## rough fit-time warning before the heavy batch. Default calibrated on ONE
  ## validated run (4404 rows, 40 participants, 3 participant slopes,
  ## shifted gamma -> ~60 s for one maximal fit), so treat it as an
  ## order-of-magnitude guess: cost is assumed to scale with rows, with
  ## sqrt(participants) (more random-effect levels), and with the
  ## per-participant covariance dimension ^1.5. With runtime-log rows from
  ## this machine available, the constant is calibrated from them instead.
  q_p_rt <- sum(vapply(re_terms_rt, function(t)
    if (identical(t$group, col_part)) length(t$slopes) else 0, 1))
  fam_f_rt <- if (fam_rt == "gaussian") 0.5 else if (fam_rt == "binomial") 0.6 else 1
  rtlog_shape <- (nrow(d_rt) / 4404) *
    (nlevels(d_rt[[col_part]]) / 40)^0.5 *
    ((q_p_rt + 1) / 4)^1.5 * fam_f_rt
  rtlog_const <- ol_rtlog$calib_c()
  est_sec_rt <- rtlog_const * rtlog_shape
  ## start from the complexity model (constant x shape), then let
  ## the log REFINE it: nearest-shape scaling from the most similar logged
  ## run(s). The refined value may correct the shape model in either
  ## direction but is kept within [0.5, 4] x the complexity-based estimate
  ## as a sanity bound, so a few unusual logged runs cannot produce an
  ## absurd estimate in either direction.
  est_sec_ref <- ol_rtlog$est_refined(rtlog_shape)
  if (!is.na(est_sec_ref)) {
    est_sec_rt <- max(min(est_sec_ref, 4 * est_sec_rt), 0.5 * est_sec_rt)
    cat(sprintf(paste0("Runtime log: refined estimate from the nearest ",
                       "previous run(s) on this machine: %.0f s per fit ",
                       "(complexity model alone: %.0f s; combined, ",
                       "sanity-bounded: %.0f s)\n"),
                est_sec_ref, rtlog_const * rtlog_shape, est_sec_rt))
  }
  ## better to overestimate than
  ## underestimate. The estimate is advice; running past its own upper
  ## bound costs more trust than finishing early. A 1.5x safety margin is
  ## applied to every user-facing number (the big-model NOTE, the batch
  ## message, the deadline-feasibility check), so with the existing
  ## [0.7, 1.6] range the printed band is ~[1.05, 2.4] x the model estimate.
  ## The measured batch time is printed afterwards, so the margin stays
  ## honest rather than secret.
  est_sec_rt <- 1.5 * est_sec_rt
  if (est_sec_rt > 120)
    cat(sprintf(paste0("NOTE: the maximal %s model is large (%d rows, %d ",
                       "participants, %d random slopes). A ROUGH, ",
                       "hardware-dependent estimate for one maximal fit is ",
                       "%.0f-%.0f minutes (order of magnitude only). With the ",
                       "parallel batch this is roughly the wall time of the ",
                       "slowest fit, and every pruning step adds one refit. ",
                       "Let it run; progress is logged with timestamps.\n"),
                fam_rt, nrow(d_rt), nlevels(d_rt[[col_part]]), q_p_rt,
                est_sec_rt * 0.7 / 60, est_sec_rt * 1.6 / 60))
  ## checkpoint reuse: jobs whose fit is already on disk are not re-run
  if (length(jobs))
    jobs <- jobs[vapply(names(jobs), function(nm) !ol_ck$has_fit(nm), TRUE)]
  rtlog_n_jobs <- length(jobs)
  rtlog_parallel <- (isTRUE(USE_PARALLEL) ||
                       (USE_PARALLEL == "auto" && length(jobs) >= 2)) &&
    parallel::detectCores() > 1
  ## time-limit feasibility: with a finite stage3_deadline_min, compare the
  ## calibrated estimate against it BEFORE the hours are spent. The estimate
  ## assumes every batch job costs like the maximal RT fit (rough; the
  ## zero-correlation and accuracy fits are usually faster, and in a parallel
  ## batch the wall time is that of the slowest fit per worker wave)
  if (is.finite(stage3_deadline_min) && length(jobs) > 0) {
    waves <- if (rtlog_parallel)
      max(1L, ceiling(length(jobs) / ol_rtlog$cores())) else length(jobs)
    est_wall_min <- est_sec_rt / 60 * waves
    if (est_wall_min > stage3_deadline_min)
      cat(sprintf(paste0("WARNING: the estimated batch wall time (~%.0f min; ",
                         "%d fit(s) in ~%d wave(s) x ~%.0f min per fit) ",
                         "exceeds your stage3_deadline_min = %g min. The run ",
                         "WILL be cut short: fits already in flight complete, ",
                         "the rest is skipped and checkpointed. A realistic ",
                         "limit for this dataset is ~%.0f min or more (plus ",
                         "one refit per pruning step).\n"),
                  est_wall_min, length(jobs), waves, est_sec_rt / 60,
                  stage3_deadline_min, est_wall_min))
    else
      cat(sprintf("Time limit feasible: estimated batch ~%.0f min vs stage3_deadline_min = %g min\n",
                  est_wall_min, stage3_deadline_min))
  }
  ## fit_timeout_min feasibility: warn BEFORE the hours are spent when the
  ## calibrated per-fit estimate exceeds the hard limit, so the user can
  ## raise it in the same run instead of losing the maximal fit to a timeout
  if (is.finite(fit_timeout_min) && fit_timeout_min > 0 && length(jobs) > 0 &&
      !is.na(est_sec_rt) && est_sec_rt > fit_timeout_min * 60)
    cat(sprintf(paste0("WARNING: the estimated time per maximal fit (~%.0f min) ",
                       "exceeds your fit_timeout_min = %g min. The fits WILL ",
                       "be interrupted and treated as failed. Raise ",
                       "fit_timeout_min (e.g. fit_timeout_min = %.0f) or set ",
                       "Inf and re-run with use_checkpoints = TRUE so ",
                       "completed fits are saved and reused.\n"),
                est_sec_rt / 60, fit_timeout_min, est_sec_rt / 60))
  fits <- list()
  if (length(jobs)) {
    fits_new <- ol_run_jobs(jobs, fam_rt == "gamma_shift", deadline = t_deadline,
                            est_fit_sec = est_sec_rt)
    for (nm in names(fits_new)) ol_ck$add_fit(nm, fits_new[[nm]])
  }
  for (nm in c("rt_max", "rt_zc", "acc_max", "acc_zc"))
    if (ol_ck$has_fit(nm)) fits[[nm]] <- ol_ck$get_fit(nm)
  cat(sprintf("Batch done in %.1f s\n", as.numeric(difftime(Sys.time(), t_batch, units = "secs"))))
  
  ## v2.0.5: SECOND BATCH. For the RT and the accuracy model alike: when neither
  ## the maximal nor the zero-correlation fit succeeded, the lighter structure
  ## (no item slopes, participant slopes uncorrelated; without item slopes in the
  ## design: main-effect slopes only) is fitted for both at the same time
  fit_ok <- function(f) !is.null(f) && !inherits(f, "try-error") && !inherits(f, "error")
  ol_lighter <- function(terms) {
    it <- vapply(terms, function(t) nzchar(col_item) && identical(t$group, col_item) &&
                   length(t$slopes) > 0, TRUE)
    lapply(seq_along(terms), function(k) {
      t <- terms[[k]]
      if (it[k]) t$slopes <- character(0)
      if (!any(it)) t$slopes <- t$slopes[!grepl(":", t$slopes, fixed = TRUE)]
      t$corr <- FALSE
      t
    })
  }
  acc_fb <- NULL; acc_terms <- re_terms_acc
  if (isTRUE(m1$accuracy_analysis) && !fit_ok(fits$acc_max) && fit_ok(fits$acc_zc)) {
    acc_fb <- "the zero-correlation variant (same random slopes, all correlations 0)"
    acc_terms <- ol_zero_corr_terms(re_terms_acc); fits$acc_max <- fits$acc_zc
  }
  jobs2 <- list()
  if (!fit_ok(fits$rt_max) && !fit_ok(fits$rt_zc) &&
      any(vapply(re_terms_rt, function(t) identical(t$group, col_item) && length(t$slopes) > 0, TRUE)))
    jobs2$rt_light <- list(fml = ol_formula(dv_rt, fixed_str, ol_lighter(re_terms_rt)),
                           dat_name = "d_rt", fam = fam_rt)
  if (isTRUE(m1$accuracy_analysis) && !fit_ok(fits$acc_max))
    jobs2$acc_light <- list(fml = ol_formula(".acc", fixed_str, ol_lighter(re_terms_acc)),
                            dat_name = "d_acc", fam = "binomial")
  if (length(jobs2)) {
    cat("Second batch: lighter random structures, because the maximal fits failed\n")
    fits2 <- ol_run_jobs(jobs2, fam_rt == "gamma_shift", deadline = t_deadline,
                         own_process = TRUE)
    if (fit_ok(fits2$rt_light)) fits$rt_light <- fits2$rt_light
    if (!is.null(jobs2$acc_light)) {
      if (fit_ok(fits2$acc_light)) {
        fits$acc_max <- fits2$acc_light; acc_terms <- ol_lighter(re_terms_acc)
        acc_fb <- "a lighter structure (no item slopes or no interaction slopes, uncorrelated)"
      } else {
        acc_terms <- lapply(re_terms_acc, function(t) { t$slopes <- character(0); t })
        fits$acc_max <- try(ol_fit(ol_formula(".acc", fixed_str, acc_terms), d_acc, "binomial"),
                            silent = TRUE)
        acc_fb <- "random intercepts only"
      }
    }
  }
  if (!is.null(acc_fb) && fit_ok(fits$acc_max))
    cat("WARNING: the maximal accuracy model could not be fitted; the accuracy analysis starts from ",
        acc_fb, ". Its p values can be too small\n", sep = "")
  re_terms_acc <- acc_terms
  ## v2.0.5: half of the time that is left is kept for the accuracy model
  t_deadline_rt <- if (is.null(t_deadline)) NULL else
    if (isTRUE(m1$accuracy_analysis) && fit_ok(fits$acc_max))
      Sys.time() + max(0, as.numeric(difftime(t_deadline, Sys.time(), units = "secs"))) / 2 else
        t_deadline

  rt_start <- fits$rt_max
  rt_terms <- re_terms_rt
  rt_fb <- NULL
  if (is.null(fits$rt_max) || inherits(fits$rt_max, "try-error")) {
    cd <- attr(fits$rt_max, "condition")
    ## v2.0.4: no stop when the overall time limit has passed; the fallback
    ## with random intercepts takes seconds and gives a result
    if (ol_dl$reached())
      cat("NOTE: the time limit (stage3_deadline_min) has passed; continuing with the fastest fallback\n")
    cat(sprintf(paste0("WARNING: the maximal RT model could not be fitted%s. ",
                       "The program does NOT stop here: it continues with the ",
                       "next likely maximal model; interpret the ",
                       "random-effect structure of the results with caution.\n"),
                if (!is.null(cd)) paste0(" (", conditionMessage(cd), ")") else ""))
    ## FALLBACK 1: the zero-correlation variant from the batch (same slopes,
    ## all RE correlations = 0): the natural "next likely maximal model",
    ## already fitted (or failed) in the same batch, so no extra time is lost
    if (report_zero_corr && !is.null(fits$rt_zc) &&
        !inherits(fits$rt_zc, "try-error")) {
      rt_start <- fits$rt_zc
      rt_terms <- ol_zero_corr_terms(re_terms_rt)
      rt_fb <- "the zero-correlation variant (same random slopes, all RE correlations = 0)"
      cat("Fallback 1/3: using the ZERO-CORRELATION variant as the maximal RT model\n")
    } else {
      ## FALLBACK 2: random intercepts + random slopes for the MAIN effects of
      ## the within factors; all INTERACTION slopes dropped. The
      ## by-participant variability of the main effects is usually the
      ## largest random-effect component, while interaction slopes are
      ## typically tiny and are the usual source of singularity/non-
      ## convergence; the FIXED effects (including any interaction) are
      ## unchanged - only the random-effect structure is simplified.
      ## Only used when the design actually has interaction slopes to drop
      ## (otherwise this rung equals the intercepts-only one).
      mt_terms <- lapply(re_terms_rt, function(t) {
        t$slopes <- t$slopes[!grepl(":", t$slopes, fixed = TRUE)]
        t
      })
      has_int_slopes <- any(vapply(re_terms_rt, function(t)
        any(grepl(":", t$slopes, fixed = TRUE)), TRUE))
      ## v2.0.4: first the exception of the JoC protocol for very large designs:
      ## all participant slopes (uncorrelated), no item slopes
      ni_terms <- lapply(re_terms_rt, function(t) {
        if (identical(t$group, col_item)) t$slopes <- character(0)
        t$corr <- FALSE
        t
      })
      has_item_slopes <- nzchar(col_item) && any(vapply(re_terms_rt, function(t)
        identical(t$group, col_item) && length(t$slopes) > 0, TRUE))
      ni_fit <- if (has_item_slopes) fits$rt_light else NULL   # v2.0.5: from the second batch
      ni_ok <- !is.null(ni_fit) && !inherits(ni_fit, "try-error") && !inherits(ni_fit, "error")
      fb_fit <- if (!ni_ok && has_int_slopes && !ol_dl$reached()) {
        cat("Fitting the fallback RT model (random intercepts + main-effect slopes)...\n")
        tryCatch(ol_fit(ol_formula(dv_rt, fixed_str, mt_terms), d_rt, fam_rt),
                 error = function(e) e)
      } else NULL
      if (ni_ok) {
        rt_start <- ni_fit
        rt_terms <- ni_terms
        rt_fb <- paste0("no by-item slopes (all participant slopes kept, uncorrelated); ",
                        "p values can be too small if the effect differs between items")
        cat("Fallback: using the model WITHOUT ITEM SLOPES as the maximal RT model\n")
      } else if (!is.null(fb_fit) && !inherits(fb_fit, "try-error") &&
          !inherits(fb_fit, "error")) {
        rt_start <- fb_fit
        rt_terms <- mt_terms
        rt_fb <- paste0("random intercepts + random slopes for the MAIN effects ",
                        "of the within factors (all interaction slopes dropped; ",
                        "fixed effects unchanged)")
        cat("Fallback 2/3: using the MAIN-EFFECT-SLOPES model as the maximal RT model\n")
      } else {
        ## FALLBACK 3: random intercepts only (all random slopes dropped),
        ## fitted here (serial, protected by fit_timeout_min like every fit)
        cat("Fitting the fallback RT model (random intercepts only)...\n")
        it_terms <- lapply(re_terms_rt,
                           function(t) { t$slopes <- character(0); t })
        fb_fit <- tryCatch(
          ol_fit(ol_formula(dv_rt, fixed_str, it_terms), d_rt, fam_rt),
          error = function(e) e)
        if (inherits(fb_fit, "error") || inherits(fb_fit, "try-error")) {
          cd2 <- if (inherits(fb_fit, "try-error")) attr(fb_fit, "condition") else fb_fit
          stop(paste0("Neither the maximal RT model, nor the zero-correlation ",
                      "variant, nor the main-effect-slopes fallback, nor the ",
                      "intercepts-only fallback could be fitted (last error: ",
                      if (!is.null(cd2)) conditionMessage(cd2) else "unknown error",
                      "). Check the data and the column roles; re-run with a ",
                      "larger fit_timeout_min / stage3_deadline_min (or Inf). ",
                      "Completed fits are checkpointed and will be reused."))
        }
        rt_start <- fb_fit
        rt_terms <- it_terms
        rt_fb <- "random intercepts only (all random slopes dropped)"
        cat("Fallback 3/3: using the RANDOM-INTERCEPTS-ONLY model as the maximal RT model\n")
      }
    }
  }
  cat("Pruning the RT model (maximal fit from the batch)...\n")
  if (!is.null(rt_fb)) cat("NOTE: pruning starts from the FALLBACK model, not the full maximal structure\n")
  ol_prog$step(4L)
  ck_rt <- ol_ck$get_prune("rt")
  if (!is.null(ck_rt) && isTRUE(ck_rt$done)) {
    max_rt <- list(fit_max = ck_rt$fit_max, fit = ck_rt$fit,
                   re_terms = ck_rt$re_terms, log = ck_rt$plog,
                   singular = ck_rt$singular, elapsed = 0)
    cat("Checkpoint: RT pruning was already complete; reusing the pruned model\n")
    ## the fallback flag travels with the pruning checkpoint, so a reused
    ## pruning keeps its "started from a fallback model" warning
    rt_fb <- ck_rt$fallback
    if (!is.null(rt_fb))
      cat(sprintf(paste0("NOTE: this pruning ran from a FALLBACK model (%s), ",
                         "because the maximal fit had failed in that run. ",
                         "Delete the checkpoint file to refit from scratch.\n"),
                  rt_fb))
  } else {
    max_rt <- ol_prune(fixed_str, dv_rt, d_rt, fam_rt, rt_terms, "RT",
                       fit_start = rt_start, deadline = t_deadline_rt,
                       ck_key = "rt", ck_save = ol_ck$set_prune,
                       resume = ck_rt)
    ol_ck$set_prune("rt", list(fit = max_rt$fit, fit_max = max_rt$fit_max,
                               re_terms = max_rt$re_terms, plog = max_rt$log,
                               n_steps = length(max_rt$log),
                               singular = max_rt$singular, done = TRUE,
                               fallback = rt_fb))
  }
  
  cat("\n==================== EXECUTION NOTES (module 2, RT) ====================\n")
  cat(sprintf("Family: %s%s\n", if (ln_rt) "lognormal_shift" else fam_rt,
              if (fam_rt == "gamma_shift") sprintf(" (shift delta = %.1f ms; fixed effects are effects on RT in ms, identity link)" , sh$delta)
              else if (ln_rt) sprintf(" (shift delta = %.1f ms; lmer on log(RT - delta): fixed effects are on the log scale, means and differences are reported back in ms)", sh$delta) else ""))
  cat(sprintf("Maximal random structure: %s\n", ol_max_txt(ol_build_terms(m1, col_part, col_item), col_part, col_item)))
  if (!is.null(rt_fb))
    cat(sprintf(paste0("NOTE: the maximal RT fit failed; the run continued from ",
                       "the FALLBACK model: %s.\nActual starting structure: %s\n",
                       "The fixed effects remain valid; the random-effect ",
                       "structure is simpler than the design justifies.\n"),
                rt_fb, ol_max_txt(rt_terms, col_part, col_item)))
  if (length(max_rt$log) == 0) {
    cat("Pruning: none needed; the maximal fit is not singular\n")
  } else {
    cat("Pruning log (one component per step, refit after each):\n")
    cat(paste0("  ", max_rt$log, collapse = "\n")); cat("\n")
  }
  if (max_rt$singular && length(ol_zero_int(max_rt$fit)))
    cat("NOTE: the random intercept of ", paste(ol_zero_int(max_rt$fit), collapse = " and "),
        " has variance 0; harmless for the fixed effects and their tests\n", sep = "")
  else if (max_rt$singular) cat("WARNING: the final RT model is still singular (pruning cap reached or non-droppable pin); report with caution\n")
  cat(sprintf("Pruning elapsed: %.1f s (maximal fits ran in the batch)\n", max_rt$elapsed))
  cat("\nFixed effects, maximal vs pruned (raw effects in DV units):\n")
  cat(sprintf("%-20s %10s %8s | %10s %8s | %8s  %s\n",
              "term", "estimate", "SE", "estimate", "SE", "change", "verdict"))
  cmp_rt <- ol_compare(max_rt$fit_max, max_rt$fit)
  ol_print_cmp(cmp_rt, 2)
  cmp_rt_zc <- NULL
  if (report_zero_corr && !is.null(rt_fb)) {
    cat("Zero-correlation variant: comparison skipped (the maximal model itself was a fallback)\n")
  } else if (report_zero_corr) {
    fit_rt_zc <- fits$rt_zc
    if (is.null(fit_rt_zc)) {
      cat("Zero-correlation variant: not run (time limit reached before it was started)\n")
    } else if (inherits(fit_rt_zc, "try-error")) {
      cd <- attr(fit_rt_zc, "condition")
      cat(sprintf("Zero-correlation variant: fit failed; skipped (%s)\n",
                  if (!is.null(cd)) paste(conditionMessage(cd)) else "unknown error"))
    } else {
      cmp_rt_zc <- ol_compare(max_rt$fit_max, fit_rt_zc)
      cat("\nZero-correlation variant (same slopes, all correlations set to 0),\n")
      cat("compared against the maximal model:\n")
      cat(sprintf("%-20s %10s %8s | %10s %8s | %8s  %s\n",
                  "term", "estimate", "SE", "zeroCorr", "SE", "change", "verdict"))
      ol_print_cmp(cmp_rt_zc, 2)
    }
  }
  cat("==========================================================================\n")
  
  ## ---------------- accuracy (secondary DV) ----------------
  ol_prog$step(5L)
  acc_sep <- character(0); acc_sep_note <- NULL
  if (isTRUE(m1$accuracy_analysis) && !is.null(d_acc)) {
    cl_acc <- interaction(d_acc[factors], sep = " / ", drop = TRUE)
    m_acc <- tapply(d_acc$.acc, cl_acc, mean)
    acc_sep <- names(m_acc)[m_acc %in% c(0, 1)]
    if (length(acc_sep)) acc_sep_note <- sprintf(paste0(
      "%d of %d conditions have only correct or only wrong answers (%s). The log-odds ",
      "estimates that involve them are infinite in theory: their size, SE, CI and Wald ",
      "test mean nothing. Use the likelihood-ratio tests and the percentages correct."),
      length(acc_sep), length(m_acc), paste(utils::head(acc_sep, 5), collapse = "; "))
  }
  fit_acc <- NULL; fit_acc_max <- NULL; cmp_acc <- NULL; acc_txt <- NULL; cmp_acc_zc <- NULL
  fit_acc_tmb <- NULL; ck_acc <- NULL
  if (isTRUE(m1$accuracy_analysis) && ol_dl$reached() && !fit_ok(fits$acc_max)) {
    m1$acc_skip_reason <- paste0("the stage-3 time limit (stage3_deadline_min = ",
                                 stage3_deadline_min, " min) was reached before ",
                                 "the accuracy model was fitted")
    cat("Accuracy model: time limit reached; not fitted. Re-run with a larger ",
        "stage3_deadline_min (or Inf), with use_checkpoints = TRUE so ",
        "completed fits are saved and reused.\n", sep = "")
  } else if (isTRUE(m1$accuracy_analysis) &&
             (is.null(fits$acc_max) || inherits(fits$acc_max, "try-error"))) {
    ## a failed accuracy fit must NOT stop the program either: the accuracy
    ## model is a secondary analysis; skip it with a recorded reason and
    ## continue to the reports (the RT analysis is not affected)
    cd <- attr(fits$acc_max, "condition")
    m1$acc_skip_reason <- paste0("the maximal accuracy model could not be fitted",
                                 if (!is.null(cd))
                                   paste0(": ", conditionMessage(cd)) else "",
                                 "; the RT analysis is not affected")
    cat(paste0("Accuracy model: fit failed or was not run; accuracy analysis ",
               "skipped. The RT analysis is not affected.\n"))
  } else if (isTRUE(m1$accuracy_analysis)) {
    cat("Pruning the accuracy model (maximal fit from the batch)...\n")
    ck_acc <- ol_ck$get_prune("acc")
    if (!is.null(ck_acc) && isTRUE(ck_acc$done)) {
      max_acc <- list(fit_max = ck_acc$fit_max, fit = ck_acc$fit,
                      re_terms = ck_acc$re_terms, log = ck_acc$plog,
                      singular = ck_acc$singular, elapsed = 0)
      cat("Checkpoint: accuracy pruning was already complete; reusing the pruned model\n")
    } else {
      max_acc <- ol_prune(fixed_str, ".acc", d_acc, "binomial", re_terms_acc, "accuracy",
                          fit_start = fits$acc_max, deadline = t_deadline,
                          ck_key = "acc", ck_save = ol_ck$set_prune,
                          resume = ck_acc)
      ol_ck$set_prune("acc", list(fit = max_acc$fit, fit_max = max_acc$fit_max,
                                  re_terms = max_acc$re_terms, plog = max_acc$log,
                                  n_steps = length(max_acc$log),
                                  singular = max_acc$singular, done = TRUE))
    }
    cat("\n================= EXECUTION NOTES (module 2, accuracy) =================\n")
    cat("Family: binomial (logit link; effects are on the log-odds scale)\n")
    if (!is.null(acc_start_note)) cat("Starting structure:", acc_start_note, "\n")
    if (!is.null(acc_fb)) cat("Starting structure: FALLBACK,", acc_fb, "\n")
    if (length(acc_sep)) cat("NOTE:", acc_sep_note, "\n")
    cat("Fitting: glmmTMB for the maximal/pruning/LRT fits; final pruned model refitted with lme4::glmer\n")
    cat(sprintf("Pruning log:\n"))
    if (length(max_acc$log) == 0) {
      cat("  none needed; the maximal fit is not singular\n")
    } else {
      cat(paste0("  ", max_acc$log, collapse = "\n")); cat("\n")
    }
    if (max_acc$singular) cat("NOTE: the pruned glmmTMB selection fit is still singular / non-PD; the final glmer refit is checked again below\n")
    cat(sprintf("Pruning elapsed: %.1f s (maximal fit ran in the batch)\n", max_acc$elapsed))
    cat("\nFixed effects, maximal vs pruned (log-odds):\n")
    cat(sprintf("%-20s %10s %8s | %10s %8s | %8s  %s\n",
                "term", "estimate", "SE", "estimate", "SE", "change", "verdict"))
    cmp_acc <- ol_compare(max_acc$fit_max, max_acc$fit)
    ol_print_cmp(cmp_acc, 3)
    if (report_zero_corr) {
      fit_acc_zc <- fits$acc_zc
      if (!is.null(acc_start_note)) {
        cat("Zero-correlation variant: not separate (the accuracy model started from the zero-correlation structure)\n")
      } else if (is.null(fit_acc_zc)) {
        cat("Zero-correlation variant: not run (time limit reached before it was started)\n")
      } else if (!inherits(fit_acc_zc, "try-error")) {
        cmp_acc_zc <- ol_compare(max_acc$fit_max, fit_acc_zc)
        cat("\nZero-correlation variant (same slopes, all correlations set to 0),\n")
        cat("compared against the maximal model:\n")
        cat(sprintf("%-20s %10s %8s | %10s %8s | %8s  %s\n",
                    "term", "estimate", "SE", "zeroCorr", "SE", "change", "verdict"))
        ol_print_cmp(cmp_acc_zc, 3)
      }
    }
    cat("==========================================================================\n")
    fit_acc_tmb <- max_acc$fit
    acc_plog <- max_acc$log
    fit_acc_max <- max_acc$fit_max
    ## the final pruned model, refitted once with lme4::glmer: the report's
    ## tables, post-hoc means, effect sizes and lme_eff_sizes() read a
    ## glmerMod (the pruning and the LRTs use the glmmTMB fits)
    fit_acc <- if (!is.null(ck_acc) && !is.null(ck_acc$fit_glmer)) ck_acc$fit_glmer else {
      cat("Final accuracy model: refitting the pruned structure with lme4::glmer...\n")
      t_g <- Sys.time()
      fg <- if (ol_dl$reached())   # v2.0.5: this refit can take another fit_timeout_min
        try(stop("not started: the overall time limit (stage3_deadline_min) was reached"), silent = TRUE) else
          try(ol_fit(stats::formula(fit_acc_tmb), d_acc, "binomial_glmer"), silent = TRUE)
      if (inherits(fg, "try-error")) {
        cat("  NOTE: the glmer refit failed (", conditionMessage(attr(fg, "condition")),
            "); the glmmTMB fit is reported\n", sep = "")
        fit_acc_tmb
      } else {
        cat(sprintf("  done in %.1f s\n", as.numeric(difftime(Sys.time(), t_g, units = "secs"))))
        ## glmmTMB can stop NEAR a boundary that glmer reaches (a slope SD
        ## of 0.0009 in glmmTMB was 0.00002 in glmer), so the glmer refit
        ## gets one more pruning pass with glmer refits; usually 0-1 steps
        if (ol_is_singular(fg)) {
          cat("  the glmer refit is singular: final pruning pass with glmer...\n")
          pg <- tryCatch(ol_prune(fixed_str, ".acc", d_acc, "binomial_glmer",
                                  max_acc$re_terms, "accuracy (glmer pass)",
                                  fit_start = fg, deadline = t_deadline),
                         error = function(e) NULL)
          if (!is.null(pg) && !is.null(pg$fit)) {
            fg <- pg$fit
            max_acc$re_terms <- pg$re_terms
            max_acc$singular <- pg$singular
            if (length(pg$log)) {
              max_acc$log <- c(max_acc$log, paste0("[glmer pass] ", pg$log))
              acc_plog <- max_acc$log
              cat(paste0("  [glmer pass] ", pg$log, collapse = "\n"), "\n")
            }
          }
        }
        if (ol_is_singular(fg))
          cat("WARNING: the final accuracy model (glmer) is still singular; report with caution\n")
        else cat("  final accuracy model (glmer): not singular\n")
        ## v2.0.4: the numerical Hessian of glmer can fail near a flat optimum
        ## (SEs of .001); glmmTMB fits the same model with exact derivatives,
        ## so its fit is reported when the SEs of the two disagree
        tm <- if (identical(stats::formula(fg), stats::formula(fit_acc_tmb))) fit_acc_tmb else
          try(ol_fit(stats::formula(fg), d_acc, "binomial"), silent = TRUE)
        se_g <- tryCatch(sqrt(diag(as.matrix(stats::vcov(fg)))), error = function(e) NA)
        se_t <- tryCatch(sqrt(diag(as.matrix(stats::vcov(tm)$cond))), error = function(e) NA)
        if (!length(acc_sep) && inherits(tm, "glmmTMB") && isTRUE(tm$sdr$pdHess) && all(is.finite(se_t)) &&
            (length(se_g) != length(se_t) || !all(is.finite(se_g)) ||
             any(abs(log(se_g / se_t)) > log(1.25)))) {
          cat("  NOTE: the SEs of glmer and glmmTMB differ by more than 25%; the glmmTMB fit is reported\n")
          fg <- tm
        }
        ol_ck$set_prune("acc", list(fit = max_acc$fit, fit_max = max_acc$fit_max,
                                    re_terms = max_acc$re_terms, plog = max_acc$log,
                                    n_steps = length(max_acc$log),
                                    singular = max_acc$singular, done = TRUE,
                                    fit_glmer = fg))
        fg
      }
    }
    acc_txt <- "binomial GLMM fitted; see table above"
    re_terms_acc_final <- max_acc$re_terms
  }
  re_terms_acc_final <- if (is.null(fit_acc)) NULL else re_terms_acc_final
  if (is.null(fit_acc))
    ol_prog$detail(paste("no accuracy model:",
                         if (is.null(m1$acc_skip_reason)) "not requested"
                         else m1$acc_skip_reason))
  
  m2 <- list(family_rt = fam_rt, shift = sh, fallback_rt = rt_fb,
             fit_rt_maximal = max_rt$fit_max,
             fit_rt = max_rt$fit, compare_rt = cmp_rt, prune_log_rt = max_rt$log,
             compare_rt_zero_corr = cmp_rt_zc, compare_acc_zero_corr = cmp_acc_zc,
             singular_rt = max_rt$singular, re_terms_rt = max_rt$re_terms,
             fit_acc = fit_acc, fit_acc_maximal = fit_acc_max,
             fit_acc_tmb = fit_acc_tmb, acc_start_note = acc_start_note,
             fallback_acc = acc_fb, acc_separation = acc_sep_note,
             prune_log_acc = if (is.null(fit_acc)) NULL else acc_plog,
             compare_acc = cmp_acc, acc_note = acc_txt,
             re_terms_acc = re_terms_acc_final,
             deadline_hit = ol_dl$flag(),
             checkpoint_path = ol_ck$path(), checkpoint_counts = ol_ck$counts(),
             checkpoint_reused = ol_ck$loaded())
  cat(sprintf("\nModule 2 done in %.1f s. Results in m2 (m2$fit_rt, m2$fit_acc,\n", as.numeric(difftime(Sys.time(), t_all, units = "secs"))))
  cat("m2$compare_rt, m2$compare_acc; maximal fits in m2$fit_rt_maximal).\n")
  
  ## ============================================================================
  ##  BAYESIAN ARBITER (brms/Stan) --------------------------------------
  ##  A SENSITIVE flag means the maximal (singular) MLE does not identify the
  ##  effect; a refit of the MAXIMAL structure with weakly informative priors
  ##  regularizes the near-zero variances and correlations instead of pruning
  ##  them, and where the posterior lands decides which estimate to report
  ##  (near the pruned value -> pruning kept the signal; near the maximal
  ##  value -> pruning removed signal; wide/unconverged -> report both).
  ##  The arbiter can never break the analysis: every failure becomes a note
  ##  and the run continues. The fits use the SAME cache files as the
  ##  standalone crosscheck scripts and the same timing log, so a fit is
  ##  never sampled twice whichever route ran first.
  bayes_arb <- list(ran = FALSE, rt = NULL, acc = NULL,
                   notes = character(0), summary = NULL)
  ## data_dir is only assigned later (module 3, before the reports are
  ## written); the arbiter runs BEFORE that, so it needs its own path
  ol_arb_dir <- dirname(normalizePath(data_file, winslash = "/",
                                      mustWork = FALSE))
  ol_sens_terms <- function(cmp)
    if (is.null(cmp)) character(0) else
      unique(cmp$term[!is.na(cmp$verdict) & cmp$verdict == "SENSITIVE"])
  sens_rt  <- unique(c(ol_sens_terms(cmp_rt), ol_sens_terms(cmp_rt_zc)))
  sens_acc <- unique(c(ol_sens_terms(cmp_acc), ol_sens_terms(cmp_acc_zc)))
  want_rt  <- length(sens_rt) > 0 && !is.null(m2$fit_rt_maximal)
  want_acc <- length(sens_acc) > 0 && !is.null(m2$fit_acc) &&
    !is.null(m2$fit_acc_maximal)
  ## the integrated arbiter now also supports gaussian models
  ## (for SYMMETRIC DVs such as ratings or scores, not RTs; previously a
  ## gaussian run with SENSITIVE effects was not arbitrated; the reports
  ## kept the standalone-script advice only)
  if (want_rt || want_acc) {
    ## v1.0 audit fix: brms/rstan errors sometimes carry a USELESS
    ## conditionMessage can be degenerate (e.g. an error printing "[arbiter] RT refit
    ## failed: 0"), so the failure notes now also name the error CLASS and,
    ## when the message is empty or degenerate, the printed condition
    ol_err_txt <- function(e) {
      msg <- tryCatch(paste(as.character(conditionMessage(e)),
                            collapse = " "), error = function(x) "")
      if (!nzchar(msg) || msg %in% c("0", "NA"))
        msg <- paste(c(if (nzchar(msg)) msg else NULL,
                       paste(utils::capture.output(print(e)),
                             collapse = " | ")), collapse = " ")
      paste0(class(e)[1], ": ", msg)
    }
    if (!requireNamespace("brms", quietly = TRUE)) {
      bayes_arb$notes <- c(bayes_arb$notes,
        "brms is not installed: the Bayesian arbiter was skipped (install brms with a working Stan backend to use it)")
    } else {
      ## measured time estimate from the brms runtime log (same policy as
      ## the standalone scripts: median of same-machine same-variant rows).
      ## returns a list with $long (full console/report sentence)
      ## and $short (compact form for the dialog button label): the
      ## graphics dialog shows only the first letters of a long title
      ## (Windows/RStudio), so the estimate must live on the console and
      ## in the button label, not only in the title
      ol_arb_est <- function(variants) {
        blg <- file.path(ol_arb_dir, "ol_brms_runtime_log.csv")
        if (file.exists(blg)) {
          prev <- tryCatch(utils::read.csv(blg, stringsAsFactors = FALSE),
                           error = function(e) NULL)
          if (!is.null(prev) &&
              all(c("total_s", "machine", "variant") %in% names(prev))) {
            sel <- prev[!is.na(prev$total_s) &
                          prev$machine == Sys.info()[["nodename"]] &
                          prev$variant %in% variants, ]
            if (nrow(sel) > 0)
              return(list(
                long = sprintf("estimated %.1f min on this machine (median of %d measured run(s))",
                               stats::median(sel$total_s) / 60, nrow(sel)),
                short = sprintf("estimated %.1f min",
                                stats::median(sel$total_s) / 60)))
          }
        }
        list(long = paste0("typically 15-60 min per model for a few thousand trials ",
                           "(first run on this machine; it will calibrate the estimate)"),
             short = "first run: 15-60 min")
      }
      est_e <- ol_arb_est(c(if (want_rt) "gamma_max", if (want_acc) "acc_max"))
      est_txt <- est_e$long; est_short <- est_e$short
      run_it <- !identical(bayes_arbiter, FALSE)
      if (identical(bayes_arbiter, "ask") && !interactive()) {
        run_it <- FALSE
        bayes_arb$notes <- c(bayes_arb$notes,
          "non-interactive session: the Bayesian arbiter prompt was skipped (set bayes_arbiter = TRUE to run it without asking)")
      }
      if (run_it && identical(bayes_arbiter, "ask")) {
        ## the dialog title is truncated on Windows/RStudio, so
        ## the full information goes to the console FIRST, and the dialog
        ## keeps a short title with the estimate in the button labels
        cat("\n[arbiter] SENSITIVE effect(s):",
            paste(unique(c(sens_rt, sens_acc)), collapse = ", "), "\n")
        cat("[arbiter] Run the Bayesian arbiter (brms/Stan)?",
            est_txt, "\n")
        ## v2: the engine choice (rstan robust / stanli fast) is offered
        ## IN the dialog, not only through the bayes_backend argument;
        ## the configured default is the first button, the other engine
        ## second (only when stanli is actually available)
        stanli_ok <- requireNamespace("stanli", quietly = TRUE) &&
          utils::packageVersion("stanli") >= "0.25.0"
        other_eng <- if (identical(bayes_backend, "rstan")) "stanli" else "rstan"
        if (stanli_ok)
          cat("[arbiter] engines: rstan (robust) / stanli (fast;",
              "precompiled runtime); default =", bayes_backend, "\n")
        else
          cat("[arbiter] engine: rstan (robust); the fast stanli route",
              "needs the stanli package (>= 0.25.0)\n")
        lbl_run <- paste0("Run with ", bayes_backend,
                          if (identical(bayes_backend, "stanli"))
                            " (fast" else " (robust",
                          ", ", est_short, ")")
        lbl_run_alt <- if (stanli_ok)
          paste0("Run with ", other_eng,
                 if (identical(other_eng, "stanli"))
                   " (fast" else " (robust",
                 ", ", est_short, ")") else NULL
        lbl_skip <- "Skip (advice only)"
        pick <- tryCatch(utils::select.list(
          c(lbl_run, lbl_run_alt, lbl_skip),
          title = paste0("Run the Bayesian arbiter? ",
                         est_short,
                         if (want_rt && want_acc) " (RT + accuracy)"
                         else if (want_rt) " (RT model)"
                         else " (accuracy model)"),
          graphics = TRUE), error = function(e) "")
        ## SKIP must really skip. The old check
        ## !identical(pick, "") treated ANY valid selection (Run or Skip
        ## alike) as "run"; only "" (cancel / no selection / error) skipped
        run_it <- identical(pick, lbl_run) || identical(pick, lbl_run_alt)
        if (run_it && identical(pick, lbl_run_alt)) {
          bayes_backend <- other_eng
          bayes_arb$notes <- c(bayes_arb$notes,
            paste0("engine chosen at the prompt: ", bayes_backend,
                   if (identical(bayes_backend, "stanli"))
                     " (fast)" else " (robust)"))
        }
        if (!run_it)
          bayes_arb$notes <- c(bayes_arb$notes,
            "the Bayesian arbiter was skipped at the prompt; the reports keep the standalone-script advice")
      }
      if (run_it) {
        ## crash safety: a bug in the arbiter code must not kill the
        ## analysis (an earlier version had exactly that bug); any error
        ## becomes a note and the run continues with the frequentist
        ## results. The per-variant tryCatch blocks below handle expected
        ## failures (gate/sampling); this one handles unexpected ones.
        tryCatch({
        cat("\n================ BAYESIAN ARBITER (brms/Stan) ================\n")
        ## lme4 moved nobars()/findbars() to the reformulas package
        if (requireNamespace("reformulas", quietly = TRUE)) {
          nb <- reformulas::nobars; fb <- reformulas::findbars
        } else { nb <- lme4::nobars; fb <- lme4:::findbars }
        ## fixed effects via summary(): fixef() formats vary across versions;
        ## glmmTMB nests the matrix under $cond, glmerMod does not
        mle_of <- function(fit) {
          cf <- summary(fit)$coefficients
          if (inherits(fit, "glmmTMB")) cf <- cf$cond
          out <- data.frame(Estimate = cf[, 1], `Std. Error` = cf[, 2],
                            check.names = FALSE)
          rownames(out) <- sub("^\\(Intercept\\)$", "Intercept", rownames(cf))
          out
        }
        ## fixed + random text from the program's own model call, with the
        ## dot-named columns renamed (Stan identifiers cannot start with ".")
        ol_arb_formula <- function(f_lme, dat) {
          fixed <- paste(deparse(nb(f_lme)[[3]]), collapse = "")
          bars <- fb(f_lme)
          re_txt <- paste(vapply(bars, function(b)
            paste0("(", paste(deparse(b), collapse = " "), ")"), ""),
            collapse = " + ")
          dat_fit <- dat
          dc <- grep("^[.]", names(dat_fit), value = TRUE)
          if (length(dc)) {
            nn <- sub("^[.]", "", dc)
            names(dat_fit)[match(dc, names(dat_fit))] <- nn
            for (j in seq_along(dc)) {
              fixed <- gsub(dc[j], nn[j], fixed, fixed = TRUE)
              re_txt <- gsub(dc[j], nn[j], re_txt, fixed = TRUE)
            }
          }
          list(dat_fit = dat_fit, fixed = fixed, re_txt = re_txt)
        }
        ## the arbiter table: posterior vs BOTH program MLEs; the verdict
        ## compares on the ROUNDED values (a 0.001 difference must not
        ## count as a side); NA when the maximal MLE is missing or the two
        ## MLEs agree to the rounded digit (nothing to arbitrate)
        ## the verdict now covers ALL candidate structures
        ## (pruned, maximal, zero-correlation). The original logic compared
        ## only pruned vs maximal, so an accuracy run triggered by
        ## zero-correlation SENSITIVITY (where pruned == maximal)
        ## arbitrated nothing: every verdict
        ## came back "(MLEs agree)" while the disagreement that triggered
        ## the arbiter (the zero-correlation variant) was not in the
        ## table at all. Candidates that agree within stable_tol are
        ## merged into one side; the two sides furthest apart are
        ## arbitrated and the posterior picks the side it lands on.
        ol_arb_cmp <- function(fit_bayes, fit_p, fit_m, fit_z = NULL) {
          est_bay <- brms::posterior_summary(fit_bayes, variable = "^b_",
                                             regex = TRUE)
          bay_nm <- sub("^b_", "", rownames(est_bay))
          m_p <- mle_of(fit_p); m_m <- mle_of(fit_m)
          m_z <- if (is.null(fit_z)) NULL else mle_of(fit_z)
          hit_p <- match(bay_nm, rownames(m_p))
          hit_m <- match(bay_nm, rownames(m_m))
          hit_z <- if (is.null(m_z)) rep(NA_integer_, length(bay_nm))
                   else match(bay_nm, rownames(m_z))
          out <- data.frame(
            term = bay_nm,
            bayes_mean = round(est_bay[, "Estimate"], 2),
            bayes_2.5 = round(est_bay[, "Q2.5"], 2),
            bayes_97.5 = round(est_bay[, "Q97.5"], 2),
            mle_pruned = round(m_p$Estimate[hit_p], 2),
            mle_pruned_SE = round(m_p$`Std. Error`[hit_p], 2),
            mle_maximal = round(m_m$Estimate[hit_m], 2),
            mle_maximal_SE = round(m_m$`Std. Error`[hit_m], 2),
            mle_zerocorr = if (is.null(m_z)) NA_real_
                           else round(m_z$Estimate[hit_z], 2),
            mle_zerocorr_SE = if (is.null(m_z)) NA_real_
                              else round(m_z$`Std. Error`[hit_z], 2))
          out <- out[!is.na(out$mle_pruned), ]
          ## merge candidates that agree within stable_tol, then find the
          ## two merged groups furthest apart; the posterior arbitrates
          ## between those two and closer/other name the groups.
          ## the SE materiality guard applies here too: two
          ## candidates also agree when their absolute difference is
          ## below stable_se_frac times the larger SE (near-zero
          ## estimates must not split into trivially different groups)
          ol_grp_of <- function(r) {
            vals <- c(pruned = out$mle_pruned[r],
                      maximal = out$mle_maximal[r],
                      zerocorr = out$mle_zerocorr[r])
            ses <- c(pruned = out$mle_pruned_SE[r],
                     maximal = out$mle_maximal_SE[r],
                     zerocorr = out$mle_zerocorr_SE[r])
            keep <- !is.na(vals)
            vals <- vals[keep]; ses <- ses[keep]
            grp <- list(); gse <- numeric(0)
            for (i in seq_along(vals)) {
              hit <- 0L
              for (g in seq_along(grp))
                if (abs(vals[i] - grp[[g]]$val) /
                    pmax(abs(grp[[g]]$val), 1e-12) <= stable_tol ||
                    (!is.na(ses[i]) && !is.na(gse[g]) &&
                     abs(vals[i] - grp[[g]]$val) <=
                     stable_se_frac * pmax(ses[i], gse[g]))) hit <- g
              if (hit > 0) {
                grp[[hit]]$val <- mean(c(grp[[hit]]$val, vals[i]))
                grp[[hit]]$nms <- c(grp[[hit]]$nms, names(vals)[i])
                gse[hit] <- if (is.na(gse[hit]) || is.na(ses[i])) gse[hit]
                            else pmax(gse[hit], ses[i])
              } else {
                grp[[length(grp) + 1]] <-
                  list(val = vals[i], nms = names(vals)[i])
                gse <- c(gse, if (is.na(ses[i])) NA_real_ else ses[i])
              }
            }
            grp
          }
          ol_verdict_of <- function(r) {
            grp <- ol_grp_of(r)
            if (length(grp) == 0)
              return(list(closer = NA_character_, other = NA_character_))
            if (length(grp) == 1)
              return(list(closer = NA_character_, other = NA_character_))
            best <- NULL
            for (a in seq_along(grp)) for (b in seq_along(grp)) {
              if (a >= b) next
              dd <- abs(grp[[a]]$val - grp[[b]]$val) /
                pmax(abs(grp[[a]]$val), abs(grp[[b]]$val), 1e-12)
              if (is.null(best) || dd > best$dd)
                best <- list(dd = dd, a = a, b = b)
            }
            ga <- grp[[best$a]]; gb <- grp[[best$b]]
            cl <- if (abs(out$bayes_mean[r] - ga$val) <=
                       abs(out$bayes_mean[r] - gb$val)) ga else gb
            ot <- if (identical(cl, ga)) gb else ga
            list(closer = paste(cl$nms, collapse = "/"),
                 other = paste(ot$nms, collapse = "/"))
          }
          vs <- lapply(seq_len(nrow(out)), ol_verdict_of)
          out$verdict <- vapply(vs, function(v)
            if (is.na(v$closer[1])) NA_character_
            else paste0("closer to ", v$closer), character(1))
          out$closer <- vapply(vs, function(v) v$closer[1], character(1))
          out$other <- vapply(vs, function(v) v$other[1], character(1))
          out
        }
        ## validated cache + gate fit + full fit + diagnostics + timing row
        ## stanvars added: the shifted-gamma custom family needs
        ## its shifted_gamma_lpdf() Stan function in the model, and the
        ## gate/full fits must compile with it (before, the function was
        ## defined but never passed, so Stan failed with "undeclared
        ## identifier 'shifted_gamma_lpdf'")
        ol_arb_fit <- function(f_brms, dat_fit, fam, priors, inits_fn, cache,
                               variant, seed, iter_full, adapt_delta,
                               stanvars = NULL) {
          t_start <- Sys.time(); timed <- FALSE; fit_bayes <- NULL
          ## default (use_checkpoints = FALSE): no cache read AND no cache
          ## write - a re-run must be a re-run
          if (isTRUE(use_checkpoints) && file.exists(cache)) {
            prev_fit <- try(readRDS(cache), silent = TRUE)
            if (!inherits(prev_fit, "try-error") && inherits(prev_fit, "brmsfit") &&
                brms::ndraws(prev_fit) > 0) {
              fit_bayes <- prev_fit
              cat("[arbiter]", variant, ": fit loaded from the cache: no new sampling\n")
            } else if (!inherits(prev_fit, "try-error")) {
              file.remove(cache)
            }
          }
          gate_s <- NA_real_; samp_s <- NA_real_
          est_s <- NA_real_; est_lo_s <- NA_real_; est_hi_s <- NA_real_
          n_cores <- min(4L, parallel::detectCores())
          if (is.null(fit_bayes)) {
            ol_prog$detail(paste0("Bayesian arbiter (", variant,
                                  "): compiling + gate fit"))
            cat("[arbiter]", variant, ": brms backend =", bayes_backend, "\n")
            cat("[arbiter]", variant,
                ": gate fit (1 chain, 50 iterations, silent; its adaptation",
                "warnings would only reflect the small warmup)...\n")
            t_gate <- Sys.time()
            fit_gate <- brms::brm(f_brms, data = dat_fit, family = fam,
                                  prior = priors, chains = 1, cores = 1,
                                  iter = 50, warmup = 25, seed = seed,
                                  init = inits_fn, stanvars = stanvars,
                                  control = list(adapt_delta = 0.95,
                                                 max_treedepth = 12),
                                  refresh = 0, silent = 2,
                                  backend = bayes_backend)
            gate_s <- as.numeric(difftime(Sys.time(), t_gate, units = "secs"))
            if (brms::ndraws(fit_gate) == 0)
              stop("the gate fit failed: the model cannot be initialized from these starting values")
            ## split the gate time into COMPILATION (one-off C++
            ## build; dominates short gates: ~570 s
            ## compile vs seconds of sampling) and SAMPLING. The estimate
            ## must scale only the SAMPLING part (50 iterations) by
            ## iter_full/50; compile time is recorded nowhere in Stan, so
            ## it is derived as gate total minus the elapsed chain time
            ## (rstan::get_elapsed_time gives per-chain warmup + sampling
            ## seconds; fit$fit is a stanfit under both brms backends)
            gate_samp_s <- gate_s; compile_s <- NA_real_
            gel <- tryCatch(rstan::get_elapsed_time(fit_gate$fit),
                            error = function(e) NULL)
            if (!is.null(gel) && is.matrix(gel) && ncol(gel) >= 2 &&
                !all(is.na(gel[1, 1:2]))) {
              gate_samp_s <- sum(gel[1, 1:2])
              compile_s <- max(0, gate_s - gate_samp_s)
              cat(sprintf(paste0("[arbiter] %s: gate %.0f s = %.0f s compile ",
                                 "(one-off) + %.0f s sampling (50 iterations)\n"),
                          variant, gate_s, compile_s, gate_samp_s))
            } else {
              cat(sprintf(paste0("[arbiter] %s: gate %.0f s total, but the ",
                                 "chain timing could not be read; the estimate",
                                 " below INCLUDES compilation and is likely",
                                 " much too high\n"), variant, gate_s))
            if (identical(bayes_backend, "stanli"))
              cat(paste0("[arbiter] the stanli backend does not report ",
                         "per-chain rstan timings; under stanli there is no ",
                         "local compilation, so the estimate is only the ",
                         "sampling time\n"))
            }
            ## the compiled model is kept and REUSED for the
            ## full fit (update with recompile = FALSE), saving the
            ## second compilation; est_chain scales the sampling part only
            est_chain <- gate_samp_s * (iter_full / 50)
            est_mult <- if (n_cores >= 4) 1 else 4
            ## keep the estimate for the timing log, so the
            ## observed/estimated ratio can be inspected later: the log
            ## then contains BOTH the prediction and the observation, and
            ## a better estimate equation can be fit
            est_s <- est_chain * est_mult
            est_lo <- est_chain * est_mult * 0.7
            est_hi <- est_chain * est_mult * 1.5
            est_lo_s <- est_lo; est_hi_s <- est_hi
            cat(sprintf(paste0("[arbiter] %s: gate OK; full fit: ",
                               "4 chains x %d iterations on %d cores",
                               if (est_mult == 1) "" else
                                 " (chains partly SERIAL: fewer than 4 cores)",
                               " reusing the compiled model (no second",
                               " compilation); rough estimate %.0f-%.0f min",
                               " from the gate SAMPLING timing...\n"),
                        variant, iter_full, n_cores,
                        est_lo / 60, est_hi / 60))
            t_full <- Sys.time()
            ol_prog$detail(paste0("Bayesian arbiter (", variant,
                                  "): sampling (estimated ",
                                  sprintf("%.0f-%.0f min",
                                          est_lo / 60, est_hi / 60), ")"))
            ## REUSE the compiled model (update with
            ## recompile = FALSE; Stan-code-changing arguments are ignored
            ## and none are changed here), saving the second compilation.
            ## If the reuse path fails for any reason, fall back to a
            ## fresh brm() call, which recompiles (slower but correct).
            ## v1.0: reuse_ok records which path ran (csv column), so the
            ## est_ratio of a fallback row is read knowing that sampling_s
            ## includes a SECOND compilation
            reuse_ok <- NA
            fit_bayes <- tryCatch({
              reuse_ok <- TRUE
              update(fit_gate, chains = 4, cores = n_cores,
                     iter = iter_full, warmup = iter_full %/% 2,
                     seed = seed, init = inits_fn,
                     control = list(adapt_delta = adapt_delta,
                                    max_treedepth = 12),
                     recompile = FALSE)
            }, error = function(e) {
              cat("[arbiter]", variant,
                  ": could not reuse the compiled model (",
                  ol_err_txt(e), "); refitting with a fresh",
                  " compilation...\n")
              reuse_ok <<- FALSE
              brms::brm(f_brms, data = dat_fit, family = fam,
                                   prior = priors, chains = 4, cores = n_cores,
                                   iter = iter_full, warmup = iter_full %/% 2,
                                   seed = seed, init = inits_fn,
                                   stanvars = stanvars,
                                   control = list(adapt_delta = adapt_delta,
                                                  max_treedepth = 12),
                                   backend = bayes_backend)
            })
            samp_s <- as.numeric(difftime(Sys.time(), t_full, units = "secs"))
            timed <- TRUE
            if (brms::ndraws(fit_bayes) == 0)
              stop("sampling failed: the fit contains no draws")
            if (isTRUE(use_checkpoints)) saveRDS(fit_bayes, cache)
          }
          ## diagnostics: worst-mixing parameters, max Rhat, divergences
          rh_all <- tryCatch(brms::rhat(fit_bayes), error = function(e) NULL)
          worst <- if (is.null(rh_all)) NULL else
            head(sort(rh_all[!is.na(rh_all)], decreasing = TRUE), 8)
          rhat_max <- if (is.null(rh_all)) NA_real_ else
            suppressWarnings(max(rh_all[!is.na(rh_all)]))
          if (!is.null(worst)) {
            cat("[arbiter]", variant,
                ": worst-mixing parameters (Rhat, needs <= 1.01):\n")
            print(round(worst, 3))
          }
          ndiv <- tryCatch(
            sum(brms::nuts_params(fit_bayes, parameter = "divergent__")$value),
            error = function(e) NA_integer_)
          ## timing row: only when THIS call sampled (a cache reload writes
          ## nothing, same policy and layout as the standalone scripts)
          if (timed) {
            blg <- file.path(ol_arb_dir, "ol_brms_runtime_log.csv")
            row <- data.frame(
              run_stamp = format(t_start, "%Y-%m-%d %H:%M:%S"),
              data_file = basename(data_file),
              machine = Sys.info()[["nodename"]],
              os = paste(Sys.info()[["sysname"]], Sys.info()[["release"]]),
              cores = min(4L, parallel::detectCores()),
              variant = variant, rows = nrow(dat_fit),
              chains = 4L, iter = iter_full, warmup = iter_full %/% 2,
              gate_s = round(gate_s, 1),
              gate_samp_s = round(gate_samp_s, 1),
              compile_s = if (is.na(compile_s)) NA_real_ else round(compile_s, 1),
              sampling_s = round(samp_s, 1),
              est_s = round(est_s, 1), est_lo_s = round(est_lo_s, 1),
              est_hi_s = round(est_hi_s, 1),
              est_ratio = if (!is.na(est_s) && est_s > 0)
                round(samp_s / est_s, 2) else NA_real_,
              reuse_ok = reuse_ok,
              total_s = round(as.numeric(difftime(Sys.time(), t_start,
                                                  units = "secs")), 1),
              ndraws = brms::ndraws(fit_bayes),
              max_rhat = round(rhat_max, 3), divergences = ndiv,
              r_version = R.version.string, stringsAsFactors = FALSE)
            tryCatch({
              if (file.exists(blg)) {
                ## v1.0 audit fix: the header written by write.table with
                ## quote = TRUE is QUOTED ("run_stamp", "machine", ...), so
                ## a raw strsplit(readLines()) never matches names(row) and
                ## the log was renamed aside on EVERY append (it never
                ## accumulated rows; all calibration history landed in
                ## .bak files). Parse with read.csv (handles the quotes),
                ## exactly like the MLE runtime log writer does.
                hn <- try(names(utils::read.csv(blg, nrow = 1L,
                                                stringsAsFactors = FALSE)),
                          silent = TRUE)
                if (inherits(hn, "try-error") ||
                    !isTRUE(all.equal(hn, names(row))))
                  file.rename(blg, paste0(sub("[.]csv$", "", blg), ".bak_",
                              format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv"))
              }
              utils::write.table(row, blg, sep = ",", row.names = FALSE,
                                 col.names = !file.exists(blg),
                                 append = file.exists(blg), quote = TRUE)
              cat("[arbiter] timing appended to", blg, "\n")
              if (!is.na(est_s) && est_s > 0)
                cat(sprintf(paste0("[arbiter] estimate check: sampling took %.0f s ",
                                   "vs estimated %.0f s (ratio %.2f; stored in the ",
                                   "log as est_ratio)%s\n"),
                            samp_s, est_s, samp_s / est_s,
                            if (identical(reuse_ok, FALSE))
                              paste0(" NOTE: the compiled model could NOT be ",
                                     "reused, so this sampling time INCLUDES ",
                                     "a second compilation; the ratio is ",
                                     "inflated (see reuse_ok in the log)")
                            else ""))
            }, error = function(e)
              warning("could not write the brms runtime log: ",
                       conditionMessage(e)))
          }
          list(fit_bayes = fit_bayes, rhat_max = rhat_max, worst = worst,
               ndiv = ndiv, timed = timed, from_cache = !timed,
               engine = bayes_backend,
               seconds = as.numeric(difftime(Sys.time(), t_start,
                                            units = "secs")),
               iter = iter_full)
        }
        base_nm <- tools::file_path_sans_ext(basename(data_file))
        if (want_rt) {
          ## gaussian models are arbitrated too. NOTE: the
          ## gaussian family is for SYMMETRIC DVs (ratings, scores, ...),
          ## not for RTs (RTs get the shifted gamma); below, "RT" is just
          ## the pipeline's label for the primary-DV analysis. The two
          ## families share everything except the brms family object, the
          ## priors/inits (scale-aware for gaussian: the DV's unit is
          ## unknown, so fixed-scale priors like cauchy(0, 5) for the RE SD
          ## could over-regularize) and the shift parameter (gamma only).
          if (fam_rt == "gamma_shift") {
          cat("[arbiter] RT: maximal structure, shifted gamma, weakly informative priors\n")
          dat_rt <- m1$data
          min_rt <- min(dat_rt[[col_dv]], na.rm = TRUE)
          ## the RE-SD prior is SCALE-AWARE:
          ## cauchy(0, sd(DV)) instead of the old fixed cauchy(0, 5), which
          ## was tight on the ms scale (a participant SD of ~80 ms had only
          ## ~2.6% prior mass beyond it). Fits cached by older versions were
          ## sampled with the old prior; they are illustrative analyses, so
          ## this is accepted (the cache is keyed on family, not priors).
          sd_rt <- stats::sd(dat_rt[[col_dv]], na.rm = TRUE)
          int_lb <- round(0.5 * min_rt)
          shift_prior <- do.call(brms::prior,
            list(prior = sprintf("normal(%g, %g)", 0.8 * min_rt, 0.2 * min_rt),
                 class = "Intercept", dpar = "shift"))
          int_prior <- do.call(brms::prior,
            list(prior = "normal(400, 200)", class = "Intercept", lb = int_lb))
          ## brms does NOT evaluate R variables in prior() strings
          ## (prior() uses non-standard evaluation; cauchy(0, sd_rt) was
          ## written verbatim into the Stan program and the model did not
          ## compile: "Identifier 'sd_rt' not in scope"). Bake the numeric
          ## value in with sprintf, like the shift/intercept priors do.
          sd_prior_rt <- do.call(brms::prior,
            list(prior = sprintf("cauchy(0, %g)", sd_rt), class = "sd"))
          priors_rt <- c(int_prior,
            brms::prior(normal(0, 200), class = "b"),
            brms::prior(normal(log(10), 1), class = "Intercept", dpar = "shape"),
            shift_prior,
            sd_prior_rt,
            brms::prior(lkj(2), class = "cor"))
          cf0 <- summary(m2$fit_rt)$coefficients$cond
          inits_rt <- function() list(
            b_Intercept = unname(cf0["(Intercept)", 1]),
            b_shape_Intercept = log(10),
            b_shift_Intercept = m2$shift$delta)
          fa <- ol_arb_formula(m2$fit_rt_maximal$call$formula, dat_rt)
          f_brms_rt <- brms::bf(as.formula(paste(col_dv, " ~ ", fa$fixed,
                                                 " + ", fa$re_txt)),
                                shape ~ 1, shift ~ 1)
          fam_rt_b <- brms::custom_family("shifted_gamma",
            dpars = c("mu", "shape", "shift"),
            links = c("identity", "log", "identity"), type = "real")
          sg_stan <- paste0("\nreal shifted_gamma_lpdf(real y, real mu, ",
                            "real shape, real shift) {\n",
                            "  return gamma_lpdf(y - shift | shape, shape / mu);\n}\n")
          stanvars_rt <- brms::stanvar(scode = sg_stan, block = "functions")
          variant_rt <- "gamma_max"; seed_rt <- 20261115
          } else {
          cat("[arbiter] RT: maximal structure, gaussian, weakly informative priors\n")
          dat_rt <- m1$data
          ## v2: the shifted lognormal is a gaussian model of
          ## .dv_logshift = log(RT - delta) (delta fixed at its profile
          ## estimate), so the arbiter fits that same DV
          dv_arb <- if (ln_rt) ".dv_logshift" else col_dv
          sd_rt <- stats::sd(dat_rt[[dv_arb]], na.rm = TRUE)
          ## scale-aware priors on the raw-ms scale: the data's SD sets the
          ## width, so the priors stay weakly informative whatever the unit
          ## same NSE trap as the gamma branch: prior() captures
          ## the literal text, so the numbers must be baked in via sprintf
          priors_rt <- c(
            do.call(brms::prior,
              list(prior = sprintf("normal(%g, %g)",
                                   mean(dat_rt[[dv_arb]], na.rm = TRUE),
                                   5 * sd_rt), class = "Intercept")),
            do.call(brms::prior,
              list(prior = sprintf("normal(0, %g)", 2 * sd_rt), class = "b")),
            do.call(brms::prior,
              list(prior = sprintf("cauchy(0, %g)", sd_rt), class = "sd")),
            do.call(brms::prior,
              list(prior = sprintf("student_t(3, 0, %g)", sd_rt), class = "sigma")),
            brms::prior(lkj(2), class = "cor"))
          cf0 <- summary(m2$fit_rt)$coefficients
          if (is.list(cf0)) cf0 <- cf0$cond
          inits_rt <- function() list(
            b_Intercept = unname(cf0["(Intercept)", 1]),
            sigma = sd_rt)
          fa <- ol_arb_formula(m2$fit_rt_maximal$call$formula, dat_rt)
          f_brms_rt <- brms::bf(as.formula(paste(dv_arb, " ~ ", fa$fixed,
                                                 " + ", fa$re_txt)))
          fam_rt_b <- brms::gaussian()
          stanvars_rt <- NULL
          variant_rt <- "gauss_max"; seed_rt <- 20261129
          }
          iter_rt <- if (nrow(fa$dat_fit) > 4000) 2000L else 4000L
          bayes_arb$rt <- tryCatch({
            o <- ol_arb_fit(f_brms_rt, fa$dat_fit, fam_rt_b, priors_rt, inits_rt,
                            file.path(ol_arb_dir, paste0(base_nm,
                                      "_brms_crosscheck_max",
                                      if (identical(bayes_backend, "stanli"))
                                        "_stanli" else "", ".rds")),
                            variant_rt, seed_rt, iter_rt, 0.95,
                            stanvars = stanvars_rt)
            o$cmp <- ol_arb_cmp(o$fit_bayes, m2$fit_rt, m2$fit_rt_maximal,
                                if (!is.null(fits$rt_zc) &&
                                    !inherits(fits$rt_zc, "try-error"))
                                  fits$rt_zc else NULL)
            if (fam_rt == "gamma_shift") {
              ps <- tryCatch(posterior::as_draws_df(o$fit_bayes)$b_shift_Intercept,
                             error = function(e) NULL)
              o$shift_txt <- if (is.null(ps))
                "shift (threshold): draws not available (inspect the cached fit)"
              else sprintf(
                "shift (threshold): posterior mean %.1f, 95%% CI [%.1f, %.1f] vs program delta %.1f",
                mean(ps), stats::quantile(ps, 0.025), stats::quantile(ps, 0.975),
                m2$shift$delta)
            } else {
              o$shift_txt <- "model: gaussian (no shift parameter)"
            }
            o
          }, error = function(e) {
            cat("[arbiter] RT refit failed:", ol_err_txt(e), "\n")
            bayes_arb$notes <- c(bayes_arb$notes,
              paste0("RT arbiter failed: ", ol_err_txt(e)))
            NULL
          })
        }
        if (want_acc) {
          cat("[arbiter] accuracy: maximal structure, bernoulli, weakly informative priors\n")
          fa <- ol_arb_formula(m2$fit_acc_maximal@call$formula,
                               m2$fit_acc_maximal@frame)
          dv_acc <- paste(deparse(m2$fit_acc_maximal@call$formula[[2]]),
                          collapse = "")
          dv_acc <- sub("^[.]", "", dv_acc)
          f_brms_acc <- brms::bf(as.formula(paste(dv_acc, " ~ ", fa$fixed,
                                                  " + ", fa$re_txt)))
          priors_acc <- c(
            brms::prior(normal(0, 10), class = "Intercept"),
            brms::prior(normal(0, 2), class = "b"),
            brms::prior(cauchy(0, 5), class = "sd"),
            brms::prior(lkj(2), class = "cor"))
          bayes_arb$acc <- tryCatch({
            o <- ol_arb_fit(f_brms_acc, fa$dat_fit, brms::bernoulli("logit"),
                            priors_acc, NULL,
                            file.path(ol_arb_dir, paste0(base_nm,
                                      "_brms_crosscheck_acc_max",
                                      if (identical(bayes_backend, "stanli"))
                                        "_stanli" else "", ".rds")),
                            "acc_max", 20261116, 4000L, 0.99)
            o$cmp <- ol_arb_cmp(o$fit_bayes, m2$fit_acc, m2$fit_acc_maximal,
                                if (!is.null(fits$acc_zc) &&
                                    !inherits(fits$acc_zc, "try-error"))
                                  fits$acc_zc else NULL)
            o
          }, error = function(e) {
            cat("[arbiter] accuracy refit failed:", ol_err_txt(e), "\n")
            bayes_arb$notes <- c(bayes_arb$notes,
              paste0("accuracy arbiter failed: ", ol_err_txt(e)))
            NULL
          })
        }
        cat("[arbiter] done\n")
        }, error = function(e) {
          cat("[arbiter] failed:", ol_err_txt(e), "\n")
          bayes_arb$notes <- c(bayes_arb$notes,
            paste0("the Bayesian arbiter could not run: ",
                   ol_err_txt(e)))
        })
      }
    }
  } else if (length(c(sens_rt, sens_acc)) == 0 &&
             !identical(bayes_arbiter, FALSE)) {
    cat("[arbiter] no SENSITIVE effects: the Bayesian arbiter is not needed\n")
  } else if (length(c(sens_rt, sens_acc)) > 0 &&
             identical(bayes_arbiter, FALSE)) {
    cat("[arbiter] SENSITIVE effect(s) present, but bayes_arbiter = FALSE: not run\n")
  }
  ## the ran flag and the rds summary live OUTSIDE the crash-safety
  ## tryCatch: a partial arbiter failure still reports whatever did run
  if (!is.null(bayes_arb$rt) || !is.null(bayes_arb$acc)) {
    bayes_arb$ran <- TRUE
    ol_smry <- function(o) if (is.null(o)) NULL else
      list(cmp = o$cmp, rhat_max = o$rhat_max, worst = o$worst,
           divergences = o$ndiv, seconds = o$seconds,
           from_cache = o$from_cache, iter = o$iter, engine = o$engine)
    bayes_arb$summary <- list(rt = ol_smry(bayes_arb$rt),
                              acc = ol_smry(bayes_arb$acc),
                              notes = bayes_arb$notes)
  }
  
  ## ============================================================================
  ##  MODULE 3: report.html + technical.txt (generated from the fitted models)
  ## ============================================================================
  
  
  ## ============================================================================
  ##  optimize_lme MODULE 3 (v0.3 core, generalized in v0.5): report.html + technical.txt. Runs on the
  ##  m1, m2 and settings objects created by the modules above. Both files are
  ##  written next to the data file. Base R only: figures are embedded as
  ##  inline SVG (no image files, no extra packages, opens anywhere).
  ## ============================================================================
  
  ## (module 3 settings moved to the function signature;
  ##  the run-order guard is unnecessary inside the function)
  
  ## ------------------------- helpers ------------------------------------------
  ol_esc <- function(x) {
    x <- gsub("&", "&amp;", x, fixed = TRUE)
    x <- gsub("<", "&lt;", x, fixed = TRUE)
    gsub(">", "&gt;", x, fixed = TRUE)
  }
  
  ol_num <- function(x, digits) {
    if (ol_fmt_on())
      return(ol_fmt_num(x, min_digits = digits))
    if (length(x) > 1)  # vector input: format element-wise (NA -> "NA")
      return(format(round(x, digits), nsmall = digits, trim = TRUE,
                    scientific = FALSE))
    if (is.na(x)) return("NA")
    format(round(x, digits), nsmall = digits, trim = TRUE, scientific = FALSE)
  }
  
  ol_p_txt <- function(p) {
    if (is.na(p)) return("NA")
    if (p < 0.001) "p < 0.001" else sprintf("p = %s", ol_num(p, 3))
  }
  
  ## run a plotting call, capture it as inline SVG (strip the XML header so it
  ## can be pasted into the middle of an HTML body)
  ol_fig_svg <- function(expr, w = 7, h = 4.5) {
    tf <- tempfile(fileext = ".svg")
    opened <- try(grDevices::svg(tf, width = w, height = h), silent = TRUE)
    if (inherits(opened, "try-error"))
      return("<p>[figure unavailable on this system (no SVG device)]</p>")
    ok <- try(expr, silent = TRUE)
    grDevices::dev.off()
    if (inherits(ok, "try-error"))
      return("<p>[figure failed to render]</p>")
    ln <- readLines(tf, warn = FALSE)
    ln <- ln[!grepl("^<\\?xml|^<!DOCTYPE", ln)]
    txt <- paste(ln, collapse = "\n")
    unlink(tf)
    ## the svg device names glyph shapes "glyph-<font>-<char>"; element ids are
    ## DOCUMENT-WIDE in HTML, so two inline figures share the same ids and the
    ## SECOND figure renders its text with the FIRST figure's glyph shapes
    ## (garbled labels). Prefix every id (defs and <use> references alike) with
    ## a per-figure unique tag derived from the temp file name.
    fig_tag <- gsub("[^A-Za-z0-9]", "", basename(tf))
    txt <- gsub("glyph-", paste0("glyph", fig_tag, "-"), txt, fixed = TRUE)
    txt
  }
  
  ## fixed-effects table (estimate, SE, 95% CI, Wald z, p) for the HTML report
  ol_eff_rows <- function(fit, digits, or_col = FALSE) {
    tab <- ol_fix_table(fit)
    zq <- stats::qnorm(0.975)
    rows <- character(0)
    for (r in seq_len(nrow(tab))) {
      est <- tab$estimate[r]; se <- tab$se[r]
      z <- if (is.na(se) || se == 0) NA else est / se
      p <- if (is.na(z)) NA else 2 * stats::pnorm(-abs(z))
      lo <- if (is.na(se)) NA else est - zq * se
      hi <- if (is.na(se)) NA else est + zq * se
      cells <- c(ol_num(est, digits), ol_num(se, digits),
                 paste0("[", ol_num(lo, digits), ", ", ol_num(hi, digits), "]"),
                 if (is.na(z)) "NA" else ol_num(z, 2), ol_p_txt(p))
      if (or_col)
        cells <- c(cells, if (is.na(est)) "NA" else ol_num(exp(est), 2))
      rows <- c(rows, paste0("<tr><td>", ol_esc(tab$term[r]), "</td><td>",
                             paste(cells, collapse = "</td><td>"), "</td></tr>"))
    }
    rows
  }
  
  ## fixed-effects table for the accuracy GLMM: same as ol_eff_rows but the
  ## p column prefers the likelihood-ratio test (better for GLMMs), falling
  ## back to the Wald z test when the LRT is unavailable or pathological
  ol_eff_rows_acc <- function(fit, digits, lrt_tab, or = TRUE) {
    tab <- ol_fix_table(fit)
    zq <- stats::qnorm(0.975)
    rows <- character(0)
    for (r in seq_len(nrow(tab))) {
      est <- tab$estimate[r]; se <- tab$se[r]
      z <- if (is.na(se) || se == 0) NA else est / se
      p <- if (is.na(z)) NA else 2 * stats::pnorm(-abs(z))
      lo <- if (is.na(se)) NA else est - zq * se
      hi <- if (is.na(se)) NA else est + zq * se
      ## map the coefficient name to the factor key used in the LRT table
      key <- ol_key_of_term(tab$term[r])
      i <- if (is.null(lrt_tab) || is.na(key)) NA_integer_ else match(key, lrt_tab$term)
      if (!is.na(i) && !is.na(lrt_tab$p[i])) {
        ptxt <- paste0(ol_p_txt(lrt_tab$p[i]), " (LRT chi2(",
                       format(lrt_tab$df[i]), ") = ",
                       ol_num(lrt_tab$chi[i], 2), ", term-level)")
      } else {
        ptxt <- paste0(ol_p_txt(p), " (Wald z = ",
                       if (is.na(z)) "NA" else ol_num(z, 2), ")")
      }
      cells <- c(ol_num(est, digits), ol_num(se, digits),
                 paste0("[", ol_num(lo, digits), ", ", ol_num(hi, digits), "]"),
                 ptxt)
      if (or)
        cells <- c(cells, if (is.na(est)) "NA" else ol_num(exp(est), 2))
      rows <- c(rows, paste0("<tr><td>", ol_esc(tab$term[r]), "</td><td>",
                             paste(cells, collapse = "</td><td>"), "</td></tr>"))
    }
    rows
  }

  ## plain-text twin of ol_eff_rows_acc for technical.txt: the FULL accuracy
  ## coefficient table, log-odds with odds ratios (the layperson report.html
  ## deliberately drops the odds-ratio column and points here instead)
  ol_eff_txt_acc <- function(fit, digits, lrt_tab) {
    tab <- ol_fix_table(fit)
    zq <- stats::qnorm(0.975)
    out <- character(0)
    for (r in seq_len(nrow(tab))) {
      est <- tab$estimate[r]; se <- tab$se[r]
      z <- if (is.na(se) || se == 0) NA else est / se
      p <- if (is.na(z)) NA else 2 * stats::pnorm(-abs(z))
      lo <- if (is.na(se)) NA else est - zq * se
      hi <- if (is.na(se)) NA else est + zq * se
      key <- ol_key_of_term(tab$term[r])
      i <- if (is.null(lrt_tab) || is.na(key)) NA_integer_ else match(key, lrt_tab$term)
      if (!is.na(i) && !is.na(lrt_tab$p[i])) {
        ptxt <- paste0(ol_p_txt(lrt_tab$p[i]), " (LRT chi2(",
                       format(lrt_tab$df[i]), ") = ",
                       ol_num(lrt_tab$chi[i], 2), ", term-level)")
      } else {
        ptxt <- paste0(ol_p_txt(p), " (Wald z = ",
                       if (is.na(z)) "NA" else ol_num(z, 2), ")")
      }
      out <- c(out, paste0(
        "  ", tab$term[r], ": b = ", ol_num(est, digits),
        ", SE = ", ol_num(se, digits),
        ", 95% CI [", ol_num(lo, digits), ", ", ol_num(hi, digits), "]",
        ", ", ptxt,
        ", odds ratio = ", if (is.na(est)) "NA" else ol_num(exp(est), 2)))
    }
    c("Fixed effects of the accuracy model (log-odds; odds ratios = exp(b)):",
      out)
  }
  
  ## the same comparison tables the console prints, as plain-text lines for
  ## technical.txt
  ol_cmp_txt <- function(cmp, digits) {
    out <- character(0)
    for (r in seq_len(nrow(cmp))) {
      if (ol_fmt_on())
        out <- c(out, sprintf(paste0("%-24s %12s %10s | %12s %10s | %7.1f%%  %s"),
                              cmp$term[r], ol_fmt_num(cmp$estimate[r]),
                              ol_fmt_num(cmp$se[r]), ol_fmt_num(cmp$estimate_pruned[r]),
                              ol_fmt_num(cmp$se_pruned[r]),
                              100 * cmp$rel_change[r], cmp$verdict[r]))
      else
        out <- c(out, sprintf(paste0("%-20s %10.", digits, "f %8.", digits,
                                     "f | %10.", digits, "f %8.", digits,
                                     "f | %7.1f%%  %s"),
                              cmp$term[r], cmp$estimate[r], cmp$se[r],
                              cmp$estimate_pruned[r], cmp$se_pruned[r],
                              100 * cmp$rel_change[r], cmp$verdict[r]))
    }
    out
  }
  
  ## map a model-matrix coefficient name (e.g. "F1" or "F1:G2") back to its
  ## factor key ("F" / "F:G"); each part is matched to the factor whose name it
  ## starts with (longest match wins, absorbing contrast suffixes like "1")
  ol_key_of_term <- function(t) {
    if (t == "(Intercept)") return("(Intercept)")
    p <- strsplit(t, ":", fixed = TRUE)[[1]]
    fk <- vapply(p, function(pp) {
      wi <- which(vapply(factors, function(fc) startsWith(pp, fc), TRUE))
      if (length(wi) == 0) return(NA_character_)
      factors[wi][which.max(nchar(factors[wi]))]
    }, character(1))
    if (anyNA(fk)) NA_character_ else paste(fk, collapse = ":")
  }
  
  ## largest SE among a factor's main-effect contrast columns (conservative)
  ol_se_of_factor <- function(tab, fc) {
    keys <- vapply(tab$term, ol_key_of_term, character(1))
    cols <- tab$term[!is.na(keys) & keys == fc & tab$term != "(Intercept)"]
    if (!length(cols)) return(NA_real_)
    se <- tab$se[tab$term %in% cols]
    if (all(is.na(se))) return(NA_real_)
    max(se, na.rm = TRUE)
  }
  
  ## largest SE among the interaction columns of a given ORDER (2 = two-way,
  ## 3 = three-way, ...; conservative)
  ol_se_of_interaction <- function(tab, order = 2L) {
    keys <- vapply(tab$term, ol_key_of_term, character(1))
    np <- ifelse(is.na(keys), 0L, lengths(strsplit(keys, ":", fixed = TRUE)))
    cols <- tab$term[!is.na(keys) & np == order]
    if (!length(cols)) return(NA_real_)
    se <- tab$se[tab$term %in% cols]
    if (all(is.na(se))) return(NA_real_)
    max(se, na.rm = TRUE)
  }

  ## interaction orders present in the design (2 .. K) with readable labels:
  ## 2-way = "interaction" (first-order), 3-way = "second-order interaction",
  ## 4-way = "third-order interaction", ...
  ol_int_orders <- if (length(factors) >= 2) 2:length(factors) else integer(0)
  ol_ordinal <- function(o)
    switch(as.character(o), "2" = "second", "3" = "third", "4" = "fourth",
           "5" = "fifth", sprintf("%dth", o))
  ol_int_names <- vapply(ol_int_orders, function(o)
    if (o == 2) "interaction"
    else paste0(ol_ordinal(o - 1), "-order interaction"), character(1))
  ## effect size assumed for each column relative to a main effect of size s:
  ## an order-o interaction is assumed s / 2^(o-1) (each higher order halves
  ## the effect: 2-way = s/2, 3-way = s/4, ...)
  ol_eff_frac <- function(orders) 1 / 2^(pmax(orders, 1L) - 1L)
  ## largest SE among the interaction terms that cross a COVARIATE with at
  ## least one factor (e.g. prime1:freq_c): per covariate, conservative
  ol_se_of_cov_int <- function(tab, ccv) {
    sel <- tab$term != "(Intercept)" & !is.na(tab$se)
    tm <- tab$term[sel]; se <- tab$se[sel]
    hit <- vapply(tm, function(t) {
      p <- strsplit(t, ":", fixed = TRUE)[[1]]
      any(p == ccv) && any(sub("[0-9]+$", "", p) %in% factors)
    }, TRUE)
    if (!any(hit) || all(is.na(se[hit]))) return(NA_real_)
    max(se[hit], na.rm = TRUE)
  }
  
  ## ------------------------- figure 1: interaction plot -------------------------
  ## the two factors with the LARGEST observed main-effect ranges go into the
  ## figures: the larger on the x-axis, the second as lines/colors
  eff_rt_tab <- ol_fix_table(m2$fit_rt)
  rng_of <- function(fc) {
    mm <- tapply(m1$data[[col_dv]], m1$data[[fc]], mean)
    max(mm, na.rm = TRUE) - min(mm, na.rm = TRUE)
  }
  frng <- vapply(factors, rng_of, 1)
  fsel <- factors[order(-frng)]
  if (length(factors) > 2)
    cat(sprintf("NOTE: %d factors; the figures show the two with the largest observed ranges: %s (x-axis) and %s (lines).\n",
                length(factors), fsel[1], fsel[2]))
  fig1_x <- fsel[1]
  ## K = 1 (single factor, typically with covariates): the two-factor figure
  ## code still works if we synthesize a ONE-LEVEL pseudo lines-factor; the
  ## figure then shows a single line/box color, and the captions drop the
  ## lines/colors mention (fig1_cap_lc / fig1_cap_col)
  if (length(factors) > 1) {
    fig1_l <- fsel[2]
    fig1_cap_lc <- paste0(", lines/colors = ", ol_esc(fsel[2]))
    fig1_cap_col <- paste0(", colors for ", ol_esc(fsel[2]), " (legend)")
  } else {
    m1$data$.ol_one <- factor(rep("all data", nrow(m1$data)))
    fig1_l <- ".ol_one"
    fig1_cap_lc <- ""
    fig1_cap_col <- ""
    cat("NOTE: single-factor design; the condition figures show one line/color.\n")
  }
  fig_cells <- ol_fig_svg({
    lx <- levels(m1$data[[fig1_x]]); ll <- levels(m1$data[[fig1_l]])
    ## marginal cell means: with more than two factors these are observed means
    ## of the modeled trials averaged over the remaining factors
    cm <- tapply(m1$data[[col_dv]], list(m1$data[[fig1_l]], m1$data[[fig1_x]]), mean)
    cs <- tapply(m1$data[[col_dv]], list(m1$data[[fig1_l]], m1$data[[fig1_x]]), sd)
    cn <- tapply(m1$data[[col_dv]], list(m1$data[[fig1_l]], m1$data[[fig1_x]]), length)
    cell_mean <- matrix(as.numeric(cm), nrow = length(ll), ncol = length(lx))
    cell_ci <- matrix(stats::qt(0.975, cn - 1) * as.numeric(cs) / sqrt(cn),
                      nrow = length(ll), ncol = length(lx))
    graphics::par(mar = c(7, 4.5, 2, 1), las = 1, cex.lab = 1.1, xpd = NA)
    ylim_ <- range(cell_mean - cell_ci, cell_mean + cell_ci, na.rm = TRUE)
    pad <- 0.06 * diff(ylim_)
    ylim_ <- c(ylim_[1] - pad, ylim_[2] + pad)
    graphics::plot(numeric(0), numeric(0), xlim = c(0.5, length(lx) + 0.5),
                   ylim = ylim_, xaxt = "n", xlab = fig1_x,
                   ylab = paste(col_dv, "(ms)"))
    graphics::grid(nx = NA, ny = NULL, col = "#e8e8e8", lty = 1)
    cols <- c("#1f77b4", "#d62728", "#2ca02c", "#9467bd",
              "#8c564b", "#e377c2", "#7f7f7f", "#bcbd22")
    pchs <- c(19, 17, 15, 18, 1, 2, 0, 5)
    for (li in seq_along(ll)) {
      cli <- cols[((li - 1) %% length(cols)) + 1]
      pli <- pchs[((li - 1) %% length(pchs)) + 1]
      graphics::lines(seq_along(lx), cell_mean[li, ], col = cli, lwd = 2)
      graphics::arrows(seq_along(lx), cell_mean[li, ] - cell_ci[li, ],
                       seq_along(lx), cell_mean[li, ] + cell_ci[li, ],
                       angle = 90, code = 3, length = 0.06, lwd = 1.5, col = cli)
      graphics::points(seq_along(lx), cell_mean[li, ], pch = pli,
                       col = cli, cex = 1.3, bg = cli)
    }
    graphics::axis(1, at = seq_along(lx), labels = lx)
    ## legend BELOW the plot (in the bottom margin) so it can never overlap
    ## the data or the error bars
    graphics::legend("bottom", legend = ll,
                     col = cols[((seq_along(ll) - 1) %% length(cols)) + 1],
                     pch = pchs[((seq_along(ll) - 1) %% length(pchs)) + 1],
                     lty = 1, lwd = 2, bty = "n", horiz = TRUE, cex = 1,
                     inset = -0.24)
  }, w = 6, h = 4.8)
  
  ## ------------------------- figure 2: RT distribution per condition -----------
  ## one box per cell, grouped along the x-axis by the x-factor, box COLOR for
  ## the lines-factor (legend below, like figure 1). Same device width as
  ## figure 1 (6 in): wider devices render smaller text once the browser scales
  ## the SVG to page width. Empty cells are skipped (boxplot drops them)
  fig_dist <- ol_fig_svg({
    lx2 <- levels(m1$data[[fig1_x]]); ll2 <- levels(m1$data[[fig1_l]])
    nl2 <- length(ll2)
    xi2 <- match(as.character(m1$data[[fig1_x]]), lx2)
    li2 <- match(as.character(m1$data[[fig1_l]]), ll2)
    grp <- (xi2 - 1) * nl2 + li2          # boxes in blocks of x, color within
    pal2 <- c("#1f77b4", "#d62728", "#2ca02c", "#9467bd",
              "#8c564b", "#e377c2", "#7f7f7f", "#bcbd22")
    cols_box <- pal2[((rep(seq_len(nl2), times = length(lx2)) - 1) %%
                        length(pal2)) + 1]
    graphics::par(mar = c(7, 4.5, 2, 1), las = 1, xpd = NA,
                  cex.lab = 1.2, cex.axis = 1.2)
    graphics::boxplot(m1$data[[col_dv]] ~ grp, range = box_coef,
                      col = cols_box, outcol = "#999999", outcex = 0.4,
                      ylab = paste(col_dv, "(ms)"), xaxt = "n")
    graphics::abline(v = nl2 + 0.5, col = "#cccccc", lty = 2)
    graphics::axis(1, at = (seq_along(lx2) - 1) * nl2 + (nl2 + 1) / 2,
                   labels = lx2, cex.axis = 1.3)
    graphics::legend("bottom", legend = ll2,
                     fill = pal2[((seq_along(ll2) - 1) %% length(pal2)) + 1],
                     horiz = TRUE, bty = "n", inset = -0.24, cex = 1.1)
  }, w = 6, h = 4.8)
  
  ## ------------------------- data and design -----------------------------------
  ## per-cell descriptives: n answered trials, % correct (all answered trials),
  ## mean and SD of the modeled (correct, trimmed) trials
  desc_rows <- character(0)
  ## index a K-dimensional table/array with a list of level values
  ## ([[ cannot be used here: for a K > 1 table, names() is the flattened cell
  ## names, so [[ with a level name partial-matches a cell and then indexes the
  ## next dimension out of bounds; match each level against the dimnames of its
  ## own dimension instead, then take the scalar cell by matrix indexing)
  tab_get <- function(tb, vals) {
    if (is.null(tb)) return(NA_real_)
    dn <- dimnames(tb)
    if (is.null(dn) || length(dn) < length(vals)) return(NA_real_)
    idx <- vapply(seq_along(vals), function(i) match(vals[i], dn[[i]]),
                  integer(1))
    if (anyNA(idx)) return(NA_real_)
    ## matrix(idx, nrow = 1) makes a 1 x K index (one cell); cbind(idx) would
    ## make a K x 1 matrix, which indexes K cells of the first dimension
    as.numeric(tb[matrix(idx, nrow = 1)])
  }
  n_ans_tab <- if (!is.null(d_acc))
    do.call(table, lapply(factors, function(fc) d_acc[[fc]])) else NULL
  pc_tab <- if (!is.null(d_acc))
    do.call(tapply, c(list(d_acc$.acc),
                      list(lapply(factors, function(fc) d_acc[[fc]])),
                      list(FUN = mean))) else NULL
  ct <- m1$cell_table
  for (r in seq_len(nrow(ct))) {
    vals <- lapply(factors, function(fc) as.character(ct[[fc]][r]))
    n_ans <- tab_get(n_ans_tab, vals)
    pc <- tab_get(pc_tab, vals)
    pc <- if (is.na(pc)) NA_real_ else 100 * pc
    desc_rows <- c(desc_rows, paste0(
      "<tr>",
      paste(vapply(vals, function(v) paste0("<td>", ol_esc(v), "</td>"),
                   character(1)), collapse = ""),
      "<td>", if (is.na(n_ans)) "-" else format(n_ans), "</td><td>",
      if (is.na(pc)) "-" else ol_num(pc, 1), "%</td><td>",
      ol_num(ct$mean[r], 1), "</td><td>", ol_num(ct$sd[r], 1), "</td><td>",
      format(ct$n[r]), "</td></tr>"))
  }
  trials_cell_txt <- paste(vapply(seq_len(nrow(ct)), function(r)
    paste(sprintf("%s=%s", factors, vapply(factors, function(fc)
      as.character(ct[[fc]][r]), character(1))), collapse = " "),
    character(1)), collapse = "; ")
  ## the sentence listed the cells without their counts
  trials_cell_txt <- paste(paste0(strsplit(trials_cell_txt, "; ", fixed = TRUE)[[1]],
                                  ": ", as.character(ct$n)), collapse = "; ")
  fact_txt <- paste0(paste(vapply(factors, function(fc) paste0(
    ol_esc(fc), " (", length(m1$levels[[fc]]), " levels) is ",
    if (m1$within_p[[fc]]) "within" else "between", " participants"),
    character(1)), collapse = "; "), ".")
  ## eye-check table of the input: the levels of every factor
  ## with the modeled trial count, and the range/mean/SD of every
  ## covariate, so typos ("Error", "Grr") and range errors show up
  ## immediately in the Data and design section
  ol_check_lev <- function(fc)
    paste(vapply(m1$levels[[fc]], function(lv)
      paste0(ol_esc(lv), " (", sum(m1$data[[fc]] == lv), ")"),
      character(1)), collapse = ", ")
  ol_check_cov <- function(cv) {
    x <- m1$data[[paste0(cv, "_c")]]
    raw <- x + m1$cov_means[[cv]]
    sprintf("range [%s, %s], mean %s, SD %s (entered mean-centered)",
            ol_num(min(raw, na.rm = TRUE), 4),
            ol_num(max(raw, na.rm = TRUE), 4),
            ol_num(m1$cov_means[[cv]], 4), ol_num(m1$cov_sds[[cv]], 4))
  }
  ol_check_rows <- c(
    vapply(factors, function(fc) paste0(
      "<tr><td>", ol_esc(fc), "</td><td>factor</td><td>",
      ol_check_lev(fc), "</td></tr>"), character(1)),
    if (length(m1$covariates))
      vapply(m1$covariates, function(cv) paste0(
        "<tr><td>", ol_esc(cv), "</td><td>covariate</td><td>",
        ol_esc(ol_check_cov(cv)), "</td></tr>"), character(1)))
  check_html <- if (length(ol_check_rows))
    paste0("<p class='note'>Levels of each factor and ranges of the ",
           "covariates (modeled trials), for a quick check of the input ",
           "file:</p>\n<table>\n<tr><th>variable</th><th>type</th>",
           "<th>levels (n) / range</th></tr>\n",
           paste(ol_check_rows, collapse = "\n"), "\n</table>\n") else ""
  design_html <- paste0(
    "<h2>Data and design</h2><p>", if (nzchar(col_item))
      sprintf("%d participants, %d items; %s. ",
              nlevels(m1$data[[col_part]]), nlevels(m1$data[[col_item]]), ol_esc(m1$struct_txt)) else
        sprintf("%d participants; %s. ",
                nlevels(m1$data[[col_part]]), ol_esc(m1$struct_txt)),
    fact_txt, " In total, ", format(nrow(m1$data), big.mark = ","),
    " observations entered the ", ol_esc(col_dv), " analysis; modeled\nobservations per cell: ", ol_esc(trials_cell_txt), ".</p>\n",
    check_html,
    "<table>\n<tr>", paste(vapply(factors, function(fc) paste0("<th>", ol_esc(fc), "</th>"), character(1)), collapse = ""), "<th>n (accuracy analysis)</th><th>% correct</th><th>mean ", ol_esc(col_dv), "</th><th>SD</th><th>n (RT analysis)</th></tr>",
    paste(desc_rows, collapse = "\n"), "</table>\n<p class='note'>n (accuracy analysis) = all answered trials (error trials\nwithout an RT count here); n (RT analysis) = the modeled trials (correct,\nplausible range, outliers trimmed). % correct uses the accuracy-analysis n;\nmean and SD use the RT-analysis n.</p>")
  
  ## ------------------------- approximate power (sensitivity) -------------------
  ## est/SE is the noncentrality of the Wald test; the power entry is the power
  ## to detect an effect of the OBSERVED size at alpha = .05 given the fitted
  ## model's SE. This is a sensitivity analysis of the data at hand, not
  ## prospective planning (for planning, use the companion planners).
  ol_power_rows <- function(tab, digits, skip_intercept = TRUE) {
    rows <- character(0)
    zc <- stats::qnorm(0.975)
    for (r in seq_len(nrow(tab))) {
      if (skip_intercept && tab$term[r] == "(Intercept)") next
      d <- if (is.na(tab$se[r]) || tab$se[r] == 0) NA else abs(tab$estimate[r] / tab$se[r])
      pw <- if (is.na(d)) NA else 1 - stats::pnorm(zc - d) + stats::pnorm(-zc - d)
      rows <- c(rows, paste0(
        "<tr><td>", ol_esc(tab$term[r]), "</td><td>", ol_num(tab$estimate[r], digits),
        "</td><td>", ol_num(tab$se[r], digits), "</td><td>",
        if (is.na(d)) "NA" else ol_num(d, 2), "</td><td>",
        if (is.na(pw)) "NA" else sprintf("%.0f%%", 100 * pw), "</td></tr>"))
    }
    rows
  }
  power_note <- paste0("<p class='note'>Approximate power to detect an effect of ",
                       "the observed size at alpha = .05, computed from the fitted ",
                       "model's SE (est/SE as the noncentrality). This is a ",
                       "sensitivity analysis, not prospective planning.</p>")
  
  ## power for a hypothetical effect of a given size (same Wald noncentrality)
  ol_power_of <- function(effect, se) {
    zc <- stats::qnorm(0.975)
    if (is.na(se) || is.na(effect) || se == 0) return(NA_real_)
    d <- abs(effect / se)
    1 - stats::pnorm(zc - d) + stats::pnorm(-zc - d)
  }
  
  ## sensitivity table for typical effect sizes: one row per size, one power
  ## column per factor (that factor's largest main-effect contrast SE,
  ## conservative) and one per interaction ORDER (2-way, 3-way, ...; each
  ## higher order assumed HALF the effect of the order below it, using that
  ## order's largest interaction SE)
  ol_typ_rows <- function(sizes, se_cols, eff_frac, unit_txt, digits = 0) {
    rows <- character(0)
    for (s in sizes) {
      cells <- character(0)
      for (i in seq_along(se_cols)) {
        eff <- s * eff_frac[i]
        pw <- ol_power_of(eff, se_cols[i])
        cells <- c(cells, if (is.na(pw)) "NA" else sprintf("%.0f%%", 100 * pw))
      }
      rows <- c(rows, paste0(
        "<tr><td>", ol_num(s, digits), " ", unit_txt, "</td><td>",
        paste(cells, collapse = "</td><td>"), "</td></tr>"))
    }
    rows
  }
  
  ## logit helper (base R has none)
  ol_logit <- function(p) log(p / (1 - p))
  
  ## ------------------------- Kenward-Roger p-values ------------------------------
  ## v2 resolution of the "auto" request (needs the modelled row count, so
  ## it happens here, not in the argument checks): "auto" always fits the
  ## type 3 lmerTest table; only the df method depends on the size (KR below
  ## kr_max_n trials, Satterthwaite above, with a NOTE). TRUE forces KR at
  ## any size (the memory risk above kr_max_n is warned about, not silently
  ## overridden); FALSE skips the refit entirely.
  kr_req_txt <- if (identical(use_kenward_roger, "auto")) "auto" else
    if (isTRUE(use_kenward_roger)) "TRUE" else "FALSE"
  kr_forced <- isTRUE(use_kenward_roger)
  if (identical(use_kenward_roger, "auto")) {
    use_kenward_roger <- TRUE
    if (identical(fam_rt, "gaussian") && nrow(m1$data) >= kr_max_n)
      cat(sprintf(paste0("NOTE: use_kenward_roger = \"auto\" with %d trials ",
                          "(>= kr_max_n = %g): the type 3 table will use ",
                          "Satterthwaite df instead of Kenward-Roger ",
                          "(KR memory grows with the square of the number ",
                          "of trials). Set use_kenward_roger = TRUE to force ",
                          "Kenward-Roger.\n"), nrow(m1$data), kr_max_n))
  }
  kr_req_disp <- kr_req_txt
  ## v2: the stage label says which df the type 3 table will use, because
  ## "auto" can switch to Satterthwaite on large datasets
  ol_prog$step(6L, if (isTRUE(use_kenward_roger) && identical(fam_rt, "gaussian"))
    paste0("type 3 table (gaussian; ",
           if (!kr_forced && nrow(m1$data) > kr_max_n) "Satterthwaite" else "Kenward-Roger",
           " df)"))
  ## KR degrees of freedom are ONLY defined for gaussian LMMs (lmer). They CANNOT
  ## be calculated for the shifted-gamma GLMM or the binomial GLMM; the report
  ## says so explicitly instead of silently substituting another model's tests.
  ## For a gaussian primary DV the fitted (pruned) model is converted to a
  ## lmerTest model and tested with type 3 Kenward-Roger df.
  kr_html <- ""
  kr_txt <- character(0)
  ## placeholder until the section runs: the reproduction settings print
  ## this as the "resolved df", so it must be honest when nothing ran
  kr_ddf <- "none (skipped or non-gaussian)"
  if (isTRUE(use_kenward_roger) && identical(fam_rt, "gaussian")) {
    ok <- try({
      if (!requireNamespace("lmerTest", quietly = TRUE))
        stop("install.packages('lmerTest') for Kenward-Roger p-values")
      cat("Kenward-Roger: fitting the lmerTest version of the pruned model...\n")
      ## HARD PER-FIT TIMEOUT also protects this refit and the KR anova: they
      ## are direct lmerTest fits, not ol_fit, so the limit must be set here.
      ## NOTE: this code sits inside try(), which CATCHES errors without
      ## unwinding this function frame, so on.exit() would only fire much
      ## later; the limit is therefore reset explicitly on the success path
      ## AND unconditionally right after the try() (error path included).
      if (is.finite(fit_timeout_min) && fit_timeout_min > 0)
        setTimeLimit(elapsed = fit_timeout_min * 60, cpu = Inf)
      ## stats::anova (NOT lmerTest::anova: 'anova' is not exported from
      ## lmerTest's namespace, calling it via :: throws an error); S3 dispatch
      ## on the lmerModLmerTest class finds lmerTest's anova method
      ## v2 FIX: Kenward-Roger df are ONLY defined for REML fits. The
      ## primary models are ML (REML = FALSE, needed for the likelihood
      ## comparisons), so on small datasets (KR df below kr_max_n) the
      ## lmerTest refit MUST switch to REML; the first small lognormal
      ## run (Baayen, 1575 trials) hit exactly this error
      ## ("Kenward-Roger's method is only available for REML model fits").
      ## Satterthwaite (the > kr_max_n route) works for ML and keeps the
      ## ML mirror of the primary model, so its behavior is unchanged.
      kr_ddf <- if (!kr_forced && nrow(m1$data) > kr_max_n)
        "Satterthwaite" else "Kenward-Roger"
      kr_reml <- lme4::isREML(m2$fit_rt) || kr_ddf == "Kenward-Roger"
      kr_reml_note <- kr_ddf == "Kenward-Roger" && !lme4::isREML(m2$fit_rt)
      ## v2: started at the pruned model's own estimates (same formula,
      ## same data), so the refit converges in a few iterations
      fit_kr <- tryCatch(
        lmerTest::lmer(stats::formula(m2$fit_rt), data = m1$data,
                       REML = kr_reml,
                       start = list(theta = lme4::getME(m2$fit_rt, "theta"))),
        error = function(e)
          lmerTest::lmer(stats::formula(m2$fit_rt), data = m1$data,
                         REML = kr_reml))
      if (kr_forced && kr_max_n < Inf && nrow(m1$data) > kr_max_n)
        cat(sprintf(paste0("WARNING: use_kenward_roger = TRUE with %d trials ",
                           "(> kr_max_n = %g): Kenward-Roger is forced as ",
                           "requested, but its memory needs grow with the ",
                           "square of the number of trials (a 6177-trial ",
                           "analysis took > 6 GB and killed the session).\n"),
                    nrow(m1$data), kr_max_n))
      if (kr_ddf != "Kenward-Roger")
        cat(sprintf(paste0("NOTE: %d trials > kr_max_n = %g: Satterthwaite df ",
                           "instead of Kenward-Roger (KR memory grows with the ",
                           "square of the number of trials)\n"),
                    nrow(m1$data), kr_max_n))
      ka <- stats::anova(fit_kr, type = 3, ddf = kr_ddf)
      kr_txt <- utils::capture.output(print(ka))
      if (kr_ddf != "Kenward-Roger")
        kr_txt <- c(sprintf(paste0("  Satterthwaite df used: %d trials > kr_max_n = %g ",
                                   "(Kenward-Roger would need memory growing with ",
                                   "the square of the number of trials)"),
                            nrow(m1$data), kr_max_n), kr_txt)
      ## verification of the KR refit itself: lmerTest::lmer must have wrapped
      ## the model (class lmerModLmerTest) for the KR df to be trustworthy
      if (kr_reml_note)
        kr_txt <- c(kr_txt, "",
                    paste0("  Note: Kenward-Roger df are defined for REML ",
                           "fits; this type 3 table comes from an REML refit ",
                           "of the pruned model (the primary model is ML)."))
      kr_txt <- c(kr_txt, "",
                  paste0("  Verification: class(fit_kr) = ",
                         paste(class(fit_kr), collapse = "/"),
                         " (expected lmerModLmerTest): ",
                         if ("lmerModLmerTest" %in% class(fit_kr)) "OK" else "CHECK"),
                  paste0("  Verification: Type 3 table (", kr_ddf, " df) with ",
                         nrow(ka), " fixed-effect row(s): ",
                         if (nrow(ka) == length(fixed_terms)) "OK" else "CHECK"))
      kr_html <- paste0(
        "<h2>", if (kr_ddf == "Kenward-Roger") "Kenward-Roger" else "Satterthwaite",
        " tests (gaussian LMM)</h2>\n",
        if (kr_reml_note)
          paste0("<p class='note'>Kenward-Roger degrees of freedom are ",
                 "defined for REML fits, so this table comes from an REML ",
                 "refit of the pruned model (the primary model is ML; ",
                 "Satterthwaite works for either).</p>\n") else "",
        if (kr_ddf != "Kenward-Roger")
          paste0("<p class='note'>Satterthwaite degrees of freedom: the data have ",
                 nrow(m1$data), " trials, more than kr_max_n = ", kr_max_n,
                 "; Kenward-Roger needs memory growing with the square of the ",
                 "number of trials.</p>\n") else "",
        "<table>\n<tr><th>term</th><th>Sum Sq</th><th>Mean Sq</th><th>NumDF</th><th>DenDF</th><th>F</th><th>p (",
        if (kr_ddf == "Kenward-Roger") "KR" else "Satterthwaite", ")</th></tr>",
        paste(vapply(seq_len(nrow(ka)), function(r) paste0(
          "<tr><td>", ol_esc(rownames(ka)[r]), "</td><td>",
          ol_num(ka[r, "Sum Sq"], 1), "</td><td>", ol_num(ka[r, "Mean Sq"], 1),
          "</td><td>", format(ka[r, "NumDF"]), "</td><td>",
          format(ka[r, "DenDF"]), "</td><td>", ol_num(ka[r, "F value"], 2),
          "</td><td>", ol_p_txt(ka[r, "Pr(>F)"]), "</td></tr>"), character(1)),
          collapse = "\n"), "</table>")
      setTimeLimit()   ## reset the hard limit on the success path
      TRUE
    }, silent = TRUE)
    setTimeLimit()     ## unconditional reset: covers the try() error path too
    if (inherits(ok, "try-error")) {
      if (grepl("time limit", paste(ok), ignore.case = TRUE))
        kr_html <- paste0(
          "<h2>Kenward-Roger tests (gaussian LMM)</h2>",
          "<p class='note'>Not available: the Kenward-Roger refit exceeded ",
          "fit_timeout_min = ", fit_timeout_min, " min. Raise fit_timeout_min ",
          "or set use_kenward_roger = FALSE; the Wald/Satterthwaite tests in ",
          "the main table remain available.</p>")
      else
        kr_html <- paste0("<h2>Kenward-Roger tests (gaussian LMM)</h2>",
                          "<p class='note'>Not available: ", ol_esc(ok), "</p>")
    }
  } else {
    kr_html <- paste0(
      "<h2>Kenward-Roger tests</h2><p class='note'>",
      if (fam_rt == "gaussian")
        paste0("Type 3 tests were not run: use_kenward_roger = FALSE ",
               "(the default \"auto\" fits the lmerTest version of the ",
               "pruned model and reports type 3 tests, with Kenward-Roger ",
               "degrees of freedom below kr_max_n = ", kr_max_n,
               " trials and Satterthwaite degrees of freedom above). ",
               "Wald z tests are reported instead.")
      else
        paste0("Kenward-Roger degrees of freedom are not defined for ",
               if (fam_rt == "gamma_shift") "the shifted-gamma GLMM" else "this model family",
               "; they cannot be calculated here. Wald z tests are reported instead."),
      "</p>")
  }
  
  ## ------------------------- likelihood-ratio tests (accuracy) ------------------
  ## KR is not defined for GLMMs either; drop-one likelihood-ratio tests are
  ## the standard alternative (chi-square on 1 df per fixed effect)
  lrt_html <- ""
  lrt_txt <- character(0)
  if (isTRUE(use_lrt_accuracy) && !is.null(m2$fit_acc)) {
    cat("Accuracy LRT: fitting the full model and one reduced model per fixed term...\n")
    ## TYPE-3 (main-effect) drop-one tests. The old version dropped every
    ## term CONTAINING the factor (pair_type tested together with
    ## pair_type:word_type, 4 df) but printed the p on the main-effect rows,
    ## and compared the reduced fits with a full fit whose random structure
    ## still had a slope the final glmer pass had pruned (one df too many).
    ## Now: the fixed part is written as explicit numeric model-matrix
    ## columns (the same scaled sum contrasts), so a term's OWN columns can be
    ## removed while every other term, interactions included, stays in the
    ## model (removing "pair_type" from a factor formula would let R recode
    ## the interaction and test nothing). The full model is refitted in the
    ## same batch, with the same engine, data and random structure as the
    ## reduced ones, so df = the number of removed columns exactly.
    X_lrt <- stats::model.matrix(stats::as.formula(paste("~", fixed_str)), d_acc)
    asg_lrt <- attr(X_lrt, "assign")
    lab_lrt <- attr(stats::terms(stats::as.formula(paste("~", fixed_str))),
                    "term.labels")
    keep_c <- which(asg_lrt > 0)
    lrt_cols <- paste0(".lrt_", seq_along(keep_c))
    d_lrt <- d_acc
    for (k in seq_along(keep_c)) d_lrt[[lrt_cols[k]]] <- X_lrt[, keep_c[k]]
    col_term <- lab_lrt[asg_lrt[keep_c]]
    terms_drop <- fixed_terms[fixed_terms %in% col_term]
    fixed_red <- vapply(terms_drop, function(tm) {
      kept <- lrt_cols[col_term != tm]
      if (length(kept)) paste(kept, collapse = " + ") else "1"
    }, character(1))
    fixed_full_lrt <- paste(lrt_cols, collapse = " + ")
    ## the reduced fits must share the PRUNED accuracy model's random structure
    ## (m2$re_terms_acc, i.e. AFTER the final glmer pass)
    re_terms_lrt <- if (!is.null(m2$re_terms_acc)) m2$re_terms_acc else re_terms_acc
    jobs_lrt <- c(
      list(list(fml = ol_formula(".acc", fixed_full_lrt, re_terms_lrt),
                dat_name = "d_lrt", fam = "binomial")),
      lapply(seq_along(terms_drop), function(i)
        list(fml = ol_formula(".acc", fixed_red[i], re_terms_lrt),
             dat_name = "d_lrt", fam = "binomial")))
    ## v2.0.4: the overall time limit also covers these fits; what is missing
    ## counts as failed, so the Wald tests are reported instead
    fits_all_lrt <- ol_run_jobs(jobs_lrt, FALSE, deadline = t_deadline,
                                hard_until = t_deadline)
    fits_all_lrt <- lapply(seq_along(jobs_lrt), function(k) {
      f <- if (k <= length(fits_all_lrt)) fits_all_lrt[[k]] else NULL
      if (is.null(f)) try(stop("time limit reached (stage3_deadline_min)"), silent = TRUE) else f
    })
    fit_full_lrt <- fits_all_lrt[[1]]
    fits_lrt <- fits_all_lrt[-1]
    if (inherits(fit_full_lrt, "try-error")) {
      cat("Accuracy LRT: the full-model refit failed; Wald tests are reported instead\n")
      fits_lrt <- lapply(fits_lrt, function(x) fit_full_lrt)
      ll1 <- NA_real_; df1 <- NA_real_
    } else {
      ll1 <- as.numeric(stats::logLik(fit_full_lrt))
      df1 <- attr(stats::logLik(fit_full_lrt), "df")
    }
    lrt_rows <- character(0)
    lrt_txt <- "Likelihood-ratio drop-one tests (accuracy GLMM):"
    lrt_tab <- data.frame(term = character(), chi = numeric(),
                          df = numeric(), p = numeric(), stringsAsFactors = FALSE)
    for (i in seq_along(terms_drop)) {
      tm <- terms_drop[i]
      f0 <- fits_lrt[[i]]
      if (inherits(f0, "try-error")) {
        cd <- attr(f0, "condition")
        msg <- if (!is.null(cd)) conditionMessage(cd)
        else paste(as.character(f0), collapse = " ")
        lrt_rows <- c(lrt_rows, paste0("<tr><td>", ol_esc(tm),
                                       "</td><td colspan='3'>fit failed: ",
                                       ol_esc(msg), "</td></tr>"))
        lrt_txt <- c(lrt_txt, paste0("  ", tm, ": fit failed: ", msg))
        next
      }
      ll0 <- as.numeric(stats::logLik(f0))
      df0 <- attr(stats::logLik(f0), "df")
      ## manual LRT from the two log-likelihoods (anova.merMod reports NA when
      ## the comparison is pathological, e.g. a convergence-problematic full fit)
      chi <- 2 * (ll1 - ll0)
      dfr <- df1 - df0
      if (chi < 0 || is.na(chi) || is.na(dfr) || dfr <= 0) {
        lrt_tab <- rbind(lrt_tab, data.frame(term = tm, chi = chi, df = dfr,
                                             p = NA_real_, stringsAsFactors = FALSE))
        lrt_rows <- c(lrt_rows, paste0(
          "<tr><td>", ol_esc(tm), "</td><td>", ol_num(chi, 2), "</td><td>",
          ol_num(dfr, 0), "</td><td>not interpretable: the full model's ",
          "log-likelihood is not higher than the reduced model's ",
          "(convergence problem in the maximal accuracy fit)</td></tr>"))
        lrt_txt <- c(lrt_txt, sprintf(
          "  %-20s chi2 = %8.2f, df = %g, NOT INTERPRETABLE (full-model logLik not higher than reduced, or df <= 0: the counted parameters do not differ; convergence problem or a random-effects mismatch in the accuracy fit)",
          tm, chi, dfr))
        next
      }
      pv <- stats::pchisq(chi, dfr, lower.tail = FALSE)
      lrt_tab <- rbind(lrt_tab, data.frame(term = tm, chi = chi, df = dfr,
                                           p = pv, stringsAsFactors = FALSE))
      lrt_rows <- c(lrt_rows, paste0(
        "<tr><td>", ol_esc(tm), "</td><td>", ol_num(chi, 2), "</td><td>",
        format(dfr), "</td><td>", ol_p_txt(pv), "</td></tr>"))
      lrt_txt <- c(lrt_txt, sprintf("  %-20s chi2 = %8.2f, df = %g, %s",
                                    tm, chi, dfr, ol_p_txt(pv)))
    }
    lrt_html <- paste0(
      "<h2>Likelihood-ratio tests (accuracy)</h2>\n<table>\n<tr><th>term</th><th>chi-square</th><th>df</th><th>p</th></tr>",
      paste(lrt_rows, collapse = "\n"), "</table>\n<p class='note'>Kenward-Roger df are not defined for GLMMs; likelihood-ratio\ndrop-one tests are reported instead (type-3 logic: each term's own contrast\ncolumns removed, every other term, interactions included, kept; df = the\nnumber of removed columns; full and reduced models share the same random\nstructure). The Wald tests from the fitted model are in the main table.</p>")
  }
  
  ## ------------------------- reader-summary bits -------------------------------
  fam_sent <- if (fam_rt == "gamma_shift") {
    paste0("a shifted gamma model (shift delta = ", ol_num(sh$delta, 1),
           " ms; effects are raw differences in ms on the RT scale)")
  } else if (ln_rt) {
    paste0("a shifted lognormal model: a linear mixed model on log(", col_dv,
           " - delta), shift delta = ", ol_num(sh$delta, 1), " ms. The ",
           "tests are on that scale; the effects below are translated back ",
           "to ms (the same contrasts applied to the model's mean RTs per ",
           "condition); the log-scale coefficients are in the review ",
           "section at the end of the report",
           if (sh$delta <= 0)
             paste0(". No shift was used (delta = 0 ms: ", sh$why,
                    "), i.e. a plain lognormal") else "")
  } else {
    "a gaussian linear mixed model (effects are raw differences in DV units)"
  }
  ## v2: compact family one-liner for the model block at the top of both
  ## reports (the full fam_sent sentence stays in the detailed sections)
  fam_short <- if (fam_rt == "gamma_shift")
    paste0("shifted gamma GLMM (shift delta = ", ol_num(sh$delta, 1), " ms)")
  else if (ln_rt)
    paste0("shifted lognormal LMM on log(", col_dv, " - ",
           ol_num(sh$delta, 1), " ms)")
  else
    paste0("gaussian LMM on ", col_dv)
  ## v2: plain-language meaning of the shift-audit verdict, for
  ## report.html (the full audit internals stay in technical.txt); the
  ## verdict codes are jargon to a layperson, and "FAIL" alone gives no
  ## clue about what it means or what to do about it
  sh_verdict_txt <- function(code, short = FALSE) {
    txt <- if (identical(code, "PASS"))
      paste0("the data are compatible with a shifted lognormal ",
             "distribution with this shift, so the shift estimate is ",
             "trustworthy")
    else if (startsWith(code, "CAVEAT"))
      paste0("the data are close enough to a shifted lognormal for a ",
             "usable shift estimate, with a minor deviation")
    else if (identical(code, "FAIL_SHAPE_HETEROGENEITY"))
      paste0("the data do not fully follow a shifted lognormal ",
             "distribution: the shape differs across participants or ",
             "conditions, so the numbers depend somewhat on the value ",
             "of the shift")
    else if (identical(code, "FAIL"))
      paste0("the data did not fully follow a shifted lognormal ",
             "distribution, so the numbers depend on the value of the ",
             "shift")
    else
      paste0("the mean-SD statistics were not usable for the shift ",
             "estimate; a fallback value was used")
    if (short || identical(code, "PASS")) txt else
      paste0(txt, "; check the sensitivity table below and technical.txt ",
             "for the details")
  }
  rt_tab <- ol_fix_table(m2$fit_rt)
  ## ---- shifted lognormal: back-transformation to ms (v2) -----------------
  ## The model is a gaussian LMM on log(RT - delta). The mean RT of a design
  ## cell c (population level, over participants, items and trials) is
  ##   delta + exp(eta_c + v_c / 2),
  ## eta_c = the fixed-part prediction on the log scale, v_c = the residual
  ## variance + the random-effect variance at that cell (participants and
  ## items, full covariance matrices): the mean of a lognormal. Marginal
  ## means average these cell means with equal weights (like the observed
  ## unweighted cell means); 95% CIs by the delta method on log(m - delta)
  ## (so they never cross delta). Effects in ms apply EXACTLY the contrast
  ## that defines each coefficient on the log scale to the ms cell means
  ## (two-level factor: difference of the two marginal means; 2 x 2
  ## interaction: difference of differences; k-level contr.sum column:
  ## the same level-vs-grand-mean contrast), with delta-method CIs; the
  ## tests (z, p) stay those of the log-scale model. Random-effect and
  ## residual variances are treated as known in the CIs.
  ## v2: the back-transformation as a function of (fit, delta), so the
  ## delta-sensitivity refits use exactly the same computation
  ol_ln_bt <- function(fit, delta) {
      ln_g <- local({
        g <- expand.grid(rev(lapply(factors, function(f) m1$levels[[f]])),
                         stringsAsFactors = FALSE)
        names(g) <- rev(factors); g <- g[, factors, drop = FALSE]
        for (f in factors) {
          g[[f]] <- factor(g[[f]], levels = m1$levels[[f]])
          contrasts(g[[f]]) <- contrasts(m1$data[[f]])
        }
        for (cc in m1$cov_c) g[[cc]] <- 0
        g
      })
      ln_X <- stats::model.matrix(stats::as.formula(paste("~", fixed_str)), ln_g)
      ln_b <- lme4::fixef(fit)
      ln_V <- as.matrix(stats::vcov(fit))
      ln_ok <- colnames(ln_X)[!is.na(ln_b[colnames(ln_X)]) &
                                colnames(ln_X) %in% colnames(ln_V)]
      ln_eta <- as.vector(ln_X[, ln_ok, drop = FALSE] %*% ln_b[ln_ok])
      ln_v <- rep(stats::sigma(fit)^2, nrow(ln_X))
      ln_G <- tryCatch(.c34_re_from_fit(fit, lme4::getME(fit, "X"),
                                        stats::model.frame(fit)),
                       error = function(e) NULL)
      if (!is.null(ln_G)) for (G in ln_G) {
        Zc <- matrix(0, nrow(ln_X), ncol(G$Z))
        for (k in seq_len(ncol(G$Z))) {
          xm <- G$xmap[k]
          Zc[, k] <- if (identical(xm, "(Intercept)")) 1
                     else if (!is.na(xm) && xm %in% colnames(ln_X)) ln_X[, xm]
                     else 0
        }
        ln_v <- ln_v + rowSums((Zc %*% G$S) * Zc)
      }
      ln_ex <- exp(ln_eta + ln_v / 2)           # mean RT - delta, per cell
      ln_med <- exp(ln_eta)                     # median RT - delta, per cell
      ln_delta <- delta
      ln_scale <- mean(ln_ex)                   # d(ms) / d(log) at the grand mean
      ln_zq <- stats::qnorm(0.975)
      ## marginal mean (ms) of the cells in sel, its gradient, and its CI
      ln_mean <- function(sel) {
        m <- ln_delta + mean(ln_ex[sel])
        g <- colMeans(ln_ex[sel] * ln_X[sel, ln_ok, drop = FALSE])
        se <- sqrt(max(0, drop(t(g) %*% ln_V[ln_ok, ln_ok] %*% g)))
        sl <- se / max(m - ln_delta, 1e-12)
        list(m = m, se = se, lo = ln_delta + (m - ln_delta) * exp(-ln_zq * sl),
             hi = ln_delta + (m - ln_delta) * exp(ln_zq * sl))
      }
      ## each coefficient as the same contrast of the ms cell means
      ## the factor and level behind a coefficient part ("pair_type2" ->
      ## pair_type, level 2); contr.sum column j <-> level j
      ln_part <- function(p) {
        for (f in factors) {
          if (startsWith(p, f)) {
            j <- suppressWarnings(as.integer(substring(p, nchar(f) + 1L)))
            if (!is.na(j) && j >= 1L && j <= length(m1$levels[[f]]))
              return(list(f = f, j = j, k = length(m1$levels[[f]])))
          }
        }
        NULL
      }
      ## readable ms contrast: with contrasts contr.sum / k a column of a
      ## k-level factor (k > 2) is k x (level - grand mean); the ms row
      ## reports the difference itself (divided by k) and says what it is
      ln_desc <- function(tm) {
        parts <- lapply(strsplit(tm, ":", fixed = TRUE)[[1]], ln_part)
        if (any(vapply(parts, is.null, TRUE))) return(list(div = 1, txt = tm))
        ks <- vapply(parts, function(z) z$k, 1)
        lv <- function(z) m1$levels[[z$f]][z$j]
        div <- prod(ks[ks > 2])
        txt <- if (length(parts) == 1L) {
          z <- parts[[1]]
          if (z$k == 2) paste0(z$f, ": ", m1$levels[[z$f]][1], " minus ",
                               m1$levels[[z$f]][2])
          else paste0(z$f, ": ", lv(z), " minus the grand mean")
        } else if (all(ks == 2)) {
          paste0(paste(vapply(parts, function(z) z$f, ""), collapse = " x "),
                 ": difference of differences")
        } else if (length(parts) == 2L && sum(ks > 2) == 1L) {
          a <- parts[[which(ks > 2)]]; b2 <- parts[[which(ks == 2)]]
          paste0(b2$f, " effect (", m1$levels[[b2$f]][1], " minus ",
                 m1$levels[[b2$f]][2], ") at ", a$f, " = ", lv(a),
                 ", minus its average")
        } else paste0(tm, " (interaction contrast, divided by ", div, ")")
        list(div = div, txt = txt)
      }
      ln_coef_ms <- function() {
        fc <- ln_ok[ln_ok != "(Intercept)" &
                      apply(ln_X[, ln_ok, drop = FALSE], 2, function(z) any(z != 0))]
        Cw <- if (length(fc))
          .c34_pinv(cbind(1, ln_X[, fc, drop = FALSE])) else NULL
        if (!is.null(Cw)) rownames(Cw) <- c("(Intercept)", fc)
        out <- NULL
        rt_tab <- ol_fix_table(fit)
        for (r in seq_len(nrow(rt_tab))) {
          tm <- rt_tab$term[r]
          if (tm == "(Intercept)") next
          el <- rt_tab$estimate[r]; sel <- rt_tab$se[r]
          z <- if (is.na(sel) || sel == 0) NA_real_ else el / sel
          dd <- ln_desc(tm)
          if (!is.null(Cw) && tm %in% rownames(Cw)) {
            w <- Cw[tm, ] / dd$div
            est <- sum(w * ln_ex)
            g <- colSums(w * ln_ex * ln_X[, ln_ok, drop = FALSE])
            se <- sqrt(max(0, drop(t(g) %*% ln_V[ln_ok, ln_ok] %*% g)))
          } else {
            ## covariate columns: ms per raw unit at the covariate mean
            est <- el * ln_scale; se <- sel * ln_scale
          }
          out <- rbind(out, data.frame(term = tm, desc = dd$txt,
                                       estimate = est, se = se,
                                       lo = est - ln_zq * se, hi = est + ln_zq * se,
                                       z = z, p = if (is.na(z)) NA_real_
                                                  else 2 * stats::pnorm(-abs(z)),
                                       stringsAsFactors = FALSE))
        }
        out
      }
    ln_tab_ms <- ln_coef_ms()
    list(g = ln_g, X = ln_X, b = ln_b, V = ln_V, ok = ln_ok, eta = ln_eta,
         v = ln_v, ex = ln_ex, med = ln_med, delta = ln_delta,
         scale = ln_scale, mean_fun = ln_mean, tab_ms = ln_tab_ms)
  }
  ln_tab_ms <- NULL
  if (ln_rt) {
    lnb <- ol_ln_bt(m2$fit_rt, sh$delta)
    ln_g <- lnb$g; ln_X <- lnb$X; ln_eta <- lnb$eta; ln_ex <- lnb$ex
    ln_med <- lnb$med; ln_delta <- lnb$delta; ln_scale <- lnb$scale
    ln_mean <- lnb$mean_fun; ln_tab_ms <- lnb$tab_ms
  }
  ## the table the ms-based report parts read (estimate / se in ms for the
  ## shifted lognormal; the model's own table otherwise)
  rt_tab_rep <- if (ln_rt) rbind(
    data.frame(term = "(Intercept)", estimate = ln_delta + mean(ln_ex),
               se = NA_real_),
    ln_tab_ms[, c("term", "estimate", "se")]) else rt_tab
  rt_unit <- if (fam_rt == "gamma_shift" || ln_rt) "ms" else paste(col_dv, "units")

  ## ------------------- v2: GAUSSIAN COMPANION (RT) -------------------------
  ## A plain gaussian LMM with the SAME (pruned) fixed and random structure
  ## as the primary RT model, fitted on an easily interpreted transformation
  ## of the DV: inverse (1/DV, the "speed" scale; higher = faster) or
  ## log(DV - delta) with the primary model's shift estimate. Motivation
  ## (Marc's observation): the gaussian and the skew-aware analyses differ
  ## little in practice, while the gaussian model is easier to interpret and
  ## has indices the primary family cannot offer (lmerTest type 3 table; a
  ## fit lme_eff_sizes() reads directly). The companion NEVER replaces the
  ## primary model; it is reported in the Robustness section only.
  gc_fit <- NULL
  gc_html <- ""
  gc_txt <- character(0)
  gc_req <- tolower(trimws(as.character(gaussian_companion)))
  if (!(gc_req %in% c("none", "inverse", "log"))) {
    cat(sprintf(paste0("WARNING: gaussian_companion = '%s' not recognized ",
                       "(none/inverse/log); no companion fitted\n"),
                gaussian_companion))
    gc_req <- "none"
  }
  if (gc_req != "none" && identical(fam_rt, "gaussian") && !ln_rt) {
    cat("NOTE: gaussian_companion skipped: the primary RT model is already a\n",
        "     plain gaussian LMM on the DV as-is\n")
    gc_req <- "none"
  }
  if (gc_req != "none") {
    gc_raw <- m1$data[[col_dv]]
    gc_delta <- if (fam_rt == "gamma_shift") sh$delta else if (ln_rt) ln_delta else 0
    if (gc_req == "inverse") {
      if (any(!is.finite(gc_raw)) || any(gc_raw <= 0)) {
        cat(paste0("WARNING (gaussian companion): the DV has non-positive ",
                   "values; the inverse scale is impossible; companion skipped\n"))
        gc_req <- "none"
      } else {
        gc_lab <- paste0("1000/", col_dv,
                         " (speed scale; higher = faster)")
        gc_y <- 1000 / gc_raw
        gc_dig <- 3
      }
    } else {
      if (gc_delta > 0 && any(gc_raw <= gc_delta)) {
        cat(sprintf(paste0("WARNING (gaussian companion): %d trial(s) at or ",
                           "below delta = %g; using plain log(%s) ",
                           "for the companion\n"),
                    sum(gc_raw <= gc_delta), gc_delta, col_dv))
        gc_delta <- 0
      }
      if (any(gc_raw <= 0)) {
        cat(paste0("WARNING (gaussian companion): the DV has non-positive ",
                   "values; the log scale is impossible; companion skipped\n"))
        gc_req <- "none"
      } else {
        gc_lab <- if (gc_delta > 0)
          paste0("log(", col_dv, " - delta = ", ol_num(gc_delta, 1), ")")
        else paste0("log(", col_dv, ")")
        gc_y <- if (gc_delta > 0) log(gc_raw - gc_delta) else log(gc_raw)
        gc_dig <- 3
      }
    }
  }
  if (gc_req != "none") {
    gc_d <- m1$data
    gc_d[[col_dv]] <- gc_y
    ok <- try({
      if (is.finite(fit_timeout_min) && fit_timeout_min > 0)
        setTimeLimit(elapsed = fit_timeout_min * 60, cpu = Inf)
      ## the primary model's formula usually has a HIDDEN transformed
      ## response (.dv_logshift for the lognormal, .dv_shifted for the
      ## gamma): swap the left-hand side for col_dv and keep the fixed +
      ## random structure; every other column the formula mentions
      ## (centered covariates, .rc_ slope products) exists in m1$data
      gc_fml <- stats::formula(m2$fit_rt)
      gc_fml[[2]] <- base::as.symbol(col_dv)
      gc_fit <- lme4::lmer(gc_fml, data = gc_d,
                           control = lme4::lmerControl(calc.derivs = FALSE))
    }, silent = TRUE)
    setTimeLimit()     ## unconditional reset: try() catches without unwinding
    if (inherits(ok, "try-error")) {
      cat("WARNING (gaussian companion): the fit failed: ", ok, "\n")
      gc_fit <- NULL
    } else {
      cat(sprintf("Gaussian companion: the pruned structure was refitted on %s\n",
                  gc_lab))
    }
  }
  if (!is.null(gc_fit)) {
    ## type 3 table via lmerTest, same df rules as the main KR section
    gc_ka <- NULL
    gc_ddf <- if (!kr_forced && nrow(m1$data) > kr_max_n) "Satterthwaite" else "Kenward-Roger"
    if (isTRUE(use_kenward_roger)) {
      ok2 <- try({
        if (!requireNamespace("lmerTest", quietly = TRUE))
          stop("install.packages('lmerTest') for the companion type 3 table")
        if (is.finite(fit_timeout_min) && fit_timeout_min > 0)
          setTimeLimit(elapsed = fit_timeout_min * 60, cpu = Inf)
        gc_lt <- lmerTest::lmer(stats::formula(gc_fit), data = gc_d,
                                start = list(theta = lme4::getME(gc_fit, "theta")))
        gc_ka <- stats::anova(gc_lt, type = 3, ddf = gc_ddf)
      }, silent = TRUE)
      setTimeLimit()
      if (inherits(ok2, "try-error")) {
        cat("WARNING (gaussian companion): the type 3 table failed: ", ok2, "\n")
        gc_ka <- NULL
      }
    }
    ## significance comparison with the primary model (term level; primary
    ## = Wald z, companion = type 3, so the comparison is approximate)
    gc_cmp <- ""
    if (!is.null(gc_ka)) {
      pk <- vapply(seq_len(nrow(rt_tab)), function(r) {
        z <- if (is.na(rt_tab$se[r]) || rt_tab$se[r] == 0) NA else
          rt_tab$estimate[r] / rt_tab$se[r]
        if (is.na(z)) NA_real_ else 2 * stats::pnorm(-abs(z))
      }, 0)
      ## v2: term keys for the comparison must ALSO cover covariate terms
      ## (ol_key_of_term returns NA for them, which made the agreement count
      ## silently drop covariate and factor x covariate terms); a covariate
      ## part keeps its own name, factor parts collapse their contrast
      ## suffixes, so "prime1:freq_c" and the anova row "prime:freq_c" key
      ## to the same term
      gc_key <- function(t) {
        pp <- strsplit(t, ":", fixed = TRUE)[[1]]
        fk <- vapply(pp, function(z) {
          wi <- which(vapply(factors, function(fc) startsWith(z, fc), TRUE))
          if (length(wi) == 0) return(z)
          factors[wi][which.max(nchar(factors[wi]))]
        }, character(1))
        paste(fk, collapse = ":")
      }
      keysp <- vapply(rt_tab$term, gc_key, character(1), USE.NAMES = FALSE)
      pm <- list()
      for (r in seq_along(pk))
        if (is.finite(pk[r]))
          pm[[keysp[r]]] <- min(pm[[keysp[r]]], pk[r], na.rm = TRUE)
      ckeys <- vapply(rownames(gc_ka), gc_key, character(1),
                      USE.NAMES = FALSE)
      gc_agree <- 0L
      gc_mism <- character(0)
      for (i in seq_along(ckeys)) {
        k <- ckeys[i]
        if (is.null(pm[[k]]) || !is.finite(gc_ka[["Pr(>F)"]][i])) next
        s1 <- pm[[k]] < .05
        s2 <- gc_ka[["Pr(>F)"]][i] < .05
        if (identical(s1, s2)) gc_agree <- gc_agree + 1L
        else gc_mism <- c(gc_mism, sprintf(
          "%s: primary Wald p = %s, companion type 3 p = %s",
          k, ol_p_txt(pm[[k]]), ol_p_txt(gc_ka[["Pr(>F)"]][i])))
      }
      gc_cmp <- if (length(gc_mism) == 0)
        paste0("The significance pattern (p < .05) agrees with the primary ",
               "model for all ", gc_agree, " shared term(s).")
      else paste0("The significance pattern (p < .05) agrees for ", gc_agree,
                  " term(s) and DISAGREES for: ",
                  paste(gc_mism, collapse = "; "), ".")
    }
    gc_tab <- ol_fix_table(gc_fit)
    gc_rows <- paste(vapply(seq_len(nrow(gc_tab)), function(r) paste0(
      "<tr><td>", ol_esc(gc_tab$term[r]), "</td><td>",
      ol_num(gc_tab$estimate[r], gc_dig), "</td><td>",
      ol_num(gc_tab$se[r], gc_dig), "</td></tr>"), character(1)),
      collapse = "\n")
    gc_krows <- if (is.null(gc_ka)) "" else paste0(
      "<p><b>type 3 tests (", gc_ddf, " df, lmerTest):</b></p>\n<pre>",
      paste(ol_esc(utils::capture.output(print(gc_ka))), collapse = "\n"),
      "</pre>\n")
    gc_html <- paste0(
      "<h3>Gaussian companion (interpretation aid)</h3>\n",
      "<p>The same (pruned) structure as the primary RT model, refitted as a ",
      "plain gaussian LMM on ", ol_esc(gc_lab),
      ". This is a companion for interpretation, never a replacement: the ",
      "primary model keeps the skew-aware family. ", ol_esc(gc_cmp), "</p>\n",
      "<table>\n<tr><th>term</th><th>estimate</th><th>SE</th></tr>\n",
      gc_rows, "</table>\n", gc_krows,
      "<p class='note'>", if (gc_req == "inverse")
      paste0("Differences are in 1000/", ol_esc(col_dv),
             ": a difference of d corresponds to roughly -d * mean^2 / 1000 ",
             ol_esc(col_dv), " units at a condition mean of mean ",
             ol_esc(col_dv), " units. ") else "",
      "The fit is saved as res$fit_gaussian, so lme_eff_sizes(res$fit_gaussian) ",
      "works on it (gaussian model).</p>\n")
    gc_txt <- c("",
                paste0("Gaussian companion (the pruned structure refitted on ",
                       gc_lab, "):"),
                vapply(seq_len(nrow(gc_tab)), function(r) paste0(
                  "  ", gc_tab$term[r], ": ", ol_num(gc_tab$estimate[r], gc_dig),
                  " (SE ", ol_num(gc_tab$se[r], gc_dig), ")"), character(1)),
                if (!is.null(gc_ka))
                  c(paste0("  Type 3 tests (", gc_ddf, " df, lmerTest):"),
                    utils::capture.output(print(gc_ka))) else
                  "  (no type 3 table: use_kenward_roger = FALSE or lmerTest failed)",
                paste0("  ", gc_cmp),
                paste0("  The fit is saved as res$fit_gaussian ",
                       "(lme_eff_sizes can process it)."))
  }
  ## typical effect sizes: ms-style differences (5-30) only make sense for
  ## DVs on a ms scale (shifted gamma, or a raw DV with an RT-like median);
  ## other continuous DVs (log RT, ratings, proportions) get SD fractions
  typ_rt_eff <- if (identical(typ_rt_sizes, "auto")) {
    med_dv <- stats::median(m1$data[[col_dv]])
    if (fam_rt == "gamma_shift" || (med_dv > 100 && med_dv < 10000)) {
      c(5, 10, 15, 20, 25, 30)
    } else {
      s_ <- round(c(0.05, 0.1, 0.25, 0.5) * stats::sd(m1$data[[col_dv]]), 3)
      cat("NOTE: the DV is not on a ms scale (median ", ol_num(med_dv, 2),
          "); typical effect sizes set to 0.05/0.1/0.25/0.5 x SD of the DV: ",
          paste(s_, collapse = "/"), "\n", sep = "")
      s_
    }
  } else typ_rt_sizes
  typ_rt_dig <- if (identical(typ_rt_sizes, "auto") &&
                    !(fam_rt == "gamma_shift" ||
                      (stats::median(m1$data[[col_dv]]) > 100 &&
                       stats::median(m1$data[[col_dv]]) < 10000))) 3 else 0
  acc_html <- ""
  if (!is.null(m2$fit_acc)) {
    at <- ol_fix_table(m2$fit_acc)
    acc_html <- paste0(
      "<h2>Accuracy</h2><p>A binomial mixed model was fitted to all ",
      format(nrow(d_acc), big.mark = ","), " answered trials. Effects are on the ",
      "log-odds scale; the reader-friendly accuracy results are the ",
      "% correct condition means and the % point differences in the ",
      "post-hoc section (technical.txt has the full coefficient table ",
      "with odds ratios).",
      if (!is.null(m2$acc_start_note)) paste0(" ", ol_esc(m2$acc_start_note)) else "",
      if (!is.null(m2$fallback_acc)) paste0(" <b>The maximal accuracy model could not be fitted; the analysis started from ",
        ol_esc(m2$fallback_acc), ", so p values can be too small.</b>") else "",
      if (!is.null(m2$acc_separation)) paste0(" <b>", ol_esc(m2$acc_separation), "</b>") else "",
      " The random structure was selected with glmmTMB fits (fast); the ",
      if (inherits(m2$fit_acc, "glmmTMB"))
        "final model is the glmmTMB fit, because the lme4::glmer refit failed or gave other standard errors" else
          "final model was refitted with lme4::glmer", ".</p>\n<table>\n<tr><th>term</th><th>estimate</th><th>SE</th><th>95% CI</th><th>p</th></tr>",
      paste(ol_eff_rows_acc(m2$fit_acc, 3, if (exists("lrt_tab")) lrt_tab else NULL,
                            or = FALSE),
            collapse = "\n"), "</table>\n<p class='note'>p-values are likelihood-ratio drop-one tests where available\n(type-3 logic: the term's own contrast columns removed, all other terms kept,\nmodel refitted); the test is term-level, so the contrast rows of one term\nshare it; the test used is shown in parentheses after each p (Wald z as\nfallback). Coefficients are log-odds: positive values mean higher accuracy\nfor the contrast level; the odds-ratio column of the full table is in\ntechnical.txt.</p>")
  } else if (!is.null(m1$acc_skip_reason) && nzchar(m1$acc_skip_reason)) {
    ## the accuracy analysis was explicitly skipped: say so with the reason
    acc_html <- paste0(
      "<h2>Accuracy</h2><p class='note'>No accuracy model was fitted. Reason: ",
      ol_esc(m1$acc_skip_reason), ".</p>")
  }
  ## time-limit note for the html: only shown when the deadline actually bit
  dl_html <- ""
  if (isTRUE(m2$deadline_hit)) {
    dl_html <- paste0(
      "<p class='note'>Time limit: the stage-3 deadline (stage3_deadline_min = ",
      ol_esc(as.character(stage3_deadline_min)), " min) was reached during this ",
      "run. Fits that were already running completed; fits that had not started ",
      "(pruning refits, the accuracy model or the zero-correlation variants) ",
      "were skipped and are marked as such in the tables above. Re-run with a ",
      "larger stage3_deadline_min to complete them (use_checkpoints = ",
      "TRUE saves and reuses finished fits).</p>")
  }
  
  ## checkpoint-reuse note for the html: shown whenever any fit or pruning
  ## result came from the checkpoint file of a previous run instead of being
  ## refitted in this run (a report-only re-run is indistinguishable from a
  ## fresh analysis without this line)
  ck_html <- ""
  if (sum(m2$checkpoint_reused) > 0) {
    ck_html <- paste0(
      "<p class='note'>Checkpoint reuse: the models in this report were not ",
      "all fitted in this run: ", m2$checkpoint_reused[["batch"]],
      " model fit(s) and ", m2$checkpoint_reused[["prune"]],
      " pruning result(s) were loaded from the checkpoint file of a previous ",
      "run on this dataset (identical data, design and program version), so ",
      "the estimates come from that earlier run and only the reports were ",
      "regenerated. Delete or rename the checkpoint file (see technical.txt) ",
      "to force a complete refit from scratch.</p>")
  }

  ## Wald z tests for the accuracy model (shown at the end of the report,
  ## after the LRT p-values in the main table)
  acc_wald_html <- ""
  if (!is.null(m2$fit_acc)) {
    wrows <- character(0)
    for (r in seq_len(nrow(at))) {
      z <- if (is.na(at$se[r]) || at$se[r] == 0) NA else at$estimate[r] / at$se[r]
      p <- if (is.na(z)) NA else 2 * stats::pnorm(-abs(z))
      wrows <- c(wrows, paste0(
        "<tr><td>", ol_esc(at$term[r]), "</td><td>", ol_num(at$estimate[r], 3),
        "</td><td>", ol_num(at$se[r], 3), "</td><td>",
        if (is.na(z)) "NA" else ol_num(z, 2), "</td><td>", ol_p_txt(p),
        "</td></tr>"))
    }
    acc_wald_html <- paste0(
      "<h2>Accuracy: Wald tests</h2>\n<table>\n<tr><th>term</th><th>estimate</th><th>SE</th><th>z</th><th>p (Wald)</th></tr>",
      paste(wrows, collapse = "\n"), "</table>\n<p class='note'>Wald z tests (estimate / SE) without df correction, shown\nfor completeness next to the likelihood-ratio p-values in the main accuracy\ntable; treat them as approximate.</p>")
  }
  
  ## ------------------------- typical effect sizes: sensitivity ---------------
  ## power to detect a HYPOTHETICAL effect of typical sizes (settings
  ## typ_rt_sizes / typ_acc_sizes), using the SEs of the two main effects from
  ## the fitted models. Still a sensitivity analysis of the data at hand.
  ## v2: rt_tab_rep = the ms table for the shifted lognormal (delta-
  ## method SEs of the ms effects), the model table otherwise
  se_rt_f <- vapply(factors, function(fc) ol_se_of_factor(rt_tab_rep, fc), 1)
  names(se_rt_f) <- factors
  se_rt_ints <- vapply(ol_int_orders, function(o) ol_se_of_interaction(rt_tab_rep, o), 1)
  ## covariate columns: power for an association of s DV units per 1 SD of
  ## the covariate (effect per unit = s / SD, SE = the covariate's SE)
  se_cov_rt <- if (length(m1$cov_c))
    vapply(m1$cov_c, function(cc)
      if (cc %in% rt_tab_rep$term) rt_tab_rep$se[rt_tab_rep$term == cc] else NA_real_, 1) else numeric(0)
  names(se_cov_rt) <- m1$covariates
  ## factor x covariate interaction columns: power for a slope DIFFERENCE of
  ## s DV units per 1 SD of the covariate (assumed half a main effect), using
  ## the largest SE among that covariate's interaction terms
  se_covint_rt <- if (length(m1$cov_c))
    stats::setNames(vapply(m1$cov_c, function(cc) ol_se_of_cov_int(rt_tab_rep, cc), 1),
                    paste0("factor x ", m1$covariates)) else numeric(0)
  se_rt_all <- c(se_rt_f, stats::setNames(se_rt_ints, ol_int_names), se_cov_rt,
                 se_covint_rt)
  cov_frac_rt <- if (length(m1$cov_sds))
    vapply(m1$cov_sds, function(s) if (is.na(s) || s == 0) NA_real_ else 1 / s, 1) else numeric(0)
  rt_typ_html <- paste0(
    "<h3>Power for typical effect sizes (RT)</h3>\n<table>\n<tr><th>difference</th>",
    paste(vapply(c(factors, ol_int_names, m1$covariates, names(se_covint_rt)), function(nm)
      paste0("<th>power (", ol_esc(nm), ")</th>"), character(1)), collapse = ""),
    "</tr>",
    paste(ol_typ_rows(typ_rt_eff, se_rt_all,
                      c(rep(1, length(factors)), ol_eff_frac(ol_int_orders),
                        cov_frac_rt, cov_frac_rt / 2),
                      rt_unit, digits = typ_rt_dig),
          collapse = "\n"),
    "</table>\n<p class='note'>Same sensitivity logic as above, but for hypothetical raw\ndifferences of ", paste(ol_num(typ_rt_eff, typ_rt_dig), collapse = "/"), " ", rt_unit,
    ". Each factor column uses that factor's largest main-effect contrast SE\nin the fitted RT model (conservative for factors with more than two\nlevels); each interaction column uses the largest interaction SE of that\norder and assumes an interaction effect HALF the size of the order below\nit (a 2-way interaction = half a main effect, a 3-way (second-order)\ninteraction = half a 2-way, and so on). Covariate columns give the power\nfor an association of that many ", rt_unit, " per 1 SD increase of the\ncovariate; factor x covariate interaction columns give the power for a\nslope difference of that many ", rt_unit, " per 1 SD (assumed half a\nmain effect).</p>")
  acc_typ_html <- ""
  if (!is.null(m2$fit_acc)) {
    se_acc_f <- vapply(factors, function(fc) ol_se_of_factor(at, fc), 1)
    names(se_acc_f) <- factors
    se_acc_ints <- vapply(ol_int_orders, function(o) ol_se_of_interaction(at, o), 1)
    se_cov_acc <- if (length(m1$cov_c))
      vapply(m1$cov_c, function(cc)
        if (cc %in% at$term) at$se[at$term == cc] else NA_real_, 1) else numeric(0)
    names(se_cov_acc) <- m1$covariates
    se_covint_acc <- if (length(m1$cov_c))
      stats::setNames(vapply(m1$cov_c, function(cc) ol_se_of_cov_int(at, cc), 1),
                      paste0("factor x ", m1$covariates)) else numeric(0)
    se_acc_all <- c(se_acc_f, stats::setNames(se_acc_ints, ol_int_names), se_cov_acc,
                    se_covint_acc)
    acc_fracs <- c(rep(1, length(factors)), ol_eff_frac(ol_int_orders),
                   cov_frac_rt, cov_frac_rt / 2)
    ## a "X% difference" = one condition at the observed overall % correct, the
    ## other X percentage points LOWER: going up is impossible near ceiling,
    ## so the difference is taken downward; converted to the log-odds scale
    p0 <- mean(d_acc$.acc)
    acc_sizes_lo <- vapply(typ_acc_sizes, function(x)
      ol_logit(p0) - ol_logit(pmax(p0 - x / 100, 0.02)), NA_real_)
    acc_typ_rows <- character(0)
    for (i in seq_along(typ_acc_sizes)) {
      cells <- character(0)
      for (j in seq_along(se_acc_all)) {
        eff <- acc_sizes_lo[i] * acc_fracs[j]
        pw <- ol_power_of(eff, se_acc_all[j])
        cells <- c(cells, if (is.na(pw)) "NA" else sprintf("%.0f%%", 100 * pw))
      }
      acc_typ_rows <- c(acc_typ_rows, paste0(
        "<tr><td>", ol_num(typ_acc_sizes[i], 0), " %</td><td>",
        paste(cells, collapse = "</td><td>"), "</td></tr>"))
    }
    acc_typ_html <- paste0(
      "<h3>Power for typical accuracy differences</h3>\n<table>\n<tr><th>difference</th>",
      paste(vapply(c(factors, ol_int_names, m1$covariates, names(se_covint_acc)), function(nm)
        paste0("<th>power (", ol_esc(nm), ")</th>"), character(1)), collapse = ""),
      "</tr>", paste(acc_typ_rows, collapse = "\n"), "</table>\n<p class='note'>Same sensitivity logic, for hypothetical differences of ",
      paste(ol_num(typ_acc_sizes, 0), collapse = "/"),
      " percentage points in % correct: one condition at the observed overall\naccuracy of ", ol_num(100 * p0, 1), "% and the other X points lower (a higher\ncondition would be impossible this close to ceiling). Each factor column\nuses that factor's largest main-effect contrast SE in the fitted accuracy\nmodel; each interaction column uses the largest interaction SE of that\norder and assumes an interaction effect HALF the size of the order below\nit (a 2-way interaction = half a main effect, a 3-way (second-order)\ninteraction = half a 2-way, and so on). Covariate columns give the power\nfor a change of that many percentage points per 1 SD increase of the\ncovariate; factor x covariate interaction columns give the power for a\nslope difference of that many percentage points per 1 SD (assumed half a\nmain effect).</p>")
  }
  
  ## ------------------------- summary for the manuscript ------------------------
  ## a ready-to-adapt Methods/Results narrative of the analysis as run, in the
  ## order the steps were taken, with the actual numbers and the R packages
  fml_rt_txt <- paste(deparse(stats::formula(m2$fit_rt), width.cutoff = 500L), collapse = " ")
  fml_acc_txt <- if (is.null(m2$fit_acc)) "" else
    paste(deparse(stats::formula(m2$fit_acc), width.cutoff = 500L), collapse = " ")
  ## one-line R calls readers can copy into their manuscript: function +
  ## formula + family in a single line, exactly as the fits were run (dat is
  ## the modeled data frame, i.e. res$m1$data: covariates centered as _c
  ## columns and, for gamma_shift, .dv_shifted = DV - delta)
  call_rt_txt <- if (ln_rt)
    paste0("lme4::lmer(", fml_rt_txt, ", data = dat, REML = FALSE)  ",
           "# dat$.dv_logshift = log(dat$", col_dv, " - ", ol_num(sh$delta, 1), ")")
  else if (fam_rt == "gamma_shift")
    paste0("glmmTMB::glmmTMB(", fml_rt_txt,
           ", data = dat, family = Gamma(link = \"identity\"))")
  else
    paste0("lme4::lmer(", fml_rt_txt, ", data = dat, REML = FALSE)")
  call_acc_txt <- if (is.null(m2$fit_acc)) "" else
    paste0("lme4::glmer(", fml_acc_txt,
           ", data = dat, family = binomial, nAGQ = 1)")
  call_note_txt <- paste0(
    "dat is the modeled data frame (res$m1$data) after preprocessing: ",
    "covariates mean-centered as _c columns",
    if (fam_rt == "gamma_shift")
      paste0("; for the shifted gamma model the DV column is .dv_shifted = ",
             col_dv, " - ", ol_num(sh$delta, 1), " ms")
    else if (ln_rt)
      paste0("; for the shifted lognormal model the DV column is ",
             ".dv_logshift = log(", col_dv, " - ", ol_num(sh$delta, 1), ")") else "",
    ". Optimizer/control settings are in the reproduction settings.")
  
  ## numbers for the narrative (all from objects already in the session)
  n_ans_ms <- if (is.null(d_acc)) nrow(m1$data) else nrow(d_acc)
  n_corr_ms <- if (is.null(d_acc)) nrow(m1$data) else sum(d_acc$.acc, na.rm = TRUE)
  n_excl_ms <- n_corr_ms - nrow(m1$data)
  dv_skew <- mean((m1$data[[col_dv]] - mean(m1$data[[col_dv]]))^3) /
    stats::sd(m1$data[[col_dv]])^3
  zq_ms <- stats::qnorm(0.975)
  sig_rt <- rt_tab$term[rt_tab$term != "(Intercept)" & !is.na(rt_tab$se) &
                          rt_tab$se > 0 & abs(rt_tab$estimate / rt_tab$se) >= zq_ms]
  ## per-step exclusion numbers for the manuscript sentence, from the
  ## module-1 flow counters. The OLD text wrongly lumped every exclusion
  ## (missing DVs + range + incorrect + boxplot) into "removed by the
  ## plausible range" (e.g. claiming 164 of 4641 = 3.5% for the range when
  ## the range actually removed 0). Each step now carries its own count.
  fl <- m1$flow
  if (is.null(fl)) fl <- list(n_raw = n_ans_ms, n_rm_missing = 0L,
                              n_miss_err = 0L, n_rm_cov = 0L,
                              n_rm_rng = n_excl_ms, n_rm_err = 0L,
                              n_out = 0L, n_kept = nrow(m1$data))
  rng_ms <- paste0(
    " Of the ", fl$n_raw, " rows read, ", fl$n_rm_missing,
    " had no numeric ", col_dv, " (", fl$n_miss_err, " of them error trials)",
    if (fl$n_rm_cov > 0) paste0(", ", fl$n_rm_cov, " had a missing covariate value") else "",
    if (!is.na(dv_min) || !is.na(dv_max))
      paste0("; ", fl$n_rm_rng, " fell outside the plausible range [",
             if (is.na(dv_min)) "no limit" else ol_num(dv_min, 0), ", ",
             if (is.na(dv_max)) "no limit" else ol_num(dv_max, 0), " ms]")
    else "",
    if (fl$n_rm_err > 0)
      paste0("; ", fl$n_rm_err, " incorrect trial(s) were removed (keep_correct)")
    else "",
    paste0("; and ", fl$n_out, " outlier", if (fl$n_out == 1) "" else "s",
           " (", sprintf("%.1f", 100 * fl$n_out / max(fl$n_kept + fl$n_out, 1)),
           "%) were removed by the trimming described above",
           ". This left ", fl$n_kept, " trial(s) for the ", col_dv,
           " analysis (", sprintf("%.1f", 100 * fl$n_kept / max(fl$n_raw, 1)),
           "% of the rows read)."))
  ## ------------------------- standardized effect sizes -------------------------
  ## R2 (and r = sqrt(R2), signed for single-column terms) per fixed effect of
  ## the PRUNED (primary) model, regression-style: the numerator is the
  ## variance of the effect's fixed-part prediction across the modelled rows
  ## (for covariates this is the familiar standardized beta: |b| x SD over
  ## the total SD); two denominators: (1) the TOTAL variance of the DV and
  ## (2) the WITHIN-participants total, i.e. all components that vary inside
  ## a person (participant slope variances, item variances, residual; the
  ## total minus the by-participant intercept variance). The within columns
  ## give within-participant effects the size they have inside the person,
  ## undiluted by the between-participant intercept variance they never
  ## compete with; purely between-participant terms get n/a because the
  ## within denominator has no subject-level meaning for them. This avoids
  ## the partial-eta-squared mistake of relating an effect only to its own
  ## residual. Random slopes enter the pools as tau^2 * var(x) (the
  ## variance they induce in the DV, the same scaling as the fixed
  ## effects), intercepts as tau^2 (Brysbaert & Debeer, 2025). Two denominator variants for the non-gaussian families:
  ## model-implied (from the fitted model) and observed (variance of the
  ## modelled DV); both are tabulated in technical.txt and large
  ## discrepancies are flagged. Accuracy follows Nakagawa, Johnson &
  ## Schielzeth (2017): link-scale fixed and random variances over the
  ## logistic distribution variance pi^2/3 (latent logit scale; v2, was p(1-p) in v1).
  ol_std_b <- function(fit) {
    b <- lme4::fixef(fit); if (is.list(b)) b <- b$cond; b
  }
  ol_std_phi <- function(fit) {
    ## Gamma(identity) dispersion phi, Var(y | random) = phi x mu^2; the
    ## parameter sits on the log scale in the TMB object; fallbacks because
    ## the extraction route differs across glmmTMB versions
    try_num <- function(expr) tryCatch(expr, error = function(e) NA_real_)
    cand <- c(
      try_num({ p <- fit$fit$par
                dn <- grep("^disp", names(p), value = TRUE)
                if (length(dn) == 1) exp(p[dn]) else NA_real_ }),
      try_num(stats::sigma(fit)^2),
      try_num(stats::sigma(fit)))
    cand <- cand[!is.na(cand) & cand > 1e-8 & cand < 100]
    if (length(cand)) cand[1] else NA_real_
  }
  ## gamma SHAPE k of the final (pruned) RT model. For
  ## Gamma(identity), Var(y | random) = phi x mu^2 and the matching
  ## gamma variance is mu^2 / k, so k = 1/phi. k is a scale-free
  ## dispersion index: SD/mean = 1/sqrt(k), skewness = 2/sqrt(k)
  gam_k <- NA_real_; gam_phi <- NA_real_; gam_mu <- NA_real_
  if (fam_rt == "gamma_shift" && !is.null(m2$fit_rt)) {
    gam_phi <- ol_std_phi(m2$fit_rt)
    if (!is.na(gam_phi) && gam_phi > 0) gam_k <- 1 / gam_phi
    ## mu of the gamma component = the model INTERCEPT on the
    ## identity link (with sum contrasts: the grand mean of the SHIFTED
    ## DV); the modelled grand mean RT is delta + mu
    fx <- lme4::fixef(m2$fit_rt)
    if (is.list(fx)) fx <- fx$cond
    if (length(fx) > 0 && !is.na(fx[["(Intercept)"]]))
      gam_mu <- fx[["(Intercept)"]]
  }
  gam_ms <- if (!is.na(gam_k) && gam_k > 0)
    paste0("The gamma shape parameter of the final model was k = ",
           ol_num(gam_k, 1), " (dispersion phi = ", ol_num(gam_phi, 3),
           "): the standard deviation of the RT distribution grows as ",
           "1/sqrt(k) = ", ol_num(1 / sqrt(gam_k), 2),
           " times the mean and its skewness is 2/sqrt(k) = ",
           ol_num(2 / sqrt(gam_k), 2), ".",
           if (!is.na(gam_mu))
             paste0(" The gamma component itself had mean mu = ",
                    ol_num(gam_mu, 1), " ms (the model intercept of the ",
                    "shifted DV), so the three distribution parameters ",
                    "were delta = ", ol_num(sh$delta, 1), ", k = ",
                    ol_num(gam_k, 1), " and mu = ", ol_num(gam_mu, 1),
                    ", giving a modelled grand mean of delta + mu = ",
                    ol_num(sh$delta + gam_mu, 1), " ms.")
           else "")
  else ""
  if (nzchar(gam_ms)) cat("[report] gamma shape of the final RT model: k =",
                          ol_num(gam_k, 1), "(phi =", ol_num(gam_phi, 3),
                          "); SD/mean = 1/sqrt(k) =",
                          ol_num(1 / sqrt(gam_k), 2),
                          ", skewness = 2/sqrt(k) =",
                          ol_num(2 / sqrt(gam_k), 2),
                          if (!is.na(gam_mu))
                            paste0("; mu = ", ol_num(gam_mu, 1),
                                   " ms, modelled grand mean delta + mu = ",
                                   ol_num(sh$delta + gam_mu, 1), " ms")
                          else "", "\n")
  ol_std_txt <- function(x) {
    ## fixed 4-decimal precision for the R2 values (and r in technical.txt);
    ## leading zero stripped for compactness (.0239, not 0.0239)
    if (is.na(x)) return("n/a")
    sub("^(-?)0\\.", "\\1.", sprintf("%.4f", x))
  }
  ol_std_key <- function(t) {
    ## coefficient name (e.g. Repetition1:Case1, prime1:freq_c) -> term label
    ## (Repetition:Case, prime:freq_c), longest factor-name match per part;
    ## covariate column names pass through unchanged
    if (t == "(Intercept)") return("(Intercept)")
    p <- strsplit(t, ":", fixed = TRUE)[[1]]
    fk <- vapply(p, function(pp) {
      wi <- which(vapply(factors, function(fc) startsWith(pp, fc), TRUE))
      if (length(wi) == 0) return(pp)
      factors[wi][which.max(nchar(factors[wi]))]
    }, character(1))
    paste(fk, collapse = ":")
  }
  ## v2: the older (pre-v2) computation, kept ONLY for the shifted-gamma family
  ## (lme_eff_sizes 2.0 does not support shifted-gamma models, so there is
  ## no counterpart to contradict; a NOTE in the report says so)
  ol_std_eff_legacy <- function(fit, fam, d, dv_col, part_col) {
    b <- ol_std_b(fit)
    V <- stats::vcov(fit); if (is.list(V)) V <- V$cond
    tf <- stats::terms(stats::as.formula(paste0("~", fixed_str)))
    X <- stats::model.matrix(tf, d)
    cX <- colnames(X)
    asg <- attr(X, "assign")
    tnm <- attr(tf, "term.labels")
    bb <- b[cX]
    okc <- cX[!is.na(bb) & cX %in% colnames(V)]
    if (length(okc) < length(cX))
      cat(paste0("NOTE: standardized effect sizes use the estimable columns only (unestimable: ",
                 paste(setdiff(cX, okc), collapse = ", "), ")\n"))
    non_int <- setdiff(okc, "(Intercept)")
    ## per-term variance of the fixed-part prediction component, weighted by
    ## the observed design distribution across the modelled rows
    eff_var <- vapply(seq_along(tnm), function(j) {
      cols <- cX[asg == j & cX %in% non_int]
      if (!length(cols)) return(NA_real_)
      stats::var(as.vector(X[, cols, drop = FALSE] %*% b[cols]))
    }, 0)
    ncols_t <- vapply(seq_along(tnm), function(j)
      sum(asg == j & cX %in% non_int), 1L)
    slope_t <- vapply(seq_along(tnm), function(j) {
      cols <- cX[asg == j & cX %in% non_int]
      if (length(cols) == 1) b[cols] else NA_real_
    }, 0)
    ## total fixed-part variance (covariances between components allowed)
    fix_var <- if (length(non_int))
      stats::var(as.vector(X[, non_int, drop = FALSE] %*% b[non_int])) else 0
    eta_g <- sum(colMeans(X[, okc, drop = FALSE]) * b[okc])
    vtab <- ol_vc_table(fit)
    vtab$grp <- sub("\\.[0-9]+$", "", vtab$grp)
    ## exclude the residual row. Two reasons: (1) in lme4 1.1-x the residual
    ## row has var1 "(Intercept)", so filtering on var1 never removed it and
    ## sigma^2 entered the random pool AND the distribution pool
    ## (double-counted, inflating every denominator); (2) in lme4 2.x the
    ## residual row has var1 NA, so `var1 != "Residual"` evaluates to NA and
    ## logical subsetting inserts an all-NA phantom row, making rand_var /
    ## p_int_var NA and every standardized effect size n/a. Filtering on grp
    ## (never NA) is clean in both versions
    vr <- vtab[is.na(vtab$var2) & vtab$grp != "Residual", ]
    ## defensive: for VARIANCE rows (var2 NA by the filter) the variance is
    ## sdcor^2 by definition; built from sdcor, the column the
    ## pruning/pinning code already trusts, rather than from the vcov
    ## column (also correct for the glmmTMB branch, whose sdcor = sdv)
    vr$vcov <- vr$sdcor^2
    ## fail loudly, never silently n/a: NA variance components make every
    ## standardized effect size n/a; report the offending rows so the
    ## cause can be traced (fit class + grp/var1 of the NA entries)
    if (nrow(vr) && anyNA(vr$vcov)) {
      bad <- vr[is.na(vr$vcov), ]
      cat(paste0("WARNING (effect sizes): the fitted model (class ",
                 class(fit)[1], ") has NA variance component(s): ",
                 paste(paste0(bad$grp, "/", bad$var1), collapse = ", "),
                 "; all standardized effect sizes will be n/a. ",
                 "Please report this message.\n"))
    }
    ## v2: design-variance multipliers for random slopes. In the variance
    ## decomposition of Brysbaert & Debeer (2025) a random slope on predictor
    ## x contributes tau^2 * var(x) to the total variance (what the slope
    ## induces in the DV), not tau^2 (the variance of the slope COEFFICIENT;
    ## up to 4x too large for a +-0.5 coded two-level factor, whose design
    ## variance is .25). Multiplies the same way as the fixed effects
    ## (beta^2 * var(x)) and the intercepts (tau^2 * 1), so all pools are
    ## on one scale; matches lme_eff_sizes(). The multiplier is the
    ## population variance of the design variable over the modelled rows
    vfun <- function(x) {
      x <- as.numeric(x)
      stats::var(x) * (length(x) - 1) / length(x)
    }
    slope_mult <- vapply(seq_len(nrow(vr)), function(r) {
      k <- vr$var1[r]
      if (identical(k, "(Intercept)")) return(1)
      if (k %in% cX) return(vfun(X[, k]))
      if (!is.null(d[[k]])) return(vfun(d[[k]]))
      NA_real_
    }, 0)
    miss <- is.na(slope_mult)
    if (any(miss)) {
      slope_mult[miss] <- 1
      cat(paste0("NOTE (effect sizes): the design variable of random ",
                 "term(s) ",
                 paste(unique(vr$var1[miss]), collapse = ", "),
                 " was not found in the model matrix or the data; their ",
                 "contribution is tau^2 (multiplier 1)\n"))
    }
    vr$mult <- slope_mult
    rand_var <- sum(vr$vcov * vr$mult)
    p_int_var <- sum(vr$vcov[vr$grp == part_col & vr$var1 == "(Intercept)"])
    dist_var <- switch(fam,
                       gaussian = stats::sigma(fit)^2,
                       ## v2: the logistic distribution variance on the
                       ## latent (logit) scale, Nakagawa et al. (2017); the
                       ## fixed and random variances are on that scale too
                       binomial = pi^2 / 3,
                       gamma_shift = { phi <- ol_std_phi(fit)
                                       if (is.na(phi)) NA_real_ else phi * eta_g^2 },
                       NA_real_)
    ## the observed total must be on the MODEL's scale: for the shifted
    ## lognormal the gaussian LMM is fitted to log(RT - delta), but dv_col
    ## is the raw RT column, so the check compared 0.11 (log scale) with
    ## 28535 (ms^2) and always warned. Take the response the model was
    ## actually fitted to.
    y_fit <- if (fam == "gaussian")
      tryCatch(lme4::getME(fit, "y"), error = function(e) NULL) else NULL
    obs_tot <- if (!is.null(y_fit) && length(y_fit) > 1)
      stats::var(as.numeric(y_fit)) else stats::var(d[[dv_col]])
    tab <- data.frame(term = tnm, eff_var = eff_var,
                      ncols = ncols_t, slope = slope_t,
                      stringsAsFactors = FALSE)
    tab$within <- vapply(tab$term, function(tm) {
      parts <- strsplit(tm, ":", fixed = TRUE)[[1]]
      any(vapply(parts, function(p)
        if (p %in% factors) isTRUE(m1$within_p[[p]]) else TRUE, TRUE))
    }, TRUE)
    div <- function(num, den) if (is.na(den) || den <= 0) NA_real_ else num / den
    tot_imp <- fix_var + rand_var + dist_var
    ## within-participants denominators (v2): subtract BOTH the
    ## by-participant intercept variance AND the fixed-part variance of
    ## purely between-participant terms (a between-person effect varies
    ## across persons, not inside them, so within-participant effects do
    ## not compete with it); covariances between fixed components are
    ## ignored in that split (noted in the report)
    bfix_var <- if (nrow(tab)) sum(tab$eff_var[!tab$within], na.rm = TRUE) else 0
    wi_imp <- tot_imp - p_int_var - bfix_var
    ## trial-level columns (denominators include the observation-level /
    ## distribution variance: the effect size of a single trial)
    tab$r2_tot <- div(tab$eff_var, tot_imp)
    tab$r2_wi <- ifelse(tab$within, div(tab$eff_var, wi_imp), NA_real_)
    ## ------------- Coefficients 3 and 4: shared engine (c34) -----------------
    ## v2: C3 and C4 come from the SHARED C3/C4 ENGINE (the identical
    ## block at the top of this file and of lme_eff_sizes.R), so both
    ## programs give the same numbers. C4 is the population partial eta^2
    ## of the combined by-participants and by-items analysis: the term's
    ## effect variance against the sum of its F1 and F2 error terms (own
    ## participant slopes; own item slopes for parts that vary within
    ## items, the item level variance for parts that are between items),
    ## plus the trial noise the design keeps in the participants' cell
    ## means. Full covariance matrices; other fixed effects never enter
    ## (those constant within items or participants are added back to that
    ## level's variance), so C3/C4 do not depend on which other factors
    ## are in the model. Eligibility: C3 for every factor term with >= 5
    ## participants; C4 for factor terms that vary within participants
    ## (not mixed within x between), with the participant slopes AND the
    ## item random effects their error strata need (a pruned slope gives
    ## n/a, never an inflated value), and >= 5 participants with >= 2 cells.
    ## Covariate terms: n/a (no factor cells). NO LATENT ESTIMATES.
    tab$mixed_int <- vapply(tab$term, function(tm) {
      parts <- strsplit(tm, ":", fixed = TRUE)[[1]]
      if (length(parts) < 2L) return(FALSE)
      any(vapply(parts, function(p)
        if (p %in% factors) !isTRUE(m1$within_p[[p]]) else FALSE, TRUE))
    }, TRUE)
    tab$r2_tot_p <- rep(NA_real_, nrow(tab))
    tab$r2_wi_p <- rep(NA_real_, nrow(tab))
    tab$r2_wi_p100 <- rep(NA_real_, nrow(tab))
    tab$reliab <- rep(NA_real_, nrow(tab))
    tab$c4_why <- rep("", nrow(tab))
    tab$es_dbg <- rep("", nrow(tab))
    tab$c4_part <- rep("", nrow(tab))
    re_g <- tryCatch(.c34_re_from_fit(fit, X, d), error = function(e) {
      cat("WARNING (effect sizes): the random-effect structure could not ",
          "be read for C3/C4 (", conditionMessage(e), "); C3/C4 are n/a\n",
          sep = "")
      NULL
    })
    if (!is.null(re_g) && any(vapply(re_g, function(G) length(G$f) != nrow(X),
                                     TRUE))) {
      cat("WARNING (effect sizes): grouping factors do not line up with the ",
          "modelled rows; C3/C4 are n/a\n")
      re_g <- NULL
    }
    if (!is.null(re_g) && !(part_col %in% names(re_g))) {
      cat("NOTE (effect sizes): no random effects for '", part_col,
          "'; C3/C4 are n/a\n", sep = "")
      re_g <- NULL
    }
    bb_e <- b[cX]
    names(bb_e) <- cX
    fam_fitv <- if (fam == "gaussian") NULL else
      as.numeric(suppressWarnings(stats::fitted(fit)))
    gam_phiv <- if (fam == "gamma_shift") ol_std_phi(fit) else NA_real_
    ## per-trial noise at a cell mean m, on the scale of the model:
    ## sigma^2 (gaussian), phi * m^2 (shifted gamma, identity link),
    ## 1 / (m (1 - m)) (binomial: the noise of a proportion on the LOGIT
    ## scale, delta method; the scale of the fixed and random effects)
    noise_fun <- switch(fam,
      gaussian = function(m) rep(dist_var, length(m)),
      gamma_shift = function(m) gam_phiv * m * m,
      binomial = function(m) 1 / pmax(m * (1 - m), 1e-6),
      function(m) rep(NA_real_, length(m)))
    tcols <- lapply(seq_along(tnm), function(j) cX[asg == j & cX %in% non_int])
    names(tcols) <- tnm
    toks <- lapply(tnm, function(t) strsplit(t, ":", fixed = TRUE)[[1]])
    cols_of <- function(W) {
      k <- which(vapply(toks, function(tt) setequal(tt, W), TRUE))
      if (length(k) != 1L) NULL else tcols[[k]]
    }
    mterms_of <- function(T)
      tnm[vapply(toks, function(tt) all(tt %in% T) && !setequal(tt, T), TRUE)]
    margins_of <- function(T) unique(unlist(tcols[mterms_of(T)]))
    varies_in <- function(v, g) {
      x <- d[[v]]
      fg <- re_g[[g]]$f
      if (is.null(x) || length(x) != length(fg)) return(TRUE)
      !all(vapply(split(as.character(x), fg, drop = TRUE),
                  function(z) length(unique(z)) == 1L, TRUE))
    }
    allrows <- rep(TRUE, nrow(X))
    for (j in seq_len(nrow(tab))) {
      if (is.null(re_g)) break
      T <- toks[[j]]
      cols <- tcols[[j]]
      if (!length(cols)) next
      if (!all(T %in% factors)) {
        tab$c4_why[j] <- "covariate term (no factor cells)"
        next
      }
      strata <- list(); need_ok <- TRUE; why <- character(0)
      part_why <- character(0)
      for (g in names(re_g)) {
        vw <- vapply(T, varies_in, TRUE, g = g)
        W <- T[vw]
        wc <- if (length(W)) cols_of(W) else character(0)
        if (is.null(wc)) { need_ok <- FALSE; next }
        strata[[g]] <- list(wcols = wc,
                            wmargins = if (length(W)) margins_of(W) else character(0))
        if (g != part_col) {
          need <- .c34_needed(T, vw, cols_of)
          hs <- .c34_has_status(re_g[[g]], need)
          if (hs == "part")
            part_why <- c(part_why, paste0("by-", g, " slope for ",
                                           paste(W, collapse = ":")))
          if (hs == "none") {
            need_ok <- FALSE
            why <- c(why, if (identical(need, "(Intercept)"))
              paste0("no by-", g, " random intercept") else
              paste0("no by-", g, " random slope for ", paste(W, collapse = ":")))
          }
        }
      }
      skip <- c(tnm[j], mterms_of(T))
      ab <- lapply(names(re_g), function(g)
        .c34_addback(X, bb_e, tcols, skip, re_g[[g]]$f, allrows))
      names(ab) <- names(re_g)
      res <- tryCatch(.c34_term(X, bb_e, cols, margins_of(T), allrows, re_g,
                                part_col, fam_fitv, noise_fun, ab, strata),
                      error = function(e) {
                        cat("WARNING (effect sizes): C3/C4 failed for ",
                            tab$term[j], ": ", conditionMessage(e), "\n",
                            sep = "")
                        NULL
                      })
      if (is.null(res)) next
      cf <- .c34_coefs(res, part_col)
      if (res$n_present >= 5L) tab$r2_tot_p[j] <- cf$R2_3
      if (!tab$within[j]) next
      if (tab$mixed_int[j]) {
        tab$c4_why[j] <- "mixed within x between-participants interaction"
        next
      }
      hp <- .c34_has_status(re_g[[part_col]], cols)
      if (hp == "none") {
        tab$c4_why[j] <- paste0("no by-", part_col, " random slope")
        next
      }
      if (hp == "part")
        part_why <- c(part_why, paste0("by-", part_col, " slope"))
      if (!need_ok) {
        tab$c4_why[j] <- paste(c(why, if (!length(why))
          "an error stratum could not be formed"), collapse = "; ")
        next
      }
      if (res$n_multi < 5L) {
        tab$c4_why[j] <- "fewer than 5 participants with >= 2 cells"
        next
      }
      tab$r2_wi_p[j] <- cf$R2_4
      tab$reliab[j] <- cf$reliability
      if (length(part_why))
        tab$c4_part[j] <- paste(part_why, collapse = ", ")
      sat <- all(is.finite(res$cell_tot)) && min(res$cell_tot) >= 1600 &&
        min(res$trials, na.rm = TRUE) >= 20
      if (sat) tab$r2_wi_p100[j] <- cf$R2_100
      tab$es_dbg[j] <- sprintf(
          "term=%s K=%d e=%.6g P4=%s P3=%s K4=%.6g K3=%.6g",
          tab$term[j], res$K, res$e,
          paste(sprintf("%s:%.4g(%s)", names(res$P4), res$P4, res$ptype),
                collapse = ","),
          paste(sprintf("%s:%.4g", names(res$P3), res$P3), collapse = ","),
          res$K4, res$K3)
      if (getOption("ol_debug_std", FALSE))
        cat(paste0("std debug: ", tab$es_dbg[j], "\n"))
    }
    tab$r2_tot_obs <- div(tab$eff_var, obs_tot)
    tab$r2_wi_obs <- ifelse(tab$within, div(tab$eff_var, obs_tot - p_int_var - bfix_var), NA_real_)
    ## coding-dependence note: with interactions present, the coded
    ## (simple-effect) components differ from the coding-invariant
    ## ANOVA components unless unordered factors use contr.sum
    ## v2: judged from the factors' OWN contrasts (the program sets
    ## scaled sum contrasts on every factor), not from the session option
    nonsum <- any(vapply(intersect(factors, names(d)), function(fc) {
      cm <- tryCatch(stats::contrasts(d[[fc]]), error = function(e) NULL)
      !is.null(cm) && any(abs(colSums(as.matrix(cm))) > 1e-8)
    }, TRUE))
    if (any(grepl(":", tnm, fixed = TRUE)) && nonsum)
      cat(paste0("NOTE: the session's unordered-factor contrast is not contr.sum; ",
                 "with interactions in the model, C1/C2 and the two-level ",
                 "person-level R2 reflect the coded simple effects rather than ",
                 "the coding-invariant ANOVA components (the multi-column ",
                 "person-level values always use the ANOVA component). For ",
                 "coding-invariant values everywhere, fit with ",
                 "options(contrasts = c('contr.sum', 'contr.poly')) set before ",
                 "the analysis.\n"))
    attr(tab, "tot") <- c(fix_var = fix_var, rand_var = rand_var,
                          dist_var = dist_var, p_int_var = p_int_var,
                          bfix_var = bfix_var, tot_imp = tot_imp,
                          tot_obs = obs_tot)
    tab
  }

  ## v2: the effect-size snapshot for the gaussian (also the shifted
  ## lognormal: a gaussian LMM on log(RT - delta)) and binomial families,
  ## computed with the SAME algorithm as lme_eff_sizes 2.0 (engine block
  ## es-2.0 at the top of this file), so the two programs give the same
  ## numbers. Coefficients (single-effect rule: no other fixed effect
  ## enters any denominator):
  ##   C1 = e/(e + T + s2)   trial level, against all random variation
  ##   C2 = e/(e + W + s2)   trial level, within (the term's error strata)
  ##   C3 = e/(e + T3 + K3)  cell means: the participants' condition-mean
  ##                         variance plus the items' error strata, the
  ##                         kept trial/item noise of the condition means
  ##   C4 = e/(e + W + K4)   the combined F1 + F2 error terms plus the
  ##                         kept trial noise (the population partial
  ##                         eta^2 of the combined by-participants and
  ##                         by-items analysis)
  ##   C4_100               as C4 with the noise at 100 trials per cell
  ## e is the term's effect variance on the plane of the design's cells,
  ## every cell weighted equally. Missing random slopes are estimated
  ## from the data by the method of moments (with a note); when that is
  ## impossible, C4/C4_100 are withheld (never an inflated bound). NO
  ## latent (fully disattenuated) values. Accuracy is on the PROBABILITY
  ## scale (lme_eff_sizes 2.0's default), the participants' part
  ## simulated from the fitted model. Covariate terms get C1 only.
  ol_std_eff <- function(fit, fam, d, dv_col, part_col) {
    if (fam == "gamma_shift")
      return(ol_std_eff_legacy(fit, fam, d, dv_col, part_col))
    b <- ol_std_b(fit)
    tf <- stats::terms(stats::as.formula(paste0("~", fixed_str)))
    X <- stats::model.matrix(tf, d)
    cX <- colnames(X)
    asg <- attr(X, "assign")
    tnm <- attr(tf, "term.labels")
    bb <- b[cX]
    keep <- !is.na(bb)
    if (!all(keep))
      cat(paste0("NOTE: standardized effect sizes use the estimable columns ",
                 "only (unestimable: ",
                 paste(cX[!keep], collapse = ", "), ")\n"))
    ## the response on the analysis scale (log(RT - delta) for the shifted
    ## lognormal) and, for accuracy, the fitted probabilities
    y <- tryCatch(as.numeric(lme4::getME(fit, "y")), error = function(e) NULL)
    prob <- fam == "binomial"
    fitted_p <- if (prob)
      tryCatch(as.numeric(suppressWarnings(stats::fitted(fit))),
               error = function(e) NULL) else NULL
    if (prob && is.null(fitted_p)) {
      cat("WARNING (effect sizes): fitted probabilities could not be ",
          "extracted; the accuracy effect sizes are n/a\n")
      fitted_p <- rep(NA_real_, nrow(X))
    }
    ## probability scale: q = the average marginal effect factor; every
    ## log-odds variance component is rescaled by q^2, the trial noise of
    ## one observation is the mean Bernoulli variance q
    q <- if (prob) mean(fitted_p * (1 - fitted_p), na.rm = TRUE) else 1
    cf2 <- if (prob) q^2 else 1
    sig2 <- if (fam == "gaussian") stats::sigma(fit)^2 else pi^2 / 3
    s2 <- if (prob) q else sig2
    ## marginal pools (model-implied total, for the denominators note and
    ## the covariate terms' C1; the marginal R^2 benchmark of
    ## lme_eff_sizes 2.0)
    re_g <- tryCatch(.c34_re_from_fit(fit, X, d), error = function(e) {
      cat("WARNING (effect sizes): the random-effect structure could not ",
          "be read (", conditionMessage(e), "); the effect sizes are n/a\n",
          sep = "")
      NULL
    })
    if (!is.null(re_g) && any(vapply(re_g, function(G)
      length(G$f) != nrow(X), TRUE))) {
      cat("WARNING (effect sizes): grouping factors do not line up with the ",
          "modelled rows; the effect sizes are n/a\n")
      re_g <- NULL
    }
    jj <- which(keep & cX != "(Intercept)")
    vf <- if (length(jj)) .es2_popvar(as.numeric(X[, jj, drop = FALSE] %*%
                                                   bb[jj])) else 0
    vr_mar <- if (is.null(re_g)) NA_real_ else
      sum(vapply(re_g, function(G)
        mean(rowSums((G$Z %*% G$S) * G$Z)), numeric(1)))
    p_int_var <- if (is.null(re_g) || is.null(re_g[[part_col]])) NA_real_ else {
      ic <- which(colnames(re_g[[part_col]]$Z) == "(Intercept)")
      if (length(ic)) sum(diag(re_g[[part_col]]$S)[ic]) else 0
    }
    tot_imp <- cf2 * vf + cf2 * vr_mar + s2
    obs_tot <- if (!is.null(y) && length(y) > 1) stats::var(y) else
      if (!is.null(d[[dv_col]])) stats::var(d[[dv_col]]) else NA_real_
    tab <- data.frame(term = tnm, eff_var = NA_real_,
                      ncols = vapply(seq_along(tnm), function(j)
                        sum(asg == j & cX != "(Intercept)" & keep), 1L),
                      slope = vapply(seq_along(tnm), function(j) {
                        cols <- cX[asg == j & cX != "(Intercept)" & keep]
                        if (length(cols) == 1) bb[cols] else NA_real_
                      }, 0),
                      stringsAsFactors = FALSE)
    tab$within <- vapply(tab$term, function(tm) {
      parts <- strsplit(tm, ":", fixed = TRUE)[[1]]
      any(vapply(parts, function(p)
        if (p %in% factors) isTRUE(m1$within_p[[p]]) else TRUE, TRUE))
    }, TRUE)
    tab$r2_tot <- tab$r2_wi <- tab$r2_tot_p <- tab$r2_wi_p <-
      tab$r2_wi_p100 <- tab$reliab <- rep(NA_real_, nrow(tab))
    tab$c4_why <- rep("", nrow(tab))
    tab$es_dbg <- rep("", nrow(tab))
    tab$c4_part <- rep("", nrow(tab))
    tab$c4_note <- rep("", nrow(tab))
    tab$es_T <- tab$es_W <- tab$es_T3 <- tab$es_K3 <- tab$es_K4 <-
      rep(NA_real_, nrow(tab))
    tcols <- lapply(seq_along(tnm), function(j)
      cX[asg == j & cX != "(Intercept)" & keep])
    names(tcols) <- tnm
    toks <- lapply(tnm, function(t) strsplit(t, ":", fixed = TRUE)[[1]])
    names(toks) <- tnm
    cols_of <- function(W) {
      k <- which(vapply(toks, function(tt) setequal(tt, W), TRUE))
      if (length(k) != 1L) NULL else tcols[[k]]
    }
    margins_of <- function(W)
      unique(unlist(tcols[vapply(toks, function(tt)
        all(tt %in% W) && !setequal(tt, W), TRUE)]))
    varies <- function(tok, g) {
      cc <- tcols[[tok]]
      if (is.null(cc)) return(TRUE)
      f <- re_g[[g]]$f
      any(vapply(cc, function(c1)
        any(tapply(X[, c1], f, function(z) length(unique(z)) > 1L),
            na.rm = TRUE), logical(1)))
    }
    for (j in seq_len(nrow(tab))) {
      if (is.null(re_g)) break
      T <- toks[[j]]
      cols <- tcols[[j]]
      if (!length(cols)) next
      if (!all(T %in% factors)) {
        ## covariate-involving term: C1 only (a covariate has no cells)
        e <- cf2 * sum(vapply(cols, function(cc)
          if (keep[cc]) bb[cc]^2 * .es2_popvar(X[, cc]) else 0, 0))
        tab$eff_var[j] <- e
        if (is.finite(e) && is.finite(tot_imp) && tot_imp > 0)
          tab$r2_tot[j] <- e / tot_imp
        tab$c4_why[j] <- "covariate term (C1 only; a covariate has no cells for C2-C4)"
        next
      }
      res <- tryCatch(.es2_term(X, bb, keep, cols, margins_of(T), T, re_g,
                                part_col, varies, cols_of, margins_of,
                                y = y, family = fam, fitted_p = fitted_p,
                                prob = prob, sig2 = sig2),
                      error = function(e) {
                        cat("WARNING (effect sizes): the coefficients failed ",
                            "for ", tab$term[j], ": ", conditionMessage(e),
                            "\n", sep = "")
                        NULL
                      })
      if (is.null(res)) next
      R2 <- res$R2
      tab$eff_var[j] <- res$e
      tab$r2_tot[j] <- R2[1]
      tab$r2_wi[j] <- R2[2]
      tab$r2_tot_p[j] <- R2[3]
      tab$r2_wi_p[j] <- R2[4]
      tab$r2_wi_p100[j] <- R2[5]
      tab$reliab[j] <- res$parts[["reliability"]]
      tab$es_T[j] <- res$parts[["T"]]
      tab$es_W[j] <- res$parts[["W"]]
      tab$es_T3[j] <- res$parts[["T3"]]
      tab$es_K3[j] <- res$parts[["K3"]]
      tab$es_K4[j] <- res$parts[["K4"]]
      if (length(res$note)) {
        tab$c4_note[j] <- paste(res$note, collapse = "; ")
        if (is.na(R2[4])) tab$c4_why[j] <- tab$c4_note[j]
      }
      tab$es_dbg[j] <- sprintf("term=%s K=%d e=%.6g T=%.6g W=%.6g T3=%.6g K3=%.6g K4=%.6g typ=%s",
                               tab$term[j], res$K, res$parts[["e"]],
                               res$parts[["T"]], res$parts[["W"]],
                               res$parts[["T3"]], res$parts[["K3"]],
                               res$parts[["K4"]], res$ptype)
      if (getOption("ol_debug_std", FALSE))
        cat(paste0("std debug: ", tab$es_dbg[j], "\n"))
    }
    attr(tab, "tot") <- c(fix_var = vf, rand_var = vr_mar,
                          dist_var = s2, p_int_var = p_int_var,
                          bfix_var = 0, tot_imp = tot_imp,
                          tot_obs = obs_tot)
    tab
  }
  std_rt <- ol_std_eff(m2$fit_rt, fam_rt, m1$data, col_dv, col_part)
  if (fam_rt == "gamma_shift")
    cat("NOTE: the shifted-gamma family keeps optimize_lme's own (pre-v2) effect-size computation; lme_eff_sizes() 2.0 cannot process res$fit1 of this run (it supports gaussian models, also on log(rt - delta), and binomial logit models). The shifted lognormal (the default family) is the recommended route for RT data.\n")
  ## ---- delta sensitivity (shifted lognormal, v2) -----------------------
  ## The final RT model (same formula, same random structure) is refitted
  ## at every delta of the grid (the chosen delta, the rule estimate, the
  ## participant-bootstrap CI and, for CAVEAT / FAIL verdicts, delta -/+
  ## the parametric bias); at each delta the effects in ms (with their
  ## tests) and C1-C4 are recomputed with the same code as the main table.
  ## Verdict as in pipeline_shift_lognormal: insensitive when every r of
  ## C1-C4 moves less than 0.02 across the grid; any change of a test's
  ## significance (p < .05) is reported separately.
  sens <- NULL
  if (ln_rt && isTRUE(shift_sensitivity) && length(sh$grid) > 1) {
    cat(sprintf("delta sensitivity: refitting the final RT model at %d delta values (%s ms)...\n",
                length(sh$grid), paste(sh$grid, collapse = ", ")))
    fml_s <- stats::formula(m2$fit_rt)
    th0 <- lme4::getME(m2$fit_rt, "theta")
    ms_rows <- list(); c_rows <- list(); fails <- character(0)
    for (dg_delta in sh$grid) {
      same <- abs(dg_delta - sh$delta) < 1e-6
      dg <- sh$data_all[sh$data_all[[col_dv]] > dg_delta, , drop = FALSE]
      dg$.dv_logshift <- log(dg[[col_dv]] - dg_delta)
      fit_g <- if (same) m2$fit_rt else tryCatch(suppressWarnings(suppressMessages(
        lme4::lmer(fml_s, data = dg, REML = FALSE,
                   control = lme4::lmerControl(calc.derivs = FALSE),
                   start = list(theta = th0)))), error = function(e) NULL)
      if (is.null(fit_g)) { fails <- c(fails, format(dg_delta)); next }
      bt <- tryCatch(ol_ln_bt(fit_g, dg_delta), error = function(e) NULL)
      sg <- if (same) std_rt else tryCatch({
        utils::capture.output(z <- ol_std_eff(fit_g, "gaussian", dg, col_dv, col_part))
        z }, error = function(e) NULL)
      if (is.null(bt) || is.null(sg)) { fails <- c(fails, format(dg_delta)); next }
      ms_rows[[length(ms_rows) + 1L]] <- data.frame(
        delta = dg_delta, term = bt$tab_ms$term, desc = bt$tab_ms$desc,
        ms = bt$tab_ms$estimate, p = bt$tab_ms$p, n = nrow(dg),
        stringsAsFactors = FALSE)
      c_rows[[length(c_rows) + 1L]] <- data.frame(
        delta = dg_delta, term = sg$term,
        C1 = sqrt(pmax(sg$r2_tot, 0)), C2 = sqrt(pmax(sg$r2_wi, 0)),
        C3 = sqrt(pmax(sg$r2_tot_p, 0)), C4 = sqrt(pmax(sg$r2_wi_p, 0)),
        stringsAsFactors = FALSE)
    }
    if (length(ms_rows)) {
      ms_tab <- do.call(rbind, ms_rows); c_tab <- do.call(rbind, c_rows)
      spr <- function(v) if (all(is.na(v))) NA_real_ else diff(range(v, na.rm = TRUE))
      c_spread <- do.call(rbind, lapply(split(c_tab, c_tab$term), function(z)
        data.frame(term = z$term[1], C1 = spr(z$C1), C2 = spr(z$C2),
                   C3 = spr(z$C3), C4 = spr(z$C4))))
      ms_spread <- do.call(rbind, lapply(split(ms_tab, ms_tab$term), function(z)
        data.frame(term = z$term[1], desc = z$desc[1],
                   lo = min(z$ms), hi = max(z$ms),
                   sig_flip = length(unique(z$p < 0.05)) > 1)))
      mx <- suppressWarnings(max(as.matrix(c_spread[, c("C1", "C2", "C3", "C4")]),
                                 na.rm = TRUE))
      sens <- list(grid = sort(unique(ms_tab$delta)), ms = ms_tab, C = c_tab,
                   C_spread = c_spread, ms_spread = ms_spread,
                   max_r_change = mx, fails = fails,
                   insensitive = is.finite(mx) && mx <= 0.02,
                   flips = ms_spread$desc[ms_spread$sig_flip])
      cat(sprintf("  delta sensitivity: max change of the C1-C4 r values %.4f; %s\n",
                  mx, if (length(sens$flips))
                    paste0("significance changes for: ", paste(sens$flips, collapse = "; "))
                  else "no test changes significance"))
    }
  }
  sh_src_txt <- if (ln_rt) switch(sh$source,
    delta_bc = "bias-corrected mean-SD rule", delta = "mean-SD rule",
    "no shift (unshifted lognormal)") else ""

  std_acc <- if (!is.null(m2$fit_acc))
    ol_std_eff(m2$fit_acc, "binomial", d_acc, ".acc", col_part) else NULL
  std_t <- attr(std_rt, "tot")
  cat(sprintf(paste0("Standardized effect sizes computed from the fitted model ",
                     "(no refit): model-implied total variance = %.1f, ",
                     "observed = %.1f\n"),
              std_t[["tot_imp"]], std_t[["tot_obs"]]))
  ## HTML rows: r is signed for single-column terms (two-level factors,
  ## covariates, 2 x 2 and factor x covariate interactions); multi-level
  ## terms are magnitudes because their contrast columns point in
  ## different directions
  ol_std_r <- function(tab, r, col) {
    ## v2: as lme_eff_sizes 2.0, r is signed only for single-column
    ## terms (two-level factors, covariates); a multi-column term has no
    ## single direction, so r is not given (the R2 value stands alone)
    if (tab$ncols[r] != 1 || is.na(tab$slope[r])) return(NA_real_)
    sign(tab$slope[r]) * sqrt(tab[[col]][r])
  }
  ol_std_rows_html <- function(tab) {
    paste(vapply(seq_len(nrow(tab)), function(r) {
      wi <- isTRUE(tab$within[r])
      paste0("<tr><td>", ol_esc(tab$term[r]),
             "</td><td>", ol_std_txt(tab$r2_tot[r]), "</td><td>",
             if (wi) ol_std_txt(tab$r2_wi[r]) else "n/a (between)",
             "</td><td>", ol_std_txt(tab$r2_tot_p[r]), "</td><td>",
             if (wi) ol_std_txt(tab$r2_wi_p[r]) else "n/a (between)",
             "</td></tr>")
    }, character(1)), collapse = "\n")
  }
  ## v2: why a C4 is n/a, per term (empty when every C4 has a value)
  ol_std_why <- function(tab, html = TRUE) {
    if (is.null(tab$c4_why)) return(if (html) "" else character(0))
    w <- nzchar(tab$c4_why) & is.na(tab$r2_wi_p) & tab$within
    pw <- if (is.null(tab$c4_part)) rep(FALSE, nrow(tab)) else
      nzchar(tab$c4_part) & !is.na(tab$r2_wi_p)
    ## v2: informational notes on C4 values that were computed (e.g. a
    ## missing random slope estimated from the data by the method of
    ## moments, as in lme_eff_sizes 2.0)
    nn <- if (is.null(tab$c4_note)) rep(FALSE, nrow(tab)) else
      nzchar(tab$c4_note) & !is.na(tab$r2_wi_p)
    txt <- character(0)
    if (any(w))
      txt <- c(txt, paste0("C4 n/a: ", paste(sprintf("%s (%s)", tab$term[w],
                                                    tab$c4_why[w]),
                                             collapse = "; "), "."))
    if (any(pw))
      txt <- c(txt, paste0(
        "C4 with a partly pruned random slope: ",
        paste(sprintf("%s (%s)", tab$term[pw], tab$c4_part[pw]),
              collapse = "; "),
        ". Pruning removed some of the slope's contrast columns at their ",
        "boundary estimate of 0; C4 assumes their variance is 0 and may be ",
        "slightly overestimated."))
    if (any(nn))
      txt <- c(txt, paste0(
        "C4 with an estimated component: ",
        paste(sprintf("%s (%s)", tab$term[nn], tab$c4_note[nn]),
              collapse = "; "), "."))
    if (!length(txt)) return(if (html) "" else character(0))
    if (html) paste0("<p class='note'>", ol_esc(paste(txt, collapse = " ")),
                     "</p>\n") else paste0("    ", txt)
  }
  ol_std_note <- function(tab, fam, dv_lab) {
    t <- attr(tab, "tot")
    if (fam == "gamma_shift") {
      ## the shifted gamma keeps the older (pre-v2) computation (lme_eff_sizes 2.0
      ## does not support shifted-gamma models), so it keeps the pre-v2 note
      gap <- if (is.na(t[["tot_imp"]]) || t[["tot_obs"]] <= 0) NA else
        abs(t[["tot_imp"]] - t[["tot_obs"]]) / t[["tot_obs"]]
      return(paste0(
        "NOTE: the shifted-gamma family keeps optimize_lme's own (pre-v2) ",
        "effect-size computation; lme_eff_sizes 2.0 does not support ",
        "shifted-gamma models (it supports gaussian models, also on ",
        "log(rt - delta), and binomial logit models), so it cannot ",
        "process res$fit1 of a gamma_shift run. The shifted lognormal ",
        "(the default family) is the recommended route for RT data. ",
        "Denominators (", ol_esc(dv_lab), "): model-implied total = fixed (",
        ol_num(t[["fix_var"]], 1), ") + random (", ol_num(t[["rand_var"]], 1),
        ") + distribution (", ol_num(t[["dist_var"]], 1), ") = ",
        ol_num(t[["tot_imp"]], 1), "; observed total variance of the modelled DV = ",
        ol_num(t[["tot_obs"]], 1), "; the within total subtracts the ",
        "by-participant intercept variance (", ol_num(t[["p_int_var"]], 1),
        ") and the fixed variance of purely between-participant effects (",
        ol_num(t[["bfix_var"]], 1),
        "); the person-level denominators are design-corrected: ",
        "they keep the trial noise only to the extent the design ",
        "keeps it, based on each participant's own trial counts, ",
        "plus the item sampling noise the design keeps, and they ",
        "generalize over participants and items. ",
        "For the shifted-gamma model the distribution variance is dispersion x mu^2 at the model's grand mean (approximate: the gamma variance depends on the mean).",
        if (!is.na(gap) && gap > 0.25)
          " WARNING: the model-implied and observed totals differ by more than 25%; interpret with care."
          else ""))
    }
    ## v2: the pools of lme_eff_sizes 2.0 (same numbers)
    gap <- if (fam == "binomial" || is.na(t[["tot_imp"]]) ||
                 is.na(t[["tot_obs"]]) || t[["tot_obs"]] <= 0) NA else
      abs(t[["tot_imp"]] - t[["tot_obs"]]) / t[["tot_obs"]]
    fam_sent2 <- if (fam == "binomial")
      "Accuracy effect sizes are on the probability scale (lme_eff_sizes 2.0's default): the log-odds components are rescaled by the square of the average marginal effect, and the participants' part is simulated from the fitted model (a single rescaling factor understates the between-participant spread near a ceiling); the fixed-effect tables above remain on the logit scale"
      else
        "For the gaussian LMM the model-implied and observed totals should agree closely"
    paste0("Pools (", ol_esc(dv_lab), "), as in lme_eff_sizes 2.0: every ",
           "coefficient is a SINGLE-EFFECT measure, the term's effect ",
           "variance e over e + the term's own error terms, so no ",
           "coefficient depends on which other predictors are in the ",
           "model; the effect variance is computed on the plane of the ",
           "design's cells, every cell weighted equally. C1 (trial level, ",
           "total): e / (e + T + s2), T the variance of a unit's ",
           "condition mean over all random factors (participants and ",
           "items, full covariance matrices), s2 the trial noise of one ",
           "observation. C2 (trial level, within): e / (e + W + s2), W the ",
           "term's error strata (the F1 / F2 rule: the participants' ",
           "slopes on the part of the term that varies within ",
           "participants, the items' slopes on the part that varies ",
           "within items, the units' level variance when the term is a ",
           "property of the units). C3 (condition means): e / (e + T3 + ",
           "K3), the participants' condition-mean variance (their level ",
           "plus their variation in the effect) plus the items' error ",
           "strata, plus the trial and item-sampling noise the design ",
           "keeps in a participant's condition means (the d_av logic; ",
           "item intercepts enter only as that noise or as the items' ",
           "error term, not as a pool penalty). C4: e / (e + W + K4), the ",
           "combined F1 + F2 error terms plus the kept trial noise: the ",
           "population partial eta&sup2; of the combined by-participants ",
           "and by-items analysis (the d_z logic; Brysbaert, 2019; ",
           "Brysbaert &amp; Debeer, 2025). C4_100: C4 with the noise at ",
           "100 trials per cell. A missing random slope is estimated from ",
           "the data by the method of moments (noted per term); when that ",
           "is impossible, C4 is withheld rather than printed as an ",
           "inflated bound. Marginal model-implied total (the C1 pool of ",
           "the covariate terms): fixed (", ol_num(t[["fix_var"]], 1),
           ") + random (", ol_num(t[["rand_var"]], 1), ") + distribution (",
           ol_num(t[["dist_var"]], 1), ") = ", ol_num(t[["tot_imp"]], 1),
           "; observed total variance of the modelled DV = ",
           ol_num(t[["tot_obs"]], 1), ". ", fam_sent2, ".",
           if (!is.na(gap) && gap > 0.25)
             " WARNING: the model-implied and observed totals differ by more than 25%; interpret with care."
             else if (fam == "binomial")
               " The observed variance (0/1 scale) and the rescaled model-implied total (probability scale) are not compared."
             else "",
           if (!nzchar(col_item))
             " This design has no item factor (col_item = \"\"): the pools contain the participants' components only, and the values generalize over participants." else "")
  }
  ## ------------------------------------------------------------------------
  ## Effect-size semantics (C1-C4) and the relation to lme_eff_sizes():
  ## v2: the SAME computation as lme_eff_sizes VERSION 2.0 (2026-12-12).
  ## Single-effect rule: every coefficient sets the term against its own
  ## denominator, so no coefficient depends on what else is in the design
  ## and the values do not add up across terms. e is the term's effect
  ## variance on the plane of the design's cells, every cell weighted
  ## equally. C3/C4 are generalized over participants AND items (C4: the
  ## population partial eta^2 of the combined by-participants and
  ## by-items analysis). NO LATENT ESTIMATES. Missing slopes: method of
  ## moments, as lme_eff_sizes 2.0. lme_eff_sizes additionally gives the
  ## signed r, the d values where they are the classical ones, C4_100,
  ## confidence intervals, reliabilities, simple effects, pairwise
  ## comparisons and power planning.
  ## ------------------------------------------------------------------------
  std_html <- paste0(
    "<p>&nbsp;</p>\n",
    "<h2>Standardized effect sizes (C1-C4, R&sup2;)</h2>\n",
    "<p class='note'>C1/C2 are trial-level R&sup2; values, C3/C4 person-level ones. C3 is the value to compare across designs; C4 says how consistently the effect shows up across participants. The full definitions, per-term notes and caveats are in technical.txt.</p>\n",
    "<p class='note'>These are the same numbers as lme_eff_sizes() (version 2), which also gives the signed r, d values, C4_100, confidence intervals and reliabilities: lme_eff_sizes(res$fit1) (Brysbaert, 2026)",
    if (fam_rt == "gamma_shift")
      "; note that lme_eff_sizes() cannot process res$fit1 of a shifted-gamma run (it supports gaussian and binomial logit models)" else "",
    ".</p>\n",
    "<table>\n<tr><th>term</th><th>C1 R&sup2; (trial total)</th>",
    "<th>C2 R&sup2; (trial within)</th>",
    "<th>C3 R&sup2; (person total)</th>",
    "<th>C4 R&sup2; (person within)</th></tr>\n",
    ol_std_rows_html(std_rt), "\n</table>\n", ol_std_why(std_rt),
    "<p class='note'>", ol_std_note(std_rt, fam_rt, col_dv), "</p>",
    if (!is.null(std_acc)) paste0(
      "<h3>Accuracy effects</h3>\n<table>\n",
      "<tr><th>term</th><th>C1 R&sup2; (trial total)</th>",
      "<th>C2 R&sup2; (trial within)</th>",
      "<th>C3 R&sup2; (person total)</th>",
      "<th>C4 R&sup2; (person within)</th></tr>\n",
      ol_std_rows_html(std_acc), "\n</table>\n", ol_std_why(std_acc),
      "<p class='note'>", ol_std_note(std_acc, "binomial", "accuracy"), "</p>")
    else "")
  ## technical.txt: both denominator variants, full numbers
  ol_std_lines <- function(tab, ctot, cwi, cptot = NULL, cpwi = NULL) {
    has_p <- !is.null(cptot)
    hdr <- paste0("  %-28s %8s %8s %10s %8s",
                  if (has_p) " %10s %8s %10s %8s" else "")
    c(do.call(sprintf, c(list(hdr),
                as.list(c("term", "C1 R2", "C1 r", "C2 R2", "C2 r",
                          if (has_p) c("C3 R2", "C3 r", "C4 R2", "C4 r"))))),
      vapply(seq_len(nrow(tab)), function(r) {
        has_wi <- tab$within[r] && !is.na(tab[[cwi]][r])
        base <- sprintf("  %-28s %8s %8s %10s %8s", tab$term[r],
                ol_std_txt(tab[[ctot]][r]), ol_std_txt(ol_std_r(tab, r, ctot)),
                if (has_wi) ol_std_txt(tab[[cwi]][r]) else "n/a",
                if (has_wi) ol_std_txt(ol_std_r(tab, r, cwi)) else "n/a")
        if (has_p) {
          has_pwi <- tab$within[r] && !is.na(tab[[cpwi]][r])
          base <- paste0(base, sprintf(" %10s %8s %10s %8s",
                     ol_std_txt(tab[[cptot]][r]),
                     ol_std_txt(ol_std_r(tab, r, cptot)),
                     if (has_pwi) ol_std_txt(tab[[cpwi]][r]) else "n/a",
                     if (has_pwi) ol_std_txt(ol_std_r(tab, r, cpwi)) else "n/a"))
        }
        base
      }, character(1)))
  }
  std_gap_txt <- if (!is.na(std_t[["tot_imp"]]) && std_t[["tot_obs"]] > 0) {
    gapv <- 100 * abs(std_t[["tot_imp"]] - std_t[["tot_obs"]]) / std_t[["tot_obs"]]
    sprintf("  model-implied vs observed total: differ by %.0f%% %s", gapv,
            if (gapv > 25) "(WARNING: above 25%, interpret with care)"
            else "(within 25%)")
  } else "  model-implied total unavailable (distribution variance NA)"
  std_txt <- if (fam_rt == "gamma_shift") c(
    "===== STANDARDIZED EFFECT SIZES =====",
    "Per fixed effect of the pruned model: variance of the effect's",
    "fixed-part prediction across the modelled rows (regression-style),",
    "divided by four denominators (C1-C4, numbered as in Brysbaert &",
    "Debeer, 2025; C1-C4 printed at a fixed 4 decimals):",
    "This table gives C1 R2, C2 R2, C3 R2 and C4 R2 for every term; the",
    "r columns are kept here as the full audit trail (technical.txt only).",
    "NOTE: lme_eff_sizes() 2.0 cannot process res$fit1 of this",
    "shifted-gamma run (it supports gaussian models, also on",
    "log(rt - delta), and binomial logit models); the shifted",
    "lognormal (the default family) is the recommended route for RT data.",
    "- C1 trial-level total: all variance incl. the observation-level",
    "  (residual/distribution) variance of a single trial;",
    "- C2 trial-level within: total minus the by-participant",
    "  intercept variance AND minus the fixed variance of purely",
    "  between-participant effects (slope, item and residual variances",
    "  plus within-person fixed effects are what varies inside a person);",
    "- C1/C2 are shares of the variance in the data (they add up across",
    "  terms and depend on the other factors in the design); C3/C4 are",
    "  single-effect measures in the d family (they do not add up and do",
    "  not depend on the other factors); C3 is the one to compare across",
    "  designs, C4 the consistency of a within-participants effect;",
    "- C3 person-level total (shared engine c34, the same numbers as",
    "  lme_eff_sizes(res$fit1)): the term's effect variance e over e +",
    "  the variance of the condition means across participants (their",
    "  intercepts and slopes) + the same across items + the trial noise",
    "  kept in a participant's condition means (each participant's own",
    "  trial counts, plus the item noise that does not cancel); the",
    "  analog of d_av, generalized over participants and items;",
    "- C4 person-level within: the population partial eta^2 of the",
    "  combined by-participants and by-items analysis: e over e + the",
    "  F1 error term (the participants' variation in the effect) + the",
    "  F2 error term (the items' variation in it: by-item slopes for a",
    "  factor that varies within items, the item variance for a factor",
    "  that is a property of the items) + the kept trial noise;",
    "  the numbers of participants and items do not enter;",
    "- both: single-effect measures (no other fixed effect enters a",
    "  denominator; predictors constant within items or participants",
    "  are added back to that level's variance, so the values do not",
    "  depend on which other predictors are in the model); multi-level",
    "  factors and interactions on the term's ANOVA component in the",
    "  cell means (coding-invariant, full random-effect covariances);",
    "  no idealized (fully disattenuated) value is ever printed;",
    "  n/a: covariate terms (no factor cells); C4 also for terms that do",
    "  not vary within participants, mixed within x between-participants",
    "  interactions, and terms whose error terms need a random effect",
    "  the model lacks (never included or pruned): an inflated upper",
    "  bound otherwise. The reason is printed under each table.",
    "Person-level and trial-level values answer different questions and",
    "must not be compared with each other or with individual-level",
    "effect sizes from other studies without saying which is which.",
    "r = sqrt(R2), signed for single-column terms (two-level factors,",
    "covariates, 2 x 2 and factor x covariate interactions); multi-level",
    "terms report a magnitude. Person-level within values are especially",
    "sensitive to pruned slopes (their denominator contains little else).",
    "",
    "RT model, model-implied denominators:",
    ol_std_lines(std_rt, "r2_tot", "r2_wi", "r2_tot_p", "r2_wi_p"),
    ol_std_why(std_rt, html = FALSE),
    sprintf("    fixed = %s, random = %s, distribution = %s, participant intercept = %s",
            ol_num(std_t[["fix_var"]], 1), ol_num(std_t[["rand_var"]], 1),
            ol_num(std_t[["dist_var"]], 1), ol_num(std_t[["p_int_var"]], 1)),
    sprintf("    total = %s, within total = %s (minus between-person fixed = %s)",
            ol_num(std_t[["tot_imp"]], 1),
            ol_num(std_t[["tot_imp"]] - std_t[["p_int_var"]] - std_t[["bfix_var"]], 1),
            ol_num(std_t[["bfix_var"]], 1)),
    sprintf("    person-level total = %s, person-level within = %s (distribution variance removed)",
            ol_num(std_t[["tot_imp"]] - std_t[["dist_var"]], 1),
            ol_num(std_t[["tot_imp"]] - std_t[["p_int_var"]] - std_t[["bfix_var"]] -
              std_t[["dist_var"]], 1)),
    ## implied correlation between the condition means of two-level within
    ## factors at the person level (for the methodologist): SD_diff^2 =
    ## 2(1 - rho) x SD_condmean^2, with SD_diff^2 approximated by the
    ## person-level within denominator and SD_condmean^2 by the person-
    ## level total denominator minus half of it; approximate because the
    ## denominators also hold item variance and within-person fixed
    ## variance (Brysbaert, 2019, the rm correlation of the d_av / d_z pair)
    std_rho <- local({
      if (any(is.na(std_t[c("dist_var", "p_int_var", "bfix_var", "tot_imp")])))
        return(NULL)
      p_tot <- std_t[["tot_imp"]] - std_t[["dist_var"]]
      p_wi <- p_tot - std_t[["p_int_var"]] - std_t[["bfix_var"]]
      if (p_tot <= 0 || p_wi <= 0) return(NULL)
      if (!any(std_rt$within & std_rt$ncols == 1)) return(NULL)
      rho <- 1 - p_wi / (2 * p_tot)
      sd_cond <- sqrt(p_tot - p_wi / 2)
      c("",
        "    Implied correlation between the condition means of a two-level",
        "    within-participant factor (person level, approximate):",
        sprintf("      rho = %.3f (SD of a person's condition mean ~ %.1f DV units)",
                rho, sd_cond),
        "    The two condition means share the participant intercept variance;",
        "    only a small part of the person-level variance is condition-specific.",
        "    This rho is the analog of the rm correlation in the d_av / d_z pair",
        "    (Brysbaert, 2019); it explains why the person-level within values are",
        "    so much larger than the person-level total values. Approximate: the",
        "    denominators also hold item variance and within-person fixed variance.")
    }),
    "", "RT model, observed-DV denominators:",
    ol_std_lines(std_rt, "r2_tot_obs", "r2_wi_obs"),
    sprintf("    observed total variance of the modelled DV = %s, within total = %s",
            ol_num(std_t[["tot_obs"]], 1),
            ol_num(std_t[["tot_obs"]] - std_t[["p_int_var"]] - std_t[["bfix_var"]], 1)),
    std_gap_txt,
    "  Per-term decomposition internals (the audit layer of lme_eff_sizes'",
    "  expert report; P4/P3 the projection pools, K4/K3 the kept trial",
    "  noise; e the numerator effect variance):",
    vapply(seq_len(nrow(std_rt)), function(r) {
      dg <- if (is.null(std_rt$es_dbg)) "" else std_rt$es_dbg[r]
      if (!length(dg) || is.na(dg) || !nzchar(dg))
        sprintf("    %-28s (no internals: C1-only or failed term)",
                std_rt$term[r])
      else sprintf("    %s", dg)
    }, character(1)),
    if (!is.null(std_acc)) c(
      "", "Accuracy model (probability scale, as lme_eff_sizes 2.0;",
      "the participants' part simulated from the fitted model):",
      ol_std_lines(std_acc, "r2_tot", "r2_wi", "r2_tot_p", "r2_wi_p"),
      ol_std_why(std_acc, html = FALSE),
      "  Pools per term (probability scale, same layout as the RT model):",
      vapply(seq_len(nrow(std_acc)), function(r)
        sprintf("    %-28s e = %s, T = %s, W = %s, T3 = %s, K3 = %s, K4 = %s",
                std_acc$term[r], ol_num(std_acc$eff_var[r], 3),
                ol_num(std_acc$es_T[r], 3), ol_num(std_acc$es_W[r], 3),
                ol_num(std_acc$es_T3[r], 3), ol_num(std_acc$es_K3[r], 3),
                ol_num(std_acc$es_K4[r], 3)), character(1)),
      "  Per-term decomposition internals:",
      vapply(seq_len(nrow(std_acc)), function(r) {
        dg <- if (is.null(std_acc$es_dbg)) "" else std_acc$es_dbg[r]
        if (!length(dg) || is.na(dg) || !nzchar(dg))
          sprintf("    %-28s (no internals: C1-only or failed term)",
                  std_acc$term[r])
        else sprintf("    %s", dg)
      }, character(1)),
      "", "Accuracy model: the fixed-effect tables of the report remain",
      "on the logit scale; the coefficients above are on the probability",
      "scale. No observed-DV variant: the coefficients are single-effect",
      "measures, not shares of a total.") else NULL)
 else c(
    "===== STANDARDIZED EFFECT SIZES =====",
    "Per fixed effect of the pruned model, as computed by lme_eff_sizes",
    "2.0 (the same numbers; C1-C4 numbered as in Brysbaert & Debeer,",
    "2025; printed at a fixed 4 decimals). Single-effect rule: every",
    "coefficient sets the term against its own denominator, so no",
    "coefficient depends on which other predictors are in the design",
    "and the values do not add up across terms. The effect variance e is",
    "computed on the plane of the design's cells, every cell weighted",
    "equally. For the signed r, the d values where they are the classical",
    "ones (d_av for C3, d_z for C4/C4_100), the 100-trials reference",
    "coefficient C4_100, confidence intervals, the reliabilities, simple",
    "effects, pairwise comparisons and power planning, run",
    "lme_eff_sizes(res$fit1) (version 2.0; Brysbaert & Debeer, 2025).",
    if (!nzchar(col_item))
      paste0("This run has no item factor (col_item = \"\"): the pools ",
             "contain the participants' components only, and the values ",
             "generalize over participants.") else NULL,
    "- C1 trial-level total: e / (e + T + s2); T the variance of a unit's",
    "  condition mean over all random factors (participants and items,",
    "  full covariance matrices), s2 the trial noise of one observation;",
    "- C2 trial-level within: e / (e + W + s2); W the term's error strata",
    "  (the F1/F2 rule: participant slopes on the part that varies within",
    "  participants, item slopes on the part that varies within items,",
    "  the units' level variance when the term is a property of the units);",
    "- C3 condition means: e / (e + T3 + K3); the participants'",
    "  condition-mean variance plus the items' error strata plus the",
    "  trial and item-sampling noise kept in a participant's condition",
    "  means (the d_av logic; item intercepts enter only as that noise",
    "  or as the items' error term, not as a pool penalty);",
    "- C4: e / (e + W + K4); the combined F1 + F2 error terms plus the",
    "  kept trial noise: the population partial eta^2 of the combined",
    "  by-participants and by-items analysis (the d_z logic); the",
    "  numbers of participants and items do not enter;",
    "- C4_100: C4 with the noise at 100 trials per cell (printed only",
    "  when every cell has at least 1600 observations and participants",
    "  have on average at least 20 trials per cell);",
    "- a random slope the model lacks is estimated from the data by the",
    "  method of moments (noted per term); when that is impossible, C4",
    "  and C4_100 are withheld, never printed as an inflated bound;",
    "  covariate terms get C1 only; C2/C4/C4_100 are n/a for terms that",
    "  do not vary within participants; no idealized (fully",
    "  disattenuated) value is ever printed. Reasons and notes are",
    "  printed under each table.",
    "Person-level and trial-level values answer different questions and",
    "must not be compared with each other or with individual-level",
    "effect sizes from other studies without saying which is which.",
    "r = sqrt(R2), signed for single-column terms (two-level factors,",
    "covariates); multi-column terms have no single direction (n/a).",
    "",
    "RT model, coefficients and pools:",
    ol_std_lines(std_rt, "r2_tot", "r2_wi", "r2_tot_p", "r2_wi_p"),
    ol_std_why(std_rt, html = FALSE),
    "  Pools per term (e effect variance; T, W, T3 as above; K3/K4 the",
    "  kept trial noise; the audit trail for lme_eff_sizes' expert report):",
    vapply(seq_len(nrow(std_rt)), function(r)
      sprintf("    %-28s e = %s, T = %s, W = %s, T3 = %s, K3 = %s, K4 = %s",
              std_rt$term[r], ol_num(std_rt$eff_var[r], 3),
              ol_num(std_rt$es_T[r], 3), ol_num(std_rt$es_W[r], 3),
              ol_num(std_rt$es_T3[r], 3), ol_num(std_rt$es_K3[r], 3),
              ol_num(std_rt$es_K4[r], 3)), character(1)),
    "  Per-term decomposition internals (the audit layer of lme_eff_sizes'",
    "  expert report; P4/P3 projection pools under the pre-v2 gamma route,",
    "  T/W/T3/K3/K4 under the es-2.0 route; e the numerator effect",
    "  variance):",
    vapply(seq_len(nrow(std_rt)), function(r) {
      dg <- if (is.null(std_rt$es_dbg)) "" else std_rt$es_dbg[r]
      if (!length(dg) || is.na(dg) || !nzchar(dg))
        sprintf("    %-28s (no internals: C1-only or failed term)",
                std_rt$term[r])
      else sprintf("    %s", dg)
    }, character(1)),
    sprintf("    marginal model-implied total = %s (fixed %s + random %s + distribution %s); observed variance of the modelled DV = %s",
            ol_num(std_t[["tot_imp"]], 1), ol_num(std_t[["fix_var"]], 1),
            ol_num(std_t[["rand_var"]], 1), ol_num(std_t[["dist_var"]], 1),
            ol_num(std_t[["tot_obs"]], 1)),
    std_gap_txt,
    if (!is.null(std_acc)) c(
      "", "Accuracy model (probability scale, as lme_eff_sizes 2.0;",
      "the participants' part simulated from the fitted model):",
      ol_std_lines(std_acc, "r2_tot", "r2_wi", "r2_tot_p", "r2_wi_p"),
      ol_std_why(std_acc, html = FALSE),
      "  Pools per term (probability scale, same layout as the RT model):",
      vapply(seq_len(nrow(std_acc)), function(r)
        sprintf("    %-28s e = %s, T = %s, W = %s, T3 = %s, K3 = %s, K4 = %s",
                std_acc$term[r], ol_num(std_acc$eff_var[r], 3),
                ol_num(std_acc$es_T[r], 3), ol_num(std_acc$es_W[r], 3),
                ol_num(std_acc$es_T3[r], 3), ol_num(std_acc$es_K3[r], 3),
                ol_num(std_acc$es_K4[r], 3)), character(1)),
      "  Per-term decomposition internals:",
      vapply(seq_len(nrow(std_acc)), function(r) {
        dg <- if (is.null(std_acc$es_dbg)) "" else std_acc$es_dbg[r]
        if (!length(dg) || is.na(dg) || !nzchar(dg))
          sprintf("    %-28s (no internals: C1-only or failed term)",
                  std_acc$term[r])
        else sprintf("    %s", dg)
      }, character(1)),
      "", "Accuracy model: the fixed-effect tables of the report remain",
      "on the logit scale; the coefficients above are on the probability",
      "scale. No observed-DV variant: the coefficients are single-effect",
      "measures, not shares of a total.") else NULL)
  ## manuscript summary sentence: standardized sizes of the reliable effects
  std_ms <- local({
    ## manuscript summary: EVERY RT effect (reliable or not) with its
    ## estimated difference and both r values; the accuracy effects
    ## follow when the accuracy model was fitted
    zq <- stats::qnorm(0.975)
    ol_ms_est <- function(tm, tab) {
      ## the term's estimated difference: the (single) contrast
      ## coefficient, or the largest-magnitude contrast when the term
      ## has several columns (multi-level factors)
      cols <- tab$term[tab$term != "(Intercept)" &
                         vapply(tab$term, function(k) ol_std_key(k) == tm,
                                TRUE)]
      if (!length(cols)) return(NA_real_)
      est <- tab$estimate[match(cols, tab$term)]
      est[which.max(abs(est))]
    }
    ol_ms_rel <- function(tm, z_tab) {
      ## contrast-wise reliability: the term is reliable when the
      ## largest |z| of its coefficient columns clears the two-sided
      ## .05 threshold
      ok <- !is.na(z_tab$se) & z_tab$se > 0 & z_tab$term != "(Intercept)"
      cols <- z_tab$term[ok & vapply(z_tab$term, function(k)
                                      ol_std_key(k) == tm, TRUE)]
      if (!length(cols)) return("")
      zz <- z_tab$estimate[match(cols, z_tab$term)] /
        z_tab$se[match(cols, z_tab$term)]
      if (all(is.na(zz))) return("")
      if (max(abs(zz)) >= zq) " (reliable)" else " (not reliable)"
    }
    ol_ms_unit <- function(tm, base_unit) {
      parts <- strsplit(tm, ":", fixed = TRUE)[[1]]
      if (length(m1$cov_c) && any(vapply(parts, function(p)
                                         p %in% m1$cov_c ||
                                           any(startsWith(p, m1$cov_c)),
                                         TRUE)))
        paste0(base_unit, " per raw unit") else base_unit
    }
    ol_ms_clause <- function(std_tab, r, est, dig, unit_txt, rel_txt,
                             fit_nm = "res$fit1") {
      has_wi <- std_tab$within[r] && !is.na(std_tab$r2_wi[r])
      has_pwi <- std_tab$within[r] && !is.na(std_tab$r2_wi_p[r])
      paste0(ol_esc(std_tab$term[r]), ": ",
             if (is.na(est)) "no estimable difference" else
               paste0(ol_num(est, dig), " ", unit_txt,
                      " estimated difference"),
             rel_txt,
             " (C1 R&sup2; total = ",
             ol_std_txt(std_tab$r2_tot[r]),
             ", C2 R&sup2; within-participants = ",
             ol_std_txt(std_tab$r2_wi[r]),
             ", C3 R&sup2; person-level total = ",
             ol_std_txt(std_tab$r2_tot_p[r]),
             ", C4 R&sup2; person-level within = ",
             if (has_pwi) ol_std_txt(std_tab$r2_wi_p[r]) else "n/a",
             if (fam_rt == "gamma_shift" && fit_nm == "res$fit1")
               "; lme_eff_sizes() 2.0 cannot process this shifted-gamma fit (it supports gaussian models, also on log(rt - delta), and binomial logit models)"
             else
               paste0("; signed r and d values, C4_100, CIs and reliabilities: lme_eff_sizes(",
                      fit_nm, "), version 2.0)"))
    }
    ms_scale <- fam_rt == "gamma_shift" || ln_rt ||
      (stats::median(m1$data[[col_dv]]) > 100 &&
       stats::median(m1$data[[col_dv]]) < 10000)
    base_unit <- if (ms_scale) "ms" else "DV units"
    body_txt <- if (nrow(std_rt)) paste0(
      "In standardized terms (R&sup2; values C1-C4 from the standardized ",
      "effect size table",
      if (fam_rt == "gamma_shift")
        "; for the shifted-gamma family these keep optimize_lme's own (pre-v2) computation, and lme_eff_sizes() 2.0 cannot process res$fit1 of this run"
      else
        ", computed as in lme_eff_sizes 2.0: every coefficient is a single-effect measure, the term's effect variance against its own denominator, so no value depends on which other predictors are in the design",
      "; C1 and C2 are trial-level ",
      "coefficients, C3 and C4 concern the condition means and ",
      "generalize over participants",
      if (nzchar(col_item)) " and items" else "",
      " (C4 is the partial ",
      "eta&sup2; of the combined by-participants ",
      if (nzchar(col_item)) "and by-items " else "",
      "analysis), ",
      "the generalizations of d_av (C3) and d_z (C4) for aggregated ",
      "means; a missing random slope is estimated from the data by the ",
      "method of moments; terms for which no value exists are reported ",
      "as n/a (no idealized, fully disattenuated value is ever printed); ",
      if (fam_rt == "gamma_shift") "" else
        paste0("the signed r and d values, C4_100, confidence intervals and the ",
               "reliabilities are computed by lme_eff_sizes(res$fit1); "),
      "Brysbaert, 2019; ",
      "Brysbaert &amp; Debeer, 2025): ",
      paste(vapply(seq_len(nrow(std_rt)), function(r) {
        tm <- std_rt$term[r]
        ol_ms_clause(std_rt, r, ol_ms_est(tm, rt_tab_rep), typ_rt_dig,
                     ol_ms_unit(tm, base_unit), ol_ms_rel(tm, rt_tab))
      }, character(1)), collapse = "; "), ".") else ""
    acc_txt2 <- ""
    if (!is.null(std_acc)) {
      rel_acc <- function(tm) {
        if (exists("lrt_tab") && !is.null(lrt_tab) &&
            tm %in% lrt_tab$term && any(!is.na(lrt_tab$p))) {
          pp <- lrt_tab$p[lrt_tab$term == tm]
          if (!is.na(pp))
            return(if (pp < 0.05) " (reliable)" else " (not reliable)")
        }
        ol_ms_rel(tm, at)
      }
      acc_txt2 <- paste0(
        " For accuracy (estimates on the log-odds scale; the R&sup2; values ",
        "are on the probability scale, as in lme_eff_sizes 2.0): ",
        paste(vapply(seq_len(nrow(std_acc)), function(r) {
          tm <- std_acc$term[r]
          ol_ms_clause(std_acc, r, ol_ms_est(tm, at), 2,
                       ol_ms_unit(tm, "log-odds"), rel_acc(tm),
                       fit_nm = "res$fit3")
        }, character(1)), collapse = "; "), ".")
    }
    if (nzchar(body_txt)) paste0(body_txt, acc_txt2) else ""
  })
  trim_ms <- paste0(
    if (outlier_rule == "adjbox") {
      paste0("Outliers were detected with the adjusted boxplot method (Hubert ",
             "&amp; Vandervieren, 2008), which adapts the fences to skewness, ",
             if (outlier_scope == "global") "globally" else
               paste0("per ", outlier_scope),
             ", with a conservative fence multiplier of ", ol_num(box_coef, 1),
             "; exclusion was kept minimal because aggressive trimming of ",
             "RT data tends to do more harm than good (Miller, 2023).")
    } else if (outlier_rule == "median") {
      if (is.na(dv_min) && is.na(dv_max)) "No outliers were removed." else
        paste0("Outliers were defined by limits that scale with the speed of the ",
               "task: by default the lower limit is the larger of 200 ms and one ",
               "sixth of the median correct RT, the upper limit the larger of ",
               "3000 ms and 2.5 times that median.")
    } else if (outlier_rule == "fixed") {
      "Only the fixed range limits were applied (outlier_rule = \"fixed\")."
    } else {
      "No outlier trimming was requested (outlier_rule = \"none\")."
    }, rng_ms)
  fam_ms <- if (ln_rt) {
    paste0("Because the distribution of the modelled trials was skewed ",
           "(skewness = ", ol_num(dv_skew, 2), "), a shifted lognormal mixed ",
           "model was used: a linear mixed model on log(", col_dv, " - delta), ",
           "with the shift delta = ", ol_num(sh$delta, 1), " ms estimated by ",
           "the mean-SD rule (the x-intercept of the cell SDs regressed on ",
           "the cell means; ", sh_src_txt, ", at most 0.5% of the trials at ",
           "or below delta; audit verdict ", sh$verdict, " = ",
           sh_verdict_txt(sh$verdict, short = TRUE), "). Tests ",
           "were carried out on that scale; condition means and effects are ",
           "reported back in ms (model mean RTs, delta + exp(eta + v/2)).")
  } else if (fam_rt == "gamma_shift") {
    paste0("Because the distribution of the modelled trials was skewed ",
           "(skewness = ", ol_num(dv_skew, 2), "), a shifted gamma mixed model ",
           "was used (shift delta = ", ol_num(sh$delta, 1), " ms, estimated by ",
           "profiling and kept below the fastest observed RT). This keeps all ",
           "reported effects on the raw ms scale.")
  } else {
    paste0("A gaussian linear mixed model was used (skewness of the modelled ",
           "trials = ", ol_num(dv_skew, 2), "), so effects are raw differences ",
           "in DV units.")
  }
  ## the shape sentence joins the family sentence in the summary
  fam_ms <- if (nzchar(fam_ms)) paste0(fam_ms, " ", gam_ms) else gam_ms
  max_str_ms <- ol_max_txt(ol_build_terms(m1, col_part, col_item),
                           col_part, col_item)
  final_str_ms <- ol_max_txt(m2$re_terms_rt, col_part, col_item)
  fact_ms <- sub("\\.$", "", fact_txt)
  ## use the PRE-filtering participant/item counts (m1$n_part/n_item)
  ## so the ms does not silently under-report when filtering emptied a
  ## participant or item; fallback for old m1 objects
  n_part_ms <- if (!is.null(m1$n_part)) m1$n_part else
    nlevels(m1$data[[col_part]])
  n_item_ms <- if (!is.null(m1$n_item) && !is.na(m1$n_item)) m1$n_item else
    if (nzchar(col_item)) nlevels(m1$data[[col_item]]) else 0L
  design_ms <- if (nzchar(col_item)) paste0(
    "The dataset contained ", n_part_ms, " participants and ",
    n_item_ms, " items (", ol_esc(m1$struct_txt), "); ",
    fact_ms, ".") else paste0(
      "The dataset contained ", n_part_ms, " participants (",
      ol_esc(m1$struct_txt), "); ",
      fact_ms, ".")
  ## random slopes present in the maximal model but not in the final one
  ## (by group), for the pruning sentence and the reviewer-facing justification
  pr_dropped <- if (length(m2$prune_log_rt) > 0) {
    tmax <- ol_build_terms(m1, col_part, col_item)
    unlist(lapply(tmax, function(t) {
      fm <- Filter(function(x) identical(x$group, t$group), m2$re_terms_rt)
      kept <- if (length(fm) == 1) fm[[1]]$slopes else character(0)
      setdiff(t$slopes, kept)
    }))
  } else character(0)
  ## designs with 3+ factors: the maximal structure excludes the highest-order
  ## random slope by design; say so explicitly with a citation (reviewers ask)
  hi_slope_ms <- if (length(m1$factors) >= 3) {
    paste0("Because designs with three or more factors rarely support ",
           "highest-order random slopes, the maximal structure included ",
           "random slopes for the main effects and the two-way interactions ",
           "only; random slopes for the three-way (and higher) interaction(s) ",
           "were not included, as such slopes are generally not estimable and ",
           "tend to produce degenerate (singular) fits (Bates, Kliegl et al., 2015; ",
           "Matuschek et al., 2017)")
  } else ""
  
  ## what a SENSITIVE verdict means and what to do about it (both files)
  verdict_note <- paste0(
    "STABLE means the estimate changed by at most ",
    ol_num(100 * stable_tol, 0),
    "% with the same sign across the maximal, pruned and zero-correlation ",
    "structures (or, for estimates close to zero, by less than ",
    ol_num(stable_se_frac, 2),
    " of its SE: small absolute changes on a near-zero estimate give ",
    "large percentages that cannot alter any conclusion), so the ",
    "conclusion does not depend on the random-effects ",
    "choice. SENSITIVE means it did not: then treat the first non-degenerate ",
    "fit (the pruned model; for the accuracy model, the zero-correlation ",
    "variant) as the primary analysis, report the maximal value only as a ",
    "caveat, and word conclusions for that effect ",
    "cautiously. A SENSITIVE verdict indicates that the maximal (singular) ",
    "model does not identify that effect; it is not evidence that the pruned ",
    "estimate is unreliable.")

  ## html table for a comparison data frame (maximal vs pruned or
  ## vs zero-correlation); col_lab labels the third column ("pruned" or
  ## "zeroCorr"); digits = fig_digits for RT (ms), 3 for log-odds
  ol_cmp_html <- function(cmp, digits, col_lab) {
    if (is.null(cmp)) return("<p class='note'>not requested</p>")
    rows <- paste(vapply(seq_len(nrow(cmp)), function(r) paste0(
      "<tr><td>", ol_esc(cmp$term[r]), "</td><td>",
      ol_num(cmp$estimate[r], digits), "</td><td>",
      ol_num(cmp$se[r], digits), "</td><td>",
      ol_num(cmp$estimate_pruned[r], digits), "</td><td>",
      ol_num(cmp$se_pruned[r], digits), "</td><td>",
      sprintf("%.1f%%", 100 * cmp$rel_change[r]), "</td><td>",
      cmp$verdict[r], "</td></tr>"), character(1)), collapse = "\n")
    paste0("<table>\n<tr><th>term</th><th>maximal est.</th><th>SE</th><th>",
           col_lab, " est.</th><th>SE</th><th>change</th><th>verdict</th></tr>\n",
           rows, "\n</table>\n")
  }
  ## what to do about a SENSITIVE effect: the recommended primary
  ## analysis, plus the Bayesian arbitration option with the code and an
  ## honest time warning (both files; the scripts print a measured
  ## estimate from previous runs on the same machine)
  bayes_note_txt <- paste0(
    "When an effect is SENSITIVE, the first non-degenerate fit (the ",
    "pruned model; for accuracy, the zero-correlation variant) is the ",
    "recommended primary analysis, with the maximal value reported as a ",
    "caveat. In case of doubt, a Bayesian refit of the MAXIMAL random-effects structure ",
    "with weakly informative priors (brms/Stan) can arbitrate: the priors ",
    "regularize the near-zero variances and correlations instead of ",
    "pruning them, and if the posterior lands near the pruned estimate ",
    "the SENSITIVE flag can be downgraded. WARNING: such a fit is ",
    "expensive (4 chains; typically 15-60 min for a few thousand trials, ",
    "longer with many random-effect terms). Run, from the folder that ",
    "holds the *_optimize_lme.rds files:\n",
    "  source(\"brms_crosscheck_gamma_maximal.R\")      # RT effects (res$fit2)\n",
    "  source(\"brms_crosscheck_accuracy_maximal.R\")   # accuracy effects (res$fit4)\n",
    "The scripts print a time estimate from previous runs on the same ",
    "machine (ol_brms_runtime_log.csv) before sampling starts.")
  ## when the Bayesian arbiter RAN (bayes_arb$ran), its measured
  ## outcome replaces the generic advice above, and its tables/diagnostics
  ## join the robustness section of both files
  bayes_arb_html <- ""
  bayes_ms <- ""
  if (bayes_arb$ran) {
    ol_arb_lines <- function(cmp, digits) {
      vapply(seq_len(nrow(cmp)), function(r) {
        if (ol_fmt_on())
          sprintf(paste0("%-24s %12s [%10s, %10s]",
                         " | pruned %12s | maximal %12s",
                         " | zeroCorr ", if (is.na(cmp$mle_zerocorr[r])) "       n/a"
                         else format(ol_fmt_num(cmp$mle_zerocorr[r]), width = 12),
                         " | %s"),
                  cmp$term[r], ol_fmt_num(cmp$bayes_mean[r]),
                  ol_fmt_num(cmp$bayes_2.5[r]), ol_fmt_num(cmp$bayes_97.5[r]),
                  ol_fmt_num(cmp$mle_pruned[r]), ol_fmt_num(cmp$mle_maximal[r]),
                  if (is.na(cmp$verdict[r])) "(MLEs agree)"
                  else gsub("zerocorr", "zero-correlation", cmp$verdict[r]))
        else
          sprintf(paste0("%-20s %10.", digits, "f [%8.", digits, "f, %8.", digits, "f]",
                         " | pruned %10.", digits, "f | maximal %10.", digits, "f",
                         " | zeroCorr ", if (is.na(cmp$mle_zerocorr[r])) "      n/a"
                         else sprintf(paste0("%10.", digits, "f"), cmp$mle_zerocorr[r]),
                         " | %s"),
                  cmp$term[r], cmp$bayes_mean[r], cmp$bayes_2.5[r], cmp$bayes_97.5[r],
                  cmp$mle_pruned[r], cmp$mle_maximal[r],
                  if (is.na(cmp$verdict[r])) "(MLEs agree)"
                  else gsub("zerocorr", "zero-correlation", cmp$verdict[r]))
      }, "")
    }
    ol_arb_table_html <- function(cmp, digits, title) {
      rows <- paste(vapply(seq_len(nrow(cmp)), function(r) paste0(
        "<tr><td>", ol_esc(cmp$term[r]), "</td><td>",
        ol_num(cmp$bayes_mean[r], digits), "</td><td>[",
        ol_num(cmp$bayes_2.5[r], digits), ", ",
        ol_num(cmp$bayes_97.5[r], digits), "]</td><td>",
        ol_num(cmp$mle_pruned[r], digits), "</td><td>",
        ol_num(cmp$mle_maximal[r], digits), "</td><td>",
        if (is.na(cmp$mle_zerocorr[r])) "n/a"
        else ol_num(cmp$mle_zerocorr[r], digits), "</td><td>",
        if (is.na(cmp$verdict[r])) "(MLEs agree)"
        else ol_esc(gsub("zerocorr", "zero-correlation", cmp$verdict[r])),
        "</td></tr>"), ""), collapse = "\n")
      paste0("<p><b>", title, ":</b></p>\n",
             "<table>\n<tr><th>term</th><th>Bayes est.</th><th>95% CI</th>",
             "<th>pruned MLE</th><th>maximal MLE</th>",
             "<th>zeroCorr MLE</th><th>verdict</th></tr>\n",
             rows, "\n</table>\n")
    }
    ## one interpretation sentence per arbitrated (SENSITIVE) effect;
    ## labels come from cmp$closer/cmp$other (pruned, maximal
    ## and/or zero-correlation, possibly merged like "pruned/maximal")
    ol_arb_sentence <- function(cmp) {
      out <- character(0)
      for (r in seq_len(nrow(cmp))) {
        v <- cmp$verdict[r]
        if (is.na(v)) next
        cl <- gsub("zerocorr", "zero-correlation", cmp$closer[r])
        ot <- gsub("zerocorr", "zero-correlation", cmp$other[r])
        out <- c(out, paste0(
          cmp$term[r], ": posterior ", ol_num(cmp$bayes_mean[r], 2),
          " [", ol_num(cmp$bayes_2.5[r], 2), ", ",
          ol_num(cmp$bayes_97.5[r], 2), "] ",
          "sits at the ", cl, " estimate: report the ", cl,
          " value as the primary estimate and the ", ot,
          " value as a caveat",
          if (identical(cl, "maximal"))
            " (pruning removed signal here)"
          else if (identical(cl, "zero-correlation"))
            " (the zero-correlation structure is the primary fit here)"))
      }
      out
    }
    ol_arb_diag_txt <- function(o, what) {
      if (is.null(o)) return(NULL)
      conv <- if (is.na(o$rhat_max)) "" else
        if (o$rhat_max <= 1.01)
          paste0("all parameters mixed well (max Rhat ",
                 sprintf("%.3f", o$rhat_max), ")")
        else
          paste0("max Rhat ", sprintf("%.3f", o$rhat_max),
                 " (> 1.01): treat the posterior means as tentative and report both MLE values with the caution")
      c(paste0(what, ": ",
               if (o$from_cache) "fit reloaded from the cache (no new sampling)"
               else sprintf("fresh fit, %.0f s (%d iterations x 4 chains)",
                            o$seconds, o$iter)),
        if (nzchar(conv)) paste0("  convergence: ", conv),
        if (is.na(o$ndiv) || o$ndiv == 0) NULL
        else paste0("  divergent transitions: ", o$ndiv,
                    " (raise adapt_delta if this recurs)"))
    }
    rt_tech <- acc_tech <- NULL
    bayes_sent <- character(0)
    if (!is.null(bayes_arb$rt)) {
      rt_tech <- c("RT model (shifted gamma, maximal structure):",
                   paste0("  brms backend: ", bayes_backend),
                   paste0("  ", ol_arb_lines(bayes_arb$rt$cmp, fig_digits)),
                   paste0("  ", bayes_arb$rt$shift_txt),
                   ol_arb_diag_txt(bayes_arb$rt, "  fit"))
      bayes_sent <- c(bayes_sent, ol_arb_sentence(bayes_arb$rt$cmp))
    }
    if (!is.null(bayes_arb$acc)) {
      acc_tech <- c("Accuracy model (bernoulli, maximal structure, log-odds):",
                    paste0("  brms backend: ", bayes_backend),
                    paste0("  ", ol_arb_lines(bayes_arb$acc$cmp, 2)),
                    ol_arb_diag_txt(bayes_arb$acc, "  fit"))
      bayes_sent <- c(bayes_sent, ol_arb_sentence(bayes_arb$acc$cmp))
    }
    rt_bad <- !is.null(bayes_arb$rt) && !is.na(bayes_arb$rt$rhat_max) &&
      bayes_arb$rt$rhat_max > 1.01
    acc_bad <- !is.null(bayes_arb$acc) && !is.na(bayes_arb$acc$rhat_max) &&
      bayes_arb$acc$rhat_max > 1.01
    bayes_note_txt <- paste0(
      "The Bayesian arbiter (brms/Stan) refitted the MAXIMAL random-effects structure ",
      "with weakly informative priors to arbitrate the SENSITIVE effect(s). ",
      ## bayes_sent is empty when the pruned and maximal MLEs
      ## agreed for every effect (verdict NA): the old text kept a
      ## dangling "Per arbitrated effect:" with nothing after it
      if (length(bayes_sent))
        paste0("Per arbitrated effect: ",
               paste(bayes_sent, collapse = "; "), ".")
      else paste0("No effect needed arbitration: all candidate ",
                  "structures (pruned, maximal, zero-correlation) ",
                  "agreed within 10% (or within half an SE) for every ",
                  "term, so the posterior ",
                  "means (tables in the Robustness section) ",
                  "confirm rather than arbitrate them."),
      if (rt_bad || acc_bad)
        " The arbiter did not fully converge, so treat its verdicts as tentative."
      else paste0(" The arbiter's estimates are part of the analysis ",
                  "(tables in the Robustness section)."),
      " The brmsfits are cached next to the data file ",
      "(<data>_brms_crosscheck_*_max*.rds; a _stanli suffix under the ",
      "stanli backend) and can be ",
      "re-inspected without resampling; they are also part of the saved ",
      "result (res$bayes_arbiter_fit$rt / $acc) and of the returned list, ",
      "ready for standard brms work: summary(), pp_check(), ",
      "conditional_effects(), posterior::as_draws_df().")
    bayes_arb$tech_txt <- c(rt_tech, acc_tech)
    bayes_arb$ver_txt <- c(
      if (!is.null(bayes_arb$rt))
        sprintf("Bayesian arbiter (RT): max Rhat %.3f %s", bayes_arb$rt$rhat_max,
                if (is.na(bayes_arb$rt$rhat_max) || bayes_arb$rt$rhat_max > 1.01)
                  "[CHECK]" else "[OK]") else NULL,
      if (!is.null(bayes_arb$acc))
        sprintf("Bayesian arbiter (accuracy): max Rhat %.3f %s",
                bayes_arb$acc$rhat_max,
                if (is.na(bayes_arb$acc$rhat_max) || bayes_arb$acc$rhat_max > 1.01)
                  "[CHECK]" else "[OK]") else NULL)
    bayes_arb_html <- paste0(
      if (!is.null(bayes_arb$rt))
        ol_arb_table_html(bayes_arb$rt$cmp, fig_digits,
                          "Bayesian arbiter, RT model (maximal structure)") else "",
      if (!is.null(bayes_arb$acc))
        ol_arb_table_html(bayes_arb$acc$cmp, 2,
                          "Bayesian arbiter, accuracy model (maximal structure, log-odds)") else "")
    ## no trailing note here anymore: bayes_note_txt is already
    ## rendered once, just above, via bayes_html; printing it again
    ## duplicated the identical paragraph in report.html
    ## the manuscript summary needs PASTE-READY prose: the
    ## the old text was author-facing advice ("report the maximal value
    ## ..."), which a reviewer cannot read and does not survive
    ## copy-paste into a Results section. bayes_sent stays advice-style
    ## for the robustness note. The prose goes into its own paragraph
    ## next to the results, and pkg_ms + the reference list credit brms.
    ol_arb_prose <- function(cmp, digits, unit) {
      vapply(seq_len(nrow(cmp)), function(r) {
        if (is.na(cmp$verdict[r])) return("")
        closer <- gsub("zerocorr", "zero-correlation", cmp$closer[r])
        other <- gsub("zerocorr", "zero-correlation", cmp$other[r])
        ## list every candidate structure that was fitted
        cands <- c(
          paste0(ol_num(cmp$mle_pruned[r], digits), unit, " (pruned)"),
          paste0(ol_num(cmp$mle_maximal[r], digits), unit, " (maximal)"),
          if (!is.na(cmp$mle_zerocorr[r]))
            paste0(ol_num(cmp$mle_zerocorr[r], digits), unit,
                   " (zero-correlation)"))
        paste0("for ", ol_esc(cmp$term[r]), " the candidate structures ",
               "gave ", paste(cands, collapse = " vs "),
               "; the Bayesian posterior mean was ",
               ol_num(cmp$bayes_mean[r], digits), unit, ", 95% CI [",
               ol_num(cmp$bayes_2.5[r], digits), ", ",
               ol_num(cmp$bayes_97.5[r], digits), "], in line with the ",
               closer, " estimate, so the ", closer, " value is the ",
               "primary estimate and the ", other, " value a caveat")
      }, "")
    }
    arb_prose_all <- Filter(nzchar, c(
      if (!is.null(bayes_arb$rt))
        ol_arb_prose(bayes_arb$rt$cmp, fig_digits, paste0(" ", rt_unit)),
      if (!is.null(bayes_arb$acc))
        ol_arb_prose(bayes_arb$acc$cmp, 2, " log-odds")))
    bayes_ms <- if (length(arb_prose_all)) {
      paste0(
        "Some fixed-effect estimates depended on the random-effects ",
        "structure, so the maximal random-effects structure was also refitted with a ",
        "Bayesian mixed model (weakly informative priors, brms; ",
        "B&uuml;rkner, 2017): ", paste(arb_prose_all, collapse = "; "), ".",
        if (rt_bad || acc_bad)
          paste0(" The Bayesian model did not fully converge (max Rhat ",
                 "above 1.01), so its posterior means should be ",
                 "presented as tentative."))
    } else {
      paste0(
        "A Bayesian refit of the maximal random-effects structure (weakly informative ",
        "priors, brms; B&uuml;rkner, 2017) confirmed that the fixed-",
        "effect estimates did not depend on the random-effects ",
        "structure, so they are reported without further qualification.")
    }
  }
  ## when SENSITIVE effects exist but the arbiter did not run
  ## (skipped at the prompt, failed, or non-interactive ask), the summary
  ## numbers silently follow the pruned model; say so explicitly, WITH the
  ## actual selected-vs-maximal values so the caveat is concrete. And when
  ## everything was STABLE (all fixed-effect changes within stable_tol),
  ## say so too: a reviewer must learn that stability was checked, also
  ## when the arbiter was not needed
  ol_sens_txt <- function(cmp, digits, unit) {
    if (is.null(cmp)) return(character(0))
    keep <- !is.na(cmp$verdict) & cmp$verdict == "SENSITIVE"
    vapply(cmp$term[keep], function(tm)
      paste0(ol_esc(tm), ": ", ol_num(cmp$estimate_pruned[cmp$term == tm][1], digits),
            unit, " in the selected model vs ",
            ol_num(cmp$estimate[cmp$term == tm][1], digits), unit,
            " in the maximal model"), character(1))
  }
  sens_txt_all <- c(ol_sens_txt(cmp_rt, fig_digits, paste0(" ", rt_unit)),
                    ol_sens_txt(cmp_acc, 3, " log-odds"))
  bayes_ms <- if (!bayes_arb$ran && (length(sens_rt) || length(sens_acc))) {
    paste0(
      "Some fixed-effect estimates depended on the random-effects ",
      "structure (",
      if (length(sens_txt_all)) paste(sens_txt_all, collapse = "; ") else
        paste(c(sens_rt, sens_acc), collapse = ", "),
      "; see the Robustness section). The estimates reported above ",
      "follow the first viable (pruned) model; report the maximal-model ",
      "values as a caveat. The Bayesian arbiter can arbitrate these ",
      "differences (bayes_arbiter argument, or the standalone ",
      "brms_crosscheck scripts) and is recommended before finalizing ",
      "the manuscript.")
  } else if (!bayes_arb$ran && length(m2$prune_log_rt) > 0) {
    paste0(
      "The fixed-effect estimates changed by at most ",
      sprintf("%.0f%%", 100 * stable_tol), " (or less than ",
      ol_num(stable_se_frac, 2), " SE, for estimates near zero)",
      " between the maximal and the selected (pruned) structure (all ",
      "verdicts STABLE in the Robustness section), so the choice of ",
      "random-effects structure did not affect the conclusions and no ",
      "Bayesian arbitration was needed.")
  } else bayes_ms
  bayes_html <- paste0(
    "<p class='note'>",
    paste(vapply(strsplit(bayes_note_txt, "\n", fixed = TRUE)[[1]],
                ol_esc, character(1)),
          collapse = "<br>\n"), "</p>\n")
  ## the robustness section now covers BOTH models: RT maximal vs
  ## pruned, RT zero-correlation, accuracy maximal vs pruned, and accuracy
  ## zero-correlation (previously only the RT maximal-vs-pruned table was
  ## shown, so accuracy SENSITIVITY was invisible in report.html)
  robust_html <- paste0(
    "<h2>Robustness: maximal vs pruned vs zero-correlation</h2>\n",
    "<p><b>RT model, maximal vs pruned:</b></p>\n",
    ol_cmp_html(cmp_rt, fig_digits, "pruned"),
    "<p><b>RT model, zero-correlation vs maximal:</b></p>\n",
    ol_cmp_html(cmp_rt_zc, fig_digits, "zeroCorr"),
    if (!is.null(m2$fit_acc))
      paste0("<p><b>Accuracy model, maximal vs pruned (log-odds):</b></p>\n",
             ol_cmp_html(cmp_acc, 3, "pruned"),
             "<p><b>Accuracy model, zero-correlation vs maximal (log-odds):</b></p>\n",
             ol_cmp_html(cmp_acc_zc, 3, "zeroCorr")) else "",
    gc_html,
    "<p>", verdict_note, "</p>\n",
    bayes_html,
    bayes_arb_html,
    "<p class='note'>Maximal-model SEs rest on a non-positive-definite ",
    "Hessian when flagged above and are shown for completeness only.</p>\n")

  ## reviewers (and AI drafts) ask why a between-participant
  ## factor has no random slope; say so explicitly, with the reason
  wp_f <- m1$factors[m1$within_p[m1$factors]]
  wi_f <- m1$factors[m1$within_items[m1$factors]]
  bp_f <- setdiff(m1$factors, wp_f)
  slope_ms <- paste0(
    "A random slope was included only for a factor under a grouping ",
    "variable within which it varies",
    if (length(wp_f))
      paste0(" (", paste(wp_f, collapse = ", "),
             " vary within participants)")
    else " (no factor varies within participants)",
    if (length(wi_f))
      paste0("; ", paste(wi_f, collapse = ", "), " vary within items") else "",
    ". ",
    if (length(bp_f))
      paste0("Factors that do not vary within participants (",
             paste(bp_f, collapse = ", "),
             ") have no by-participant slope: their model-matrix column ",
             "is constant within a participant and would be perfectly ",
             "confounded with the participant intercept. The same holds ",
             "for an interaction involving such a factor, because its ",
             "column is proportional to the slope column of its ",
             "within-participant component. These effects are therefore ",
             "carried by the fixed effects alone and tested against the ",
             "between-participant intercept variance, which is why their ",
             "SEs are markedly larger than those of within-participant ",
             "effects. ") else "",
    "The final models were decided as follows.")

  pr_ms <- if (length(m2$prune_log_rt) == 0) {
    paste0("The fixed-effects part (all terms listed below) was combined ",
           "with the maximal random-effects structure justified by the ",
           "design, ", max_str_ms, ", and this structure was supported by ",
           "the data, so it was kept as such")
  } else {
    n_split <- sum(startsWith(m2$prune_log_rt, "Split "))
    paste0("The fixed-effects part (all terms listed below) was combined ",
           "with the maximal random-effects structure justified by the ",
           "design, ", max_str_ms, "; degenerate (singular) parts were then removed ",
           "or split off one at a time (", length(m2$prune_log_rt),
           " pruning step", if (length(m2$prune_log_rt) > 1) "s" else "",
           ") until the first viable model, ", final_str_ms,
           ", was reached. Pruning changes only the random-effects ",
           "structure; the fixed-effects part was the same in every ",
           "candidate model.",
           if (n_split > 0)
             paste0(" A split step removes only the (non-identifiable) ",
                    "correlation of a random-effects block, keeping its ",
                    "intercept and slopes as uncorrelated parts (the || ",
                    "notation); no variance component is dropped in ",
                    "such a step.") else "",
           if (length(pr_dropped) == 0) "" else paste0(
             " The removed random-effect term(s) were: ",
             paste(pr_dropped, collapse = ", "),
             ". Their variance components were estimated at (virtually) zero, ",
             "meaning the data contained no reliable variability for these ",
             "contrasts; retaining them leaves the model degenerate (singular ",
             "fit) without changing the fixed-effect estimates, so removing ",
             "them is the recommended treatment (Bates, Kliegl et al., 2015, ",
             "Parsimonious mixed models, arXiv:1506.04967; Matuschek et al., ",
             "2017, Journal of Memory and Language, 94, 305-315)"))
  }
  contrast_ms <- paste0(
    "All fixed effects were coded with scaled sum (deviation) contrasts ",
    "(contr.sum / nlevels), so each main-effect coefficient equals the number ",
    "of levels times (level mean minus grand mean); for two-level factors ",
    "this is the raw difference between the two level means, and for factors ",
    "with more levels divide the coefficient by the number of levels to get ",
    "the level-versus-grand-mean difference. The intercept is the grand ",
    "mean, and interactions are differences of the lower-order differences.",
    if (length(m1$covariates)) paste0(
      " Continuous covariates (", paste(m1$covariates, collapse = ", "),
      ") were mean-centered before fitting, so covariate coefficients express ",
      "the change per raw unit (multiply by the SD for the change per 1 SD), ",
      "and covariates entered the models as fixed effects only, without ",
      "random slopes (item-level covariates have no by-item slope variation, ",
      "and by-participant covariate slopes are rarely estimable); the ",
      "covariate x factor interactions should therefore be treated as ",
      "somewhat anticonservative.") else "")
  p_ms <- if (identical(fam_rt, "gaussian") && isTRUE(use_kenward_roger) && length(kr_txt) > 0) {
    paste0("For the ", ol_esc(col_dv), " model, Wald z tests are reported, ",
           "supplemented above by type 3 tests with ",
           if (nrow(m1$data) > kr_max_n) "Satterthwaite" else "Kenward-Roger",
           " degrees of freedom (lmerTest)")
  } else if (fam_rt == "gaussian") {
    paste0("For the ", ol_esc(col_dv), " model, Wald z tests are reported",
           if (!isTRUE(use_kenward_roger))
             " (Kenward-Roger tests were not requested: use_kenward_roger = FALSE)"
           else
             "; the Kenward-Roger refit did not complete, so no type 3 table is available")
  } else {
    paste0("For the ", ol_esc(col_dv), " model, Wald z tests (estimate / SE) ",
           "are reported; Kenward-Roger degrees of freedom cannot be ",
           "calculated for gamma GLMMs, so no finite-sample correction was ",
           "possible")
  }
  p_acc_ms <- if (is.null(m2$fit_acc)) "" else paste0(
    ". For accuracy, likelihood-ratio tests are reported, in which each fixed ",
    "effect is removed and the model refitted, as these are more trustworthy ",
    "for binomial GLMMs than Wald tests")
  ## plain-language direction of each reliable effect. For a two-level factor
  ## the coefficient = mean(level 1) - mean(level 2), so a NEGATIVE estimate
  ## means level 1 is the faster/lower one. (v0.3 named the levels in the
  ## opposite order; fixed here. The estimates themselves were always right.)
  ## For factors with more than two levels each contrast column compares one
  ## level against the grand mean (scaled by the number of levels).
  cmp_ms <- if (stats::median(m1$data[[col_dv]]) > 100)
    c("faster", "slower") else c("lower", "higher")
  ol_dir_txt <- function(term, est) {
    ## covariate coefficients (and covariate x factor interactions) get their
    ## own wording: per raw unit and per 1 SD
    if (length(m1$covariates)) {
      parts <- strsplit(term, ":", fixed = TRUE)[[1]]
      wi <- which(parts %in% m1$cov_c)
      if (length(wi)) {
        ci <- match(parts[wi[1]], m1$cov_c)
        fparts <- parts[-wi]
        if (!length(fparts))
          return(paste0("an association of ", ol_num(est, fig_digits), " ",
                        rt_unit, " per raw unit of ", ol_esc(m1$covariates[ci]),
                        " (", ol_num(est * m1$cov_sds[ci], fig_digits), " ",
                        rt_unit, " per 1 SD)"))
        return(paste0("the association of ", ol_esc(m1$covariates[ci]),
                      " with ", ol_esc(col_dv), " differing by ",
                      ol_num(est, fig_digits), " ", rt_unit,
                      " per raw unit between the levels of ",
                      ol_esc(paste(fparts, collapse = " : "))))
      }
    }
    key <- ol_key_of_term(term)
    if (is.na(key))
      return(paste0("the ", ol_esc(term), " contrast (estimate ",
                    ol_num(est, fig_digits), " ", rt_unit, ")"))
    if (grepl(":", key, fixed = TRUE))
      return(paste0("the ", ol_esc(key), " interaction (estimate ",
                    ol_num(est, fig_digits), " ", rt_unit, ")"))
    fc <- key
    nl <- length(m1$levels[[fc]])
    if (nl == 2) {
      lv <- m1$levels[[fc]]
      if (est < 0)
        paste0("the ", ol_esc(fc), " effect, with ", ol_num(-est, fig_digits),
               " ", rt_unit, " ", cmp_ms[1], " responses for ", ol_esc(lv[1]),
               " than for ", ol_esc(lv[2]))
      else
        paste0("the ", ol_esc(fc), " effect, with ", ol_num(est, fig_digits),
               " ", rt_unit, " ", cmp_ms[2], " responses for ", ol_esc(lv[1]),
               " than for ", ol_esc(lv[2]))
    } else {
      j <- suppressWarnings(as.numeric(sub(fc, "", term, fixed = TRUE)))
      j <- if (is.na(j)) 1 else j
      ## shifted lognormal: est comes from the ms table, which already
      ## holds "level minus grand mean"; the raw coefficients (gaussian,
      ## shifted gamma) are nl x (level - grand mean)
      dev <- if (ln_rt) est else est / nl
      paste0("the ", ol_esc(fc), " contrast for level ",
             ol_esc(m1$levels[[fc]][j]), " (its mean deviates ",
             ol_num(dev, fig_digits), " ", rt_unit, " from the grand ",
             "mean, ", if (dev < 0) cmp_ms[1] else cmp_ms[2],
             " than the average of all levels)")
    }
  }
  concl_ms <- if (length(sig_rt) == 0) {
    "None of the fixed effects was reliable (all 95% CIs included zero)"
  } else {
    ## the estimate in REPORT units: for the shifted lognormal the ms effect
    ## (rt_tab_rep), not the log(RT - delta) coefficient, which was printed
    ## with "ms" attached (0.0278 "ms" instead of 13.8 ms)
    descs_ms <- vapply(sig_rt, function(t)
      ol_dir_txt(t, rt_tab_rep$estimate[rt_tab_rep$term == t][1]), character(1))
    paste0("The analysis yielded ", length(sig_rt), " reliable effect",
           if (length(sig_rt) > 1) "s" else "",
           " (95% CI excluding zero): ", paste(descs_ms, collapse = "; "))
  }
  acc_concl_ms <- ""
  if (!is.null(m2$fit_acc)) {
    sig_acc <- character(0)
    if (exists("lrt_tab") && any(!is.na(lrt_tab$p)))
      sig_acc <- lrt_tab$term[!is.na(lrt_tab$p) & lrt_tab$p < 0.05]
    acc_concl_ms <- if (length(sig_acc) == 0)
      " For accuracy, none of the effects was reliable (all likelihood-ratio tests above .05)."
    else
      paste0(" For accuracy, the reliable effects were: ",
             ol_esc(paste(sig_acc, collapse = ", ")), ".")
  }
  ol_pct <- function(p) if (is.na(p)) "NA" else sprintf("%.0f%%", 100 * p)
  s1_ms <- min(typ_rt_eff)
  ## the power sentence covered the FACTORS only, so the summary
  ## understated what the tables report; mirror the typical-size table
  ## exactly (factors, interaction orders with the halving rule,
  ## covariates and factor x covariate interactions)
  rt_pow_labels <- c(factors, ol_int_names, m1$covariates, names(se_covint_rt))
  rt_pow_fracs <- c(rep(1, length(factors)), ol_eff_frac(ol_int_orders),
                    cov_frac_rt, cov_frac_rt / 2)
  pow_f_txt <- paste(vapply(seq_along(se_rt_all), function(j) paste0(
    ol_pct(ol_power_of(s1_ms * rt_pow_fracs[j], se_rt_all[[j]])), " (",
    ol_esc(rt_pow_labels[j]), ")"), character(1)), collapse = ", ")
  pow_extra_txt <- paste(c(
    if (length(ol_int_names))
      "each interaction (assumed half the size of a main effect)" else NULL,
    if (length(m1$covariates))
      "each covariate association (per 1 SD)" else NULL,
    if (length(se_covint_rt))
      "each factor x covariate slope difference (per 1 SD, assumed half a main effect)" else NULL),
    collapse = ", ")
  pow_ms <- paste0("According to the approximate sensitivity analysis above, ",
                   "the study had the following power to detect a difference of ",
                   ol_num(s1_ms, typ_rt_dig), " ", rt_unit, " (the smallest typical size considered) ",
                   "in each factor effect",
                   if (nzchar(pow_extra_txt))
                     paste0(", and for ", pow_extra_txt) else "",
                   ": ", pow_f_txt,
                   " (see the power tables for the other sizes).")
  if (!is.null(m2$fit_acc)) {
    acc_pow_labels <- c(factors, ol_int_names, m1$covariates,
                        names(se_covint_acc))
    pow_acc_txt <- paste(vapply(seq_along(se_acc_all), function(j) paste0(
      ol_pct(ol_power_of(acc_sizes_lo[1] * acc_fracs[j], se_acc_all[[j]])), " (",
      ol_esc(acc_pow_labels[j]), ")"), character(1)), collapse = ", ")
    pow_ms <- paste0(pow_ms, " For accuracy differences the corresponding ",
                     "values were ", pow_acc_txt, ".")
  }
  pkg_ms <- paste0(
    "All analyses were run in R (", R.version.string,
    ") with the lme4 package (Bates, M&auml;chler et al., 2015) for the ",
    "mixed models",
    if (fam_rt == "gamma_shift")
      "; the shifted gamma model was fitted with glmmTMB (Brooks et al., 2017)" else "",
    if (fam_rt == "gaussian" && length(kr_txt) > 0)
      paste0("; ", if (identical(kr_ddf, "Kenward-Roger"))
        "Kenward-Roger" else "Satterthwaite",
        " tests used lmerTest (Kuznetsova, Brockhoff &amp; Christensen, 2017)") else "",
    if (!is.null(m2$fit_acc))
      paste0("; the binomial accuracy model was selected with glmmTMB ",
             "(Brooks et al., 2017) and its final form fitted with lme4::glmer") else "",
    if (bayes_arb$ran)
      "; the Bayesian refits used brms (B&uuml;rkner, 2017)" else "",
    if (outlier_rule == "adjbox") paste0(". Outlier detection used ",
    "the adjusted boxplot method of Hubert &amp; Vandervieren (2008), with ",
    "conservative fences (multiplier ", ol_num(box_coef, 1), ") because ",
    "aggressive outlier exclusion of RT data does more harm than good ",
    "(Miller, 2023).") else ".")
  
  models_html <- paste0(
    "<h2>Summary of the analysis (for the manuscript)</h2>\n<p class='note'>The following text summarizes the analysis in the order it\nwas run, with the actual numbers, so it can be adapted for the Method and\nResults sections of a paper.</p>\n<p>", design_ms, " ", trim_ms, "</p>\n<p>", fam_ms, " ", contrast_ms, " ", slope_ms, " ", pr_ms,
    if (nzchar(hi_slope_ms)) paste0(" ", hi_slope_ms) else "",
    ". The final models were:\n<pre>RT (primary DV): ", fam_sent, "\n  ", ol_esc(call_rt_txt),
    if (!is.null(m2$fit_acc))
      paste0("\n\nAccuracy: binomial GLMM (lme4::glmer, logit link)\n  ",
             ol_esc(call_acc_txt)) else "",
    "</pre>\n<p class='note'>", ol_esc(call_note_txt), "</p>\n<p>", p_ms, p_acc_ms, ".</p>\n<p>", concl_ms, ".", acc_concl_ms, " ", pow_ms, if (nzchar(std_ms)) paste0(" ", std_ms) else "", "</p>\n",
    if (nzchar(bayes_ms)) paste0("<p>", bayes_ms, "</p>\n") else "",
    "<p>", pkg_ms, "</p>")
  ## references cited in the manuscript summary (and the standardized-
  ## effect notes), listed at the end of the manuscript-summary section
  ms_refs_all <- list(
    c("Bates, Kliegl",
      "Bates, D., Kliegl, R., Vasishth, S., &amp; Baayen, H. (2015). ",
      "Parsimonious mixed models. arXiv preprint arXiv:1506.04967. ",
      "<a href='https://doi.org/10.48550/arXiv.1506.04967' target='_blank'>https://doi.org/10.48550/arXiv.1506.04967</a>"),
    c("Bates, M&auml;chler",
      "Bates, D., M&auml;chler, M., Bolker, B., &amp; Walker, S. (2015). ",
      "Fitting linear mixed-effects models using lme4. Journal of ",
      "Statistical Software, 67, 1-48. ",
      "<a href='https://doi.org/10.18637/jss.v067.i01' target='_blank'>https://doi.org/10.18637/jss.v067.i01</a>"),
    c("Brooks et al.",
      "Brooks, M. E., Kristensen, K., Van Benthem, K. J., Magnusson, A., ",
      "Berg, C. W., Nielsen, A., ... &amp; Bolker, B. M. (2017). glmmTMB ",
      "balances speed and flexibility among packages for zero-inflated ",
      "generalized linear mixed modeling. The R Journal Vol. 9/2, 378-400. ",
      "<a href='https://doi.org/10.32614/RJ-2017-066' target='_blank'>https://doi.org/10.32614/RJ-2017-066</a>"),
    c("Brysbaert 2019",
      "Brysbaert, M. (2019). How many participants do we have to ",
      "include in properly powered experiments? A tutorial of power ",
      "analysis with reference tables. Journal of Cognition, 2(1), ",
      "16. ",
      "<a href='https://doi.org/10.5334/joc.72' target='_blank'>https://doi.org/10.5334/joc.72</a>"),
    c("Brysbaert, 2026",
      "Brysbaert, M. (2026). LME-based standardized effect sizes (r and ",
      "R&sup2;) for linear mixed-effects models (Version 2) [Computer ",
      "software]. Zenodo. ",
      "<a href='https://doi.org/10.5281/zenodo.25134279' target='_blank'>https://doi.org/10.5281/zenodo.25134279</a>"),
    c("Brysbaert",
      "Brysbaert, M., &amp; Debeer, D. (2025). How to run linear mixed ",
      "effects analysis for pairwise comparisons? A tutorial and a ",
      "proposal for the calculation of standardized effect sizes. ",
      "Journal of Cognition, 8(1), 5. ",
      "<a href='https://doi.org/10.5334/joc.409' target='_blank'>https://doi.org/10.5334/joc.409</a>"),
    c("B&uuml;rkner",
      "B&uuml;rkner, P.-C. (2017). brms: An R package for Bayesian ",
      "multilevel models using Stan. Journal of Statistical Software, ",
      "80(1), 1-28. ",
      "<a href='https://doi.org/10.18637/jss.v080.i01' target='_blank'>https://doi.org/10.18637/jss.v080.i01</a>"),
    c("Hubert",
      "Hubert, M., &amp; Vandervieren, E. (2008). An adjusted boxplot for ",
      "skewed distributions. Computational Statistics &amp; Data Analysis, ",
      "52(12), 5186-5201. ",
      "<a href='https://doi.org/10.1016/j.csda.2007.11.008' target='_blank'>https://doi.org/10.1016/j.csda.2007.11.008</a>"),
    c("Kuznetsova",
      "Kuznetsova, A., Brockhoff, P. B., &amp; Christensen, R. H. B. ",
      "(2017). lmerTest package: Tests in linear mixed effects models. ",
      "Journal of Statistical Software, 82, 1-26. ",
      "<a href='https://doi.org/10.18637/jss.v082.i13' target='_blank'>https://doi.org/10.18637/jss.v082.i13</a>"),
    c("Matuschek",
      "Matuschek, H., Kliegl, R., Vasishth, S., Baayen, H., &amp; ",
      "Bates, D. (2017). Balancing Type I error and power in linear mixed ",
      "models. Journal of Memory and Language, 94, 305-315. ",
      "<a href='https://doi.org/10.1016/j.jml.2017.01.001' target='_blank'>https://doi.org/10.1016/j.jml.2017.01.001</a>"),
    c("Miller",
      "Miller, J. (2023). Outlier exclusion procedures for reaction time ",
      "analysis: The cures are generally worse than the disease. Journal of ",
      "Experimental Psychology: General, 152(11), 3189. ",
      "<a href='https://doi.org/10.1037/xge0001450' target='_blank'>https://doi.org/10.1037/xge0001450</a>"),
    c("Nakagawa",
      "Nakagawa, S., Johnson, P. C., &amp; Schielzeth, H. (2017). The ",
      "coefficient of determination R2 and intra-class correlation ",
      "coefficient from generalized linear mixed-effects models revisited ",
      "and expanded. Journal of the Royal Society Interface, 14(134), ",
      "20170213. ",
      "<a href='https://doi.org/10.1098/rsif.2017.0213' target='_blank'>https://doi.org/10.1098/rsif.2017.0213</a>"))
  ms_refs_txt <- paste(models_html, std_html, collapse = "\n")
  ms_refs <- vapply(ms_refs_all, function(rr)
    if (grepl(rr[1], ms_refs_txt, fixed = TRUE))
      paste0(rr[-1], collapse = "") else "",
    character(1))
  ms_refs <- ms_refs[nzchar(ms_refs)]
  if (length(ms_refs))
    models_html <- paste0(models_html,
      "\n<h3>References</h3>\n<ul>\n<li>",
      paste(ms_refs, collapse = "</li>\n<li>"), "</li>\n</ul>")
  ## how to summarize the analysis in a manuscript (kept short; the
  ## details are in the sections above and in technical.txt)
  ## v2: the html list is the SHORT layperson version (the user may be
  ## very inexperienced); the full expert checklist, with every detail an
  ## AI assistant needs to draft the text, is the numbered list in
  ## technical.txt, which the note below points to
  sum_gamma_note <- if (fam_rt == "gamma_shift")
    paste0("<li>For the shifted-gamma model, also report the shift (delta) and ",
           "that it stayed below the fastest observed RT.</li>\n")
  else if (ln_rt)
    paste0("<li>For the shifted lognormal model, also report the shift ",
           "(delta), that the tests are on the log(", ol_esc(col_dv),
           " - delta) scale, and that the condition means and effects in ",
           ol_esc(col_dv), " units are the model's mean RTs (the log-scale ",
           "coefficients are in the review section).</li>\n")
  else ""
  models_html <- paste0(models_html,
    "\n<h3>How to summarize this analysis in your manuscript</h3>\n",
    "<ol class='note'>\n",
    "<li>Report the final model above (family, fixed effects and ",
    "random-effects structure) and say that singular terms were pruned ",
    "from the maximal justified structure; word effects marked SENSITIVE ",
    "in the robustness section cautiously (Matuschek et al., 2017).</li>\n",
    "<li>Report estimates with their 95% CIs, not only p-values.</li>\n",
    "<li>Include the standardized effect sizes and say which level you ",
    "report (trial-level C1/C2 or person-level C3/C4).</li>\n",
    sum_gamma_note,
    "<li>Do not claim an absence for a non-significant effect without ",
    "checking the power section: a non-significant effect with low power ",
    "is an absence of evidence, not evidence of absence.</li>\n",
    "<li>Keep the model-based marginal means and the observed cell means ",
    "distinct, and say which one you report.</li>\n",
    "<li>Cite the sources in the reference list below where relevant.</li>\n",
    "</ol>\n",
    "<p class='note'>This is the short version. The full checklist with all ",
    "details (for an expert or an AI assistant drafting the text) is in ",
    "technical.txt, section HOW TO SUMMARIZE THIS ANALYSIS.</p>\n")
  
  ## caption addendum when the figures pool over remaining factors
  fig_cap_pool <- if (length(factors) > 2)
    paste0(" With more than two factors the figure pools over the remaining factors (",
           ol_esc(paste(setdiff(factors, c(fig1_x, fig1_l)), collapse = ", ")), ").") else ""
  
  ## ------------------------- HTML assembly -------------------------------------
  css <- "body{font-family:Georgia,serif;max-width:820px;margin:2em auto;padding:0 1em;color:#222}h1{font-size:1.5em;margin-bottom:0.2em}h2{font-size:1.2em;border-bottom:1px solid #999;margin-top:1.6em}.meta{color:#666;font-size:0.9em}table{border-collapse:collapse;margin:1em 0;font-size:0.95em}th,td{border:1px solid #bbb;padding:4px 10px;text-align:right}th{background:#eee}td:first-child,th:first-child{text-align:left}.note{font-size:0.85em;color:#555}pre.model{font-size:1em;background:none;padding:0}figure{margin:1.5em 0}figcaption{font-size:0.9em;color:#555}svg{max-width:100%;height:auto}pre{background:#f6f6f6;padding:0.8em;font-size:0.8em;overflow-x:auto}"
  
  settings_txt <- c(
    sprintf("Data file: %s (sheet %s)", data_file, sheet_no),
    sprintf("columns: participant = %s, item = %s, factors = %s, covariates = %s, DV = %s, accuracy = %s",
            col_part, if (nzchar(col_item)) col_item else "(none)",
            paste(factors, collapse = ", "),
            if (length(m1$covariates)) paste(m1$covariates, collapse = ", ") else "(none)",
            col_dv, col_acc),
    sprintf("keep_correct = %s, acc_correct_val = %s",
            keep_correct, acc_correct_val),
    sprintf("dv bounds = [%s, %s], outlier_rule = %s, scope = %s, box_coef = %s",
            dv_min, dv_max, outlier_rule, outlier_scope, box_coef),
    sprintf("family_choice = %s, skew_gamma_min = %s",
            family_choice, skew_gamma_min),
    sprintf("gaussian_companion = %s (RT only; inverse = 1000/DV, log = log(DV - delta), none)",
            gaussian_companion),
    sprintf("shift: step = %s, margin = %s, refine = %s",
            shift_step, shift_margin, shift_refine),
    sprintf("pruning: singular_tol = %s, corr_tol = %s, max_prune_steps = %s",
            singular_tol, corr_tol, max_prune_steps),
    sprintf("time limits: stage3_deadline_min = %s (soft), fit_timeout_min = %s (hard, per fit)",
            stage3_deadline_min, fit_timeout_min),
    sprintf("accuracy: acc_max_error_rate = %s (ceiling skip), accuracy_analysis = %s",
            acc_max_error_rate, accuracy_analysis),
    sprintf("report_zero_corr = %s, USE_PARALLEL = %s",
            report_zero_corr, USE_PARALLEL),
    sprintf(paste0("reports: use_kenward_roger = %s (gaussian only; ",
                    "resolved df: %s), use_lrt_accuracy = %s"),
            kr_req_disp, kr_ddf, use_lrt_accuracy),
    sprintf("bayes_arbiter = %s", as.character(bayes_arbiter)),
    sprintf("bayes_backend = %s", bayes_backend),
    sprintf("typical sizes: RT = %s (%s), accuracy = %s (%% points)",
            paste(ol_num(typ_rt_eff, typ_rt_dig), collapse = "/"), rt_unit,
            paste(typ_acc_sizes, collapse = "/")),
    sprintf("R: %s", R.version.string),
    sprintf("lme4: %s", as.character(utils::packageVersion("lme4"))),
    if (fam_rt == "gamma_shift")
      sprintf("glmmTMB: %s", as.character(utils::packageVersion("glmmTMB"))) else NULL,
    if (ln_rt) sprintf(paste0("RT family: shifted lognormal, delta = %.1f ms (%s; audit %s; ",
                              "shift_audit_nsim = %d, shift_audit_B = %d, seed = %d; ",
                              "profile-likelihood cross-check %.1f ms)"),
                       sh$delta, sh_src_txt, sh$verdict, as.integer(shift_audit_nsim),
                       as.integer(shift_audit_B), as.integer(shift_audit_seed),
                       sh$ml_delta) else NULL)
  
  p_foot <- if (identical(fam_rt, "gaussian") && isTRUE(use_kenward_roger) && length(kr_txt) > 0) {
    paste0("<p class='note'>p-values are Wald z tests (estimate / SE) from ",
           "the pruned model; type 3 tests with ", kr_ddf, " degrees of ",
           "freedom are in the ", kr_ddf, " section. Treat the Wald z tests ",
           "as approximate.</p>")
  } else if (fam_rt == "gaussian") {
    paste0("<p class='note'>p-values are Wald z tests (estimate / SE) from ",
           "the pruned model, with no degrees-of-freedom correction ",
           "(e.g. Kenward-Roger",
           if (!isTRUE(use_kenward_roger)) "; Kenward-Roger tests were not requested (use_kenward_roger = FALSE)" else "",
           "); treat them as approximate.</p>")
  } else {
    paste0("<p class='note'>p-values are Wald z estimates (estimate / SE): ",
           "Kenward-Roger degrees of freedom cannot be calculated for the ",
           "gamma (GLMM) family, so no degrees-of-freedom correction is ",
           "available; treat them as approximate.</p>")
  }
  max_caveat <- paste0(
    "<p class='note'>Model caveats: the maximal random structure (",
    ol_max_txt(ol_build_terms(m1, col_part, col_item), col_part, col_item),
    ") did not yield a trustworthy variance-covariance estimate",
    if (m2$singular_rt) "; even after pruning the final model carries a singularity warning" else "",
    ". The reported (pruned) model is ",
    ol_max_txt(m2$re_terms_rt, col_part, col_item), ". ",
    if (length(sens_rt) == 0 && length(sens_acc) == 0)
      paste0("Fixed effects were unchanged (within ",
             sprintf("%.0f%%", 100 * stable_tol), ", or less than ",
             ol_num(stable_se_frac, 2), " SE for estimates near zero",
             ") across the maximal, pruned and zero-correlation variants ",
             "(see technical.txt), so the conclusions do not depend on ",
             "this choice.")
    else
      paste0("Some fixed effects differed across these variants (",
             ## name the MODEL of each sensitive term: this caveat sits in
             ## the RT section, and listing accuracy terms without saying
             ## so suggested the RT estimates were sensitive when the RT
             ## robustness tables were all STABLE
             paste(c(if (length(sens_rt))
                       paste0("RT: ", paste(unique(sens_rt), collapse = ", "))
                     else "RT: none",
                     if (length(sens_acc))
                       paste0("accuracy: ", paste(unique(sens_acc), collapse = ", "))),
                   collapse = "; "),
             ## name the arbiter results directly when they
             ## exist; "when available" only while they are absent
             "): see the robustness comparison and ",
             if (isTRUE(bayes_arb$ran))
               "the Bayesian arbiter results in the Robustness section "
             else "the Bayesian arbiter results (when available) ",
             "before drawing conclusions for these effects."),
    if (length(m1$covariates)) paste0(
      " Covariates (", paste(m1$covariates, collapse = ", "),
      ") enter as fixed effects only: the random structure contains no ",
      "covariate slopes (item-level covariates have no by-item slope ",
      "variation; by-participant covariate slopes are rarely estimable), so ",
      "covariate coefficients and covariate x factor interactions should be ",
      "treated as somewhat anticonservative.") else "",
    "</p>")
  
  ## ---------------- figure 3: covariate partial-effect plots (visreg style) ----
  ## For each continuous IV: partial residuals against the RAW covariate
  ## (visreg presentation). The partial residual of row i = response
  ## residual + the model's covariate contribution; because the gamma shift
  ## delta cancels (the model predicts y - delta), the raw-DV scale needs no
  ## extra offset. The line is the model-implied association: for additive
  ## covariates exactly linear; when the covariate is crossed with factors
  ## the contribution is piecewise linear per factor combination, and the
  ## drawn line is its least-squares marginalization (the average
  ## conditional association).
  cov_figs_html <- ""
  cov_figs_txt <- character(0)
  if (length(m1$covariates)) {
    b_fig <- lme4::fixef(m2$fit_rt); if (is.list(b_fig)) b_fig <- b_fig$cond
    mm_fig <- stats::model.matrix(stats::as.formula(paste("~", fixed_str)), m1$data)
    fig_cov_html <- lapply(seq_along(m1$covariates), function(ci) {
      cv <- m1$covariates[ci]; cc <- m1$cov_c[ci]
      ccols <- colnames(mm_fig)[vapply(strsplit(colnames(mm_fig), ":", fixed = TRUE),
                                      function(p) cc %in% p, TRUE)]
      if (!length(ccols))
        return(paste0("<p>[covariate ", ol_esc(cv), " not found in the model terms]</p>"))
      contrib <- as.vector(mm_fig[, ccols, drop = FALSE] %*% b_fig[ccols])
      ## the fitted model predicts the SHIFTED DV (DV - delta), so the raw-DV
      ## partial residual (DV - fitted) ALREADY contains one delta: do NOT
      ## add it again to the points; the drawn LINE (the covariate
      ## contribution, ~0-centered) needs + delta to sit on the same scale
      del_fig <- if (fam_rt == "gamma_shift") sh$delta else 0
      ## v2: the shifted lognormal predicts log(RT - delta); its partial
      ## residuals are drawn on that (model) scale, labelled as such
      resid_p <- (if (ln_rt) m1$data$.dv_logshift else m1$data[[col_dv]]) -
        stats::fitted(m2$fit_rt)
      py <- resid_p + contrib
      ## the model-implied association on the same scale: LS marginalization
      ## of the (piecewise-linear, when crossed) contribution, with a 95% CI
      ## band for the marginalized line
      xfig <- m1$data[[cv]]
      pfig <- stats::predict(stats::lm(contrib ~ xfig), se.fit = TRUE)
      o <- order(xfig)
      zq_f <- stats::qnorm(0.975)
      ## FILE-SIZE GUARD: with tens of thousands of rows the SVG
      ## embedded one path per point and ~2 x N polygon vertices (a
      ## 73,843-point file produced a 42 MB report.html). Deterministic subsample of
      ## the POINT CLOUD (seeded; evenly spread over the x range by drawing
      ## from the sorted order), and ~200 decimated vertices for the line
      ## and band (both are smooth; the fit itself uses ALL rows).
      n_fig <- length(xfig)
      fig_max_pts <- 5000
      set.seed(20261132)
      keep_i <- if (n_fig > fig_max_pts) {
        sort(o[stats::quantile(seq_along(o),
                               probs = seq(0, 1, length.out = fig_max_pts),
                               type = 1)])
      } else seq_len(n_fig)
      poly_i <- unique(o[round(seq(1, length(o), length.out = 200))])
      pts_note <- if (n_fig > fig_max_pts)
        paste0("; the point cloud is a deterministic subsample of ",
               fig_max_pts, " of ", n_fig,
               " points for file size (the line and band use all rows)")
      else ""
      svg <- ol_fig_svg({
        graphics::par(mar = c(4.5, 4.5, 2, 1), las = 1, cex.lab = 1.1)
        graphics::plot(xfig[keep_i], py[keep_i], pch = 1, cex = 0.4,
                       col = grDevices::adjustcolor("#999999", 0.45),
                       xlab = cv,
                       ylab = paste(col_dv, "(partial residual + covariate effect)"))
        ## no grid lines here: behind tens of thousands of dots a horizontal
        ## grid line reads as a white band across the cloud
        graphics::polygon(c(xfig[poly_i], rev(xfig[poly_i])),
                          c(pfig$fit[poly_i] + zq_f * pfig$se.fit[poly_i] + del_fig,
                            rev(pfig$fit[poly_i] - zq_f * pfig$se.fit[poly_i] + del_fig)),
                          col = grDevices::adjustcolor("#1f77b4", 0.15),
                          border = NA)
        graphics::lines(xfig[poly_i], pfig$fit[poly_i] + del_fig, col = "#1f77b4", lwd = 2)
      }, w = 6, h = 4.5)
      est_c <- unname(b_fig[cc])
      se_c <- if (cc %in% rt_tab$term) rt_tab$se[rt_tab$term == cc] else NA_real_
      fig_main <- paste0(
        "<figure>", svg, "\n<figcaption>Partial-effect plot (visreg style) for ",
        ol_esc(cv), ": gray dots are partial residuals (the DV with all ",
        "other model terms removed, plus this covariate's contribution), on ",
        "the RAW covariate scale; the blue line is the model-implied association ",
        "with its 95% CI band (shaded) ",
        "(", ol_num(est_c, fig_digits), " ", rt_unit, " per raw unit, ",
        ol_num(est_c * m1$cov_sds[ci], fig_digits), " ", rt_unit,
        " per 1 SD; SE ", ol_num(se_c, fig_digits),
        if (cov_cross) "; averaged over factor combinations when the covariate interacts with factors" else "",
        pts_note, ").</figcaption></figure>")
      ## interaction figures: when this covariate is CROSSED with factor(s),
      ## one extra figure per crossed factor with the same partial residuals
      ## COLORED by factor level and one model-implied regression line per
      ## level. The per-level slope = the covariate main effect + the level's
      ## contrast weights times the interaction coefficients; with scaled
      ## sum contrasts the other factors sit at their average (contrast 0),
      ## so each line is the marginal association within that level
      figs_int <- character(0)
      for (fc in factors) {
        int_nms <- colnames(mm_fig)[vapply(
          strsplit(colnames(mm_fig), ":", fixed = TRUE),
          function(p) length(p) == 2 && cc %in% p &&
            any(sub("[0-9]+$", "", p[!p %in% cc]) == fc), TRUE)]
        if (!length(int_nms)) next
        lvls <- m1$levels[[fc]]
        Cf <- contrasts(m1$data[[fc]])
        cand <- paste0(fc, seq_len(ncol(Cf)), ":", cc)
        if (!all(cand %in% int_nms)) next
        slope_lv <- as.vector(unname(b_fig[cc]) + Cf %*% b_fig[cand])
        pal_f <- c("#1f77b4", "#d62728", "#2ca02c", "#9467bd",
                   "#8c564b", "#e377c2", "#7f7f7f", "#bcbd22")
        li_idx <- match(as.character(m1$data[[fc]]), lvls)
        svg_i <- ol_fig_svg({
          graphics::par(mar = c(4.5, 4.5, 2, 1), las = 1, cex.lab = 1.1)
          graphics::plot(xfig[keep_i], py[keep_i], pch = 16, cex = 0.35,
                         col = grDevices::adjustcolor(pal_f[li_idx][keep_i], 0.45),
                         xlab = cv,
                         ylab = if (ln_rt)
                           paste0("log(", col_dv, " - ", ol_num(sh$delta, 0),
                                  ") (partial residual + covariate effect)")
                         else paste(col_dv, "(partial residual + covariate effect)"))
          for (li in seq_along(lvls))
            ## cov_c = x - mean, so the line is y = delta + slope * (x - mean)
            graphics::abline(a = del_fig - slope_lv[li] * m1$cov_means[ci],
                             b = slope_lv[li],
                             col = pal_f[((li - 1) %% length(pal_f)) + 1], lwd = 2)
          graphics::legend("topright", legend = lvls,
                           col = pal_f[((seq_along(lvls) - 1) %% length(pal_f)) + 1],
                           lwd = 2, bty = "n", cex = 0.9)
        }, w = 6, h = 4.5)
        sl_txt <- paste(vapply(seq_along(lvls), function(li) paste0(
          ol_esc(lvls[li]), " = ", ol_num(slope_lv[li], fig_digits),
          " ", rt_unit), character(1)), collapse = ", ")
        int_txt <- if (length(cand) == 1) {
          se_i <- if (cand %in% rt_tab$term)
            rt_tab$se[rt_tab$term == cand] else NA_real_
          paste0("the slope difference is the ", ol_esc(cand),
                 " interaction (est ", ol_num(unname(b_fig[cand]), fig_digits),
                 ", SE ", ol_num(se_i, fig_digits), " ", rt_unit, ")")
        } else {
          paste0("the slope differences are the ",
                 ol_esc(paste(cand, collapse = ", ")), " interactions")
        }
        figs_int <- c(figs_int, paste0(
          "<figure>", svg_i, "\n<figcaption>Interaction plot for ",
          ol_esc(cv), " x ", ol_esc(fc), ": the same partial residuals as ",
          "above, colored by ", ol_esc(fc), " level; the lines are the ",
          "model-implied associations per level (slopes per raw unit: ",
          sl_txt, "; ", int_txt, ").</figcaption></figure>"))
      }
      paste(c(fig_main, figs_int), collapse = "\n")
    })
    cov_figs_html <- paste(fig_cov_html, collapse = "\n")
    cov_figs_txt <- "===== COVARIATE PARTIAL-EFFECT PLOTS ====="
    cat(sprintf("Covariate partial-effect figures: %d\n", length(m1$covariates)))
  }
  
  ## ---------------- post-hoc condition means (stage 3) ------------------------
  ## Meta-analysis-style estimated condition means with Wald 95% CIs: one
  ## horizontal forest figure for the main effects (pooled); interaction
  ## families are rendered as tables only (figures dropped per user review). Computed in base R as
  ## linear combinations of the fitted fixed effects (no emmeans dependency):
  ## each row averages the prediction grid's model matrix with equal weights
  ## over the marginalized factors, so the numbers match the coefficient
  ## table exactly. Filled dots: model means; open circles: observed
  ## unweighted cell means; dashed line: posthoc_ref_line.
  ph_z <- stats::qnorm(0.975)
  
  ## v2: SIMULTANEOUS (FAMILYWISE) CIs for the post-hoc difference tables.
  ## The per-comparison 95% CIs of a family of m comparisons do not give
  ## 95% familywise coverage, so readers who read "the CI excludes 0" as a
  ## test are working at a per-comparison error rate. The difference tables
  ## therefore also carry Bonferroni-widened intervals per family of
  ## comparisons (all contrasts / all pairs of ONE factor; interactions
  ## form their own family; m = 1 keeps the ordinary 95% CI). report.html
  ## shows the simultaneous interval (an interval crossing 0 is honestly
  ## non-significant at the familywise level); technical.txt prints both.
  ## Bonferroni (not Sidak): valid under any dependence between the
  ## contrasts (they share the model's vcov).
  ph_zf <- function(m) if (m <= 1L) ph_z else stats::qnorm(1 - 0.05 / (2 * m))
  ph_add_simci <- function(tab, fam) {
    if (is.null(tab) || nrow(tab) == 0) return(tab)
    m <- vapply(fam, function(k) sum(fam == k), integer(1))
    zf <- vapply(m, ph_zf, 1)
    tab$lo2 <- tab$mu - zf * tab$se
    tab$hi2 <- tab$mu + zf * tab$se
    tab$fam_n <- m
    tab
  }
  ## family key of a model coefficient: the term with the contrast-column
  ## numbers stripped ("Relation1:SOA1" -> "Relation:SOA")
  ph_famkey <- function(nms) vapply(nms, function(nm)
    paste(sub("[0-9]+$", "", strsplit(nm, ":", fixed = TRUE)[[1]]),
          collapse = ":"), character(1))
  
  ## visual separator between the post-hoc subsections (families and
  ## difference sections), so the block does not look cluttered
  ph_sep <- "\n<div style='height:1.4em'></div>\n"
  
  ## prediction grid over ALL factor levels, with the same scaled contrasts as
  ## the fitted data (so model.matrix reproduces the fit's design columns)
  ph_cellgrid <- local({
    g <- expand.grid(rev(lapply(factors, function(f) m1$levels[[f]])),
                     stringsAsFactors = FALSE)
    names(g) <- rev(factors); g <- g[, factors, drop = FALSE]
    for (f in factors) {
      g[[f]] <- factor(g[[f]], levels = m1$levels[[f]])
      contrasts(g[[f]]) <- contrasts(m1$data[[f]])
    }
    ## covariates are held at their MEAN (the centered copies are 0 there);
    ## every post-hoc mean is therefore a conditional mean at average
    ## covariate values
    for (cc in m1$cov_c) g[[cc]] <- 0
    g
  })
  ph_X <- stats::model.matrix(stats::as.formula(paste("~", fixed_str)), ph_cellgrid)
  
  ## one family of condition rows: by = factor(s) defining the rows, all
  ## remaining factors marginalized with equal weights
  ph_family <- function(fit, by, fam, delta, obs_cells) {
    b <- lme4::fixef(fit); if (is.list(b)) b <- b$cond
    V <- stats::vcov(fit); if (is.list(V)) V <- V$cond
    ## align b and V to the design matrix. Rank-deficient designs (a missing
    ## design cell, aliased columns) have unestimable columns: lme4/glmmTMB
    ## drop them from vcov (glmmTMB keeps NA coefficients, lme4 NAs too), so
    ## the post-hoc means are computed from the estimable columns only, with
    ## a NOTE naming what was dropped, instead of turning every mean into NA
    cX <- colnames(ph_X)
    bb <- b[cX]
    okc <- cX[!is.na(bb) & cX %in% colnames(V)]
    okc <- okc[okc %in% colnames(V)]
    if (length(okc) < length(cX))
      cat(paste0("NOTE: ", length(cX) - length(okc),
                 " fixed-effect column(s) unestimable (rank deficiency, e.g. an empty design cell): ",
                 paste(setdiff(cX, okc), collapse = ", "),
                 "; post-hoc means use the estimable columns only\n"))
    combos <- expand.grid(lapply(by, function(f) m1$levels[[f]]),
                          stringsAsFactors = FALSE)
    names(combos) <- by
    eta <- se <- obs <- numeric(nrow(combos))
    lnm <- vector("list", nrow(combos))
    for (r in seq_len(nrow(combos))) {
      sel <- rep(TRUE, nrow(ph_cellgrid))
      for (f in by) sel <- sel & ph_cellgrid[[f]] == combos[[f]][r]
      if (fam == "lognormal_shift") lnm[[r]] <- ln_mean(which(sel))
      L <- colMeans(ph_X[sel, okc, drop = FALSE])
      eta[r] <- sum(L * b[okc])
      se[r]  <- sqrt(drop(t(L) %*% V[okc, okc, drop = FALSE] %*% L))
      osel <- rep(TRUE, nrow(obs_cells))
      for (f in by) osel <- osel & as.character(obs_cells[[f]]) == combos[[f]][r]
      v <- obs_cells$mean[osel]
      obs[r] <- if (length(v)) mean(v, na.rm = TRUE) else NA_real_
    }
    off <- if (fam == "gamma_shift") delta else 0
    if (fam == "lognormal_shift") {
      ## v2: mean RT in ms, delta + mean over the cells of
      ## exp(eta + v / 2); CI by the delta method on log(m - delta)
      mu <- vapply(lnm, function(z) z$m, 1)
      se <- vapply(lnm, function(z) z$se, 1)
      lo <- vapply(lnm, function(z) z$lo, 1)
      hi <- vapply(lnm, function(z) z$hi, 1)
    } else if (fam == "binomial") {
      mu <- 100 * stats::plogis(eta)
      lo <- 100 * stats::plogis(eta - ph_z * se)
      hi <- 100 * stats::plogis(eta + ph_z * se)
      obs <- 100 * obs
    } else {
      mu <- off + eta
      lo <- off + eta - ph_z * se
      hi <- off + eta + ph_z * se
    }
    lab <- if (length(by) == 1)
      paste0(by, ": ", as.character(combos[[by]]))
    else
      do.call(paste, c(lapply(by, function(f) as.character(combos[[f]])),
                       list(sep = ", ")))
    data.frame(lab, mu, se, lo, hi, obs, stringsAsFactors = FALSE)
  }
  
  ## the reference line (returned on the same scale as the means)
  ph_refval <- function(fit, fam, delta) {
    if (posthoc_ref_line == "none") return(NA_real_)
    if (posthoc_ref_line == "zero") return(0)
    b <- lme4::fixef(fit); if (is.list(b)) b <- b$cond
    if (fam == "binomial") 100 * stats::plogis(b[["(Intercept)"]])
    else if (fam == "lognormal_shift") ln_delta + mean(ln_ex)
    else (if (fam == "gamma_shift") delta else 0) + b[["(Intercept)"]]
  }
  
  ## horizontal forest figure (captured as inline SVG by ol_fig_svg)
  ## The left margin used to grow with the label length in LINES
  ## (0.34 x nchar), on a figure of fixed width: long contrast labels such
  ## as "word_type effect (...) at pair_type = different, minus its
  ## average" took ~33 lines of margin and squeezed the plotting region
  ## into a sliver (unreadable axis, clipped x label). Now the labels are
  ## wrapped at ~40 characters, the margin is set in INCHES from the
  ## measured text width, and the figure widens so the plotting region
  ## always keeps at least 3.5 inches.
  ph_fig <- function(tab, ref, xlab, w = 7) {
    labs <- vapply(as.character(tab$lab), function(s)
      paste(strwrap(s, width = 40), collapse = "\n"), character(1),
      USE.NAMES = FALSE)
    n_ln <- vapply(strsplit(labs, "\n", fixed = TRUE), length, integer(1))
    longest <- max(nchar(unlist(strsplit(labs, "\n", fixed = TRUE))), 1)
    lab_in_est <- 0.075 * longest + 0.5   # rough, for the device width only
    w_fig <- max(w, lab_in_est + 3.5 + 0.3)
    h_fig <- max(1.8, 0.22 * sum(n_ln) + 0.25 * nrow(tab) + 1.1)
    ol_fig_svg({
      n <- nrow(tab); ys <- rev(seq_len(n))
      lim <- range(c(tab$lo, tab$hi, tab$obs, ref), na.rm = TRUE)
      pd <- diff(lim); if (!is.finite(pd) || pd <= 0) pd <- max(abs(lim), 1)
      lim <- lim + c(-0.07, 0.07) * pd
      ## measured label width (inches) on the open device
      lab_in <- max(graphics::strwidth(labs, units = "inches", cex = 0.85))
      graphics::par(mai = c(0.9, lab_in + 0.5, 0.1, 0.25), las = 1)
      graphics::plot(NA, NA, xlim = lim, ylim = c(0.4, n + 0.6),
                     xlab = xlab, ylab = "", yaxt = "n", bty = "l")
      if (!is.na(ref)) graphics::abline(v = ref, lty = 2, col = "#999999")
      graphics::arrows(tab$lo, ys, tab$hi, ys, angle = 90, code = 3,
                       length = 0.04, lwd = 1.5)
      graphics::points(tab$mu, ys, pch = 16, cex = 1.0)
      if (any(!is.na(tab$obs)))
        graphics::points(tab$obs, ys, pch = 1, cex = 0.9)
      graphics::axis(2, at = ys, labels = labs, tick = FALSE, cex.axis = 0.85,
                     padj = 0.5)
    }, w = w_fig, h = h_fig)
  }
  
  ## one family rendered as HTML (figure + numbers table)
  ph_family_html <- function(fm) {
    show_fig <- isTRUE(fm$fig)
    ref <- ph_refval(fm$fit, fm$fam, fm$delta)
    fig <- if (show_fig) ph_fig(fm$tab, ref, fm$xlab) else NULL
    rows <- vapply(seq_len(nrow(fm$tab)), function(r) paste0(
      "<tr><td>", ol_esc(fm$tab$lab[r]), "</td><td>",
      ol_num(fm$tab$mu[r], fig_digits), "</td><td>[",
      ol_num(fm$tab$lo[r], fig_digits), ", ",
      ol_num(fm$tab$hi[r], fig_digits), "]</td><td>",
      ol_num(fm$tab$obs[r], 1), "</td></tr>"), character(1))
    paste0("<h3>", ol_esc(fm$title), "</h3>\n",
           if (show_fig) paste0("<figure>", fig, "</figure>\n") else "",
           "<table>\n<tr><th>condition</th><th>model mean</th><th>95% CI</th>",
           "<th>observed</th></tr>\n", paste(rows, collapse = "\n"), "</table>")
  }
  
  ## differences between conditions: the fixed-effect contrasts themselves,
  ## one row per coefficient with a zero reference line (shows users that
  ## difference CIs are much narrower than the condition-mean CIs)
  ph_diff_table <- function(fit) {
    b <- lme4::fixef(fit); if (is.list(b)) b <- b$cond
    V <- stats::vcov(fit); if (is.list(V)) V <- V$cond
    nms <- names(b)
    se <- sqrt(diag(V)[nms])
    keep <- nms != "(Intercept)" & !is.na(b) & nms %in% colnames(V)
    ph_add_simci(data.frame(lab = nms[keep], mu = b[keep], se = se[keep],
               lo = b[keep] - ph_z * se[keep], hi = b[keep] + ph_z * se[keep],
               obs = NA_real_, stringsAsFactors = FALSE),
               ph_famkey(nms[keep]))
  }
  ## layperson-friendly accuracy differences: pairwise differences between
  ## the marginal condition means of each factor (the same means as the
  ## tables above), converted to % correct with delta-method CIs; the
  ## log-odds contrast table stays in technical.txt
  ph_diff_table_pct <- function(fit) {
    b <- lme4::fixef(fit); if (is.list(b)) b <- b$cond
    V <- stats::vcov(fit); if (is.list(V)) V <- V$cond
    cX <- colnames(ph_X)
    bb <- b[cX]
    okc <- cX[!is.na(bb) & cX %in% colnames(V)]
    if (length(okc) == 0) return(NULL)
    Vv <- V[okc, okc, drop = FALSE]
    out <- NULL
    for (f in factors) {
      levs <- m1$levels[[f]]
      if (length(levs) < 2) next
      eta <- numeric(length(levs))
      Ls <- matrix(0, nrow = length(levs), ncol = length(okc),
                   dimnames = list(levs, okc))
      for (i in seq_along(levs)) {
        sel <- ph_cellgrid[[f]] == levs[i]
        Ls[i, ] <- colMeans(ph_X[sel, okc, drop = FALSE])
        eta[i] <- sum(Ls[i, ] * b[okc])
      }
      for (i in seq_len(length(levs) - 1))
        for (j in (i + 1):length(levs)) {
          p1 <- stats::plogis(eta[i]); p2 <- stats::plogis(eta[j])
          d <- 100 * (p1 - p2)
          ## gradient of 100*(plogis(e1) - plogis(e2)) w.r.t. b
          grad <- 100 * (p1 * (1 - p1)) * Ls[i, ] -
                  100 * (p2 * (1 - p2)) * Ls[j, ]
          se <- sqrt(drop(grad %*% Vv %*% grad))
          out <- rbind(out, data.frame(
            lab = paste0(f, ": ", levs[i], " - ", levs[j]),
            fam = f, mu = d, se = se,
            lo = d - ph_z * se, hi = d + ph_z * se,
            obs = NA_real_, stringsAsFactors = FALSE))
        }
    }
    ph_add_simci(out, out$fam)
  }

  ## readable row labels for the difference figures: for two-level factors the
  ## coefficient names are the main effects / interaction (trailing contrast
  ## column numbers stripped); other coefficients keep their raw names
  ph_diff_labels <- function(nms) {
    vapply(nms, function(nm) {
      parts <- strsplit(nm, ":", fixed = TRUE)[[1]]
      fs <- sub("[0-9]+$", "", parts)
      two <- all(vapply(fs, function(f)
        f %in% factors && length(m1$levels[[f]]) == 2, logical(1)))
      if (!two) return(nm)
      if (length(parts) == 1) paste0(fs, " (main effect)")
      else paste0(paste(fs, collapse = " x "), " (interaction)")
    }, character(1), USE.NAMES = FALSE)
  }
  ph_diff_html <- function(tab, xlab, title, digits) {
    fig_tab <- tab
    fig_tab$lab <- ph_diff_labels(tab$lab)
    sim <- nrow(tab) > 0 && any(tab$fam_n > 1L)
    if (sim) { fig_tab$lo <- tab$lo2; fig_tab$hi <- tab$hi2 }
    fig <- ph_fig(fig_tab, 0, xlab)
    clo <- if (sim) tab$lo2 else tab$lo
    chi <- if (sim) tab$hi2 else tab$hi
    rows <- vapply(seq_len(nrow(tab)), function(r) paste0(
      "<tr><td>", ol_esc(tab$lab[r]), "</td><td>",
      ol_num(tab$mu[r], digits), "</td><td>[",
      ol_num(clo[r], digits), ", ", ol_num(chi[r], digits),
      "]</td></tr>"), character(1))
    paste0("<h3>", ol_esc(title), "</h3>\n<figure>", fig, "</figure>\n",
           "<table>\n<tr><th>contrast</th><th>difference</th><th>",
           if (sim) "CI (familywise)" else "95% CI",
           "</th></tr>\n",
           paste(rows, collapse = "\n"), "</table>",
           if (sim) paste0(
             "\n<p class='note'>The intervals are simultaneous (slightly ",
             "widened, Bonferroni within each factor's set of comparisons, ",
             "familywise error 5%): a difference whose interval crosses 0 is ",
             "not significant. The ordinary per-comparison 95% intervals are ",
             "in technical.txt.</p>") else "")
  }
  ph_diff_txt <- function(tab, xlab, digits) {
    sim <- nrow(tab) > 0 && any(tab$fam_n > 1L)
    c(paste0("Differences between conditions (fixed effects) [", xlab, "]:"),
      if (sim) c("  Two intervals per row: the ordinary per-comparison 95% CI",
                 "  and the simultaneous CI (Bonferroni within each factor's",
                 "  set of comparisons; familywise error 5% per family, i.e.",
                 "  level 100 * (1 - 0.05 / m) per comparison). A difference",
                 "  is familywise significant only if the simultaneous CI",
                 "  excludes 0.") else NULL,
      vapply(seq_len(nrow(tab)), function(r) {
        base <- paste0("  ", tab$lab[r], ": ", ol_num(tab$mu[r], digits),
                       " [", ol_num(tab$lo[r], digits), ", ",
                       ol_num(tab$hi[r], digits), "]")
        if (sim && tab$fam_n[r] > 1L)
          paste0(base, "; simultaneous ",
                 ol_num(100 * (1 - 0.05 / tab$fam_n[r]), 1), "% CI [",
                 ol_num(tab$lo2[r], digits), ", ",
                 ol_num(tab$hi2[r], digits), "] (Bonferroni over ",
                 tab$fam_n[r], " comparisons)")
        else base
      }, character(1)))
  }
  
  posthoc_html <- ""
  posthoc_txt <- character(0)
  posthoc_rt <- list(); posthoc_acc <- list()
  if (posthoc_means) {
    ph_delta <- if (fam_rt == "gamma_shift" || ln_rt) sh$delta else 0
    ph_xlab <- paste0(col_dv, if (fam_rt == "gamma_shift" || ln_rt) " (ms)" else "")
    ## the shifted lognormal means are computed by ph_family's ms branch
    ph_famrt <- if (ln_rt) "lognormal_shift" else fam_rt
    ## RT families: main effects pooled, then one per two-way interaction
    ph_fams <- list(list(
      fit = m2$fit_rt, fam = ph_famrt, delta = ph_delta, xlab = ph_xlab,
      fig = TRUE,
      title = "Main effects (marginal means, averaged over the other factors)",
      tab = do.call(rbind, lapply(factors, function(f)
        ph_family(m2$fit_rt, f, ph_famrt, ph_delta, m1$cell_table)))))
    if (length(factors) >= 2)
      for (pr in utils::combn(factors, 2, simplify = FALSE))
        ph_fams <- c(ph_fams, list(list(
          fit = m2$fit_rt, fam = ph_famrt, delta = ph_delta, xlab = ph_xlab,
          fig = FALSE,
          title = paste0("Interaction ", paste(pr, collapse = " : "),
                         " (simple means, averaged over the remaining factors)"),
          tab = ph_family(m2$fit_rt, pr, ph_famrt, ph_delta, m1$cell_table))))
    ## higher-order interaction families (3-way up to the full K-way), so
    ## EVERY design combination appears in the post-hoc section; table-only
    ## (no figure), like the two-way families
    if (length(factors) >= 3)
      for (k in 3:length(factors))
        for (cb in utils::combn(factors, k, simplify = FALSE))
          ph_fams <- c(ph_fams, list(list(
            fit = m2$fit_rt, fam = ph_famrt, delta = ph_delta, xlab = ph_xlab,
            fig = FALSE,
            title = paste0("Interaction ", paste(cb, collapse = " : "),
                           if (k == length(factors))
                             " (cell means: the full design combinations)"
                           else " (simple means, averaged over the remaining factors)"),
            tab = ph_family(m2$fit_rt, cb, ph_famrt, ph_delta, m1$cell_table))))
    for (i in seq_along(ph_fams)) {
      posthoc_rt[[i]] <- ph_fams[[i]]$tab
      names(posthoc_rt)[i] <- sub("^Main.*$", "main", ph_fams[[i]]$title)
    }
    ## concrete example for the wide-mean-CIs explanation: the difference
    ## between the first two-level factor's condition means with its CI
    ph_ex_txt <- local({
      tnm <- paste0(factors[1], "1")
      if (factors[1] %in% factors && tnm %in% rt_tab_rep$term &&
          !is.na(rt_tab_rep$se[rt_tab_rep$term == tnm]) && length(m1$levels[[factors[1]]]) == 2) {
        est <- rt_tab_rep$estimate[rt_tab_rep$term == tnm]
        se <- rt_tab_rep$se[rt_tab_rep$term == tnm]
        paste0(" For example, the ", factors[1],
               " difference between the two condition means is ",
               ol_num(est, fig_digits), " ", rt_unit, " with 95% CI [",
               ol_num(est - ph_z * se, fig_digits), ", ",
               ol_num(est + ph_z * se, fig_digits),
               "]: the CI of a DIFFERENCE is far narrower than the CIs of ",
               "the two means it combines, because the shared grand-mean ",
               "uncertainty cancels.")
      } else ""
    })
    posthoc_html <- paste0(
      "<h2>Estimated condition means (post-hoc)</h2>",
      "<p class='note'>Model-estimated condition means with 95% CIs",
      if (length(m1$covariates)) "; covariates held at their mean" else "",
      ". Filled dots: model means; open circles: observed cell means. Overlapping CIs are not significance tests; the tests are in the tables above.</p>",
      paste(vapply(ph_fams, ph_family_html, character(1)), collapse = ph_sep))
    posthoc_txt <- c(
      "===== POST-HOC CONDITION MEANS (95% CIs) =====",
      "Population-level model means (random effects at zero), marginalized",
      "with equal weights over the other factors; Wald 95% CIs; observed =",
      "unweighted raw cell means. The CIs of the means are wide because every",
      "mean carries the shared grand-mean (intercept) uncertainty; the CIs of",
      "the differences (below) are much narrower.",
      unlist(lapply(ph_fams, function(fm) c(
        "", paste0("RT, ", fm$title, " [", fm$xlab, "]:"),
        vapply(seq_len(nrow(fm$tab)), function(r) paste0(
          "  ", fm$tab$lab[r], ": ", ol_num(fm$tab$mu[r], fig_digits),
          " [", ol_num(fm$tab$lo[r], fig_digits), ", ",
          ol_num(fm$tab$hi[r], fig_digits), "], observed ",
          ol_num(fm$tab$obs[r], 1)), character(1))))))
    posthoc_rt$diff <- if (ln_rt)
      ph_add_simci(data.frame(lab = ln_tab_ms$desc, mu = ln_tab_ms$estimate,
                 se = ln_tab_ms$se, lo = ln_tab_ms$lo, hi = ln_tab_ms$hi,
                 obs = NA_real_, stringsAsFactors = FALSE),
                 ph_famkey(ln_tab_ms$term))
      else ph_diff_table(m2$fit_rt)
    posthoc_html <- paste0(posthoc_html, ph_sep,
                           ph_diff_html(posthoc_rt$diff,
                                        paste0("difference in ", col_dv,
                                               if (fam_rt == "gamma_shift" || ln_rt) " (ms)" else ""),
                                        "RT, differences between conditions (fixed effects)",
                                        fig_digits))
    posthoc_txt <- c(posthoc_txt, "",
                     ph_diff_txt(posthoc_rt$diff,
                                 paste0("difference in ", col_dv,
                                        if (fam_rt == "gamma_shift" || ln_rt) " (ms)" else ""),
                                 fig_digits))
    ## accuracy model: same families on the % correct scale (logit means are
    ## back-transformed; the CI is plogis of the logit CI, so never outside
    ## [0, 100])
    if (!is.null(m2$fit_acc)) {
      acc_cells <- stats::aggregate(d_acc$.acc,
                                    by = lapply(factors, function(f) d_acc[[f]]),
                                    FUN = mean, na.rm = TRUE)
      names(acc_cells) <- c(factors, "mean")
      ph_fams_acc <- list(list(
        fit = m2$fit_acc, fam = "binomial", delta = 0,
        xlab = "accuracy (% correct)",
        fig = TRUE,
        title = "Accuracy, main effects (marginal, averaged over the other factors)",
        tab = do.call(rbind, lapply(factors, function(f)
          ph_family(m2$fit_acc, f, "binomial", 0, acc_cells)))))
      if (length(factors) >= 2)
        for (pr in utils::combn(factors, 2, simplify = FALSE))
          ph_fams_acc <- c(ph_fams_acc, list(list(
            fit = m2$fit_acc, fam = "binomial", delta = 0,
            xlab = "accuracy (% correct)",
            fig = FALSE,
            title = paste0("Accuracy, interaction ", paste(pr, collapse = " : "),
                           " (simple means, averaged over the remaining factors)"),
            tab = ph_family(m2$fit_acc, pr, "binomial", 0, acc_cells))))
      ## higher-order interaction families for accuracy as well (3-way up to
      ## the full K-way), table-only
      if (length(factors) >= 3)
        for (k in 3:length(factors))
          for (cb in utils::combn(factors, k, simplify = FALSE))
            ph_fams_acc <- c(ph_fams_acc, list(list(
              fit = m2$fit_acc, fam = "binomial", delta = 0,
              xlab = "accuracy (% correct)",
              fig = FALSE,
              title = paste0("Accuracy, interaction ", paste(cb, collapse = " : "),
                             if (k == length(factors))
                               " (cell means: the full design combinations)"
                             else " (simple means, averaged over the remaining factors)"),
              tab = ph_family(m2$fit_acc, cb, "binomial", 0, acc_cells))))
      for (i in seq_along(ph_fams_acc)) {
        posthoc_acc[[i]] <- ph_fams_acc[[i]]$tab
        names(posthoc_acc)[i] <- sub("^Accuracy, m.*$", "main", ph_fams_acc[[i]]$title)
      }
      posthoc_html <- paste0(posthoc_html, ph_sep,
                             "<p class='note'>Accuracy: with a logit link, the model means at random effects of zero are the % correct of a TYPICAL participant on a TYPICAL item, not the population average. Because the logistic curve is nonlinear, the population average lies closer to 50% (below these values near ceiling), so the observed % correct can fall outside these CIs without any misfit. Compare conditions with the differences below, not the means with the observed values.</p>\n",
                             paste(vapply(ph_fams_acc, ph_family_html, character(1)), collapse = ph_sep))
      posthoc_txt <- c(posthoc_txt,
                       unlist(lapply(ph_fams_acc, function(fm) c(
                         "", paste0("Accuracy (% correct), ",
                                    sub("^Accuracy, ", "", fm$title), ":"),
                         vapply(seq_len(nrow(fm$tab)), function(r) paste0(
                           "  ", fm$tab$lab[r], ": ", ol_num(fm$tab$mu[r], 1),
                           " [", ol_num(fm$tab$lo[r], 1), ", ",
                           ol_num(fm$tab$hi[r], 1), "], observed ",
                           ol_num(fm$tab$obs[r], 1)), character(1))))))
      posthoc_acc$diff <- ph_diff_table(m2$fit_acc)
      posthoc_acc$diff_pct <- ph_diff_table_pct(m2$fit_acc)
      ## layperson report: differences between the marginal condition means
      ## in % points (the same means as the tables above); the log-odds
      ## contrast table stays in technical.txt
      if (!is.null(posthoc_acc$diff_pct) && nrow(posthoc_acc$diff_pct) > 0) {
        posthoc_html <- paste0(posthoc_html, ph_sep,
                               ph_diff_html(posthoc_acc$diff_pct,
                                            "difference (% points)",
                                            paste0("Accuracy, differences between condition means ",
                                                   "(in % correct; differences of the marginal means above)"),
                                            1),
                               "<p class='note'>Differences are in percentage points: ",
                               "how many % correct the second condition gains or loses ",
                               "relative to the first, for a typical participant on a ",
                               "typical item. Coefficients on the log-odds scale and all ",
                               "pairwise contrasts of interactions are in technical.txt.</p>\n")
        posthoc_txt <- c(posthoc_txt, "",
                         ph_diff_txt(posthoc_acc$diff_pct,
                                     "difference (% points)", 1))
      }
      posthoc_txt <- c(posthoc_txt, "",
                       ph_diff_txt(posthoc_acc$diff, "difference (log-odds)", 2))
    }
    cat(sprintf("Post-hoc condition means: %d RT + %d accuracy family/families computed from the fitted model (no refit)\n",
                length(posthoc_rt), length(posthoc_acc)))
  }
  
  ## v2: main RT table. Shifted lognormal: the effects in ms (each
  ## coefficient's contrast applied to the model's mean RTs per condition,
  ## delta-method CIs) with the tests of the log-scale model; the log-scale
  ## coefficients move to the review section near the end
  ## v2: delta estimation and sensitivity (shifted lognormal)
  sh_sum_txt <- if (!ln_rt) "" else paste0(
    "Shift delta = ", ol_num(sh$delta, 1), " ms (", sh_src_txt,
    "; audit verdict ", sh$verdict, " = ",
    sh_verdict_txt(sh$verdict, short = TRUE), ")",
    if (!is.null(sens)) paste0(
      "; across the delta grid [", ol_num(min(sens$grid), 1), ", ",
      ol_num(max(sens$grid), 1), "] ms the C1-C4 r values move by at most ",
      ol_num(sens$max_r_change, 3),
      if (sens$insensitive) " (delta-insensitive)" else " (NOT delta-insensitive)",
      if (length(sens$flips)) paste0(", and the significance of ",
                                     paste(sens$flips, collapse = "; "),
                                     " changes across the grid")
      else ", and no test changes significance") else "",
    ". Details: see the shift section at the end of the report.")
  shift_html <- if (!ln_rt) "" else local({
    au <- sh$audit
    est <- paste0(
      "<p>The shift delta was estimated with the mean-SD rule: across the ",
      "participant x condition cells the SD of the RTs grows linearly with ",
      "the mean, and delta is the x-intercept of that line (for a shifted ",
      "lognormal with constant sigma, SD = (mean - delta) x constant). A ",
      "few fast outliers cannot move this estimate, unlike the fastest RT ",
      "or the likelihood. At most 0.5% of the trials may lie at or below ",
      "delta (otherwise the 0.5% quantile is used); a parametric bootstrap ",
      "gives the bias correction and the audit verdict.</p>\n<table>\n",
      "<tr><td>delta used</td><td>", ol_num(sh$delta, 1), " ms (", sh_src_txt,
      ")", if (nzchar(sh$why)) paste0("; ", ol_esc(sh$why)) else "",
      "</td></tr>\n",
      if (!is.null(au$delta)) paste0(
        "<tr><td>mean-SD rule</td><td>", ol_num(au$delta, 1), " ms",
        if (isTRUE(au$delta_fallback)) " (0.5% quantile fallback)" else "",
        "</td></tr>\n<tr><td>bias-corrected</td><td>",
        ol_num(au$delta_bc, 1), " ms (parametric bias ",
        ol_num(au$delta_bias_est, 1), " ms)</td></tr>\n",
        "<tr><td>participant-bootstrap 95% CI</td><td>[",
        ol_num(au$np_ci[1], 1), ", ", ol_num(au$np_ci[2], 1),
        "] ms</td></tr>\n") else "",
      "<tr><td>audit verdict</td><td>", ol_esc(sh$verdict), ": ",
      ol_esc(sh$verdict_msg), " <b>In plain words:</b> ",
      ol_esc(sh_verdict_txt(sh$verdict)), "</td></tr>\n",
      "<tr><td>profile-likelihood cross-check</td><td>",
      ol_num(sh$ml_delta, 1), " ms",
      if (is.finite(sh$ml_delta) && abs(sh$ml_delta - sh$delta) > 50)
        " (differs by more than 50 ms: the likelihood follows the fastest trials, the rule the cell means and SDs; read the sensitivity table)"
      else "", "</td></tr>\n",
      "<tr><td>fastest RT / trials at or below delta (dropped)</td><td>",
      ol_num(sh$min_rt, 1), " ms / ", sh$n_dropped, "</td></tr>\n</table>\n",
      if (!identical(sh$verdict, "PASS"))
        paste0("<p class='note'>The audit verdict is not PASS: delta is a ",
               "scale calibration only, and the conclusions must rest on ",
               "their insensitivity to delta (table below).</p>\n") else "")
    sen <- if (is.null(sens)) "<p class='note'>No sensitivity grid (a single admissible delta value, or shift_sensitivity = FALSE).</p>\n"
    else {
      gd <- sens$grid
      cell <- function(term, dl) {
        z <- sens$ms[sens$ms$term == term & abs(sens$ms$delta - dl) < 1e-6, ]
        if (!nrow(z)) "" else paste0(ol_num(z$ms[1], 1), " (", ol_p_txt(z$p[1]), ")")
      }
      terms <- unique(sens$ms$term)
      t1 <- paste0("<table>\n<tr><th>contrast</th>",
        paste0("<th>delta = ", ol_num(gd, 1), " ms</th>", collapse = ""), "</tr>\n",
        paste(vapply(terms, function(tm) paste0(
          "<tr><td>", ol_esc(sens$ms$desc[sens$ms$term == tm][1]), "</td>",
          paste0("<td>", vapply(gd, function(dl) ol_esc(cell(tm, dl)), ""), "</td>",
                 collapse = ""), "</tr>"), ""), collapse = "\n"), "</table>\n")
      cs <- sens$C_spread
      t2 <- paste0("<table>\n<tr><th>term</th><th>C1</th><th>C2</th><th>C3</th><th>C4</th></tr>\n",
        paste(vapply(seq_len(nrow(cs)), function(r) paste0(
          "<tr><td>", ol_esc(cs$term[r]), "</td>",
          paste0("<td>", vapply(c("C1", "C2", "C3", "C4"), function(k)
            if (is.na(cs[[k]][r])) "n/a" else ol_num(cs[[k]][r], 4), ""), "</td>",
            collapse = ""), "</tr>"), ""), collapse = "\n"), "</table>\n")
      paste0("<h3>Sensitivity to delta</h3>\n<p class='note'>The final model ",
             "(same formula, same random structure) refitted at every delta ",
             "of the grid. Effects in ms (p of the log-scale test):</p>\n", t1,
             "<p class='note'>Largest change of the r values of C1-C4 across the grid ",
             "(per term):</p>\n", t2,
             "<p><strong>", if (sens$insensitive)
               "Delta-insensitive: no r value of C1-C4 moves by more than 0.02"
             else paste0("Not delta-insensitive: r values move by up to ",
                         ol_num(sens$max_r_change, 3),
                         "; interpret with care and report this table"),
             if (length(sens$flips)) paste0(". The significance of ",
               ol_esc(paste(sens$flips, collapse = "; ")),
               " changes across the grid") else ". No test changes significance",
             ".</strong>",
             if (length(sens$fails)) paste0(" (refit failed at delta = ",
               paste(sens$fails, collapse = ", "), " ms)") else "", "</p>\n")
    }
    paste0("<h2>Shift (delta): estimation and sensitivity</h2>\n", est, sen)
  })
  rt_main_tab_html <- if (ln_rt) paste0(
    "<table>\n<tr><th>term</th><th>contrast</th><th>effect (ms)</th>",
    "<th>95% CI (ms)</th><th>z</th><th>p</th></tr>\n",
    paste(vapply(seq_len(nrow(ln_tab_ms)), function(r) paste0(
      "<tr><td>", ol_esc(ln_tab_ms$term[r]), "</td><td>",
      ol_esc(ln_tab_ms$desc[r]), "</td><td>",
      ol_num(ln_tab_ms$estimate[r], fig_digits), "</td><td>[",
      ol_num(ln_tab_ms$lo[r], fig_digits), ", ",
      ol_num(ln_tab_ms$hi[r], fig_digits), "]</td><td>",
      if (is.na(ln_tab_ms$z[r])) "NA" else ol_num(ln_tab_ms$z[r], 2),
      "</td><td>", ol_p_txt(ln_tab_ms$p[r]), "</td></tr>"), character(1)),
      collapse = "\n"),
    "</table>\n<p class='note'>Shifted lognormal model (delta = ",
    ol_num(ln_delta, 1), " ms). Effects in ms: the contrast that defines ",
    "each coefficient, applied to the model's mean RTs per condition ",
    "(delta + exp(eta + v/2), v = residual plus random-effect variance at ",
    "the condition), as described in the contrast column: for a two-level ",
    "factor the difference between its two condition means, for a 2 x 2 ",
    "interaction the difference of differences, for a factor with more ",
    "levels a level minus the grand mean; covariates: ms per raw unit at ",
    "the covariate mean. 95% CIs by the delta method. The ",
    "z and p values are the tests of the model itself, on the log(RT - ",
    "delta) scale (the ms CI and the log-scale test can disagree slightly ",
    "near p = .05). Model-scale coefficients: see the review section at ",
    "the end of the report. Model mean RT at the grand mean: ",
    ol_num(ln_delta + mean(ln_ex), 1), " ms. ", ol_esc(sh_sum_txt), "</p>\n")
  else paste0(
    "<table>\n<tr><th>term</th><th>estimate</th><th>SE</th><th>95% CI</th><th>z</th><th>p</th></tr>",
    paste(ol_eff_rows(m2$fit_rt, fig_digits), collapse = "\n"),
    "</table>")
  ln_review_html <- if (ln_rt) local({
    cl <- do.call(paste, c(lapply(factors, function(f) as.character(ln_g[[f]])),
                           list(sep = ", ")))
    oc <- vapply(seq_len(nrow(ln_g)), function(i) {
      sel <- rep(TRUE, nrow(m1$cell_table))
      for (f in factors)
        sel <- sel & as.character(m1$cell_table[[f]]) == as.character(ln_g[[f]][i])
      v <- m1$cell_table$mean[sel]
      if (length(v)) mean(v, na.rm = TRUE) else NA_real_
    }, 1)
    paste0(
      "<h2>Review: the model on the log(", ol_esc(col_dv), " - delta) scale</h2>\n",
      "<p class='note'>For checking and for readers who want the model ",
      "scale. The shifted lognormal model is a linear mixed model on log(",
      ol_esc(col_dv), " - ", ol_num(ln_delta, 1), "); its coefficients are ",
      "differences of log(RT - delta), i.e. approximately proportional ",
      "changes of the RT above the shift (a coefficient b means a factor ",
      "exp(b) on RT - delta). The tests in the main table are these.</p>\n",
      "<table>\n<tr><th>term</th><th>estimate</th><th>SE</th><th>95% CI</th><th>z</th><th>p</th></tr>",
      paste(ol_eff_rows(m2$fit_rt, 4), collapse = "\n"), "</table>\n",
      "<h3>Design cells: model scale and back-transformations</h3>\n",
      "<table>\n<tr><th>cell</th><th>eta (log scale)</th>",
      "<th>median RT (ms)</th><th>mean RT (ms)</th><th>observed mean (ms)</th></tr>\n",
      paste(vapply(seq_len(nrow(ln_g)), function(i) paste0(
        "<tr><td>", ol_esc(cl[i]), "</td><td>", ol_num(ln_eta[i], 4),
        "</td><td>", ol_num(ln_delta + ln_med[i], 1), "</td><td>",
        ol_num(ln_delta + ln_ex[i], 1), "</td><td>", ol_num(oc[i], 1),
        "</td></tr>"), character(1)), collapse = "\n"),
      "</table>\n<p class='note'>median RT = delta + exp(eta) (a typical ",
      "participant on a typical item); mean RT = delta + exp(eta + v/2), ",
      "the population mean the report uses, comparable with the observed ",
      "unweighted cell means. ",
      if (length(m1$covariates)) "Covariates at their mean. " else "",
      "</p>\n")
  }) else ""

  ## ------------------- v2.0.2: conditional BIS arbitration pointer -----------
  ## Shown ONLY when the RT and accuracy analyses of the factorial condition
  ## terms do not point in the same direction - the same trigger logic as the
  ## optimize_BIS companion: both significant but opposite directions
  ## (conflict_tradeoff), or exactly one significant (conflict_divergent).
  ## When every term agrees (or both channels are null), the pointer is
  ## suppressed: no needless burden. Covariate and intercept terms are not
  ## part of the arbitration (the BIS companion arbitrates factorial
  ## condition terms only, the optimize_lme v2 convention).
  bis_html <- ""
  bis_txt <- character(0)
  bis_conflict_terms <- character(0)
  bis_alpha <- 0.05
  if (!is.null(m2$fit_acc) && !is.null(m2$fit_rt)) {
    acc_tab_bis <- ol_fix_table(m2$fit_acc)
    cand <- intersect(rt_tab$term[rt_tab$term != "(Intercept)"],
                      acc_tab_bis$term[acc_tab_bis$term != "(Intercept)"])
    keys <- vapply(cand, ol_key_of_term, character(1))
    cand <- cand[!is.na(keys)]
    if (length(cand)) {
      bis_class <- do.call(rbind, lapply(cand, function(tm) {
        i <- match(tm, rt_tab$term); j <- match(tm, acc_tab_bis$term)
        r_est <- rt_tab$estimate[i]; r_se <- rt_tab$se[i]
        a_est <- acc_tab_bis$estimate[j]; a_se <- acc_tab_bis$se[j]
        r_z <- if (is.na(r_se) || r_se == 0) NA_real_ else r_est / r_se
        r_p <- if (is.na(r_z)) NA_real_ else 2 * stats::pnorm(-abs(r_z))
        a_z <- if (is.na(a_se) || a_se == 0) NA_real_ else a_est / a_se
        a_p <- if (is.na(a_z)) NA_real_ else 2 * stats::pnorm(-abs(a_z))
        key <- ol_key_of_term(tm)
        k <- if (nrow(lrt_tab) && key %in% lrt_tab$term &&
                 !is.na(lrt_tab$p[match(key, lrt_tab$term)]))
          match(key, lrt_tab$term) else NA_integer_
        if (!is.na(k)) a_p <- lrt_tab$p[k]
        r_sig <- !is.na(r_p) && r_p < bis_alpha
        a_sig <- !is.na(a_p) && a_p < bis_alpha
        cls <- if (r_sig && a_sig) {
          if ((!is.na(r_est) && r_est < 0) == (!is.na(a_est) && a_est > 0))
            "agree" else "conflict_tradeoff"
        } else if (r_sig != a_sig) "conflict_divergent" else "agree_null"
        data.frame(term = tm, rt_est = r_est, rt_p = r_p,
                   acc_est = a_est, acc_p = a_p, class = cls,
                   stringsAsFactors = FALSE)
      }))
      bis_conflict_terms <- bis_class$term[grepl("^conflict", bis_class$class)]
      ## --- the BIS gate, previewed with the same thresholds as the ---
      ## --- companion (er 2.5-20%, min 5 trials per participant-    ---
      ## --- condition cell): no point suggesting a BIS analysis for  ---
      ## --- a design the companion would refuse. er and min_n are    ---
      ## --- computed on the same substrate as the companion: every   ---
      ## --- answered trial, errors included (d_acc).                 ---
      bis_er <- if (is.null(d_acc)) NA_real_ else 1 - mean(d_acc$.acc)
      bis_min_n <- NA_integer_
      if (!is.null(d_acc)) {
        bis_cond <- if (length(factors) == 1) d_acc[[factors]] else
          do.call(interaction, c(lapply(factors, function(fc) d_acc[[fc]]),
                                 list(drop = TRUE)))
        bis_min_n <- min(table(interaction(d_acc[[col_part]], bis_cond,
                                           drop = TRUE)))
      }
      bis_gate <- if (is.na(bis_er)) "run" else if (bis_er < 0.025)
          "skip_ceiling" else if (bis_er > 0.20) "skip_higherr" else
        if (is.na(bis_min_n) || bis_min_n < 5) "skip_sparse" else "run"
      bis_gate_txt <- if (identical(bis_gate, "skip_ceiling"))
          paste0("the overall error rate is ", ol_num(100 * bis_er, 1),
                 "%, at ceiling: the BIS analysis would reduce to the ",
                 "z-scored RT analysis, which the RT model already ",
                 "provides")
        else if (identical(bis_gate, "skip_higherr"))
          paste0("the overall error rate is ", ol_num(100 * bis_er, 1),
                 "%: with this many errors the RT channel (correct trials ",
                 "only) is too selected for a combined score to mean what ",
                 "BIS means")
        else if (identical(bis_gate, "skip_sparse"))
          paste0("only ", bis_min_n, " trials in the thinnest ",
                 "participant-condition cell: the per-cell z-scores and ",
                 "cell means would be estimated from too few trials")
        else ""
      if (length(bis_conflict_terms)) {
        bis_desc <- vapply(which(grepl("^conflict", bis_class$class)),
          function(r) paste0(
            bis_class$term[r], ": RT effect ", ol_num(bis_class$rt_est[r], 2),
            " (p = ", ol_p_txt(bis_class$rt_p[r]), "), accuracy effect ",
            ol_num(bis_class$acc_est[r], 2), " (p = ", ol_p_txt(bis_class$acc_p[r]),
            ") - ", if (bis_class$class[r] == "conflict_tradeoff")
              "both significant, but faster goes with less accurate (a speed-accuracy trade-off)"
            else "only one channel significant; the other does not follow it",
            " (", bis_class$class[r], ")"), character(1))
        if (identical(bis_gate, "run")) {
          bis_html <- paste0(
            "<h2>Speed-accuracy arbitration advised (BIS)</h2>\n",
            "<p>For the following condition term(s) the RT and accuracy ",
            "analyses do not point in the same direction:</p>\n<ul>\n",
            paste0("<li>", ol_esc(bis_desc), "</li>", collapse = "\n"),
            "</ul>\n<p>For these terms the two separate analyses cannot say ",
            "whether overall performance improved. The BIS companion ",
            "(optimize_BIS.R) arbitrates: it z-scores RT and accuracy within ",
            "each participant, combines them with opposite signs (faster and ",
            "more accurate both count as better), and re-tests the condition ",
            "effect on combined performance; only the conflicting terms get ",
            "a BIS sentence.</p>\n",
            "<p>This design qualifies for the BIS analysis: overall error ",
            "rate ", ol_num(100 * bis_er, 1), "% and at least ",
            bis_min_n, " trials in the thinnest participant-condition cell ",
            "(the companion's gate accepts 2.5-20% errors and a minimum of ",
            "5 trials per cell).</p>\n",
            "<p>To run the arbitration on this dataset (the companion needs ",
            "the RAW trial-level data frame: all trials, errors included; ",
            "the optimize_lme result passes the design settings):</p>\n",
            "<pre>source(\"optimize_BIS.R\")             # the companion script (same folder)\n",
            "res2 <- optimize_BIS(a, ol = res)    # a = the raw trial-level data frame of this analysis\n",
            "print(res2)                         # trigger table + BIS sentences\n",
            "bis_report(res2)                     # report_BIS_&lt;data&gt;.html + technical_BIS_&lt;data&gt;.txt</pre>\n",
            "<p class='note'>Replace a with the name of your raw data frame ",
            "and res with the name of the optimize_lme result object ",
            "(the variable this report was generated from). ",
            "The companion reads the participant/item/factor columns, the ",
            "factor levels, the covariates and alpha from the optimize_lme ",
            "result, so the arbitration tests the same terms as the tables ",
            "above.</p>")
          bis_txt <- c(
            "The RT and accuracy analyses do not point in the same direction",
            "for the following factorial condition term(s):",
            paste0("  ", bis_desc),
            "The BIS companion (optimize_BIS.R) arbitrates these terms: it",
            "z-scores RT and accuracy within each participant, combines them",
            "with opposite signs (faster and more accurate both count as",
            "better), and re-tests the condition effect on combined",
            "performance; only the conflicting terms get a BIS sentence.",
            "This design qualifies for the BIS analysis: overall error rate",
            paste0("  ", ol_num(100 * bis_er, 1), "% and at least ", bis_min_n,
                   " trials in the thinnest participant-condition cell"),
            "  (the companion's gate accepts 2.5-20% errors and a minimum of",
            "   5 trials per cell).",
            "Run it with:",
            '  source("optimize_BIS.R")',
            "  res2 <- optimize_BIS(a, ol = res)   # a = the raw trial-level data",
            "                                    # frame (all trials, errors",
            "                                    # included); res = the",
            "                                    # optimize_lme result",
            "  print(res2)",
            "  bis_report(res2)",
            "The companion reads the participant/item/factor columns, the",
            "factor levels, the covariates and alpha from the optimize_lme",
            "result, so the arbitration tests the same terms as this report.")
          cat("NOTE: RT and accuracy point in different directions for: ",
              paste(bis_conflict_terms, collapse = ", "),
              "; this design qualifies for the BIS analysis (er = ",
              ol_num(100 * bis_er, 1), "%, min cell n = ", bis_min_n,
              ") - run optimize_BIS(a, ol = res) to arbitrate (section in ",
              "report.html and technical.txt).\n", sep = "")
        } else {
          bis_html <- paste0(
            "<h2>RT and accuracy point in different directions</h2>\n",
            "<p>For the following condition term(s) the RT and accuracy ",
            "analyses do not point in the same direction:</p>\n<ul>\n",
            paste0("<li>", ol_esc(bis_desc), "</li>", collapse = "\n"),
            "</ul>\n<p>Usually the BIS companion (optimize_BIS.R) would ",
            "arbitrate such conflicts, but this design does not qualify ",
            "for a BIS analysis: ", ol_esc(bis_gate_txt),
            ". The companion would refuse it for the same reason (its ",
            "gate decision would be ", bis_gate, "). Report the separate ",
            "RT and accuracy analyses and discuss the divergence in the ",
            "discussion.</p>")
          bis_txt <- c(
            "The RT and accuracy analyses do not point in the same direction",
            "for the following factorial condition term(s):",
            paste0("  ", bis_desc),
            "Usually the BIS companion (optimize_BIS.R) arbitrates such",
            "conflicts, but this design does not qualify for a BIS analysis:",
            paste0("  ", bis_gate_txt),
            paste0("  (the companion's gate decision would be ", bis_gate,
                   ")."),
            "Report the separate RT and accuracy analyses and discuss the",
            "divergence in the discussion.")
          cat("NOTE: RT and accuracy point in different directions for: ",
              paste(bis_conflict_terms, collapse = ", "),
              ", but this design does NOT qualify for a BIS analysis (gate ",
              bis_gate, ": ", bis_gate_txt, ").\n", sep = "")
        }
      }
    }
  }

  ## ------------------------- report.html ---------------------------------------
  html <- paste0(
    "<!DOCTYPE html>\n<html>\n<head>\n<meta charset='utf-8'>\n<title>optimize_lme report: ", ol_esc(basename(data_file)), "</title>\n<style>", css, "</style>\n</head>\n<body>\n<h1>Analysis report: ", ol_esc(basename(data_file)), "</h1>\n<p class='meta'>optimize_lme v2.0.2 | ", format(Sys.time(), "%Y-%m-%d %H:%M"), " | ",
    ol_esc(m1$pilot_summary), "</p>\n\n<h2>Final model</h2>\n<pre class='model'>RT: ",
    ol_esc(fam_short), "\n  ", ol_esc(fml_rt_txt),
    if (!is.null(m2$fit_acc))
      paste0("\nAccuracy: binomial GLMM (logit)\n  ", ol_esc(fml_acc_txt)) else "",
    "</pre>\n<p class='note'>In words: the dataset was analysed with ",
    fam_sent, ".</p>\n\n", design_html, "\n<h2>", ol_esc(col_dv), "</h2>\n<p class='note'>For two-level factors every coefficient is a raw difference between the two condition means", if (length(m1$covariates)) paste0("; covariates (", ol_esc(paste(m1$covariates, collapse = ", ")), ") were mean-centered") else "", ". Details in technical.txt.</p>\n", rt_main_tab_html, p_foot, max_caveat, ck_html, acc_html, bis_html, dl_html,
    
    "<h2>Approximate power (RT)</h2>\n<table>\n<tr><th>term</th><th>estimate</th><th>SE</th><th>est/SE</th><th>power</th></tr>",
    paste(ol_power_rows(rt_tab_rep, fig_digits), collapse = "\n"), "</table>",
    if (ln_rt) paste0("<p class='note'>Shifted lognormal: estimates and SEs in ms ",
                      "(the ms effects of the table above, delta-method SEs).</p>") else "",
    power_note,
    rt_typ_html,
    
    if (!is.null(m2$fit_acc)) paste0(
      "<h2>Approximate power (accuracy)</h2>\n<table>\n<tr><th>term</th><th>estimate</th><th>SE</th><th>est/SE</th><th>power</th></tr>",
      paste(ol_power_rows(at, 3), collapse = "\n"), "</table>", power_note,
      acc_typ_html) else "",
    
    "<h2>Figures</h2>\n<figure>", fig_cells, "\n<figcaption>Cell means after filtering and trimming as an interaction\nplot: x-axis = ", ol_esc(fig1_x), " (the larger observed range)", fig1_cap_lc, ";\nerror bars are 95% t confidence intervals (descriptive, per\ncell).", fig_cap_pool, "</figcaption></figure>\n<figure>", fig_dist, "\n<figcaption>Distribution of the DV per condition (box = quartiles, line =\nmedian, whiskers = ", ol_num(box_coef, 1), " x IQR, gray dots = the displayed\npoints beyond the whiskers): boxes grouped\nby ", ol_esc(fig1_x), " on the x-axis", fig1_cap_col,
    if (outlier_rule == "adjbox") paste0(
    ". The whisker multiplier matches the trimming fences (box_coef = ",
    ol_num(box_coef, 1), ").") else ".", fig_cap_pool, "</figcaption></figure>",
    if (length(cov_figs_html)) cov_figs_html else "",
    
    if (posthoc_means) posthoc_html else "",
    
    std_html,
    
    kr_html, acc_wald_html,
    
    models_html,
    
    robust_html,
    shift_html,
    ln_review_html,
    "<h2>Reproduction settings</h2>\n<pre>", paste(ol_esc(settings_txt), collapse = "\n"), "</pre>\n\n<p class='note'>This report was generated automatically by optimize_lme v2.0.2.\nThe full audit trail, model summaries and pruning log are in technical.txt\nnext to this file.</p>\n</body>\n</html>")
  
  ## ------------------------- verification ---------------------------------------
  ## machine-checkable self-checks of the analysis as run: every check prints
  ## the found value and OK/CHECK, so remaining weaknesses are visible in
  ## technical.txt instead of silent; plus copy-paste commands a reader can
  ## run against the saved result to verify it without refitting
  ver_lines <- character(0)
  ver_n_ok <- 0L
  ver_add <- function(label, value_txt, ok) {
    ok <- isTRUE(ok)
    if (ok) ver_n_ok <<- ver_n_ok + 1L
    ver_lines <<- c(ver_lines, paste0("  ", label, ": ", value_txt,
                                      if (ok) "  [OK]" else "  [CHECK]"))
  }
  cls_rt_exp <- switch(fam_rt, gamma_shift = "glmmTMB", gaussian = "lmerMod", NA_character_)
  ver_add("class(fit_rt)", paste(class(m2$fit_rt), collapse = "/"),
          identical(class(m2$fit_rt)[1], cls_rt_exp))
  ver_add("fit_rt matches family", paste0(fam_rt, " (expected ", cls_rt_exp, ")"),
          identical(class(m2$fit_rt)[1], cls_rt_exp))
  if (!is.null(m2$fit_acc))
    ver_add("class(fit_acc)", paste(class(m2$fit_acc), collapse = "/"),
            class(m2$fit_acc)[1] %in% c("glmerMod", "glmmTMB"))   # v2.0.5: glmmTMB when it replaced glmer
  for (ci in seq_along(m1$cov_c)) {
    v <- m1$data[[m1$cov_c[ci]]]
    ver_add(paste0("covariate centered (", m1$cov_c[ci], "), max |mean|"),
            format(max(abs(mean(v))), digits = 3),
            abs(mean(v)) < 1e-6)
  }
  for (fc in factors) {
    cf <- contrasts(m1$data[[fc]])
    ver_add(paste0("factor ", fc, " uses scaled sum contrasts (columns sum to 0)"),
            paste(format(colSums(cf), digits = 3), collapse = ", "),
            isTRUE(all(abs(colSums(cf)) < 1e-8)))
  }
  ver_add("fitted RT values contain no NA",
          sum(is.na(stats::fitted(m2$fit_rt))), !anyNA(stats::fitted(m2$fit_rt)))
  if (fam_rt == "gamma_shift")
    ver_add("shift delta below the fastest modeled RT",
            paste0(ol_num(sh$delta, 1), " < ", ol_num(min(m1$data[[col_dv]]), 1)),
            sh$delta < min(m1$data[[col_dv]]))
  if (fam_rt == "gamma_shift")
    ver_add("gamma shape k extracted from the final model",
            if (!is.na(gam_k)) sprintf("k = %.2f", gam_k) else "n/a",
            !is.na(gam_k))
  ver_add("post-hoc families computed",
          paste0(length(posthoc_rt), " RT",
                 if (is.null(m2$fit_acc)) "" else
                   paste0(" + ", length(posthoc_acc), " accuracy")),
          if (posthoc_means) length(posthoc_rt) > 0 else TRUE)
  ver_add("type 3 lmerTest refit verified in its section",
          if (identical(fam_rt, "gaussian") && isTRUE(use_kenward_roger))
            "class(fit_kr) = lmerModLmerTest expected" else
            "not applicable (non-gaussian family)",
          fam_rt != "gaussian" || !isTRUE(use_kenward_roger) || length(kr_txt) > 0)
  std_t_v <- attr(std_rt, "tot")
  ver_add("standardized sizes: model-implied vs observed total variance (RT)",
          if (!is.na(std_t_v[["tot_imp"]]) && std_t_v[["tot_obs"]] > 0)
            sprintf("%.0f%% difference",
                    100 * abs(std_t_v[["tot_imp"]] - std_t_v[["tot_obs"]]) /
                      std_t_v[["tot_obs"]]) else "not computable",
          !is.na(std_t_v[["tot_imp"]]) && std_t_v[["tot_obs"]] > 0 &&
            abs(std_t_v[["tot_imp"]] - std_t_v[["tot_obs"]]) /
            std_t_v[["tot_obs"]] < 0.25)
  rds_name <- paste0(tools::file_path_sans_ext(basename(data_file)),
                     "_optimize_lme.rds")
  ver_txt <- c("===== VERIFICATION =====",
               "Self-checks of the analysis as run (OK = as expected, CHECK = inspect manually):",
               ver_lines, "",
               if (bayes_arb$ran) bayes_arb$ver_txt else NULL,
               "Copy-paste verification (reload the saved result, no refit needed):",
               paste0("  res <- readRDS(\"", rds_name, "\")   # written next to the data file when save_model = TRUE"),
               "  class(res$fit1)            # the pruned RT model directly (lmerMod or glmmTMB)",
               "  lme4::fixef(res$fit1)      # must match the estimate column of the RT table above",
               "  res$fit2, res$fit3         # the maximal RT model and the accuracy model",
    if (is.null(gc_fit)) NULL else
      "  res$fit_gaussian           # the gaussian companion (RT; inverse/log scale)",
               "  # (fit1/fit2/fit3 are the same fits as res$m2$fit_rt, fit_rt_maximal, fit_acc)",
               "  res$m1$cov_means; res$m1$cov_sds   # the centering constants (cov_c = cov - mean)",
               "  # external plotting of glmmTMB (gamma) fits with visreg needs:",
               paste0("  #   visreg(res$fit1, \"xvar\", data = res$m1$data, ",
                      "predict = list(re.form = NA))"),
               if (!is.null(m2$fit_acc))
                 "  class(res$m2$fit_acc)       # glmerMod, or glmmTMB when the glmer refit was not used" else NULL,
               if (fam_rt == "gaussian")
                 "  # Kenward-Roger: the lmerTest refit (class lmerModLmerTest) and its Type 3 table are in the Kenward-Roger section above" else NULL,
               paste0("  # ", ver_n_ok, " of ", length(ver_lines), " self-checks OK at generation time"))

  ## ------------------------- technical.txt -------------------------------------
  ## how-to-summarize section for technical.txt (plain text, for a reader or
  ## an AI assistant asked to draft a short Results/Discussion from this file)
  sum_tech_txt <- c(
    "===== HOW TO SUMMARIZE THIS ANALYSIS (for a short manuscript) =====",
    "If you use this file to draft a Results/Discussion text (e.g., with an AI",
    "assistant), follow these points:",
    "1. Describe the random-effects structure honestly: the analysis started",
    "   from the maximal justified structure and pruned singular terms; report",
    "   whether each estimate was STABLE or SENSITIVE across the maximal,",
    "   pruned and zero-correlation structures (see the comparison tables",
    "   above), and word SENSITIVE effects cautiously (Matuschek et al., 2017;",
    "   Bates, Kliegl et al., 2015).",
    "2. Report estimates with their 95% CIs, not only p-values.",
    "3. Include the standardized effect sizes",
    if (fam_rt == "gamma_shift")
      " (for the shifted-gamma family these keep optimize_lme's own (pre-v2) computation): every coefficient is a"
    else
      paste0(", computed as in lme_eff_sizes 2.0 (the same numbers): every ",
             "coefficient is a single-effect measure, the term's effect ",
             "variance against its own denominator, so no value depends on ",
             "which other predictors are in the design; C1 R2 is trial-level ",
             "total, C2 R2 is trial-level within; the person-level variants ",
             "(C3, C4) are design-corrected: they keep the trial noise only ",
             "to the extent the design keeps it, at each participant's own ",
             "trial counts, plus the item sampling noise the design keeps, ",
             "and generalize over participants and items (C4: the partial ",
             "eta^2 of the combined by-participants and by-items analysis; ",
             "the d_av / d_z generalization for aggregated means, ",
             "Brysbaert, 2019)"),
    "   terms for which no design-corrected value exists are",
    "   reported as n/a (no idealized, fully disattenuated value is",
    "   ever printed); always say which level you report",
    "   (Brysbaert & Debeer, 2025).",
    if (fam_rt == "gamma_shift")
      paste0("   lme_eff_sizes() 2.0 cannot process res$fit1 of this ",
             "shifted-gamma run; it supports gaussian models, also on ",
             "log(rt - delta), and binomial logit models.")
    else
      paste0("   The signed r and d values, C4_100, the confidence ",
             "intervals and the reliabilities of the effects are ",
             "computed by lme_eff_sizes(res$fit1) (version 2.0)."),
    "4. Do not claim an absence for a non-significant effect without",
    "   reporting the approximate power listed above: a non-significant",
    "   effect with low power is an absence of evidence, not evidence of",
    "   absence.",
    "5. Keep the model-based marginal means (emmeans) and the observed cell",
    "   means distinct, and say which one you report.",
    "6. Report the per-cell descriptives (n, %correct, mean/SD) for the",
    "   cells you discuss; they are listed under DATA AND DESIGN.",
    "6b. Report the data exclusions with the exact numbers per step, taken",
    "   from the 'Trial flow' line in the module 1 audit: missing DV values,",
    "   trials outside the plausibility range, incorrect trials, and the",
    "   outliers removed by the adjusted boxplot, if used (count and %) - cite each",
    "   step with its own number, not only the overall retention rate.",
    if (fam_rt == "gamma_shift")
      paste0("7. For the shifted-gamma model, report the shift (delta = ",
             sh$delta, " ms), the shape (k = ", ol_num(gam_k, 1),
             "; SD/mean = 1/sqrt(k) = ", ol_num(1 / sqrt(gam_k), 2),
             ", skewness = 2/sqrt(k) = ", ol_num(2 / sqrt(gam_k), 2),
             "), and that the shift stayed below the fastest observed RT."),
    paste0(if (fam_rt == "gamma_shift") "8" else "7",
           ". Cite the sources above (Matuschek et al., 2017; Bates, Kliegl et al.,",
           "   2015; Brysbaert & Debeer, 2025) where relevant in the text."))
  ## ------------------------- runtime timings -----------------------------------
  ## per-stage durations from the progress tracker, written to technical.txt so
  ## an AI agent (or a human) can make runtime estimates for new datasets and
  ## other computers. Timestamps are collected even when show_progress = FALSE.
  ## Everything is wrapped in try(): the timings must never break the report.
  time_txt <- try({
    tp <- ol_prog$times()
    starts <- as.numeric(difftime(tp$t_marks, tp$t0, units = "secs"))
    now_s <- as.numeric(difftime(Sys.time(), tp$t0, units = "secs"))
    n_lab <- length(tp$labels)
    durs <- rep(NA_real_, n_lab)
    for (k in seq_len(n_lab)) {
      if (k < n_lab && (k + 1L) <= length(starts) && !is.na(starts[k + 1L]))
        durs[k] <- starts[k + 1L] - starts[k]
    }
    if (n_lab >= 1L && n_lab <= length(starts) && !is.na(starts[n_lab]))
      durs[n_lab] <- now_s - starts[n_lab]   # last stage: measured until now
    tot <- if (length(starts) >= 1L && !is.na(starts[1])) now_s else NA_real_
    fmt_t <- function(s) {
      if (is.na(s)) return("n/a")
      si <- as.integer(s)
      sprintf("%d:%02d:%02d", si %/% 3600L, (si %/% 60L) %% 60L, si %% 60L)
    }
    stage_lines <- vapply(seq_len(n_lab), function(k) {
      pct <- if (is.na(durs[k]) || is.na(tot) || tot <= 0) NA_real_
             else 100 * durs[k] / tot
      sprintf("  stage %d (%5s%%): %s = %s", k,
              if (is.na(pct)) "n/a" else sprintf("%4.1f", pct),
              tp$labels[k], fmt_t(durs[k]))
    }, character(1))
    c("===== RUNTIME (stage durations on this computer) =====",
      paste0("Computer: ", Sys.info()[["nodename"]],
             " | platform ", R.version$platform,
             " | ", parallel::detectCores(), " cores detected"),
      paste0("Data size: ", length(m1$data[[col_dv]]), " analyzed rows | ",
             nlevels(m1$data[[col_part]]), " participants | ",
             if (nzchar(col_item)) paste0(nlevels(m1$data[[col_item]]), " items") else
               "no item factor"),
      paste0("Factors: ", paste(factors, collapse = ", "),
             " | RT family: ", fam_rt),
      stage_lines,
      paste0("Total elapsed when this file was written: ", fmt_t(tot)),
      "",
      "How to use these numbers for time estimates (for an AI agent or a human):",
      "1. Durations are specific to this computer and this dataset. They transfer to another computer roughly in proportion to single-core speed; stage 3 also profits from more cores.",
      "2. The model-fitting stages (2 to 5) scale roughly linearly with the number of analyzed rows. Estimate a new dataset on the SAME computer as: stage time x (new rows / rows here).",
      "3. The design matters as much as the rows: stages 3 and 4 grow with the number of random-effect terms. A two-factor design with all random slopes costs several times a one-factor design, not twice.",
      "4. To calibrate a different computer, rerun this dataset (or a subset of rows) there and use the ratio of stage 3 durations as the machine factor for all model-fitting stages.",
      "5. The stage 7 duration is partial: it was measured while this file was being written.",
      "6. For gamma_shift runs, stage 2 includes the shift profiling; on big datasets this is the stage to subset first when only a quick estimate is needed.")
  }, silent = TRUE)
  if (inherits(time_txt, "try-error"))
    time_txt <- c("===== RUNTIME =====",
                  "  stage timings not available (progress tracker returned an error)")

  ## accuracy-skip text (ceiling threshold, time limit, or no errors/column):
  ## one string used in every spot that reports the absence of the model
  acc_none_txt <- if (!is.null(m2$fit_acc)) ""
                  else if (!is.null(m1$acc_skip_reason) && nzchar(m1$acc_skip_reason))
                    paste0("  no accuracy analysis: ", m1$acc_skip_reason)
                  else "  no accuracy analysis (no accuracy column or no errors)"
  ## time limit + checkpoint section for technical.txt
  lim_ck_txt <- c(
    "===== TIME LIMIT AND CHECKPOINTS =====",
    if (!is.finite(stage3_deadline_min))
      "  stage3_deadline_min = Inf: no time limit was set for this run"
    else sprintf("  stage3_deadline_min = %g min (counted from the start of module 2); the limit %s reached during this run",
                 stage3_deadline_min, if (isTRUE(m2$deadline_hit)) "WAS" else "was NOT"),
    if (isTRUE(m2$deadline_hit))
      "    fits already running completed; fits not yet started were skipped and are marked in the affected sections"
    else NULL,
    if (!isTRUE(use_checkpoints))
      "  checkpoints disabled (use_checkpoints = FALSE)"
    else sprintf("  checkpoint file: %s (%d batch fit(s), %d pruning result(s) saved; a re-run on this data reuses them instead of refitting)",
                 m2$checkpoint_path, m2$checkpoint_counts[["batch"]],
                 m2$checkpoint_counts[["prune"]]),
    if (sum(m2$checkpoint_reused) > 0)
      sprintf("  of these, %d batch fit(s) and %d pruning result(s) were reused in THIS run (loaded at the start, not refitted here)",
              m2$checkpoint_reused[["batch"]], m2$checkpoint_reused[["prune"]]),
    if (!isTRUE(log_runtime))
      "  runtime log disabled (log_runtime = FALSE)"
    else sprintf("  runtime log: %s (time estimate %s; %d previous run(s) on this machine used for calibration)",
                 ol_rtlog$path(),
                 if (ol_rtlog$calib_n() >= 3)
                   sprintf("calibrated, constant %.0f s", ol_rtlog$calib_c())
                 else "on the default one-point calibration (60 s)",
                 ol_rtlog$calib_n()))
  tech <- c(
    "optimize_lme v2.0.5 technical report",
    paste0("Data file: ", data_file),
    paste0("Generated: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
    paste0("R: ", R.version.string),
    if (sum(m2$checkpoint_reused) > 0)
      c("NOTE CHECKPOINT REUSE: this run did not refit the models from scratch;",
        sprintf("  %d batch fit(s) and %d pruning result(s) were loaded from the checkpoint",
                m2$checkpoint_reused[["batch"]], m2$checkpoint_reused[["prune"]]),
        "  file of a previous run on this dataset, so the model estimates come from",
        "  that earlier run and only the reports were regenerated. Delete or rename the",
        "  checkpoint file (see TIME LIMIT AND CHECKPOINTS below) to force a complete refit."),
    "", "===== FINAL MODEL =====",
    paste0("RT: ", fam_short),
    paste0("  ", fml_rt_txt),
    if (is.null(m2$fit_acc)) NULL else
      c("Accuracy: binomial GLMM (logit)", paste0("  ", fml_acc_txt)),
    "  (the full description, R call and notes are under FINAL MODELS below)",
    "", "===== DATA AND DESIGN =====",
    paste0("Participants: ", nlevels(m1$data[[col_part]]),
           if (nzchar(col_item))
             paste0(" | Items: ", nlevels(m1$data[[col_item]])) else
             " | no item factor"),
    paste0("Structure: ", m1$struct_txt),
    "Factor levels (modeled trials per level):",
    vapply(factors, function(fc) paste0(
      "  ", fc, ": ", paste(vapply(m1$levels[[fc]], function(lv)
        paste0(lv, " (", sum(m1$data[[fc]] == lv), ")"), character(1)),
        collapse = ", ")), character(1)),
    if (length(m1$covariates)) c("Covariates (modeled trials):",
      paste0("  ", m1$covariates, ": ",
             vapply(m1$covariates, ol_check_cov, character(1)))) else NULL,
    "Per-cell descriptives (n accuracy analysis, % correct, mean/SD/n RT analysis):",
    vapply(seq_len(nrow(ct)), function(r) {
      vals <- lapply(factors, function(fc) as.character(ct[[fc]][r]))
      fmt <- paste0("  ", paste(rep("%-14s", length(factors)), collapse = " "),
                    " n_ans %5s  %%correct %5s  mean %8.1f  sd %7.1f  n_mod %5d")
      pc_v <- tab_get(pc_tab, vals)
      ## no accuracy analysis -> "-" instead of NA (n_ans/pc absent)
      n_ans_s <- if (is.null(n_ans_tab) || is.na(tab_get(n_ans_tab, vals))) "-"
                 else sprintf("%5d", tab_get(n_ans_tab, vals))
      pc_s <- if (is.null(pc_tab)) "-" else
        (if (is.na(pc_v)) "NA" else sprintf("%5.1f", 100 * pc_v))
      do.call(sprintf, c(list(fmt), vals,
                         list(n_ans_s, pc_s,
                              ct$mean[r], ct$sd[r], ct$n[r])))
    }, character(1)),
    if (length(bis_txt)) c("",
      "===== SPEED-ACCURACY ARBITRATION (BIS) =====", bis_txt) else NULL,
    "", "===== APPROXIMATE POWER (sensitivity) =====",
    "RT (est, SE, est/SE, power at alpha = .05):",
    Filter(nzchar, vapply(seq_len(nrow(ol_fix_table(m2$fit_rt))), function(r) {
      tb <- ol_fix_table(m2$fit_rt); zc <- stats::qnorm(0.975)
      if (tb$term[r] == "(Intercept)") return("")
      d <- if (is.na(tb$se[r]) || tb$se[r] == 0) NA else abs(tb$estimate[r] / tb$se[r])
      pw <- if (is.na(d)) NA else 1 - stats::pnorm(zc - d) + stats::pnorm(-zc - d)
      sprintf("  %-20s est %10.2f  SE %8.2f  est/SE %6.2f  power %5.0f%%",
              tb$term[r], tb$estimate[r], tb$se[r], d, 100 * pw)
    }, character(1))),
    "Accuracy:",
    if (is.null(m2$fit_acc)) acc_none_txt else
      Filter(nzchar, vapply(seq_len(nrow(at)), function(r) {
        zc <- stats::qnorm(0.975)
        if (at$term[r] == "(Intercept)") return("")
        d <- if (is.na(at$se[r]) || at$se[r] == 0) NA else abs(at$estimate[r] / at$se[r])
        pw <- if (is.na(d)) NA else 1 - stats::pnorm(zc - d) + stats::pnorm(-zc - d)
        sprintf("  %-20s est %10.3f  SE %8.3f  est/SE %6.2f  power %5.0f%%",
                at$term[r], at$estimate[r], at$se[r], d, 100 * pw)
      }, character(1))),
    "", "===== KENWARD-ROGER =====",
    if (fam_rt == "gaussian" && length(kr_txt) > 0) kr_txt
    else "  Kenward-Roger df cannot be calculated for this family (defined for gaussian LMMs only)",
    "", "===== FINAL MODELS =====",
    paste0("RT: ", fam_sent),
    paste0("  formula: ", fml_rt_txt),
    paste0("  R call:  ", call_rt_txt),
    if (is.null(m2$fit_acc)) NULL else c("Accuracy: binomial GLMM (lme4::glmer, logit)",
                                         paste0("  formula: ", fml_acc_txt),
                                         paste0("  R call:  ", call_acc_txt)),
    call_note_txt,
    if (length(lrt_txt) == 0) NULL else c("", "===== LIKELIHOOD-RATIO TESTS (accuracy) =====",
                                          lrt_txt),
    "", "===== MODULE 1 AUDIT =====",
    m1$audit,
    "", "===== RT MODEL =====",
    if (ln_rt) c(paste0("Family: shifted lognormal (lmer on .dv_logshift = log(",
                        col_dv, " - delta)), shift delta = ", ol_num(sh$delta, 1),
                        " ms, residual SD (log scale) = ",
                        ol_num(stats::sigma(m2$fit_rt), 4),
                        "; model mean RT at the grand mean = ",
                        ol_num(ln_delta + mean(ln_ex), 1), " ms"),
                 paste0("Shift delta: ", ol_num(sh$delta, 1), " ms (", sh_src_txt,
                        if (nzchar(sh$why)) paste0("; ", sh$why) else "",
                        "); profile-likelihood cross-check ", ol_num(sh$ml_delta, 1),
                        " ms; ", sh$n_dropped, " trial(s) at or below delta dropped"),
                 "Shift audit (mean-SD rule, shared block sla-1.0):",
                 paste0("  ", sh$audit_txt),
                 if (!is.null(sens)) c(
                   paste0("Delta sensitivity (final model refitted at ",
                          paste(ol_num(sens$grid, 1), collapse = ", "), " ms):"),
                   vapply(split(sens$ms, sens$ms$term), function(z) paste0(
                     "  ", z$desc[1], ": ", paste(sprintf("%s ms -> %s (%s)",
                       ol_num(z$delta, 1), ol_num(z$ms, 1),
                       vapply(z$p, ol_p_txt, "")), collapse = "; ")),
                     character(1)),
                   "  largest change of the C1-C4 r values per term:",
                   vapply(seq_len(nrow(sens$C_spread)), function(r) sprintf(
                     "    %-24s C1 %s  C2 %s  C3 %s  C4 %s", sens$C_spread$term[r],
                     ol_num(sens$C_spread$C1[r], 4), ol_num(sens$C_spread$C2[r], 4),
                     ol_num(sens$C_spread$C3[r], 4), ol_num(sens$C_spread$C4[r], 4)),
                     character(1)),
                   paste0("  verdict: ", if (sens$insensitive) "delta-insensitive" else
                     "NOT delta-insensitive", " (max r change ", ol_num(sens$max_r_change, 4),
                     ")", if (length(sens$flips)) paste0("; significance changes: ",
                       paste(sens$flips, collapse = "; ")) else "; no test changes significance"))
                 else "Delta sensitivity: not computed (single admissible delta or shift_sensitivity = FALSE)",
                 "Effects in ms (contrasts of the model mean RTs, delta-method 95% CIs; z/p from the log-scale model):",
                 vapply(seq_len(nrow(ln_tab_ms)), function(r) sprintf(
                   "  %-28s %10s [%s, %s]  z = %s  %s  (%s)",
                   ln_tab_ms$term[r], ol_num(ln_tab_ms$estimate[r], 1),
                   ol_num(ln_tab_ms$lo[r], 1), ol_num(ln_tab_ms$hi[r], 1),
                   ol_num(ln_tab_ms$z[r], 2), ol_p_txt(ln_tab_ms$p[r]),
                   ln_tab_ms$desc[r]),
                   character(1))) else NULL,
    paste0("Family", if (ln_rt) " (fitting engine)" else "", ": ", fam_rt,
           if (fam_rt == "gamma_shift")
             paste0(", shift delta = ", sh$delta, " ms, shape k = ",
                    ol_num(gam_k, 1), " (phi = ", ol_num(gam_phi, 3),
                    "; SD/mean = 1/sqrt(k) = ", ol_num(1 / sqrt(gam_k), 2),
                    ", skewness = 2/sqrt(k) = ", ol_num(2 / sqrt(gam_k), 2),
                    if (!is.na(gam_mu))
                      paste0("; mu = ", ol_num(gam_mu, 1), " ms (intercept",
                             " of the shifted DV), modelled grand mean = ",
                             ol_num(sh$delta + gam_mu, 1), " ms")
                    else "")
             else ""),
    paste0("Maximal random structure: ",
           ol_max_txt(ol_build_terms(m1, col_part, col_item), col_part, col_item)),
    paste0("Final (pruned) structure: ",
           ol_max_txt(m2$re_terms_rt, col_part, col_item)),
    "Pruning log:",
    if (length(m2$prune_log_rt) == 0) "  none needed; the maximal fit was not singular"
    else paste0("  ", m2$prune_log_rt),
    "", "Fixed effects, maximal vs pruned:",
    ol_cmp_txt(m2$compare_rt, 2),
    "", "Zero-correlation variant vs maximal:",
    if (is.null(m2$compare_rt_zero_corr)) "  not requested"
    else ol_cmp_txt(m2$compare_rt_zero_corr, 2),
    "", verdict_note,
    "", bayes_note_txt,
    if (bayes_arb$ran) c("", "===== BAYESIAN ARBITER (brms/Stan) =====",
                         "Maximal structure refitted with weakly informative",
                         "priors to arbitrate the SENSITIVE effect(s); verdicts:",
                         "closer to pruned = report the pruned value as primary;",
                         "closer to maximal = report the maximal value as primary;",
                         "closer to zero-correlation = report the zero-correlation value as primary.",
                         "Candidates within 10% (or half an SE) of each other are merged.",
                         bayes_arb$tech_txt,
                         ## v2: the arbiter notes (engine chosen at the
                         ## prompt, cache reuse, fallbacks) belong in the
                         ## expert file; previously they were only in
                         ## res$bayes_arbiter$notes
                         if (length(bayes_arb$notes))
                           c("", "Arbiter notes:",
                             paste0("  - ", bayes_arb$notes)) else NULL) else NULL,
    "", "Summary of the final RT model:",
    utils::capture.output(print(summary(m2$fit_rt))),
    gc_txt,
    "", "===== ACCURACY MODEL =====",
    if (is.null(m2$fit_acc)) acc_none_txt
    else c("Family: binomial (logit)",
           "Summary of the accuracy model:",
           utils::capture.output(print(summary(m2$fit_acc))),
           "",
           ol_eff_txt_acc(m2$fit_acc, 3,
                          if (exists("lrt_tab") && !is.null(lrt_tab)) lrt_tab else NULL),
           "", "Fixed effects, maximal vs pruned (log-odds):",
           if (is.null(m2$compare_acc)) "  (no pruned comparison available)"
           else ol_cmp_txt(m2$compare_acc, 3),
           "", "Zero-correlation variant vs maximal:",
           if (is.null(m2$compare_acc_zero_corr)) "  not requested"
           else ol_cmp_txt(m2$compare_acc_zero_corr, 3),
           "", verdict_note),
    if (posthoc_means && length(posthoc_txt) > 0) c("", posthoc_txt),
    c("", std_txt),
    if (length(cov_figs_txt)) c("", cov_figs_txt,
      vapply(seq_along(m1$covariates), function(ci) {
        cc <- m1$cov_c[ci]
        est_c <- unname(b_fig[cc])
        se_c <- if (cc %in% rt_tab$term) rt_tab$se[rt_tab$term == cc] else NA_real_
        crossed_f <- factors[vapply(factors, function(fc) {
          cand <- paste0(fc, seq_len(ncol(contrasts(m1$data[[fc]]))), ":", cc)
          any(cand %in% names(b_fig))
        }, TRUE)]
        paste0("  ", m1$covariates[ci], ": per raw unit ", ol_num(est_c, fig_digits),
               " (per 1 SD ", ol_num(est_c * m1$cov_sds[ci], fig_digits),
               "), SE ", ol_num(se_c, fig_digits),
               "; partial-effect figure in report.html",
               if (length(crossed_f))
                 paste0(", plus interaction figure(s) with ", paste(crossed_f, collapse = ", ")) else "")
      }, character(1))),
    "", sum_tech_txt,
    "", time_txt, "", lim_ck_txt,
    "", "===== SETTINGS (reproduction) =====",
    settings_txt, "", ver_txt, "")
  
  ## ------------------------- write + run ---------------------------------------
  ol_prog$step(7L)
  data_dir <- dirname(data_file)
  report_path <- file.path(data_dir, paste0(
    tools::file_path_sans_ext(basename(data_file)), "_report.html"))
  tech_path <- file.path(data_dir, paste0(
    tools::file_path_sans_ext(basename(data_file)), "_technical.txt"))
  m3 <- list(report_path = report_path, technical_path = tech_path,
             std_rt = std_rt, std_acc = std_acc,
             posthoc_rt = if (posthoc_means) posthoc_rt else NULL,
             posthoc_acc = if (posthoc_means) posthoc_acc else NULL)
  if (write_report_html) {
    ok <- try(writeLines(html, report_path), silent = TRUE)
    if (inherits(ok, "try-error")) {
      cat("WARNING: could not write the HTML report: ", ok, "\n")
    } else {
      cat(sprintf("HTML report written: %s (%.0f KB)\n",
                  report_path, file.size(report_path) / 1024))
    }
  }
  if (write_technical_txt) {
    ok <- try(writeLines(tech, tech_path), silent = TRUE)
    if (inherits(ok, "try-error")) {
      cat("WARNING: could not write the technical report: ", ok, "\n")
    } else {
      cat(sprintf("Technical report written: %s (%.0f KB)\n",
                  tech_path, file.size(tech_path) / 1024))
    }
  }
  cat(sprintf("Verification: %d of %d self-checks OK (details at the end of technical.txt)\n",
              ver_n_ok, length(ver_lines)))
  cat("Module 3 done. Paths are in m3 (m3$report_path, m3$technical_path).\n")
  ol_prog$done()
  
  ## --- append one row to the runtime calibration log -------------------------
  ## Measured stage durations of THIS run; later runs on the same machine use
  ## per_fit_sec / est_shape_sec to calibrate their time estimate. Wrapped in
  ## try(): logging must never break the analysis. per_fit_sec is left NA for
  ## runs that cannot support calibration (nothing fitted, or the deadline cut
  ## the batch short, biasing the wall time).
  ok_l <- try({
    tp <- ol_prog$times()
    starts <- as.numeric(difftime(tp$t_marks, tp$t0, units = "secs"))
    now_s <- as.numeric(difftime(Sys.time(), tp$t0, units = "secs"))
    n_lab <- length(tp$labels)
    durs <- rep(NA_real_, n_lab)
    for (k in seq_len(n_lab))
      if (k < n_lab && (k + 1L) <= length(starts) && !is.na(starts[k + 1L]))
        durs[k] <- starts[k + 1L] - starts[k]
    if (n_lab >= 1L && n_lab <= length(starts) && !is.na(starts[n_lab]))
      durs[n_lab] <- now_s - starts[n_lab]
    waves <- if (rtlog_parallel)
      max(1L, ceiling(rtlog_n_jobs / ol_rtlog$cores())) else max(1L, rtlog_n_jobs)
    per_fit <- if (rtlog_n_jobs == 0 || isTRUE(ol_dl$flag()) ||
                   is.na(durs[3])) NA_real_ else durs[3] / waves
    row <- data.frame(
      run_stamp = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      data_file = basename(data_file),
      machine = ol_rtlog$machine(), os = ol_rtlog$os(), cores = ol_rtlog$cores(),
      fam_rt = fam_rt,
      rows_rt = nrow(d_rt), n_part = nlevels(d_rt[[col_part]]),
      n_item = if (nzchar(col_item)) nlevels(d_rt[[col_item]]) else 0L,
      n_factors = length(factors), q_p_rt = q_p_rt,
      q_i_rt = sum(vapply(ol_build_terms(m1, col_part, col_item), function(t)
        if (identical(t$group, col_item)) length(t$slopes) else 0, 1)),
      acc_analysis = as.integer(isTRUE(m1$accuracy_analysis)),
      rows_acc = if (is.null(d_acc)) 0L else nrow(d_acc),
      n_jobs = rtlog_n_jobs, parallel = as.integer(rtlog_parallel),
      stage1_s = durs[1], stage2_s = if (n_lab >= 2) durs[2] else NA_real_,
      stage3_s = if (n_lab >= 3) durs[3] else NA_real_,
      stage4_s = if (n_lab >= 4) durs[4] else NA_real_,
      stage5_s = if (n_lab >= 5) durs[5] else NA_real_,
      stage6_s = if (n_lab >= 6) durs[6] else NA_real_,
      stage7_s = if (n_lab >= 7) durs[7] else NA_real_,
      total_s = now_s,
      per_fit_sec = per_fit, est_shape_sec = rtlog_shape,
      est_const_used = rtlog_const, calib_runs = ol_rtlog$calib_n(),
      stage3_deadline_min = stage3_deadline_min,
      deadline_hit = as.integer(isTRUE(ol_dl$flag())),
      r_version = R.version.string, check.names = FALSE)
    ol_rtlog$append(row)
  }, silent = TRUE)
  if (inherits(ok_l, "try-error"))
    cat("WARNING: could not update the runtime log:", ok_l, "\n")
  
  
  
  
  
  ## ------------------------- RETURN --------------------------------------------
  ## the models are the expensive part (the Nusbaumer batch alone is ~45 min),
  ## so by default the full result is ALSO saved to disk next to the reports:
  ## reload with res <- readRDS("<data>_optimize_lme.rds"); the fits inside
  ## (res$fit1 = pruned RT, res$fit2 = maximal RT, res$fit3 = pruned
  ## accuracy, res$fit4 = maximal accuracy, plus res$m2$fit_rt etc.) can
  ## then be reused for post-hoc work without refitting
  ## include the brms fits in the saved/returned result so users
  ## can mine them (summary(), pp_check(), posterior::as_draws_df(), ...)
  ## without hunting for the cache file. The cache RDS next to the data
  ## file remains the authoritative copy (identical object, reused on
  ## re-runs), so the arbiter never resamples; the res .rds just gets
  ## larger because it now also carries the brmsfit(s)
  arb_fits <- list(
    rt  = if (!is.null(bayes_arb$rt))  bayes_arb$rt$fit_bayes  else NULL,
    acc = if (!is.null(bayes_arb$acc)) bayes_arb$acc$fit_bayes else NULL)
  if (save_model) {
    rds_path <- file.path(data_dir, paste0(
      tools::file_path_sans_ext(basename(data_file)), "_optimize_lme.rds"))
    res_out <- list(m1 = m1, m2 = m2, m3 = m3,
                    fit1 = m2$fit_rt, fit2 = m2$fit_rt_maximal, fit3 = m2$fit_acc,
                    fit4 = m2$fit_acc_maximal,
                    fit_gaussian = gc_fit,
                    gamma_shape = list(k = gam_k, phi = gam_phi, mu = gam_mu,
                                        delta = sh$delta),
                    bayes_arbiter = bayes_arb$summary,
                    bayes_arbiter_fit = arb_fits,
                    data_file = data_file,
                    generated = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
                    version = "v2.0.5",
                    r_version = R.version.string)
    ok <- try(saveRDS(res_out, rds_path), silent = TRUE)
    if (inherits(ok, "try-error")) {
      cat("WARNING: could not save the result to ", rds_path, ": ", ok, "\n")
    } else {
      m3$save_path <- rds_path
      cat(sprintf("Result saved: %s (%.0f MB); reload with readRDS(), no refit needed\n",
                  rds_path, file.size(rds_path) / 1024 / 1024))
    }
  }
  cat("optimize_lme finished. Results in the returned list:\n")
  cat("  res$fit1 = pruned RT model, res$fit2 = maximal RT model,\n")
  cat("  res$fit3 = pruned accuracy model, res$fit4 = maximal accuracy\n")
  cat("  model (fit3/fit4 NULL if there was none); these are ordinary\n")
  cat("  lme4/glmmTMB fits: summary(res$fit1) works as usual.\n")
  cat("  res$m1 = data audit + design, res$m2 = fitted models,\n")
  cat("  res$m3 = paths (res$m3$report_path, res$m3$technical_path).\n")
  cat("  res$fit_gaussian = the gaussian companion (RT; NULL if the\n")
  cat("  primary model is gaussian or gaussian_companion = 'none'); a\n")
  cat("  plain gaussian LMM on inverse(DV) or log(DV - delta), saved so\n")
  cat("  lme_eff_sizes(res$fit_gaussian) works on it.\n")
  cat("  res$bayes_arbiter$rt/$acc = arbiter verdicts (NULL if not run);\n")
  cat("  res$bayes_arbiter_fit$rt/$acc = the brms fits themselves,\n")
  cat("  ready for mining: summary(), pp_check(), as_draws_df(), etc.\n")
  invisible(list(m1 = m1, m2 = m2, m3 = m3,
                 fit1 = m2$fit_rt, fit2 = m2$fit_rt_maximal, fit3 = m2$fit_acc,
                 fit4 = m2$fit_acc_maximal,
                 fit_gaussian = gc_fit,
                 gamma_shape = list(k = gam_k, phi = gam_phi, mu = gam_mu,
                                     delta = sh$delta),
                 bayes_arbiter = bayes_arb$summary,
                 bayes_arbiter_fit = arb_fits))
}

## ------------------------- HELPER FUNCTIONS ----------------------------
## Friendly access to the result of optimize_lme(). Every helper accepts the
## list returned by optimize_lme() or reloaded with readRDS(), prints a small
## commented table to the console (the # lines explain what you are looking
## at, so the output can be copied straight into a report or an R script),
## and returns the model invisibly, so you can also assign it and use it
## with summary(), predict(), visreg(), emmeans(), ... like any other fit.
##
##   fit <- pruned_model(res)     # the primary RT model (printed + returned)
##   fit <- maximum_model(res)    # the maximal RT model before pruning
##   fit <- accuracy_model(res)   # the accuracy GLMM (when present)
##   fixed_effects(res, "pruned")          # coefficient table as a data frame
##   random_effects(res, "pruned")         # variance components as a data frame

ol_check_res <- function(res) {
  if (!is.list(res) || is.null(res$m2) || is.null(res$m2$fit_rt))
    stop(paste("Expected the result of optimize_lme() (or its readRDS() reload),",
               "with components res$m1, res$m2, res$m3"))
}

ol_fix_tab <- function(fit) {
  co <- tryCatch({
    sm <- summary(fit)
    if (inherits(fit, "glmmTMB")) sm$coefficients$cond else sm$coefficients
  }, error = function(e) NULL)
  if (is.null(co)) return(NULL)
  est <- co[, "Estimate"]; se <- co[, "Std. Error"]
  data.frame(term = rownames(co), estimate = est, se = se,
             ci_low = est - 1.959964 * se,
             ci_high = est + 1.959964 * se,
             p = 2 * stats::pnorm(-abs(est / se)),
             row.names = NULL, check.names = FALSE)
}

ol_print_model <- function(fit, res, title) {
  if (is.null(fit)) {
    cat("#", title, ": not available in this result\n")
    return(invisible(NULL))
  }
  fam_txt <- if (inherits(fit, "merMod") && !inherits(fit, "glmerMod"))
    "gaussian linear mixed model (lme4)"
  else if (inherits(fit, "glmerMod"))
    "binomial GLMM, effects on the log-odds scale (odds ratios: exp(estimate))"
  else if (inherits(fit, "glmmTMB"))
    paste0("shifted gamma model, Gamma family with identity link (glmmTMB)")
  else "mixed model"
  cat("#", title, "\n")
  cat("# family:", fam_txt, "\n")
  cat("# formula:", paste(deparse(formula(fit)), collapse = " "), "\n")
  cat("# data: res$m1$data (covariates mean-centered, _c suffix)\n")
  if (inherits(fit, "glmmTMB") && !is.null(res$m2$shift$delta) &&
      !is.na(res$m2$shift$delta)) {
    cat("# NOTE: fitted to .dv_shifted = RT -", ol_hlp_num(res$m2$shift$delta),
        "ms; add", ol_hlp_num(res$m2$shift$delta), "to estimates to get RT in ms\n")
  }
  if (inherits(fit, "merMod") && !inherits(fit, "glmerMod"))
    cat("# p values below are normal approximations; the technical report has the\n",
        "# Kenward-Roger table (lmerTest::as_lmerModLmerTest + anova, see the guide)\n",
        sep = "")
  tab <- ol_fix_tab(fit)
  if (is.null(tab)) { cat("# (coefficient table not available)\n"); return(invisible(fit)) }
  w <- max(nchar(tab$term))
  cat(sprintf("# %-*s %10s %8s %10s %10s %9s\n", w + 1, "term",
              "estimate", "se", "ci_low", "ci_high", "p"))
  for (i in seq_len(nrow(tab)))
    cat(sprintf("%-*s %10.3f %8.3f %10.3f %10.3f %9.4g\n",
                w + 3, tab$term[i], tab$estimate[i], tab$se[i],
                tab$ci_low[i], tab$ci_high[i], tab$p[i]))
  cat("# data frame of this table: fixed_effects(res, ...); the model itself is",
      "returned invisibly\n")
  invisible(fit)
}

ol_hlp_num <- function(x) sprintf("%.1f", x)

ol_pick_fit <- function(res, model) {
  ol_check_res(res)
  model <- match.arg(model, c("pruned", "maximal", "accuracy",
                              "accuracy_maximal"))
  fit <- switch(model, pruned = res$m2$fit_rt, maximal = res$m2$fit_rt_maximal,
                accuracy = res$m2$fit_acc,
                ## old rds files (saved by very old versions) have no maximal accuracy
                ## fit stored; be honest about it rather than failing obscurely
                accuracy_maximal = if (is.null(res$m2$fit_acc_maximal))
                  stop("No maximal accuracy model in this result ",
                       "(saved with optimize_lme v0.6 or earlier, which did ",
                       "not store it); re-run to obtain it")
                  else res$m2$fit_acc_maximal)
  if (is.null(fit)) stop("No ", model, " model in this result")
  fit
}

pruned_model <- function(res) {
  ol_print_model(ol_pick_fit(res, "pruned"), res,
                 "RT model (pruned): the primary analysis")
}
maximum_model <- function(res) {
  ol_print_model(ol_pick_fit(res, "maximal"), res,
                 "RT model (maximal, before pruning): report only as a caveat")
}
accuracy_model <- function(res) {
  ol_check_res(res)
  if (is.null(res$m2$fit_acc)) {
    cat("# No accuracy model in this result:",
        if (!is.null(res$m1$acc_skip_reason)) res$m1$acc_skip_reason
        else "no accuracy column in the data file", "\n")
    return(invisible(NULL))
  }
  ol_print_model(res$m2$fit_acc, res, "Accuracy model: binomial GLMM")
}
accuracy_maximum_model <- function(res) {
  ol_print_model(ol_pick_fit(res, "accuracy_maximal"), res,
                 "Accuracy model (maximal, before pruning): report only as a caveat")
}

fixed_effects <- function(res, model = c("pruned", "maximal", "accuracy",
                                          "accuracy_maximal")) {
  tab <- ol_fix_tab(ol_pick_fit(res, model[1]))
  cat("# fixed effects (Wald 95% CIs; p = normal approximation), model =", model[1], "\n")
  tab
}

## variance components as a data frame for any fit in res (lme4 AND glmmTMB):
## glmmTMB's VarCorr has no registered as.data.frame method, so its $cond
## matrices are unpacked manually (same columns as lme4's: grp, var1, var2,
## vcov, sdcor; var2 = NA for variances). MATRIX FORMAT (v2): older
## glmmTMB returned CORRELATION matrices (diag = 1, vcov = m[i, j] *
## sd_i * sd_j); newer glmmTMB (e.g. 1.1.15) returns COVARIANCE matrices
## (diag = variances, vcov = m[i, j] directly, correlation =
## m[i, j] / sqrt(m[i, i] * m[j, j])). The diagonals decide which format a
## given glmmTMB version produced.
ol_vc_table <- function(fit) {
  if (inherits(fit, "merMod")) {
    vc <- as.data.frame(lme4::VarCorr(fit))
    ## defensive repair of a NA vcov column (sdcor is authoritative; for a
    ## VARIANCE row (var2 NA) the variance is sdcor^2 by definition).
    ## Correlation rows are left alone (their covariance cannot be derived
    ## from sdcor alone, and the variance pool below only uses variance
    ## rows). Not known to trigger in lme4 1.1-x or 2.x; a safety net
    bad <- is.na(vc$var2) & is.na(vc$vcov) & !is.na(vc$sdcor)
    if (any(bad)) {
      vc$vcov[bad] <- vc$sdcor[bad]^2
      cat("NOTE: the fitted model's VarCorr table had NA variance entries; ",
          "they were recomputed as sdcor^2\n")
    }
    return(vc)
  }
  vcl <- glmmTMB::VarCorr(fit)$cond
  rows <- list()
  for (g in names(vcl)) {
    m <- vcl[[g]]
    sdv <- attr(m, "stddev")
    if (is.null(sdv)) next
    nms <- names(sdv)
    mm <- as.matrix(m)
    is_cov <- if (ncol(mm) == 1L) {
      ## a single component: diag 1 is ambiguous (a correlation or a
      ## variance of exactly 1); anything else must be a covariance
      !isTRUE(all.equal(mm[1, 1], 1))
    } else {
      any(abs(diag(mm) - 1) >= 1e-8)
    }
    for (i in seq_along(nms)) {
      rows[[length(rows) + 1]] <-
        data.frame(grp = g, var1 = nms[i], var2 = NA_character_,
                   vcov = sdv[i]^2, sdcor = sdv[i], stringsAsFactors = FALSE)
      for (j in seq_along(nms)) if (j > i) {
        cov_ij <- if (is_cov) mm[i, j] else mm[i, j] * sdv[i] * sdv[j]
        cor_ij <- if (is_cov) {
          if (mm[i, i] > 0 && mm[j, j] > 0)
            mm[i, j] / sqrt(mm[i, i] * mm[j, j]) else NA_real_
        } else mm[i, j]
        rows[[length(rows) + 1]] <-
          data.frame(grp = g, var1 = nms[i], var2 = nms[j],
                     vcov = cov_ij, sdcor = cor_ij,
                     stringsAsFactors = FALSE)
      }
    }
  }
  do.call(rbind, rows)
}

random_effects <- function(res, model = c("pruned", "maximal", "accuracy")) {
  fit <- ol_pick_fit(res, model[1])
  vc <- ol_vc_table(fit)
  cat("# variance components (SD = sqrt(var)), model =", model[1], "\n")
  cat("# singular components (SD 0, correlations +/-1) were pruned by the program;\n",
      "# see res$m2$prune_log_rt and res$m2$compare_* for what changed\n", sep = "")
  vc
}

## ------------------------- USAGE ---------------------------------------------
## source() this file once, then call the function:
##
##   res <- optimize_lme("MyData.xlsx")
##
##   res <- optimize_lme("mydata.csv", col_part = "Subject", col_item = "Word",
##                       col_dv = "RT", col_acc = "ACC",
##                       factors = c("Prime", "Case"))
##
## Leave the col_*/factors arguments "auto" to have them detected (choices
## are printed; wrong guesses are overridden by naming the columns
## explicitly). Factors: pass factors = c("F1", "F2", ...) or leave "auto";
## any number of factors (a SINGLE factor works when continuous covariates =
## c(...) are present) and any number of levels (>= 2) per factor
## is supported. All settings (trimming, family, parallel, report, ...) are
## function arguments with the same defaults. Post-hoc paired comparisons
## between conditions are the next stage.
##
## The returned list (and the .rds reload) contains the fitted models at the
## top level, ready for usual lme work: res$fit1 = pruned RT model (primary),
## res$fit2 = maximal RT model, res$fit3 = pruned accuracy model,
## res$fit4 = maximal accuracy model (fit3/fit4 NULL if there was none);
## e.g. summary(res$fit1), lme4::fixef(res$fit1), visreg(res$fit1, ...).
## Helper functions print commented tables of them: pruned_model(res),
## maximum_model(res), accuracy_model(res), accuracy_maximum_model(res),
## fixed_effects(res), random_effects(res).


