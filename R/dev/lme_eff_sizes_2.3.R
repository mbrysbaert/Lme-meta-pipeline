## lme_eff_sizes.R -------------------------------------------------------------
## Version 2.3 (2026-12-27). Standardized effect sizes (r and R^2) for
## mixed-effects models, based on the variance decomposition of the model.
##
## Changes from Version 2.0 (2026-12-12). In balanced designs the numbers of
## Version 2.0 change only in the three cases of point 6.
##   1. Unbalanced designs: equal weights for all cells of the design. 2.0
##      averaged the other factors by their numbers of trials, so that their
##      effects leaked into e, r, d and the intervals of a term, and into r
##      AND p of simple effects and pairwise comparisons. Now the difference
##      behind r is the one that p tests. The same weights are used for the
##      variance pools and the trial noise, on all routes; covariates are
##      held at their mean. With empty cells (combinations of factor levels
##      that do not occur) the equal weights are computed from the model; if
##      the model cannot estimate all its coefficients, the calculation of
##      2.0 is kept, with a warning.
##   2. Confidence intervals for terms with more than 1 df: for R^2, from
##      the noncentral F (or chi-square) distribution and the uncertainty of
##      the variance pools. In ci_low / ci_high, as with the bootstrap.
##   3. clmm with a single predictor: p and interval are now given (2.0 lost
##      the standard error). Warning when a model gives no standard errors.
##      Models with uncorrelated slopes (||) and more items than participants
##      no longer stop with "subscript out of bounds".
##   4. Planning: 2 x 2 interactions between x within are planned too;
##      r_bound = the safeguard before the floor (sesoi) is applied.
##   5. New columns: R2_adj / r_adj (corrected for the noise in the effect,
##      as omega squared beside eta squared) and flag (C4 when the
##      participants' variation in the effect is estimated as 0).
##   6. Repairs that also change balanced designs: (a) method of moments
##      (model without by-participant slope): the effects of other factors no
##      longer count as trial noise, which made C4 too high; (b) probability
##      scale: the effects of other between-participants factors no longer
##      enter the pools of an effect; (c) probability scale: r has the sign
##      and its interval the standard error of the difference in proportions
##      (the interval exploded when the log-odds coefficient was near 0).
##
## Changes from Version 2.1 (2026-12-26) to 2.3. The point estimates and the
## p values do not change.
##   7. Confidence intervals of r are computed for t = r / sqrt(1 - r^2) (the
##      effect in units of its pool's SD), with the df of the test, and
##      converted back to r. Symmetric intervals around r excluded 0 more
##      often than p < .05, and were too narrow with few participants. The
##      safeguard r of the planning uses the same scale. New columns df (of
##      the test) and ci_df (of the interval).
##      Models WITHOUT a by-participant (or by-item) slope: the variation that
##      is estimated from the data (method of moments) is added to the standard
##      error of the interval, with the df of the participants (and items). The
##      model's p value does not contain it and is too small, so the interval
##      can include 0 although p < .05; a note says so. Column p_ci: the p
##      value of the wider standard error (= p when the model has the slopes).
##      Not possible for clmm
##      and log-odds, where this variation cannot be estimated.
##   8. Empty cells, model with coefficients that cannot be estimated: r, R2
##      and d are not given (NA) when another factor is not balanced over the
##      levels compared (share of a level differs by more than .05). The rule
##      depends on the design only, never on the size of an effect.
##      Covariates are held at their mean in these designs too.
##   9. Repairs: valid JSON in the expert report for models without items;
##      number of failed bootstrap refits when the first term has > 1 df;
##      binomial effect of exactly 0 (the function stopped).
##      (The first two found in Version 2.2.1.) No advice to bootstrap for clmm models,
##      for which no bootstrap exists.
##
## Version 2 replaces Version 1 and keeps the name lme_eff_sizes: if both
## files are sourced in one session, the one sourced last wins. Arguments
## of lme_eff_sizes (version 1) are accepted for compatibility.
##
## Differences from Version 1 (major changes only; for the details compare
## the codes, both available from the source):
##   1. Item variance. Version 1 removed all item-side variance from the
##      mean-based coefficients, so that they matched the classical d
##      values computed on participant means. Version 2 includes the items'
##      error strata (and the non-cancelling item noise in K3/K4), so the
##      coefficients generalize over participants and items, like the LME
##      test itself. d values are printed only when they ARE the classical
##      ones (C3 as d_av, C4/C4_100 as d_z: the item share of the pool,
##      error strata plus non-cancelling item noise, below 0.1%); otherwise
##      r only.
##   2. Single-effect rule. The C2 of Version 1 partitioned the
##      within-participant variance across the terms of the design; in
##      Version 2 no other fixed effect enters any denominator, so no
##      coefficient depends on what else is in the design.
##   3. Missing random slopes. Version 1 withheld C4 when the
##      by-participant slope was missing. Version 2 estimates the missing
##      variance from the data by the method of moments (variance of the
##      observed contrasts minus their expected noise, floored at 0): for
##      participants from their cell means, for items (>= 10 items) from
##      the item cell means, used only when the estimate exceeds twice its
##      standard error (otherwise the output advises including the
##      by-item slope). Marked in the output. Not possible on the clmm and
##      log-odds routes (warning only).
##   4. Random-effect covariances are part of the decomposition (Version 1
##      ignored them). With equal cell weights and sum-to-zero codes they
##      cancel in balanced designs; a warning is issued when a correlation
##      reaches |r| >= .95, which signals a near-singular fit.
##   5. Distribution families and tests. The binomial route reports on the
##      probability scale by default (participants' part simulated from the
##      fitted model; scale = "logodds" keeps the model's own scale). The
##      recommended route for response times is the shifted-lognormal
##      analysis (a Gaussian model on log(rt - delta), with the shift
##      audit), replacing the shifted-gamma option of Version 1. p values
##      are given for terms and comparisons (Satterthwaite t/F via lmerTest
##      for Gaussian lmer models; large-sample z / chi-square otherwise).
##   6. Safeguard power planning (new). The safeguard r (the bound of the
##      one-sided interval closest to zero, floored at the smallest effect
##      of interest) is converted to the numbers of participants needed for
##      80%/90% power with the model's own variance components, taking the
##      numbers of trials and items into account: the item ceiling is
##      reported (maximum power, items needed), the safeguard of an
##      interaction is capped at the non-reversing maximum, and the
##      new-factor numbers are given for focused contrasts. The planning
##      machinery was validated against classical t power and against
##      simulation.
##
## The coefficients (the 2 x 2 scheme):
##                     WITH THE PARTICIPANTS'         WITHIN
##                     OVERALL LEVEL                  (only the units' variation
##                                                     in this effect)
##   trial level       C1 = e/(e + T + s2)            C2 = e/(e + W + s2)
##                     (C1: all random variation)
##   cell means        C3 = e/(e + T3 + K3)           C4 = e/(e + W + K4)
##                     (d_av analogue)                C4_100: C4 with K at 100 trials
##
##   e   effect variance of the term, on the plane of the design's cells,
##       every cell weighted equally (so trial imbalance does not change e;
##       in 2.0 this held only for the cells of the term itself)
##   T   sum over ALL random factors (participants AND items) of the variance
##       of a unit's cell mean (its level plus its slopes), cell-averaged
##   W   sum over all random factors of the term's ERROR STRATUM for that
##       factor (the F1 / F2 rule): the units' slopes on the part of the
##       term that varies within the factor; the units' level variance when
##       the term is a property of the units (between participants, or
##       between items); the projection within blocks of cells sharing
##       units for mixed terms (e.g. a within x between interaction)
##   T3  the C3 pool: the participants' part of T (variance of their
##       condition means: overall level plus variation in the effect) plus
##       the items' error strata W_items. So C3 is the C4 pool with the
##       participants' overall level added; item intercepts enter only as
##       noise (K3, counterbalanced items) or as error term (a property of
##       the items), and not at all when they cancel
##   s2  trial noise of one observation (sigma^2; pi^2/3 for logit routes)
##   K3  trial noise left in a participant's cell mean, averaged over cells
##   K4  the same, projected on the term's pattern (the noise of the
##       participant's contrast); K uses each participant's own counts, and
##       adds item noise that does not cancel (counterbalanced lists)
##
## Two rules:
##   1. single-effect: no other fixed effect enters any denominator, so no
##      coefficient depends on what else is in the design;
##   2. a random factor's level variance (intercept) leaves the WITHIN column
##      only when the term varies within that factor.
## C3 = d_av and C4 = d_z (two-level terms) whenever the items do not differ
## in the effect and item noise cancels from the condition means; item variation in the effect enters both, so that they
## generalize over items where it matters.
##
## Confidence intervals: by default approximate delta intervals that add
## the sampling uncertainty of the variance pools (normal theory: a pool
## estimated from N participants / M items has sampling variance
## 2 pool^2 / (N - 1)) to the Wald uncertainty of the effect; when that
## addition widens an interval by more than 25%, the output recommends the
## bootstrap. ci_method = "boot": parametric bootstrap (lme4::bootMer,
## nsim refits, percentile intervals; off by default because slow).
## Two-level comparisons: simple effects of every two-way interaction (the
## effect of one factor at each level of the other, both directions, every
## pair of levels) and pairwise comparisons between the levels of factors
## with more than two levels; each gets C3, C4 and C4_100 with r (and d
## where it is the classical one), from the full model's components.
## Terms with more than 1 df: interval for R^2 (it cannot go below 0).
## Limits: covariates get C1 only; no three-way slices.
## Requires sum/deviation coding of factors; continuous covariates are centred
## automatically (exact reparameterization).
## Supported: lmer (Gaussian, also log(rt - delta)), glmer binomial logit,
## ordinal::clmm logit with random intercepts (pass data = if the data are
## not reachable under their name in the clmm call).
## html = TRUE writes two reports: lme_eff_sizes_report.html (for users:
## plain explanation, forest plot, ready-to-paste results text) and
## lme_eff_sizes_expert.html (all components, formulas, notes and a JSON
## block with every number, for experts and AI assistants). html = "name"
## uses name_report.html / name_expert.html.
## The projection helpers (.es2_pinv, .es2_wproj) and the item-noise rule
## are taken from the shared c34 engine of lme_eff_sizes 1.0.
## -----------------------------------------------------------------------------

.es2_pinv <- function(M) {
  s <- svd(M)
  dmax <- if (length(s$d)) max(s$d) else 0
  if (!(dmax > 0)) return(matrix(0, ncol(M), nrow(M)))
  k <- s$d > dmax * 1e-10
  s$v[, k, drop = FALSE] %*% (t(s$u[, k, drop = FALSE]) / s$d[k])
}
.es2_wproj <- function(A, w) {
  K <- length(w)
  if (is.null(A) || ncol(A) == 0L) return(matrix(0, K, K))
  H <- A %*% .es2_pinv(crossprod(A, A * w)) %*% t(A)
  sweep(H, 2L, w, "*")
}
## equal-weight projection onto the pattern of `cols` after `base`
.es2_Q <- function(base, cols) {
  K <- nrow(cols); w <- rep(1 / K, K)
  P <- .es2_wproj(cbind(base, cols), w) - .es2_wproj(base, w)
  t(P) %*% (w * P)
}
.es2_popvar <- function(x) mean((x - mean(x))^2)

## ---------------------------------------------------------------------------
## equal weights for the cells of the design (2.1)
## ---------------------------------------------------------------------------
## The design grid: `dc` = the cell of the full design (all factor-type terms)
## of every trial; X and the random-effect columns Z with the continuous
## covariates held at their mean; `bk` = per grouping factor the part of the
## design that is constant within a unit. complete = every combination of the
## factor levels occurs. If not, dc is NULL: the other factors are then
## averaged by their numbers of trials, as in Version 2.0.
.es2_grid <- function(m, groups, tcols, toks, factorish) {
  X <- m$X; ft <- names(tcols)[vapply(names(tcols), factorish, logical(1))]
  if (!length(ft)) return(list(complete = TRUE, dc = NULL, X = X, groups = groups,
                               bk = NULL, n_cells = 0, n_comb = 0))
  keyof <- function(M) do.call(paste, c(lapply(seq_len(ncol(M)), function(j)
    format(round(M[, j], 10))), sep = "|"))
  fc <- unique(unlist(tcols[ft])); Xf <- X[, fc, drop = FALSE]
  key <- keyof(Xf); dc <- match(key, unique(key))
  ftok <- unique(unlist(toks[ft]))
  nl <- vapply(ftok, function(k) {
    if (k %in% ft) length(unique(keyof(X[, tcols[[k]], drop = FALSE]))) else
      if (!is.null(m$mf) && k %in% names(m$mf)) length(unique(m$mf[[k]])) else NA_integer_
  }, integer(1))
  complete <- !anyNA(nl) && max(dc) == prod(nl)
  out <- list(complete = complete, dc = NULL, dc0 = dc, X = X, groups = groups, bk = NULL,
              n_cells = max(dc), n_comb = prod(nl))
  ## covariates at their mean (0 after centring)
  Xg <- X; ct <- m$coef_term
  for (j in which(ct != "(Intercept)" & !(ct %in% ft))) {
    if (colnames(X)[j] %in% fc) next
    tj <- strsplit(ct[j], ":", fixed = TRUE)[[1]]
    cv <- setdiff(tj, ftok); fa <- intersect(tj, ftok)
    if (!length(cv)) next
    zero <- any(vapply(cv, function(k) k %in% colnames(X) &&
      abs(mean(X[, k])) <= 1e-8 * max(1, stats::sd(X[, k])), logical(1)))
    if (zero) { Xg[, j] <- 0; next }
    if (!length(fa)) { Xg[, j] <- mean(X[, j]); next }
    same <- function(s) which(vapply(ct, function(z)
      setequal(strsplit(z, ":", fixed = TRUE)[[1]], s), logical(1)))
    for (k in same(cv)) for (l in same(fa))
      if (max(abs(X[, j] - X[, k] * X[, l])) <= 1e-8 * max(1, abs(X[, j])))
        Xg[, j] <- mean(X[, k]) * X[, l]
  }
  for (g in names(groups)) {
    xm <- groups[[g]]$xmap
    for (k in which(!is.na(xm) & xm != "(Intercept)")) groups[[g]]$Z[, k] <- Xg[, xm[k]]
  }
  out$X <- Xg; out$groups <- groups
  if (!complete) return(out)
  out$dc <- dc
  out$bk <- lapply(groups, function(G) {
    first <- match(levels(G$f), as.character(G$f))[as.integer(G$f)]
    con <- vapply(fc, function(j) all(abs(Xf[, j] - Xf[first, j]) < 1e-8), logical(1))
    if (!any(con)) rep(1L, nrow(X)) else {
      k <- keyof(Xf[, con, drop = FALSE]); match(k, unique(k)) }
  })
  out
}
## can the model estimate all its coefficients (no column dropped)? Then
## equal weights can be computed from the model although cells are empty.
.es2_estimable <- function(m, tcols, toks) {
  if (!all(m$keep)) return(FALSE)
  nc <- vapply(names(tcols), function(k) length(tcols[[k]]), integer(1))
  all(vapply(m$tl, function(k) {
    tk <- strsplit(k, ":", fixed = TRUE)[[1]]
    all(tk %in% names(nc)) && k %in% names(nc) && nc[[k]] == prod(nc[tk])
  }, logical(1)))
}
## design with empty cells, all coefficients estimable: with sum-to-zero codes
## the equally weighted mean over the levels of the other factors is 0 for
## every column that involves a factor outside the term, so those columns of
## X and Z are set to 0
.es2_mask <- function(m, groups, T) {
  inT <- vapply(m$coef_term, function(k) k == "(Intercept)" ||
    all(strsplit(k, ":", fixed = TRUE)[[1]] %in% T), logical(1))
  m$X[, !inT] <- 0
  for (g in names(groups)) {
    xm <- groups[[g]]$xmap
    out <- which(!is.na(xm) & !(xm %in% colnames(m$X)[inT]))
    if (length(out)) groups[[g]]$Z[, out] <- 0
  }
  list(m = m, groups = groups)
}
## is another factor unbalanced over the cells compared? D = differences between
## cells (rows) in the mean of every column of X; oth = columns of the other
## factors. Largest difference relative to the range of the column (for a
## two-level factor: the difference in the share of a level).
.es2_unbal <- function(D, X, oth) {
  if (!length(oth)) return(0)
  rg <- vapply(oth, function(j) diff(range(X[, j])), numeric(1))
  max(c(0, apply(abs(D[, oth, drop = FALSE]), 2L, max)[rg > 0] / rg[rg > 0]))
}
.es2_unbal_max <- 0.05
## the design cells nested in the cells of one term (dc NULL: none)
.es2_nest <- function(cell, dc) {
  if (is.null(dc)) return(cell)
  k <- paste(cell, dc); u <- unique(k)
  match(k, u[order(cell[match(u, k)])])
}
## mean of v per cell of the term, every design cell in it weighted equally
.es2_cmfun <- function(cell, dc) {
  n1 <- tabulate(dc); own <- cell[match(seq_along(n1), dc)]; J <- tabulate(own)
  function(v) {
    a <- as.vector(rowsum(as.numeric(v), dc, reorder = TRUE)) / n1
    if (length(J) == length(n1)) a else as.vector(rowsum(a, own, reorder = TRUE)) / J
  }
}
## the same per unit (participant or item) of the grouping factor f:
##   mean(v)  unit x cell matrix of equally weighted means of v. When a unit
##            misses a design cell that it could have had, the mean is
##            corrected for the average difference between the design cells
##            it has and those it should have
##   inv      noise of such a mean relative to one trial: sum(1/n) / J^2
##            (1/n when the unit has the same number of trials everywhere)
##   rho      weights of the units per cell that give the design cells equal
##            weight (1 when they have equal numbers of units); rp: per unit
.es2_units <- function(f, cell, dc, K, bk = NULL) {
  u <- as.integer(f); nu <- nlevels(f); D <- max(dc)
  own <- cell[match(seq_len(D), dc)]
  ind <- matrix(0, D, K); ind[cbind(seq_len(D), own)] <- 1
  idx <- (u - 1L) * D + dc
  n <- matrix(tabulate(idx, nu * D), nu, D, byrow = TRUE)
  has <- (n > 0L) * 1
  J <- has %*% ind; J[J == 0] <- NA
  inv <- (ifelse(n > 0L, 1 / pmax(n, 1L), 0) %*% ind) / J^2
  Nd <- colSums(has); Nc <- colSums(!is.na(J))
  rho <- sweep(has %*% (ind / Nd), 2L, Nc / colSums(ind), "*"); rho[is.na(J)] <- NA
  rp <- rowMeans(rho, na.rm = TRUE)
  ref <- has
  if (D > K) {
    if (is.null(bk)) bk <- rep(1L, length(u))
    bd <- bk[match(seq_len(D), dc)]; bu <- bk[match(seq_len(nu), u)]
    ref <- outer(bu, bd, "==") * 1; ref[is.na(ref)] <- 0
    ref <- pmax(ref, has)
  }
  Jr <- ref %*% ind; gap <- which(rowSums(ref != has) > 0)
  ## Sd: unit x design-cell values (rows may be repeated blocks of units)
  comb <- function(Sd, adjust = TRUE) {
    ii <- rep(seq_len(nu), length.out = nrow(Sd))
    S0 <- Sd; S0[is.na(S0)] <- 0
    M <- (S0 %*% ind) / J[ii, , drop = FALSE]
    if (adjust && length(gap)) {
      md <- colMeans(Sd, na.rm = TRUE); md[!is.finite(md)] <- 0
      dev <- (ref %*% (ind * md)) / Jr - (has %*% (ind * md)) / J
      dev[!is.finite(dev)] <- 0
      M <- M + dev[ii, , drop = FALSE]
    }
    M
  }
  cells <- function(v) {
    s <- matrix(as.vector(.es2_rs(v, idx, nu * D)), nu, D, byrow = TRUE) / pmax(n, 1L)
    s[n == 0L] <- NA
    s
  }
  ## expected cell means of every unit: the design cells it belongs to
  expect <- function(md) (ref %*% (ind * md)) / Jr
  list(n = n, inv = inv, expect = expect, rho = rho, rp = rp, own = own, ind = ind, J = J,
       comb = comb, cells = cells, mean = function(v) comb(cells(v)))
}
## limits of the noncentrality of an F test (chi-square / df1 when df2 = Inf)
.es2_ncp <- function(Fv, df1, df2, level = 0.95) {
  a <- (1 - level) / 2
  if (!is.finite(df2) || df2 > 1e5) df2 <- Inf
  cdf <- function(l) if (is.finite(df2)) suppressWarnings(stats::pf(Fv, df1, df2, ncp = l)) else
    stats::pchisq(Fv * df1, df1, ncp = l)
  sol <- function(target) {
    if (cdf(0) <= target) return(0)
    up <- Fv * df1 + 10
    while (is.finite(up) && cdf(up) > target) up <- up * 1.5
    stats::uniroot(function(l) cdf(l) - target, c(0, up), tol = 1e-8 * up)$root
  }
  tryCatch(c(sol(1 - a), sol(a)), error = function(e) c(NA_real_, NA_real_))
}
## 1-df effect on the probability scale: s with e = s^2 (sign: direction of
## the contrast) and its standard error by the delta method
.es2_probeff <- function(sim, Q, dir, V) {
  ev <- eigen((Q + t(Q)) / 2, symmetric = TRUE)
  w <- sqrt(max(ev$values[1], 0)) * ev$vectors[, 1]
  if (sum(w * dir) < 0) w <- -w
  g <- as.numeric(t(w) %*% sim$grad); names(g) <- colnames(sim$grad)
  nm <- intersect(names(g), colnames(V))
  c(s = sum(w * sim$mu), se = if (length(nm)) sqrt(as.numeric(t(g[nm]) %*% V[nm, nm] %*% g[nm])) else NA_real_)
}
## interval of r: est = r on the scale t = r / sqrt(1 - r^2) = effect / SD of the
## pool; se_w = standard error of the effect / SD of the pool; rel = standard
## error of the pool / pool; q = quantile
.es2_rt <- function(r) r / sqrt(1 - r^2)
.es2_tr <- function(t) t / sqrt(1 + t^2)
.es2_tci <- function(r, se_w, rel, q) {
  t <- .es2_rt(r); se <- sqrt(se_w^2 + (t * rel / 2)^2)
  c(.es2_tr(t - q * se), .es2_tr(t + q * se), se / se_w)
}
.es2_q <- function(p, df) if (is.finite(df)) stats::qt(p, max(df, 1)) else stats::qnorm(p)
## the model lacks a random slope and the units' variation in the effect was
## estimated from the data: its share of the sampling variance of the effect
## (on the scale of e), which the model's standard error does not contain, and
## the df (Satterthwaite) of the participants' and items' parts together
.es2_addvar <- function(p, df) {
  if (!("add_p" %in% names(p)) || !(is.finite(p[["add_p"]]) || is.finite(p[["add_i"]])))
    return(list(v = 0, df = df, used = FALSE))
  z <- function(x) if (is.finite(x)) x else 0
  hasM <- is.finite(p[["M"]]) && p[["ItW"]] > 0
  a <- (p[["Wid"]] + p[["K4"]]) / p[["N"]]; b <- if (hasM) p[["ItW"]] / p[["M"]] else 0
  d <- (a + b)^2 / (a^2 / max(p[["N"]] - p[["ng"]], 1) + if (hasM) b^2 / max(p[["M"]] - 1, 1) else 0)
  list(v = z(p[["add_p"]]) / p[["N"]] + if (hasM) z(p[["add_i"]]) / p[["M"]] else 0,
       df = min(d, if (is.finite(df)) df else Inf), used = TRUE)
}
## weighted means that skip missing values (weights all 1: the plain means)
.es2_wcol <- function(M, w) vapply(seq_len(ncol(M)), function(j) {
  k <- is.finite(M[, j]) & is.finite(w[, j])
  sum(M[k, j] * w[k, j]) / sum(w[k, j]) }, numeric(1))
.es2_wvec <- function(v, w) { k <- is.finite(v) & is.finite(w); sum(v[k] * w[k]) / sum(w[k]) }

## ---------------------------------------------------------------------------
## model extraction
## ---------------------------------------------------------------------------
## group sums over groups 1..L, keeping empty groups (rowsum() drops them)
.es2_rs <- function(x, idx, L) {
  out <- matrix(0, L, 1)
  r <- rowsum(as.numeric(x), as.integer(idx), reorder = TRUE)
  out[as.integer(rownames(r)), 1] <- r[, 1]
  out
}

.es2_extract <- function(fit, data) {
  if (inherits(fit, "merMod")) {
    fam <- tryCatch(stats::family(fit), error = function(e) NULL)
    family <- if (inherits(fit, "lmerMod")) "gaussian" else
      if (!is.null(fam) && fam$family == "binomial" && fam$link == "logit")
        "binomial" else stop("only lmer, glmer(binomial, logit) and clmm(logit)")
    X <- lme4::getME(fit, "X")
    beta <- lme4::fixef(fit)
    asg <- attr(stats::model.matrix(fit), "assign")
    tl <- attr(stats::terms(stats::formula(fit, fixed.only = TRUE)),
               "term.labels")
    cnms <- lme4::getME(fit, "cnms")
    vcl <- lme4::VarCorr(fit)
    mml <- lme4::getME(fit, "mmList")
    fl <- lme4::getME(fit, "flist")
    ## lme4 can sort cnms (by number of levels) differently from mmList:
    ## match them by grouping factor and column names, not by position
    mg <- sub("^.*\\|\\s*", "", names(mml)); used <- rep(FALSE, length(mml))
    pos <- integer(length(cnms))
    for (i in seq_along(cnms)) {
      same <- !used & vapply(mml, function(M) identical(colnames(M), cnms[[i]]), logical(1))
      j <- which(same & mg == names(cnms)[i]); if (!length(j)) j <- which(same)
      pos[i] <- if (length(j)) j[1] else i
      used[pos[i]] <- TRUE
    }
    blocks <- lapply(seq_along(cnms), function(i) {
      g <- names(cnms)[i]
      Z <- as.matrix(mml[[pos[i]]])[, cnms[[i]], drop = FALSE]
      list(g = g, f = fl[[g]], S = as.matrix(vcl[[i]]), Z = Z)
    })
    sig2 <- if (family == "gaussian") stats::sigma(fit)^2 else pi^2 / 3
    fitted_p <- if (family == "binomial") as.numeric(stats::fitted(fit)) else NULL
    V <- as.matrix(stats::vcov(fit))
    y <- as.numeric(lme4::getME(fit, "y"))
    mf <- stats::model.frame(fit)
  } else if (inherits(fit, "clmm")) {
    family <- "clmm"
    if (!identical(as.character(fit$info$link), "logit"))
      stop("clmm: logit link only")
    if (is.null(data)) data <- eval(fit$call$data, environment(fit$formula))
    vv <- unique(all.vars(fit$formula))
    mf <- data[, intersect(vv, names(data)), drop = FALSE]
    if (is.numeric(fit$na.action) && length(fit$na.action))
      mf <- mf[-fit$na.action, , drop = FALSE]
    X0 <- stats::model.matrix(fit$terms, mf, contrasts.arg = fit$contrasts)
    asg0 <- attr(X0, "assign")
    j0 <- which(colnames(X0) == "(Intercept)")
    X <- cbind("(Intercept)" = 1, X0[, -j0, drop = FALSE])
    asg <- c(0L, asg0[-j0])
    beta <- c("(Intercept)" = 0, fit$beta)[colnames(X)]
    tl <- attr(fit$terms, "term.labels")
    vcl <- ordinal::VarCorr(fit)
    blocks <- lapply(names(vcl), function(g) list(
      g = g, f = fit$gfList[[g]],
      S = matrix(as.numeric(as.matrix(vcl[[g]])[1, 1]), 1, 1,
                 dimnames = list("(Intercept)", "(Intercept)")),
      Z = matrix(1, nrow(X), 1, dimnames = list(NULL, "(Intercept)"))))
    sig2 <- pi^2 / 3
    fitted_p <- NULL
    V <- tryCatch({
      vc <- stats::vcov(fit); vc[names(fit$beta), names(fit$beta), drop = FALSE]
    }, error = function(e) NULL)
    y <- NULL
  } else stop("lme_eff_sizes: unsupported model class ", class(fit)[1])

  coef_term <- ifelse(asg == 0L, "(Intercept)", tl[pmax(asg, 1L)])
  keep <- !is.na(beta)
  ## merge blocks of the same grouping factor (|| splits), block-diagonal
  groups <- list()
  for (b in blocks) {
    g <- b$g
    if (is.null(groups[[g]])) {
      groups[[g]] <- list(f = droplevels(factor(b$f)), S = b$S, Z = b$Z)
    } else {
      o <- groups[[g]]; q1 <- ncol(o$S); q2 <- ncol(b$S)
      S <- matrix(0, q1 + q2, q1 + q2)
      S[seq_len(q1), seq_len(q1)] <- o$S
      S[q1 + seq_len(q2), q1 + seq_len(q2)] <- b$S
      nm <- c(colnames(o$Z), colnames(b$Z)); dimnames(S) <- list(nm, nm)
      o$S <- S; o$Z <- cbind(o$Z, b$Z); colnames(o$Z) <- nm
      groups[[g]] <- o
    }
  }
  ## ---- continuous covariates: centre at their mean by an exact
  ## reparameterization of (X, beta, V) and of the random effects (Z, S),
  ## so that the effects of factors a covariate interacts with are the
  ## effects at the covariate's mean (as in a model fitted with the centred
  ## covariate) and an interaction column no longer carries part of the
  ## factor's main effect. The fit itself is unchanged (X beta = X' beta').
  center_note <- NULL
  if (!is.null(mf)) {
    tok_of <- function(lbl) if (lbl == "(Intercept)") character(0) else
      strsplit(lbl, ":", fixed = TRUE)[[1]]
    covs <- tl[vapply(tl, function(t) !grepl(":", t, fixed = TRUE) &&
      t %in% colnames(X) && t %in% names(mf) && is.numeric(mf[[t]]) &&
      length(unique(X[, t])) > 12L, logical(1))]
    A <- diag(length(beta)); dimnames(A) <- list(names(beta), names(beta))
    done_c <- character(0)
    for (v in covs) {
      xv <- as.numeric(X[, v]); mv <- mean(xv)
      if (!is.finite(mv) || abs(mv) < 1e-8 * max(1, stats::sd(xv))) next
      for (j in colnames(X)) {
        tj <- tok_of(coef_term[match(j, colnames(X))])
        if (!(v %in% tj) || is.na(beta[j])) next
        rest <- setdiff(tj, v)
        cand <- if (!length(rest)) "(Intercept)" else colnames(X)[vapply(
          coef_term, function(ct) setequal(tok_of(ct), rest), logical(1))]
        k <- NA_character_
        for (cc in cand) if (!is.na(beta[cc]) &&
            max(abs(X[, j] - xv * X[, cc])) <= 1e-8 * max(1, abs(X[, j]))) {
          k <- cc; break }
        if (is.na(k)) next
        X[, j] <- X[, j] - mv * X[, k]
        beta[k] <- beta[k] + mv * beta[j]
        Aj <- diag(length(beta)); dimnames(Aj) <- dimnames(A); Aj[k, j] <- mv
        A <- Aj %*% A
      }
      for (g in names(groups)) {
        G <- groups[[g]]; zn <- colnames(G$Z)
        for (j in zn) {
          tj <- tok_of(j); if (!(v %in% tj)) next
          rest <- setdiff(tj, v)
          k <- if (!length(rest)) "(Intercept)" else {
            hit <- zn[vapply(zn, function(z) setequal(tok_of(z), rest), logical(1))]
            if (length(hit)) hit[1] else NA_character_ }
          if (is.na(k) || !(k %in% zn) ||
              max(abs(G$Z[, j] - xv * G$Z[, k])) > 1e-8 * max(1, abs(G$Z[, j]))) next
          G$Z[, j] <- G$Z[, j] - mv * G$Z[, k]
          B <- diag(length(zn)); dimnames(B) <- list(zn, zn); B[k, j] <- mv
          G$S <- B %*% G$S %*% t(B); dimnames(G$S) <- list(zn, zn)
        }
        groups[[g]] <- G
      }
      done_c <- c(done_c, paste0(v, " (mean ", signif(mv, 4), ")"))
    }
    if (length(done_c)) {
      if (!is.null(V)) {
        vn <- intersect(rownames(V), rownames(A))
        Av <- A[vn, vn, drop = FALSE]; V <- Av %*% V[vn, vn] %*% t(Av)
      }
      center_note <- paste0("Continuous covariate(s) centred at the mean by ",
        "an exact reparameterization: ", paste(done_c, collapse = ", "),
        ". Effects of factors that interact with a covariate are the effects ",
        "at the covariate's mean; the fit is unchanged.")
    }
  }
  ## which fixed column each random column reproduces (by VALUE)
  for (g in names(groups)) {
    G <- groups[[g]]
    G$xmap <- vapply(seq_len(ncol(G$Z)), function(k) {
      if (colnames(G$Z)[k] == "(Intercept)") return("(Intercept)")
      z <- G$Z[, k]
      for (j in colnames(X)) {
        xj <- as.numeric(X[, j])
        if (max(abs(z - xj)) <= 1e-8 * max(1, abs(xj))) return(j)
      }
      NA_character_
    }, character(1))
    groups[[g]] <- G
  }
  list(family = family, X = X, beta = beta, keep = keep, mf = mf, tl = tl,
       coef_term = coef_term, terms = setdiff(unique(coef_term[keep]),
                                              "(Intercept)"),
       groups = groups, sig2 = sig2, fitted_p = fitted_p, V = V, y = y,
       center_note = center_note,
       A = if (exists("A", inherits = FALSE)) A else NULL,
       call = .es2_callstr(fit))
}

## the model call as fitted, with the formula written out in full (a call
## such as lmer(form, data = dd) says little once the session is gone)
.es2_callstr <- function(fit) {
  tryCatch({
    cl <- if (inherits(fit, "merMod")) stats::getCall(fit) else fit$call
    fo <- if (inherits(fit, "clmm")) fit$formula else stats::formula(fit)
    if (!is.null(fo) && inherits(fo, "formula")) {
      nm <- names(cl); if (is.null(nm)) nm <- rep("", length(cl))
      i <- which(nm == "formula")
      if (!length(i)) i <- which(nm[-1] == "")[1] + 1L
      if (length(i) && !is.na(i)) {
        environment(fo) <- NULL
        cl[[i]] <- fo
      }
    }
    gsub("\\s+", " ", paste(deparse(cl, width.cutoff = 500L), collapse = " "))
  }, error = function(e) tryCatch(paste(deparse(stats::getCall(fit)), collapse = " "),
                                  error = function(e) ""))
}

## per-trial item variance that does NOT cancel in a participant's cell
## means (items seen by a participant in only one cell of the term) --
## the rule of lme_eff_sizes 1.1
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
                        ref_trials, seed = 1, target = 20000, dc = cell, bk = NULL) {
  G <- groups[[id]]; pf <- G$f; np <- nlevels(pf)
  R <- max(2L, min(50L, ceiling(target / np)))
  eta0 <- as.numeric(m$X[, m$keep, drop = FALSE] %*% m$beta[m$keep])
  ## Zb of the participant factor only
  S <- G$S; ev <- eigen(S, symmetric = TRUE)
  L <- ev$vectors %*% diag(sqrt(pmax(ev$values, 0)), ncol(S))
  old <- if (exists(".Random.seed", envir = globalenv()))
    get(".Random.seed", envir = globalenv()) else NULL
  on.exit(if (!is.null(old)) assign(".Random.seed", old, envir = globalenv()))
  set.seed(seed)
  un <- .es2_units(pf, cell, dc, K, bk)
  M <- V <- list()
  for (r in seq_len(R)) {
    b <- matrix(stats::rnorm(np * ncol(S)), np) %*% t(L)
    eta <- eta0 + rowSums(G$Z * b[as.integer(pf), , drop = FALSE])
    p <- stats::plogis(eta)
    M[[r]] <- un$cells(p); V[[r]] <- un$cells(p * (1 - p))
  }
  Md <- do.call(rbind, M); Vd <- do.call(rbind, V)
  rr <- rep(seq_len(np), R)
  rho <- un$rho[rr, , drop = FALSE]; rp <- un$rp[rr]
  mp <- un$comb(Md)
  mu <- as.vector(colMeans(Md, na.rm = TRUE) %*% un$ind) / colSums(un$ind)
  e <- as.numeric(t(mu) %*% Q %*% mu)
  ## deviations from the mean of the participant's own design cells, so that
  ## the effects of other between-participants factors stay out of the pools
  md <- colMeans(Md, na.rm = TRUE)
  dev <- mp - un$expect(md)[rr, , drop = FALSE]
  ## gradient of the cell means to the coefficients (for the standard error)
  v1 <- colMeans(Vd, na.rm = TRUE)
  Xd <- rowsum(m$X[, m$keep, drop = FALSE], dc, reorder = TRUE) / tabulate(dc)
  grad <- (t(un$ind) %*% (Xd * v1)) / colSums(un$ind)
  T <- mean(.es2_wcol(dev^2, rho))
  if (ptype == "within") {
    ok <- rowSums(is.na(dev)) == 0L
    W <- .es2_wvec(rowSums((dev[ok, , drop = FALSE] %*% Q) * dev[ok, , drop = FALSE]), rp[ok])
  } else if (ptype == "between") W <- T else {
    W <- 0
    for (bb in unique(blk_info$blk)) {
      cb <- which(blk_info$blk == bb); pb <- length(cb) / K
      d2 <- dev[, cb, drop = FALSE]; ok <- rowSums(is.na(d2)) == 0L
      Kb <- length(cb)
      Qb <- diag(Kb) / Kb - matrix(1 / Kb^2, Kb, Kb)   # projection onto the within contrast(s)
      W <- W + pb * .es2_wvec(rowSums((d2[ok, , drop = FALSE] %*% Qb) * d2[ok, , drop = FALSE]), rp[ok])
    }
  }
  vp <- un$comb(Vd, adjust = FALSE)
  nd <- un$n[rr, , drop = FALSE]
  Kd <- Vd / nd; Kd[nd == 0L] <- NA
  k_pc <- un$comb(Kd, adjust = FALSE) / un$J[rr, , drop = FALSE]   # Bernoulli noise of a cell proportion
  K3 <- .es2_wvec(rowMeans(k_pc, na.rm = TRUE), rp)
  list(e = e, mu = mu, T = T, W = W, K3 = K3, grad = grad,
       k_cell = .es2_wcol(k_pc, rho),
       t_cell = .es2_wcol(vp, rho),
       s2 = .es2_wvec(as.vector(vp), as.vector(rho)))
}


## shared helpers for the method of moments
.es2_meanproj <- function(Y, Qm) {          # mean over complete rows of d'Qd
  ok <- rowSums(is.na(Y)) == 0L
  if (sum(ok) < 3L) return(NA_real_)
  D <- sweep(Y[ok, , drop = FALSE], 2L, colMeans(Y[ok, , drop = FALSE]))
  mean(rowSums((D %*% Qm) * D))
}
## trial noise for the method of moments (free of any absorbed slope
## variance): pooled variance within the participants' DESIGN cells, of the
## data without the fixed effects, minus the item intercept variance it
## contains. (2.0 took the cells of the term, so that the effects of the
## other factors counted as trial noise.) With hardly any replication within
## the design cells: the cells of the term.
.es2_s2within <- function(y0, u, cell, dc, groups, items) {
  pool <- function(cc) {
    k <- (as.integer(u) - 1L) * max(cc) + cc; k <- match(k, unique(k)); n <- tabulate(k)
    mu <- rowsum(y0, k)[, 1] / n
    c(ss = sum((y0 - mu[k])^2), df = sum(n - 1L))
  }
  p <- pool(if (is.null(dc)) cell else dc)
  if (p[["df"]] < max(30, nlevels(u))) p <- pool(cell)
  p[["ss"]] / p[["df"]] - sum(vapply(items, function(g) {
    G <- groups[[g]]; ic <- colnames(G$Z) == "(Intercept)"
    if (any(ic)) sum(diag(G$S)[ic]) else 0 }, numeric(1)))
}

## ---------------------------------------------------------------------------
## one two-level comparison (a simple effect or a pairwise level contrast):
## rows = the rows of the two cells, cell2 = 1 / 2 on those rows
## ---------------------------------------------------------------------------
## method-of-moments estimate of the items' variation in an effect that the
## model lacks (Gaussian route): the variance of the items' observed contrasts
## minus what the model explains and the expected noise of an item contrast
## (trial noise plus the participants' non-cancelling variance, shared
## participants entering through their covariance). Used only when the
## estimate exceeds twice its standard error.
.es2_item_mom <- function(y, fi, cell, K, Q, pf, C_id, s2, Wg_g, dc = cell, bk = NULL) {
  fi <- droplevels(fi)
  ui <- .es2_units(fi, cell, dc, K, bk)
  ybi <- ui$mean(y)
  mic <- 1 / ui$inv; mic[is.na(mic)] <- 0      # effective numbers of trials
  Wobs <- .es2_meanproj(ybi, Q)
  okr <- rowSums(is.na(ybi)) == 0L
  if (sum(okr) < 3L || !is.finite(Wobs)) return(list(est = NA_real_, se = NA_real_, add = 0))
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

.es2_pair <- function(m, groups, id, items, rows, cell2, s2, prob, cf2,
                      ref_trials, gate_cell, gate_pp, sim_target) {
  K <- 2L
  Q <- .es2_Q(matrix(1, 2, 1), matrix(c(-0.5, 0.5), 2, 1))
  X <- m$X[rows, , drop = FALSE]
  if (any(tabulate(cell2, 2L) == 0L)) return(NULL)
  dc <- .es2_nest(cell2, m$dc[rows])
  bkr <- lapply(m$bk, function(b) b[rows])
  cm <- .es2_cmfun(cell2, dc)
  Xm <- apply(X, 2L, cm)                         # 2 x p cell means of X
  L <- Xm[2, ] - Xm[1, ]                         # the contrast on beta
  mu <- cm(X[, m$keep, drop = FALSE] %*% m$beta[m$keep])
  e <- cf2 * as.numeric(t(mu) %*% Q %*% mu)
  gr <- lapply(groups, function(G) { G$f <- droplevels(G$f[rows])
    G$Z <- G$Z[rows, , drop = FALSE]; G })
  Tg <- Wg <- numeric(0); typ <- character(0); miss <- character(0)
  qd_id <- diag(Q); C_id <- NULL
  for (g in names(gr)) {
    G <- gr[[g]]
    Zc <- matrix(apply(G$Z, 2L, cm), K)
    U <- lapply(1:2, function(c) unique(as.integer(G$f[cell2 == c])))
    sh <- sum(U[[1]] %in% U[[2]]) / sqrt(length(U[[1]]) * length(U[[2]]))
    ov <- matrix(c(1, sh, sh, 1), 2)
    C <- cf2 * (Zc %*% G$S %*% t(Zc)) * ov
    Tg[g] <- mean(diag(C))
    if (sh > 0.5) {
      Wg[g] <- sum(Q * C); typ[g] <- "within"; qd <- diag(Q)
      ## a random column that differs between the two cells carries the
      ## units' variation in this comparison
      dz <- abs(Zc[2, ] - Zc[1, ]) > 1e-8 & colnames(G$Z) != "(Intercept)"
      if (!any(dz)) miss <- c(miss, g)
    } else { Wg[g] <- Tg[g]; typ[g] <- "between"; qd <- rep(0.5, 2) }
    if (g == id) { qd_id <- qd; C_id <- C }
  }
  pf <- gr[[id]]$f; np <- nlevels(pf)
  idx <- (as.integer(pf) - 1L) * K + cell2
  npc <- matrix(tabulate(idx, np * K), np, K, byrow = TRUE)
  un <- .es2_units(pf, cell2, dc, K, bkr[[id]])
  sim <- NULL
  if (prob) {
    mr <- m; mr$X <- X; mr$fitted_p <- m$fitted_p[rows]
    sim <- .es2_binsim(mr, gr, id, cell2, K, Q, typ[id], NULL, ref_trials,
                       seed = 1, target = sim_target, dc = dc, bk = bkr[[id]])
    e <- sim$e; Tg[id] <- sim$T; Wg[id] <- sim$W; mu <- sim$mu
  }
  if (m$family == "binomial") {
    mp <- un$mean(m$fitted_p[rows])
    tpc <- if (prob) mp * (1 - mp) else 1 / pmax(mp * (1 - mp), 1e-6)
  } else tpc <- matrix(m$sig2, np, K)
  itm <- cf2 * .es2_item_noise(cell2, pf, gr, id)
  tpc <- tpc + itm; tpc[npc == 0L] <- NA
  vpc <- tpc * un$inv
  pres <- which(rowSums(npc > 0L) > 0L)
  inv_c <- .es2_wcol(un$inv, un$rho)
  K3 <- .es2_wvec(rowMeans(vpc, na.rm = TRUE), un$rp)
  K4 <- sum(qd_id * .es2_wcol(vpc, un$rho))
  K100 <- sum(qd_id * .es2_wcol(tpc, un$rho)) / ref_trials
  if (!is.null(sim)) {
    K3 <- sim$K3 + itm * .es2_wvec(as.vector(un$inv), as.vector(un$rho))
    K4 <- sum(qd_id * sim$k_cell) + itm * sum(qd_id * inv_c)
    K100 <- sum(qd_id * (sim$t_cell + itm)) / ref_trials
  }
  ## item-intercept noise that does not cancel (counterbalanced lists): its
  ## share of K3 / K4, so that d is printed only when it is the classical one
  k3_itm <- itm * .es2_wvec(rowMeans(un$inv, na.rm = TRUE), un$rp)
  k4_itm <- itm * sum(qd_id * inv_c)
  pp_mean <- vapply(1:2, function(c) mean(npc[npc[, c] > 0L, c]), numeric(1))
  gate <- min(colSums(npc)) >= gate_cell && min(pp_mean) >= gate_pp
  note <- character(0); p_added <- NULL; i_added <- NA_real_
  if (id %in% miss && !is.null(m$y) && (m$family == "gaussian" || prob)) {
    yb <- un$mean(m$yt[rows])
    K4m <- K4
    if (m$family == "gaussian") {
      s2w <- .es2_s2within(m$y0[rows], pf, cell2, m$dc0[rows], gr, items)
      if (is.finite(s2w) && s2w > 0)
        K4m <- sum(qd_id * (s2w + itm) * inv_c)
    }
    Wobs <- .es2_meanproj(yb, Q)
    if (is.finite(Wobs)) {
      p_added <- max(0, Wobs - Wg[id] - K4m)
      Wg[id] <- Wg[id] + p_added; Tg[id] <- Tg[id] + p_added
      note <- c(note, "participants' variation estimated from the data (no slope in the model)")
    }
  } else if (id %in% miss) note <- c(note, paste0("no participant slope and the participants' variation could not ",
    "be estimated from the data: C4 and C4_100 not given"))
  ## items without a slope: method of moments as in the main analysis
  ## (Gaussian, at least 10 items); otherwise C4 is not given
  imom0 <- FALSE
  for (g in intersect(setdiff(miss, id), items)) {
    if (is.null(m$y) || m$family != "gaussian" || typ[g] != "within" ||
        nlevels(gr[[g]]$f) < 10L || is.null(C_id)) next
    im <- .es2_item_mom(m$yt[rows], gr[[g]]$f, cell2, 2L, Q, gr[[id]]$f, C_id, s2, Wg[g],
                       dc, bkr[[g]])
    if (!is.finite(im$est)) next
    Wg[g] <- Wg[g] + im$add; Tg[g] <- Tg[g] + im$add
    i_added <- sum(i_added, im$add, na.rm = TRUE)
    if (!(im$add > 0)) imom0 <- TRUE
    note <- c(note, paste0(g, "'s variation estimated from the data (no slope in the model)"))
    miss <- setdiff(miss, g)
  }
  i_nomom <- length(setdiff(miss, id)) > 0
  if (i_nomom)
    note <- c(note, paste0("no ", paste(setdiff(miss, id), collapse = ", "),
      " slope and the items' variation could not be estimated from the data: ",
      "C4 and C4_100 not given"))
  Tt <- sum(Tg); Ww <- sum(Wg)
  T3 <- unname(Tg[id]) + sum(Wg[items])          # C3: d_av analogue (see main)
  R2 <- c(e / (e + T3 + K3),
          if (typ[id] == "within") e / (e + Ww + K4) else NA_real_,
          if (typ[id] == "within" && gate) e / (e + Ww + K100) else NA_real_)
  sg <- sign(mu[2] - mu[1])
  dmu <- if (!is.null(sim)) abs(mu[2] - mu[1]) else sqrt(cf2) * abs(mu[2] - mu[1])
  d <- rep(NA_real_, 3); das <- rep(NA_character_, 3)
  d_scale_ok <- m$family == "gaussian" || prob
  no_p_var <- id %in% miss && is.null(p_added)      # C4 would assume no variation
  if (no_p_var || i_nomom) R2[2:3] <- NA_real_       # so it is not given
  if (d_scale_ok && !imom0 && sum(Wg[items]) + k3_itm < 1e-3 * (T3 + K3)) {
    d[1] <- sg * dmu / sqrt(T3 + K3); das[1] <- if (typ[id] == "between") "d_s" else "d_av" }
  if (d_scale_ok && !no_p_var && !imom0 && typ[id] == "within" && sum(Wg[items]) + k4_itm < 1e-3 * (Ww + K4)) {
    if (!is.na(R2[2])) { d[2] <- sg * dmu / sqrt(4 * (Ww + K4)); das[2] <- "d_z" }
    if (!is.na(R2[3])) { d[3] <- sg * dmu / sqrt(4 * (Ww + K100)); das[3] <- "d_z" }
  }
  list(R2 = R2, r = sg * sqrt(R2), d = d, d_as = das, note = paste(note, collapse = "; "),
       s_p = if (is.null(sim)) NULL else .es2_probeff(sim, Q, c(-1, 1), m$V),
       L = L, est = sum(L[m$keep] * m$beta[m$keep]),
       parts = c(e = e, Tid = unname(Tg[id]), Wid = unname(Wg[id]),
                 ItT = sum(Tg[items]), ItW = sum(Wg[items]), K3 = K3, K4 = K4,
                 add_p = if (is.null(p_added)) NA_real_ else unname(p_added), add_i = i_added, ng = 1,
                 K100 = K100, k = mean(pp_mean), gate = as.numeric(gate),
                 N = length(pres), M = if (length(items)) min(vapply(items,
                   function(g) nlevels(gr[[g]]$f), numeric(1))) else NA),
       n_persons = length(pres), trials = pp_mean, ptype = typ[id])
}


## ---------------------------------------------------------------------------
## safeguard power planning for one two-level effect (Perugini, Gallucci &
## Costantini, 2014; floor at a smallest effect size of interest). The
## sampling variance of the contrast in a new study with N participants, M
## items and k trials per condition is
##   Var = 4 [ P(k) / N + I / M ]
## with P(k) the participants' part (within: their variation in the effect
## plus the trial noise of their contrast at k trials; between: the variance
## of a participant's condition mean) and I the items' error term (item
## slopes, or the item variance for a property of the items). The items'
## part does not shrink with more participants: power has a ceiling.
## ---------------------------------------------------------------------------
.es2_plan_one <- function(cd, cl, conf, sesoi, alpha, power, plan_trials, plan_items,
                          mod_levels = 2, e_cap = NULL) {
  pp <- cd$pp; r <- cd$row$r; lo <- cd$row$ci_low; hi <- cd$row$ci_high
  pw_ <- round(100 * power)
  out <- data.frame(effect = cd$label, type = cd$type, kind = cd$kind,
    coefficient = cd$row$coefficient, r = r, ci_low = lo, ci_high = hi, p = cd$p,
    main = cd$type == "main", r_bound = NA_real_, r_safeguard = NA_real_, floor_used = NA,
    dir0 = NA, capped = FALSE, r_used = NA_real_, trials = NA_real_, items = NA_real_,
    stringsAsFactors = FALSE)
  for (nm in c("N_", "N100_", "Nnew_within_", "Nnew_between_"))
    for (p in pw_) out[[paste0(nm, p)]] <- NA_real_
  out$max_power <- NA_real_; out$items_needed <- NA_real_
  out$pattern <- if (is.null(cd$pattern)) "" else cd$pattern
  out$pattern_short <- ""
  out$note <- ""; out$e_obs <- pp[["e"]]; out$e_used <- NA_real_
  if (!is.finite(r) || !is.finite(lo) || !is.finite(hi)) {
    out$note <- "no effect size or interval available"; return(out)
  }
  zc <- stats::qnorm(1 - (1 - cl) / 2)
  ## on the scale of the interval (t = r / sqrt(1 - r^2)); df: of the test
  df0 <- if (is.null(cd$row$ci_df) || is.na(cd$row$ci_df)) Inf else cd$row$ci_df
  zc <- .es2_q(1 - (1 - cl) / 2, df0)
  se <- (.es2_rt(abs(r)) - .es2_rt(max(if (r >= 0) lo else -hi, -1 + 1e-9))) / zc
  bound <- .es2_tr(.es2_rt(abs(r)) - .es2_q(conf, df0) * se)
  rs <- max(bound, sesoi); out$floor_used <- bound < sesoi
  out$r_bound <- sign(r) * max(bound, 0)       # the safeguard before the floor
  out$r_safeguard <- sign(r) * rs
  ## the interval crosses zero: the direction of the effect is not
  ## established. The safeguard never crosses zero (the SESOI floor sees
  ## to that), and the sign plays no role in the planning (e_s uses rs^2),
  ## so this is a flag for the user, not a change of the calculation.
  out$dir0 <- (lo < 0) && (hi > 0)
  k0 <- pp[["k"]]; k <- if (is.null(plan_trials)) k0 else plan_trials
  M <- if (is.null(plan_items)) pp[["M"]] else plan_items
  out$trials <- k; out$items <- M
  if (cd$kind == "within") {
    D <- pp[["Wid"]] + pp[["ItW"]] + pp[["K4"]]
    P <- function(kk) pp[["Wid"]] + pp[["K4"]] * k0 / kk
  } else {
    D <- pp[["Tid"]] + pp[["ItW"]] + pp[["K3"]]
    P <- function(kk) pp[["Tid"]] + pp[["K3"]] * k0 / kk
  }
  I <- if (is.finite(M)) pp[["ItW"]] else 0
  es_ <- D * rs^2 / (1 - rs^2)
  if (!is.null(e_cap) && is.finite(e_cap) &&
      sqrt(e_cap / (e_cap + D)) < 0.95 * rs) {
    es_ <- e_cap; out$capped <- TRUE
  }
  out$e_used <- es_; out$r_used <- sign(r) * sqrt(es_ / (es_ + D))
  nlev <- if (cd$type == "interaction") 4 else 2
  pow <- function(N, kk, MM, mp = 1, mi = 1, ng = 1) {
    a <- mp * P(kk) / N; b <- if (I > 0 && is.finite(MM)) mi * I / MM else 0
    dfa <- N - ng
    df <- if (b > 0) (a + b)^2 / (a^2 / dfa + b^2 / max(MM - 1, 1)) else dfa
    tc <- stats::qt(1 - alpha / 2, df); ncp <- sqrt(es_ / (a + b))
    1 - stats::pt(tc, df, ncp) + stats::pt(-tc, df, ncp)
  }
  solveN <- function(target, kk, MM, mp = 1, mi = 1, ng = 1) {
    step <- ng
    if (pow(1e6, kk, MM, mp, mi, ng) < target) return(NA_real_)
    lo_ <- 2 * ng + 1; hi_ <- lo_
    while (pow(hi_, kk, MM, mp, mi, ng) < target) hi_ <- hi_ * 2
    while (hi_ - lo_ > step) { mid <- ceiling((lo_ + hi_) / 2 / step) * step
      if (mid >= hi_) break
      if (pow(mid, kk, MM, mp, mi, ng) >= target) hi_ <- mid else lo_ <- mid }
    ceiling(hi_ / step) * step
  }
  ## within x between interaction: a comparison of two groups on the
  ## participants' within contrast, so the same formula with N - 2 df
  ng0 <- if (cd$kind == "between" || isTRUE(cd$mixed)) 2 else 1
  for (p in seq_along(power))
    out[[paste0("N_", pw_[p])]] <- solveN(power[p], k, M, ng = ng0)
  if (cd$kind == "within" && isTRUE(pp[["gate"]] == 1))
    for (p in seq_along(power)) out[[paste0("N100_", pw_[p])]] <- solveN(power[p], 100, M, ng = ng0)
  ## new factor with mod_levels conditions, effect present in only one of them
  ## (focused contrast, weights 1, -1/(m-1), ...): variance x m/(m-1); with the
  ## new factor between participants the participants are split over m groups.
  if (cd$type != "interaction") {
    mm <- mod_levels; f <- mm / (mm - 1)
    if (cd$kind == "within") for (p in seq_along(power))
      out[[paste0("Nnew_within_", pw_[p])]] <- solveN(power[p], k, M, f, f, 1)
    for (p in seq_along(power))
      out[[paste0("Nnew_between_", pw_[p])]] <- solveN(power[p], k, M,
        mm * f, f, mm * ng0)
  }
  if (any(is.na(unlist(out[paste0("N_", pw_)])))) {
    out$max_power <- pow(1e6, k, M, ng = ng0)
    target <- min(power); MM <- M
    while (pow(1e6, k, MM, ng = ng0) < target && MM < 1e5) MM <- ceiling(MM * 1.25)
    out$items_needed <- MM
    out$note <- paste0("power is limited by the number of items: with ", M,
      " items the maximum is ", round(100 * out$max_power), "%; at least ", MM,
      " items are needed for ", round(100 * target), "%")
  }
  out
}

## ---------------------------------------------------------------------------
## main function
## ---------------------------------------------------------------------------
## ---------------------------------------------------------------------------
## main function
## ---------------------------------------------------------------------------
lme_eff_sizes <- function(fit, id = NULL, data = NULL, ci = 0.95,
                           scale = c("probability", "logodds"),
                           ref_trials = 100, gate_cell = 1600, gate_pp = 20,
                           html = TRUE, digits = 3, quiet = FALSE,
                           ci_method = c("wald", "boot"), nsim = 500,
                           seed = 1, ncpus = 1L,
                           plan = TRUE, plan_power = c(0.80, 0.90),
                           plan_conf = 0.80, sesoi = 0.10, alpha = 0.05,
                           plan_trials = NULL, plan_items = NULL, plan_new_levels = 2,
                           p_method = c("satterthwaite", "wald"),
                           data_file = NULL, open = FALSE, ...,
                           .inner = FALSE, .sim_target = 20000) {
  ## arguments of lme_eff_sizes (version 1) are accepted for compatibility
  dots <- list(...)
  if (length(dots)) {
    nm <- names(dots); if (is.null(nm)) nm <- rep("", length(dots))
    legacy <- c("pvar", "descriptions", "family_note", "ci.seed")
    bad <- nm[!(nm %in% legacy)]
    if (length(bad)) stop("unused argument(s): ",
      paste(ifelse(nzchar(bad), bad, "<unnamed>"), collapse = ", "))
    if (!is.null(dots$ci.seed)) seed <- dots$ci.seed
    ign <- setdiff(nm, "ci.seed")
    if (length(ign) && !quiet) message("lme_eff_sizes: argument(s) of lme_eff_sizes ",
      "ignored: ", paste(ign, collapse = ", "))
  }
  scale <- match.arg(scale)
  ci_method <- match.arg(ci_method)
  p_method <- match.arg(p_method)
  ## afex::mixed() objects: use the fitted lme4 model inside (and its data)
  if (inherits(fit, "mixed")) {
    if (is.null(data) && is.data.frame(fit$data)) data <- fit$data
    fm <- fit$full_model
    if (is.list(fm) && !inherits(fm, "merMod")) fm <- fm[[length(fm)]]
    if (!inherits(fm, "merMod"))
      stop("lme_eff_sizes: could not find the fitted lme4 model in the afex object")
    fit <- fm
  }
  ## GAMLj3::gamlj_mixed() objects: the fitted lme4 model inside. Recent
  ## GAMLj3 versions offer get_model(), which restores the original variable
  ## names; older ones store the model (with encoded names) in $model
  if (inherits(fit, "gamlj")) {
    fm <- NULL
    if (requireNamespace("GAMLj3", quietly = TRUE) &&
        exists("get_model", envir = asNamespace("GAMLj3"), inherits = FALSE))
      fm <- tryCatch(utils::getFromNamespace("get_model", "GAMLj3")(fit),
                     error = function(e) NULL)
    if (is.null(fm)) fm <- tryCatch(fit$model, error = function(e) NULL)
    if (!inherits(fm, "merMod"))
      stop("lme_eff_sizes: could not find the fitted lme4 model in the GAMLj ",
           "object; please fit the model with lme4::lmer() or glmer()")
    fit <- fm
  }
  m <- .es2_extract(fit, data)
  X <- m$X; beta <- m$beta; keep <- m$keep; groups <- m$groups
  n <- nrow(X); cnX <- colnames(X)
  terms <- m$terms
  prob <- m$family == "binomial" && scale == "probability"
  ## probability scale: delta-method factor q (average marginal effect);
  ## every log-odds variance component is multiplied by q^2, and the trial
  ## noise of one observation is the Bernoulli variance, on average q
  q <- if (m$family == "binomial") mean(m$fitted_p * (1 - m$fitted_p)) else 1
  cf2 <- if (prob) q^2 else 1                   # scale factor for components
  s2 <- if (prob) q else m$sig2                 # trial noise of one observation

  tcols <- lapply(terms, function(t) cnX[m$coef_term == t & keep])
  names(tcols) <- terms
  toks <- lapply(terms, function(t) strsplit(t, ":", fixed = TRUE)[[1]])
  names(toks) <- terms
  cols_of <- function(W) {
    k <- which(vapply(toks, function(tt) setequal(tt, W), logical(1)))
    if (length(k) == 1L) tcols[[k]] else NULL
  }
  margins_of <- function(W) unique(unlist(tcols[vapply(toks, function(tt)
    all(tt %in% W) && !setequal(tt, W), logical(1))]))
  factorish <- function(t) all(vapply(tcols[[t]], function(cc)
    length(unique(X[, cc])) <= 12L, logical(1)))

  ## participant factor
  gnames <- names(groups)
  if (is.null(id)) {
    hit <- grep("part|subj|person|^id$|session", gnames, ignore.case = TRUE)
    id <- if (length(hit)) gnames[hit[1]] else gnames[1]
  }
  if (!(id %in% gnames)) stop("'", id, "' is not a grouping factor")
  pf <- groups[[id]]$f
  items <- setdiff(gnames, id)

  ## coding check: factor-type main effects must have contrast columns whose
  ## equal-weight mean over the levels is 0
  for (t in terms) {
    if (length(toks[[t]]) != 1L || !factorish(t)) next
    u <- unique(round(X[, tcols[[t]], drop = FALSE], 10))
    if (any(abs(colMeans(u)) > 1e-8))
      stop("term '", t, "' is not sum/deviation coded (its contrast ",
           "columns must average to 0 over the levels); refit with ",
           "contr.sum or c(-0.5, 0.5).")
  }
  varies <- function(tok, g) {
    cc <- tcols[[tok]]
    if (is.null(cc)) return(TRUE)
    f <- groups[[g]]$f
    any(vapply(cc, function(c1) any(tapply(X[, c1], f, function(z)
      length(unique(z)) > 1L), na.rm = TRUE), logical(1)))
  }

  ## marginal R^2 (benchmark against MuMIn / performance)
  jj <- which(keep & cnX != "(Intercept)")
  vf <- .es2_popvar(as.numeric(X[, jj, drop = FALSE] %*% beta[jj]))
  vr <- sum(vapply(groups, function(G)
    mean(rowSums((G$Z %*% G$S) * G$Z)), numeric(1)))
  r2_marg <- cf2 * vf / (cf2 * vf + cf2 * vr + s2)

  ## level labels of a factor-type term (also used for the report text)
  levlab <- function(tok) {
    if (!(tok %in% names(tcols)) || !factorish(tok)) return(NULL)
    if (!is.null(m$mf) && tok %in% names(m$mf) && nrow(m$mf) == n) {
      v <- m$mf[[tok]]
      if (is.factor(v)) return(factor(as.character(v), levels = levels(droplevels(v))))
      ## a hand-coded numeric column: look for the factor it codes in the
      ## model's data (one level per code value), for readable labels
      if (!is.null(dat0) && nrow(dat0) == n) {
        for (nm in names(dat0)) {
          fv <- dat0[[nm]]
          if (!(is.factor(fv) || is.character(fv)) || nm == tok) next
          fv <- droplevels(factor(fv))
          if (nlevels(fv) != length(unique(v))) next
          ok <- all(tapply(v, fv, function(z) length(unique(z)) == 1L))
          if (isTRUE(ok)) {
            ord <- names(sort(tapply(v, fv, function(z) z[1])))
            return(factor(as.character(fv), levels = ord))
          }
        }
      }
      return(factor(format(v, trim = TRUE)))
    }
    key <- do.call(paste, c(lapply(tcols[[tok]], function(cc)
      format(round(X[, cc], 6))), sep = "|"))
    factor(key)
  }
  dat0 <- tryCatch({
    dd <- if (!is.null(data)) data else eval(stats::getCall(fit)$data,
                                                environment(stats::formula(fit)))
    if (is.data.frame(dd) && nrow(dd) == n) dd else NULL
  }, error = function(e) NULL)
  ## equal weights for the cells of the design: from here on m$X and the
  ## random-effect columns hold the covariates at their mean (X stays as it is)
  gd <- .es2_grid(m, groups, tcols, toks, factorish)
  m$X <- gd$X; m$dc <- gd$dc; m$bk <- gd$bk; groups <- gd$groups
  m$dc0 <- gd$dc0
  by_model <- !gd$complete && .es2_estimable(m, tcols, toks)
  ## model, random effects and data as one term sees them: yt = y without the
  ## fixed effects that the equal weights take out, y0 = y without all of them
  if (!is.null(m$y)) m$y0 <- m$y - as.numeric(X[, keep, drop = FALSE] %*% beta[keep])
  view <- function(T) {
    v <- if (by_model) .es2_mask(m, groups, T) else list(m = m, groups = groups)
    if (!is.null(m$y)) v$m$yt <- m$y0 + as.numeric(v$m$X[, keep, drop = FALSE] %*% beta[keep])
    v
  }
  leak <- zero_t <- character(0)
  fac_cols <- unique(unlist(tcols[vapply(terms, factorish, logical(1))]))
  out <- list(); notes <- list(); parts <- list(); info <- list()
  for (t in terms) {
    cols <- tcols[[t]]; T <- toks[[t]]
    nt <- character(0)
    if (!factorish(t)) {
      e <- cf2 * beta[cols]^2 * .es2_popvar(X[, cols])
      R2 <- c(e / (e + cf2 * vr + s2), NA, NA, NA, NA)
      out[[t]] <- data.frame(term = t, coefficient = c("C1", "C2", "C3",
        "C4", "C4_100"), R2 = R2, r = sign(beta[cols]) * sqrt(R2),
        d = NA_real_, d_as = NA_character_, stringsAsFactors = FALSE)
      notes[[t]] <- "covariate: C1 only (a covariate has no cells for C2-C4)"
      next
    }
    vw_ <- view(T); mt <- vw_$m; gt <- vw_$groups
    marg <- margins_of(T)
    kc <- unique(c(cols, marg))
    key <- do.call(paste, c(lapply(kc, function(cc)
      format(round(X[, cc], 10))), sep = "|"))
    cell <- match(key, unique(key)); K <- max(cell)
    dc <- .es2_nest(cell, m$dc)
    cm <- .es2_cmfun(cell, dc)
    Bc <- matrix(cbind(1, if (length(marg)) vapply(marg, function(mm)
      cm(X[, mm]), numeric(K)) else NULL), K)
    Zc2 <- matrix(vapply(cols, function(cc) cm(X[, cc]), numeric(K)), K)
    Q <- .es2_Q(Bc, Zc2)
    mu <- cm(mt$X[, keep, drop = FALSE] %*% beta[keep])
    e <- cf2 * as.numeric(t(mu) %*% Q %*% mu)
    if (!gd$complete && !by_model) {
      ## design with empty cells: are the other factors balanced over the
      ## cells of this term? (a property of the design, not of the effects)
      oth <- setdiff(fac_cols, kc)
      if (length(oth)) {
        Mo <- vapply(oth, function(j) cm(mt$X[, j]), numeric(K))
        Po <- K * Q %*% matrix(Mo, K, dimnames = list(NULL, oth))   # their part on the term's pattern
        ub <- .es2_unbal(2 * Po, X, oth)
        if (ub > .es2_unbal_max) {
          leak <- c(leak, t)
          nt <- c(nt, paste0("The design has empty cells (", gd$n_cells, " of the ", gd$n_comb,
            " combinations of the factor levels occur), the model cannot estimate all its ",
            "coefficients, and other factors are not balanced over the levels of this term (the share ",
            "of a level differs by up to ", formatC(ub, format = "f", digits = 2), "). Their effects ",
            "would be part of the effect size, which is therefore not given (NA). The p value tests a ",
            "coefficient whose meaning depends on the coefficients that were dropped: interpret it ",
            "with care, or fit a model without the terms that cannot be estimated."))
        }
      }
    }

    Tg <- Wg <- numeric(0); typ <- character(0); blk_info <- NULL
    C_id <- NULL; mom <- character(0); miss_g <- character(0); p_added <- NULL
    madd <- numeric(0)
    mu_sim <- NULL
    miss_p <- miss_i <- character(0)
    qd_id <- diag(Q)
    for (g in gnames) {
      G <- gt[[g]]
      Zc <- matrix(apply(G$Z, 2L, cm), K)
      U <- lapply(seq_len(K), function(c) unique(as.integer(G$f[cell == c])))
      ov <- outer(seq_len(K), seq_len(K), Vectorize(function(a, b)
        sum(U[[a]] %in% U[[b]]) / sqrt(length(U[[a]]) * length(U[[b]]))))
      C <- cf2 * (Zc %*% G$S %*% t(Zc)) * ov
      Tg[g] <- mean(diag(C))
      vw <- vapply(T, varies, logical(1), g = g)
      W <- T[vw]
      if (!length(W)) {
        Wg[g] <- Tg[g]; typ[g] <- "between"; need <- "(Intercept)"
        qd <- rep(1 / K, K)
      } else if (all(vw)) {
        Wg[g] <- sum(Q * C); typ[g] <- "within"; need <- cols
        qd <- diag(Q)
      } else {
        wc <- cols_of(W); wm <- margins_of(W)
        typ[g] <- "mixed"; need <- wc
        if (is.null(wc)) { Wg[g] <- NA; need <- NA; qd <- diag(Q) } else {
          blk <- rep(NA_integer_, K); kb <- 0L
          for (i in seq_len(K)) if (is.na(blk[i])) {
            kb <- kb + 1L; todo <- i
            while (length(todo)) { j <- todo[1]; todo <- todo[-1]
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
    ## from the fitted model (as lme_eff_sizes 1.0): each participant's
    ## design rows are kept, participant random effects are drawn, true
    ## probabilities computed (items at 0); the cell means of those
    ## probabilities and their Bernoulli noise give e, the participants'
    ## T/W parts and K. A single delta-method factor understates the
    ## between-participant spread near ceiling. Item parts stay linearized.
    sim <- NULL
    if (prob) sim <- .es2_binsim(mt, gt, id, cell, K, Q, typ[id],
                                 if (typ[id] == "mixed") blk_info else NULL,
                                 ref_trials, seed = 1, target = .sim_target,
                                 dc = dc, bk = m$bk[[id]])
    if (!is.null(sim)) {
      e <- sim$e; Tg[id] <- sim$T; Wg[id] <- sim$W
      mu_sim <- sim$mu
    }

    ## trial noise kept in the participants' cell means
    np <- nlevels(pf)
    idx <- (as.integer(pf) - 1L) * K + cell
    npc <- matrix(tabulate(idx, np * K), np, K, byrow = TRUE)
    un <- .es2_units(pf, cell, dc, K, m$bk[[id]])
    if (m$family == "binomial") {
      mp <- un$mean(m$fitted_p)
      tpc <- if (prob) mp * (1 - mp) else 1 / pmax(mp * (1 - mp), 1e-6)
    } else tpc <- matrix(m$sig2, np, K)
    itm <- cf2 * .es2_item_noise(cell, pf, groups, id)
    tpc <- tpc + itm
    tpc[npc == 0L] <- NA
    vpc <- tpc * un$inv
    inv_c <- .es2_wcol(un$inv, un$rho)
    K3 <- .es2_wvec(rowMeans(vpc, na.rm = TRUE), un$rp)
    K4 <- sum(qd_id * .es2_wcol(vpc, un$rho))
    K100 <- sum(qd_id * .es2_wcol(tpc, un$rho)) / ref_trials
    s2_t <- s2
    if (!is.null(sim)) {
      K3 <- sim$K3 + itm * .es2_wvec(as.vector(un$inv), as.vector(un$rho))
      K4 <- sum(qd_id * sim$k_cell) + itm * sum(qd_id * inv_c)
      K100 <- sum(qd_id * (sim$t_cell + itm)) / ref_trials
      s2_t <- sim$s2
    }
    ## share of K3 / K4 due to non-cancelling item-intercept noise
    ## (counterbalanced lists): d is printed only when it is the classical one
    k3_itm <- itm * .es2_wvec(rowMeans(un$inv, na.rm = TRUE), un$rp)
    k4_itm <- itm * sum(qd_id * inv_c)
    pp_mean <- vapply(seq_len(K), function(c) mean(npc[npc[, c] > 0L, c]),
                      numeric(1))
    gate <- min(colSums(npc)) >= gate_cell && min(pp_mean) >= gate_pp

    ## ---- method of moments for random slopes the model lacks ----------
    can_mom <- !is.null(m$y) && (m$family == "gaussian" || prob)
    mean_proj <- function(Y, Qm) {          # mean over complete rows of d'Qd
      ok <- rowSums(is.na(Y)) == 0L
      if (sum(ok) < 3L) return(NA_real_)
      D <- sweep(Y[ok, , drop = FALSE], 2L, colMeans(Y[ok, , drop = FALSE]))
      mean(rowSums((D %*% Qm) * D))
    }
    if (length(miss_p) && typ[id] != "between" && can_mom) {
      yb <- un$mean(mt$yt)
      ## trial noise WITHOUT the absorbed slope variance (Gaussian): the
      ## pooled variance within participants' cells, minus the item
      ## intercept variance it contains; the model's sigma^2 holds the
      ## missing slope variance and would make the estimate too small
      K4m <- K4
      if (m$family == "gaussian") {
        s2w <- .es2_s2within(m$y0, pf, cell, m$dc0, groups, items)
        if (is.finite(s2w) && s2w > 0)
          K4m <- sum(qd_id * (s2w + itm) * inv_c)
      }
      Wobs <- if (typ[id] == "within") mean_proj(yb, Q) else
        sum(vapply(blk_info$Qbl, function(bq) bq$pb *
          mean_proj(yb[, bq$cb, drop = FALSE], bq$Qb), numeric(1)))
      if (is.finite(Wobs)) {
        add <- max(0, Wobs - Wg[id] - K4m)
        Wg[id] <- Wg[id] + add; Tg[id] <- Tg[id] + add; madd[id] <- add
        mom <- c(mom, paste0("participants' variation in the effect estimated ",
          "from their observed contrasts (method of moments): ",
          formatC(add, format = "g", digits = 3), " added to the pool"))
        p_added <- add
      }
    }
    imom0 <- FALSE     # set when an item MoM estimate was attempted but zeroed
    for (g in intersect(miss_g, items)) {
      G <- groups[[g]]
      if (!can_mom || m$family != "gaussian" || typ[g] != "within" ||
          nlevels(G$f) < 10L) next
      im <- .es2_item_mom(mt$yt, G$f, cell, K, Q, pf, C_id, s2, Wg[g], dc, m$bk[[g]])
      est <- im$est; se_W <- im$se
      if (is.finite(est)) {
        ## item contrasts are noisy (few observations per item and cell):
        ## the estimate is used only when it exceeds twice its standard error
        add <- im$add
        Wg[g] <- Wg[g] + add; Tg[g] <- Tg[g] + add; madd[g] <- add
        if (!(add > 0)) imom0 <- TRUE
        mom <- c(mom, if (add > 0) paste0(g, "'s variation in the effect estimated from the ",
          "observed item contrasts (method of moments): ",
          formatC(add, format = "g", digits = 3), " added to the pool") else
          paste0(g, "'s variation in the effect could not be distinguished from noise ",
          "in the observed item contrasts (method-of-moments estimate ",
          formatC(max(est, 0), format = "g", digits = 3), ", standard error ",
          formatC(se_W, format = "g", digits = 3), "), so none was added; to include it, ",
          "fit the model with a by-", g, " random slope for this term. Because ",
          "variation of the items in the effect cannot be excluded, the ",
          "classical d values are not printed for this term"))
        miss_i <- miss_i[!startsWith(miss_i, paste0(g, " "))]
      }
    }

    Tt <- sum(Tg); Ww <- sum(Wg)
    ## C3 (d_av analogue): the participants' condition means (their level and
    ## their variation in the effect) plus the items' error strata, i.e. the
    ## C4 pool with the participants' overall level added. Item intercepts
    ## enter only where they affect the participants' condition means: as
    ## noise (K3) when items are counterbalanced, as error term (W) when the
    ## term is a property of the items, not at all when they cancel.
    T3 <- unname(Tg[id]) + sum(Wg[setdiff(names(Wg), id)])
    R2 <- c(e / (e + Tt + s2_t), e / (e + Ww + s2_t),
            e / (e + T3 + K3), e / (e + Ww + K4),
            if (gate) e / (e + Ww + K100) else NA_real_)
    ## C2, C4 and C4_100 remove the participants' overall level; for a
    ## between-participants variable that level is the error term, so these
    ## within-participant coefficients are not defined
    if (typ[id] == "between") R2[c(2, 4, 5)] <- NA_real_
    sg <- if (length(cols) == 1L) sign(beta[cols]) else NA_real_
    s_p <- NULL
    if (!is.null(sim) && length(cols) == 1L) {
      s_p <- .es2_probeff(sim, Q, Zc2[, 1], m$V)
      if (s_p[["s"]] != 0 && sign(s_p[["s"]]) != sg) {
        sg <- sign(s_p[["s"]])
        nt <- c(nt, paste0("The difference in proportions has the opposite sign of the log-odds ",
          "coefficient (possible for small effects and interactions); r follows the proportions, ",
          "p tests the coefficient."))
      }
    }
    r <- sg * sqrt(R2)

    ## warnings about missing random effects (computed with variance 0)
    if (length(miss_p) && !is.null(p_added)) {
      nt <- c(nt, paste0("The model has no by-", id, " ",
        paste(miss_p, collapse = ", "), "; the participants' variation in ",
        "the effect was estimated from the data instead (method of ",
        "moments), so C4, C4_100 and the reliability rest on that estimate.",
        if (p_added == 0) paste0(" The observed contrasts vary no more than ",
          "trial noise predicts, so the estimate is 0 (with few trials per ",
          "cell this estimate is imprecise).") else ""))
      miss_p_done <- TRUE
    } else miss_p_done <- FALSE
    if (length(miss_p) && !miss_p_done) {
      obs <- ""
      if (length(cols) == 1L && K == 2L && typ[id] == "within" &&
          !is.null(m$y)) {
        a1 <- tapply(m$y[cell == 1], pf[cell == 1], mean)
        a2 <- tapply(m$y[cell == 2], pf[cell == 2], mean)
        both <- intersect(names(a1)[!is.na(a1)], names(a2)[!is.na(a2)])
        dd <- a2[both] - a1[both]
        if (length(dd) > 2L)
          obs <- paste0(" For reference: the observed d_z of the participants' ",
                        "cell means is ", formatC(abs(mean(dd) / stats::sd(dd)),
                                            format = "f", digits = 2), ".")
      }
      ## without the participants' variation in the effect, C4 and C4_100
      ## would rest on the assumption that it is zero; if it is not, its
      ## variance sits in the trial noise, which C4 divides by the trial
      ## counts, and C4 is too high. Better no value than a misleading one.
      R2[4:5] <- NA_real_; r[4:5] <- NA_real_
      nt <- c(nt, paste0("The model has no by-", id, " ",
        paste(miss_p, collapse = ", "), ", and the participants' variation ",
        "in the effect could not be estimated from the data. C4 and C4_100 ",
        "are therefore not given: they would assume that participants do ",
        "not differ in the effect, and would be too high if they do. Refit ",
        "the model with the by-", id, " slope for this effect (if its ",
        "variance is then estimated at 0, C4 is given).", obs))
    }
    for (mm in mom[!startsWith(mom, "participants")])
      nt <- c(nt, paste0("The model has no slope for this term on ", sub("'s.*", "", mm),
        "; ", sub("^[^']*'s ", "the items' ", mm), "."))
    if (length(miss_i)) {
      ## same rule as for participants: no value rather than one that rests
      ## on the untestable assumption that the items do not differ
      R2[4:5] <- NA_real_; r[4:5] <- NA_real_
      nt <- c(nt, paste0("The model has no ", paste(miss_i, collapse = ", "),
        ", and the items' variation in the effect could not be estimated from ",
        "the data. C4 and C4_100 are therefore not given: they would assume ",
        "that the items do not differ in the effect, and would be too high if ",
        "they do. Refit the model with the by-item slope for this effect. (C3 is ",
        "hardly affected, because the participants' overall level dominates ",
        "its denominator.)"))
    }
    if (!gate && !is.na(R2[4]))
      nt <- c(nt, paste0("C4_100 withheld: the extrapolation needs at least ",
        gate_cell, " observations per cell and on average ", gate_pp,
        " per participant per cell."))
    if (typ[id] == "between")
      nt <- c(nt, paste0("Between-participants variable: C2, C4 and C4_100 ",
        "are within-participant coefficients and cannot be calculated for ",
        "this effect, because the differences between participants are its ",
        "error term. Use C3 (and C1)."))
    if (typ[id] == "mixed")
      nt <- c(nt, paste0("Within x between-participants interaction: C2 and ",
        "C4 use the participants' variation in the within part, within ",
        "groups (the F1 error term)."))

    ## participants' variation in the effect estimated as 0: C4 holds trial
    ## noise only and is probably too high
    w0 <- typ[id] != "between" && is.finite(R2[4]) && is.finite(Wg[id]) && Wg[id] < 1e-4 * K4
    if (w0) nt <- c(nt, paste0("The participants' variation in the effect is estimated as 0, ",
      "so the pool of C4 holds trial noise only", if (length(items)) " (plus the items' part)" else "",
      ": C4 and C4_100 are probably too high."))
    ## d only when it IS the classical value
    d <- rep(NA_real_, 5); das <- rep(NA_character_, 5)
    ## an item share below 0.1% of the pool counts as no item variance
    item_T <- sum(Tg[items]); item_W <- sum(Wg[items])
    d_scale_ok <- m$family == "gaussian" || (m$family == "binomial" && prob)
    if (length(cols) == 1L && K == 2L && d_scale_ok) {
      dmu <- if (!is.null(mu_sim)) abs(mu_sim[2] - mu_sim[1]) else
        sqrt(cf2) * abs(mu[2] - mu[1])
      if (!imom0 && item_W + k3_itm < 1e-3 * (T3 + K3)) {
        d[3] <- sg * dmu / sqrt(T3 + K3)
        das[3] <- if (typ[id] == "between") "d_s" else "d_av"
      }
      if (typ[id] == "within" && !imom0 && item_W + k4_itm < 1e-3 * (Ww + K4) &&
          (!length(miss_p) || miss_p_done)) {
        if (!is.na(R2[4])) { d[4] <- sg * dmu / sqrt(4 * (Ww + K4)); das[4] <- "d_z" }
        if (!is.na(R2[5])) { d[5] <- sg * dmu / sqrt(4 * (Ww + K100)); das[5] <- "d_z" }
      }
    }
    out[[t]] <- data.frame(term = t, coefficient = c("C1", "C2", "C3", "C4",
      "C4_100"), R2 = R2, r = r, d = d, d_as = das, stringsAsFactors = FALSE)
    if (w0) zero_t <- c(zero_t, t)
    ## extra information for the reports
    lo_lab <- hi_lab <- NA_character_; diff_raw <- NA_real_
    if (length(cols) == 1L && K == 2L) {
      hi <- which.max(Zc2[, 1]); lo <- 3L - hi
      mm <- if (!is.null(mu_sim)) mu_sim else mu
      diff_raw <- mm[hi] - mm[lo]
      if (length(T) == 1L) {
        lt <- levlab(T)
        if (!is.null(lt)) {
          hi_lab <- names(which.max(table(lt[cell == hi])))
          lo_lab <- names(which.max(table(lt[cell == lo])))
        }
      }
    }
    info[[t]] <- list(
      groups = data.frame(group = gnames, role = ifelse(gnames == id,
                            "participants", "items"),
                          error_type = unname(typ[gnames]),
                          T = unname(Tg[gnames]), W = unname(Wg[gnames]),
                          slope_missing = gnames %in% c(miss_g,
                            if (length(miss_p)) id),
                          estimated_from_data = unname(ifelse(gnames %in% names(madd),
                            madd[gnames], NA)), stringsAsFactors = FALSE),
      n_cells = K, cols = cols, lo = lo_lab, hi = hi_lab, diff = diff_raw,
      flags = list(p_missing = length(miss_p) > 0,
                   p_moments = !is.null(p_added),
                   p_zero = isTRUE(p_added == 0),
                   i_missing = length(miss_i) > 0,
                   leak = t %in% leak, w_zero = w0,
                   gate = gate, between = typ[id] == "between",
                   mixed = typ[id] == "mixed"))
    parts[[t]] <- c(e = e, T = Tt, W = Ww, T3 = T3, s2 = s2, K3 = K3, K4 = K4,
                    K100 = K100, item_noise = itm,
                    reliability = if (typ[id] == "within" && (!length(miss_p) || miss_p_done))
                      unname(Wg[id] / (Wg[id] + K4)) else NA,
                    reliability100 = if (typ[id] == "within" && gate &&
                                         (!length(miss_p) || miss_p_done))
                      unname(Wg[id] / (Wg[id] + K100)) else NA,
                    trials_min = min(pp_mean), trials_max = max(pp_mean),
                    cell_min = min(colSums(npc)),
                    N = nlevels(pf),
                    M = if (length(items)) min(vapply(items, function(g)
                      nlevels(groups[[g]]$f), numeric(1))) else NA,
                    add_p = if (id %in% names(madd)) madd[[id]] else NA_real_,
                    add_i = if (any(items %in% names(madd))) sum(madd[intersect(items, names(madd))]) else NA_real_,
                    ng = if (typ[id] == "mixed" && !is.null(blk_info)) length(unique(blk_info$blk)) else 1,
                    Tid = unname(Tg[id]), Wid = unname(Wg[id]),
                    ItT = sum(Tg[items]), ItW = sum(Wg[items]),
                    if (!is.null(s_p)) c(s_p = s_p[["s"]], se_p = s_p[["se"]]))
    notes[[t]] <- nt
  }
  es <- do.call(rbind, out); rownames(es) <- NULL
  c4s <- c("C4", "C4_100")
  es$flag <- ifelse(es$term %in% zero_t & es$coefficient %in% c4s & is.finite(es$R2),
                    .es2_zero_txt, "")
  ## empty cells and other factors unbalanced over the term: not given
  if (length(leak)) {
    lk <- es$term %in% leak
    es$R2[lk] <- NA_real_; es$r[lk] <- NA_real_; es$d[lk] <- NA_real_
    es$d_as[lk] <- NA_character_; es$flag[lk] <- .es2_leak_txt
  }

  ## ---- two-level comparisons: simple effects and pairwise contrasts -------
  pl <- list()
  add_pair <- function(source, label, rows, cell2) {
    vp <- view(toks[[source]])
    pr <- tryCatch(.es2_pair(vp$m, vp$groups, id, items, rows, cell2[rows], s2,
                             prob, cf2, ref_trials, gate_cell, gate_pp,
                             min(.sim_target, if (.inner) 5000 else 20000)),
                   error = function(e) NULL)
    if (is.null(pr)) return(invisible(NULL))
    ## design with empty cells: the same rule for this comparison
    pr$leak <- FALSE
    if (!gd$complete && !by_model) {
      oth <- setdiff(fac_cols, unlist(tcols[vapply(toks, function(k) all(k %in% toks[[source]]), logical(1))]))
      pr$leak <- .es2_unbal(matrix(pr$L, 1, dimnames = list(NULL, names(pr$L))), X, oth) > .es2_unbal_max
    }
    pl[[length(pl) + 1L]] <<- list(source = source, label = label, pr = pr)
  }
  for (t in terms) {
    T <- toks[[t]]
    if (length(T) == 1L) {
      lt <- levlab(T)
      if (is.null(lt) || nlevels(lt) < 3L) next
      lv <- levels(lt)
      for (i in 1:(length(lv) - 1L)) for (j in (i + 1L):length(lv)) {
        rows <- lt %in% c(lv[i], lv[j])
        add_pair(t, paste0(T, ": ", lv[j], " - ", lv[i]), rows,
                 ifelse(lt == lv[j], 2L, 1L))
      }
    } else if (length(T) == 2L) {
      for (k in 1:2) {
        tg <- T[k]; md <- T[3L - k]
        lt <- levlab(tg); lm <- levlab(md)
        if (is.null(lt) || is.null(lm)) next
        lv <- levels(lt)
        for (L in levels(lm)) for (i in 1:(length(lv) - 1L)) for (j in (i + 1L):length(lv)) {
          rows <- lm == L & lt %in% c(lv[i], lv[j])
          add_pair(t, paste0(tg, ": ", lv[j], " - ", lv[i], " at ", md, " = ", L),
                   rows, ifelse(lt == lv[j], 2L, 1L))
        }
      }
    }
  }
  ct <- NULL
  if (length(pl)) {
    ct <- do.call(rbind, lapply(pl, function(z) data.frame(
      source = z$source, contrast = z$label,
      coefficient = c("C3", "C4", "C4_100"), R2 = z$pr$R2, r = z$pr$r,
      d = z$pr$d, d_as = z$pr$d_as, n_persons = z$pr$n_persons,
      note = z$pr$note,
      flag = ifelse(c(FALSE, TRUE, TRUE) & is.finite(z$pr$R2) & z$pr$ptype != "between" &
        z$pr$parts[["Wid"]] < 1e-4 * z$pr$parts[["K4"]], .es2_zero_txt, ""),
      stringsAsFactors = FALSE)))
    ct$ci_low <- ct$ci_high <- NA_real_; ct$wald_ratio <- NA_real_
    ## same rule as for the terms above, per comparison
    lk <- rep(vapply(pl, function(z) isTRUE(z$pr$leak), logical(1)), each = 3L)
    if (any(lk)) {
      ct$R2[lk] <- NA_real_; ct$r[lk] <- NA_real_; ct$d[lk] <- NA_real_
      ct$d_as[lk] <- NA_character_; ct$flag[lk] <- .es2_leak_txt
    }
  }
  ## significance. Gaussian lmer: Satterthwaite t / F tests (lmerTest), the
  ## small-sample tests most users report; otherwise (glmer, clmm, or
  ## lmerTest not installed) large-sample Wald z / chi-square tests.
  vnm <- if (is.null(m$V)) character(0) else intersect(names(beta)[keep], colnames(m$V))
  sat <- NULL
  if (m$family == "gaussian" && inherits(fit, "lmerMod") && !.inner &&
      p_method == "satterthwaite" && requireNamespace("lmerTest", quietly = TRUE))
    sat <- tryCatch(lmerTest::as_lmerModLmerTest(fit), error = function(e) NULL)
  pnames <- if (inherits(fit, "merMod")) names(lme4::fixef(fit)) else names(beta)
  ## a contrast L on the (centred) coefficients is L'A on the fitted ones
  to_fit <- function(L) {
    full <- setNames(numeric(length(pnames)), pnames)
    full[names(L)] <- L
    if (!is.null(m$A)) full <- as.numeric(t(m$A[pnames, pnames, drop = FALSE]) %*% full)
    matrix(full, nrow = 1)
  }
  ## c(p, F, df1, df2); one row: F = t^2
  sat_t <- function(Lmat) tryCatch({
    if (nrow(Lmat) == 1L) {
      r <- lmerTest::contest(sat, Lmat, joint = FALSE)
      c(as.numeric(r[1, ncol(r)]), r[1, "t value"]^2, 1, r[1, "df"])
    } else {
      r <- lmerTest::contest(sat, Lmat, joint = TRUE)
      c(as.numeric(r[1, ncol(r)]), r[1, "F value"], r[1, "NumDF"], r[1, "DenDF"])
    }
  }, error = function(e) rep(NA_real_, 4))
  tst <- list(); no_p <- character(0)
  p_test <- if (!is.null(sat)) "Satterthwaite t/F tests (lmerTest)" else
    "Wald z / chi-square tests (large-sample)"
  es$p <- NA_real_
  for (t in terms) {
    cc <- intersect(tcols[[t]], vnm); if (!length(cc)) { no_p <- c(no_p, t); next }
    b <- beta[cc]; V <- m$V[cc, cc, drop = FALSE]
    okV <- all(is.finite(V)) && all(diag(V) > 0)
    x2 <- if (!okV) NA_real_ else if (length(cc) == 1L) b^2 / V[1, 1] else
      tryCatch(as.numeric(t(b) %*% solve(V, b)), error = function(e) NA_real_)
    pw <- if (!is.finite(x2)) NA_real_ else if (length(cc) == 1L)
      2 * stats::pnorm(-abs(b) / sqrt(V[1, 1])) else
      stats::pchisq(x2, length(cc), lower.tail = FALSE)
    tst[[t]] <- c(x2 / length(cc), length(cc), Inf)
    if (!is.null(sat)) {
      Lm <- do.call(rbind, lapply(cc, function(c1) to_fit(setNames(1, c1))))
      ps <- sat_t(Lm); if (is.finite(ps[1])) { pw <- ps[1]; tst[[t]] <- ps[-1] }
    }
    if (!is.finite(pw)) no_p <- c(no_p, t)
    es$p[es$term == t] <- pw
  }
  if (length(no_p)) {
    se_txt <- paste0("No p value and no confidence interval for ", paste(no_p, collapse = ", "),
      ": the fitted model gives no (valid) standard error",
      if (m$family == "clmm") paste0(". For a clmm this happens when the Hessian is singular or was ",
        "not computed; check the convergence of the model, refit it with Hess = TRUE, merge rare ",
        "response categories, or simplify the model") else "", ".")
    for (t in no_p) notes[[t]] <- c(notes[[t]], paste0("No p value and no confidence interval: ",
      "the fitted model gives no (valid) standard error for this effect."))
    if (!quiet) message("lme_eff_sizes: ", se_txt)
  } else se_txt <- NULL
  if (!is.null(ct)) {
    ct$p <- NA_real_; ctF <- rep(NA_real_, length(pl)); ctdf <- rep(Inf, length(pl))
    for (k in seq_along(pl)) {
      Lk <- pl[[k]]$pr$L[vnm]
      se <- sqrt(as.numeric(t(Lk) %*% m$V[vnm, vnm, drop = FALSE] %*% Lk))
      est <- sum(Lk * beta[vnm])
      pw <- if (is.finite(se) && se > 0) 2 * stats::pnorm(-abs(est) / se) else NA_real_
      ctF[k] <- if (is.finite(se) && se > 0) (est / se)^2 else NA_real_
      if (!is.null(sat)) { ps <- sat_t(to_fit(Lk)); if (is.finite(ps[1])) { pw <- ps[1]; ctdf[k] <- ps[4] } }
      ct$p[(k - 1L) * 3L + 1:3] <- pw
    }
  }
  ## R2 corrected for the noise in the effect itself (as omega squared beside
  ## eta squared): e contains, on average, the sampling variance of the
  ## effect, e / F; e_adj = e (1 - 1 / F), not below 0
  adj <- function(R2, Fv) { k <- pmax(0, 1 - 1 / Fv); R2 * k / (R2 * k + 1 - R2) }
  Fs <- vapply(es$term, function(t) if (is.null(tst[[t]])) NA_real_ else unname(tst[[t]][1]), numeric(1))
  Fp <- vapply(es$term, function(t) { p <- parts[[t]]
    if (is.null(p) || !("se_p" %in% names(p))) NA_real_ else (p[["s_p"]] / p[["se_p"]])^2 }, numeric(1))
  Fs <- ifelse(is.finite(Fp), Fp, Fs)
  es$R2_adj <- unname(adj(es$R2, Fs)); es$r_adj <- sign(es$r) * sqrt(es$R2_adj)
  if (!is.null(ct)) {
    for (k in seq_along(pl)) if (!is.null(pl[[k]]$pr$s_p) && is.finite(pl[[k]]$pr$s_p[["se"]]))
      ctF[k] <- (pl[[k]]$pr$s_p[["s"]] / pl[[k]]$pr$s_p[["se"]])^2
    ct$R2_adj <- adj(ct$R2, rep(ctF, each = 3L)); ct$r_adj <- sign(ct$r) * sqrt(ct$R2_adj)
  }

  ## ---- confidence intervals ---------------------------------------------
  ## computed for t = r / sqrt(1 - r^2) = effect / SD of the pool, with the df
  ## of the test, and converted to r. Effect part: the model's SE; pool part: the sampling variance of the pools
  ## (a variance estimated from N units has variance 2 v^2 / (N - 1)); the
  ## C4_100 pool inherits the uncertainty of the participants' variation
  ## estimated at the design's own trial counts (W + K4), which is why its
  ## plain Wald interval is the most optimistic.
  es$ci_low <- es$ci_high <- NA_real_; es$wald_ratio <- NA_real_
  dfs <- vapply(es$term, function(t) if (is.null(tst[[t]])) NA_real_ else unname(tst[[t]][3]), numeric(1))
  es$df <- es$ci_df <- unname(dfs); if (!is.null(ct)) ct$df <- ct$ci_df <- rep(ctdf, each = 3L)
  es$p_ci <- es$p; if (!is.null(ct)) ct$p_ci <- ct$p
  wide <- numeric(0)                         # terms whose interval was widened
  ci_note <- NULL
  if (!isFALSE(ci) && ci_method == "wald" && !is.null(m$V)) {
    ci <- if (isTRUE(ci)) 0.95 else ci
    z <- stats::qnorm(1 - (1 - ci) / 2)
    multi_ci <- FALSE
    ## standard error of R2 due to the estimated variance pool
    pool_se <- function(p, coefficient, e, D) {
      vp <- switch(coefficient,
        C1 = c(p[["Tid"]], p[["ItT"]]), C2 = c(p[["Wid"]], p[["ItW"]]),
        C3 = c(p[["Tid"]] + p[["K3"]], p[["ItW"]]),
        C4 = c(p[["Wid"]] + p[["K4"]], p[["ItW"]]),
        C4_100 = c(p[["Wid"]] + p[["K4"]], p[["ItW"]]))
      varD <- 2 * vp[1]^2 / max(p[["N"]] - 1, 1) +
        if (is.finite(p[["M"]])) 2 * vp[2]^2 / max(p[["M"]] - 1, 1) else 0
      e / (e + D)^2 * sqrt(varD)
    }
    for (i in seq_len(nrow(es))) {
      cc <- tcols[[es$term[i]]]
      if (length(cc) > 1L) {
        ## several contrast columns: interval for R2 (no direction). Limits
        ## of the noncentrality of the term's F test, converted to e; the
        ## uncertainty of the pool is added as for the other intervals.
        Fv <- tst[[es$term[i]]]; p <- parts[[es$term[i]]]; R2 <- es$R2[i]
        if (is.null(p) || is.null(Fv) || !is.finite(Fv[1]) || Fv[1] <= 0 ||
            !is.finite(R2) || R2 <= 0) next
        ## missing slope: the noise in e (e / F) plus the units' variation
        av <- .es2_addvar(p, Fv[3]); F0 <- Fv[1]
        Fv[1] <- p[["e"]] / (p[["e"]] / F0 + av$v / Fv[2]); Fv[3] <- av$df; es$ci_df[i] <- av$df
        if (av$used) { wide[es$term[i]] <- sqrt(F0 / Fv[1])
          es$p_ci[i] <- stats::pf(Fv[1], Fv[2], min(Fv[3], 1e8), lower.tail = FALSE) }
        nl <- .es2_ncp(Fv[1], Fv[2], Fv[3], ci); if (anyNA(nl)) next
        e <- p[["e"]]; D <- e * (1 - R2) / R2; el <- e * nl / (Fv[1] * Fv[2])
        lim <- el / (el + D); sp <- z * pool_se(p, es$coefficient[i], e, D)
        es$ci_low[i] <- max(0, R2 - sqrt(max(0, R2 - lim[1])^2 + sp^2))
        es$ci_high[i] <- min(1, R2 + sqrt(max(0, lim[2] - R2)^2 + sp^2))
        multi_ci <- TRUE
        next
      }
      if (length(cc) != 1L || is.na(es$r[i]) || !(cc %in% colnames(m$V))) next
      p <- parts[[es$term[i]]]
      b <- beta[cc]; r <- es$r[i]; R2 <- es$R2[i]
      if (!is.finite(m$V[cc, cc]) || m$V[cc, cc] <= 0) next
      se <- sqrt(m$V[cc, cc])
      qd <- .es2_q(1 - (1 - ci) / 2, es$df[i])
      if (is.null(p)) {          # covariate: uncertainty of the effect only
        x <- .es2_tci(r, se * abs(.es2_rt(r) / b), 0, qd)
      } else {
        ## an effect of exactly 0 (e.g. equal numbers correct): pool from its parts
        e <- p[["e"]]; D <- if (R2 > 0) e * (1 - R2) / R2 else switch(es$coefficient[i],
          C3 = p[["T3"]] + p[["K3"]], C4 = p[["W"]] + p[["K4"]], C4_100 = p[["W"]] + p[["K100"]], NA_real_)
        if (!is.finite(D) || D <= 0) next
        ## probability scale: standard error of the difference in proportions
        ## (se * |t / b| explodes when b is near 0 but the difference is not)
        se_w <- if ("se_p" %in% names(p) && is.finite(p[["se_p"]]) && D > 0)
          p[["se_p"]] / sqrt(D) else se * abs(.es2_rt(r) / b)
        av <- .es2_addvar(p, es$df[i])
        if (av$used) { wide[es$term[i]] <- sqrt(1 + av$v / D / se_w^2)
          se_w <- sqrt(se_w^2 + av$v / D); es$ci_df[i] <- av$df
          es$p_ci[i] <- 2 * stats::pt(-abs(.es2_rt(r)) / se_w, av$df); qd <- .es2_q(1 - (1 - ci) / 2, av$df) }
        x <- .es2_tci(r, se_w, if (e > 0) pool_se(p, es$coefficient[i], e, D) * (e + D)^2 / (e * D) else 0, qd)
        if (anyNA(x)) next
      }
      es$ci_low[i] <- x[1]; es$ci_high[i] <- x[2]; es$wald_ratio[i] <- x[3]
    }
    if (!is.null(ct)) for (k in seq_along(pl)) {
      pr <- pl[[k]]$pr; p <- pr$parts
      se_est <- sqrt(as.numeric(t(pr$L[vnm]) %*% m$V[vnm, vnm, drop = FALSE] %*%
                     pr$L[vnm]))
      for (qq in 1:3) {
        i <- (k - 1L) * 3L + qq
        r <- ct$r[i]; R2 <- ct$R2[i]
        if (!is.finite(r) || r == 0 || !is.finite(se_est) || pr$est == 0) next
        e <- p[["e"]]; D <- e * (1 - R2) / R2
        se_w <- if (!is.null(pr$s_p) && is.finite(pr$s_p[["se"]]) && D > 0)
          pr$s_p[["se"]] / sqrt(D) else se_est * abs(.es2_rt(r) / pr$est)
        av <- .es2_addvar(p, ct$df[i])
        if (av$used) { se_w <- sqrt(se_w^2 + av$v / D); ct$ci_df[i] <- av$df
          ct$p_ci[i] <- 2 * stats::pt(-abs(.es2_rt(r)) / se_w, av$df) }
        vp <- if (qq == 1) c(p[["Tid"]] + p[["K3"]], p[["ItW"]]) else
          c(p[["Wid"]] + p[["K4"]], p[["ItW"]])
        varD <- 2 * vp[1]^2 / max(p[["N"]] - 1, 1) +
          if (is.finite(p[["M"]])) 2 * vp[2]^2 / max(p[["M"]] - 1, 1) else 0
        x <- .es2_tci(r, se_w, sqrt(varD) / D, .es2_q(1 - (1 - ci) / 2, ct$ci_df[i]))
        ct$ci_low[i] <- x[1]; ct$ci_high[i] <- x[2]; ct$wald_ratio[i] <- x[3]
      }
    }
    wr <- es$wald_ratio[es$coefficient %in% c("C3", "C4", "C4_100")]
    wr <- wr[is.finite(wr)]
    mx <- if (length(wr)) max(wr) else 1
    for (t in names(wide)) {
      info[[t]]$flags$ci_wide <- wide[[t]] > 1.01
      notes[[t]] <- c(notes[[t]], if (wide[[t]] > 1.01) paste0("The model's standard error, and so the p value, ",
        "leaves out that participants (or items) differ in this effect: p is too small. The confidence interval ",
        "does include it (standard error ", formatC(wide[[t]], format = "f", digits = 2), " times that of the ",
        "model). The interval can therefore include 0 although p < .05; trust the interval more than p. The p value ",
        "of the wider standard error is in the column p_ci.") else
        paste0("The confidence interval was not widened for the missing slope, because the estimated variation is ",
          "0 or negligible."))
    }
    ci_note <- paste0(round(100 * ci), "% approximate intervals: the uncertainty ",
      "of the effect (with the df of its test) plus the sampling uncertainty of the ",
      "variance pools (normal theory), computed for r / sqrt(1 - r^2) and converted to r. ",
      "The variance pools widen the intervals by up to ", round(100 * (mx - 1)), "%. ",
      if (any(wide > 1.01)) paste0("The model has no random slope for ", paste(names(wide)[wide > 1.01],
        collapse = ", "), ": the variation estimated from the data was added to the standard error of the ",
        "interval (also for the comparisons within these terms), but not to the p value, which is too small. ") else "",
      if (mx > 1.25 && m$family != "clmm") paste0("The bootstrap (ci_method = \"boot\"; each draw ",
        "refits the model) can serve as a check.") else "",
      if (multi_ci) paste0(" For terms with several contrast columns the interval is for R^2: ",
        "limits of the noncentral F (or chi-square) distribution of the term's test, plus the ",
        "uncertainty of the pools. It cannot go below 0, so a lower limit of 0 means that the ",
        "effect may be absent; it always contains the printed R^2, which is itself too high in ",
        "small samples (see R2_adj).") else "")
  }
  if (!isFALSE(ci) && ci_method == "boot") {
    if (m$family == "clmm")
      stop("the parametric bootstrap is not available for clmm models")
    lev <- if (isTRUE(ci)) 0.95 else ci
    FUN <- function(f) {
      o <- tryCatch(suppressWarnings(suppressMessages(lme_eff_sizes(f,
             id = id, ci = FALSE, scale = scale, ref_trials = ref_trials,
             gate_cell = gate_cell, gate_pp = gate_pp, html = FALSE,
             quiet = TRUE, .inner = TRUE,
             .sim_target = min(.sim_target, 5000)))),
             error = function(e) NULL)
      nct <- if (is.null(ct)) 0L else nrow(ct)
      if (is.null(o) || nrow(o$effect_sizes) != nrow(es) ||
          (nct > 0L && (is.null(o$contrasts) || nrow(o$contrasts) != nct)))
        return(rep(NA_real_, 2 * nrow(es) + nct))
      c(o$effect_sizes$r, o$effect_sizes$R2, if (nct) o$contrasts$r)
    }
    if (!quiet) message("Parametric bootstrap: ", nsim, " refits ...")
    t0 <- Sys.time()
    boot_par <- if (ncpus <= 1L) "no" else
      if (.Platform$OS.type == "windows") "snow" else "multicore"
    boot_cl <- NULL
    if (boot_par == "snow") {
      ## Windows has no forking: start a socket cluster and give the workers
      ## lme4 and the functions of this file
      boot_cl <- parallel::makePSOCKcluster(ncpus)
      on.exit(if (!is.null(boot_cl)) try(parallel::stopCluster(boot_cl),
                                          silent = TRUE), add = TRUE)
      parallel::clusterEvalQ(boot_cl, suppressPackageStartupMessages(library(lme4)))
      fenv <- environment(lme_eff_sizes)
      parallel::clusterExport(boot_cl, ls(fenv, all.names = TRUE,
        pattern = "^\\.es2|^lme_eff_sizes$|^print\\.lme_eff_sizes$"), envir = fenv)
    }
    bb <- lme4::bootMer(fit, FUN, nsim = nsim, seed = seed, type = "parametric",
                        parallel = boot_par, ncpus = ncpus, cl = boot_cl)
    if (!is.null(boot_cl)) { parallel::stopCluster(boot_cl); boot_cl <- NULL }
    tt <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
    B <- bb$t; nr <- nrow(es); a <- (1 - lev) / 2
    okR <- which(is.finite(es$R2))
    ## FUN returns all r columns first, then all R2 columns, then contrasts.
    nfail <- if (length(okR)) sum(!is.finite(B[, nr + okR[1]])) else nsim
    for (i in seq_len(nr)) {
      single <- length(tcols[[es$term[i]]]) == 1L && is.finite(es$r[i])
      v <- if (single) B[, i] else B[, nr + i]
      v <- v[is.finite(v)]
      if (length(v) < 20L) next
      qq <- stats::quantile(v, c(a, 1 - a), names = FALSE)
      es$ci_low[i] <- qq[1]; es$ci_high[i] <- qq[2]
    }
    if (!is.null(ct)) for (i in seq_len(nrow(ct))) {
      v <- B[, 2L * nr + i]; v <- v[is.finite(v)]
      if (length(v) < 20L) next
      qq <- stats::quantile(v, c(a, 1 - a), names = FALSE)
      ct$ci_low[i] <- qq[1]; ct$ci_high[i] <- qq[2]
    }
    ci_note <- paste0(round(100 * lev), "% percentile intervals from a ",
      "parametric bootstrap (lme4::bootMer, ", nsim, " refits, seed ", seed,
      ", ", nfail, " failed; ", formatC(tt, format = "f", digits = 1),
      " min). For terms with several contrast columns the interval is for R^2; it lies too high ",
      "when the effect is small (R^2 of simulated data is itself too high, so the lower limit is ",
      "never 0): judge by p or by the default interval whether there is an effect. ",
      "Note: when a slope was estimated from the data (method of moments), ",
      "the simulated data come from the model without that slope, so its ",
      "share of the uncertainty is understated.",
      if (nsim - nfail < 20L) paste0(" Fewer than 20 refits succeeded, which is too ",
        "few for percentile intervals: no intervals are given. Use nsim = 500 or more.") else "")
  }

  ## general caveats (console and HTML)
  caveats <- c(
    ci_note,
    se_txt,
    if (length(zero_t)) paste0("The participants' variation in the effect was estimated as 0 for ",
      paste(zero_t, collapse = ", "), ": C4 and C4_100 of these effects are probably too high ",
      "(marked in the output)."),
    paste0("R2_adj and r_adj are corrected for the noise in the effect itself (e reduced by e / F, ",
      "as omega squared beside eta squared); r and R2 are too high in small samples, most of all ",
      "for small effects and terms with several contrast columns. The intervals belong to r and R2."),
    if (by_model) paste0("The design has empty cells: ", gd$n_cells, " of the ", gd$n_comb,
      " combinations of the factor levels occur. The model can estimate all its coefficients, so ",
      "the equal weights for the other factors were computed from the model."),
    if (!gd$complete && !by_model) paste0("The design has empty cells: ", gd$n_cells, " of the ",
      gd$n_comb, " combinations of the factor levels occur. The model cannot estimate all effects, so the cells cannot be weighted ",
      "equally; the other factors are averaged by their numbers of trials (as in Version ",
      "2.0), also in the simple effects and pairwise comparisons.",
      if (length(leak)) paste0(" The effect sizes of: ", paste(leak, collapse = ", "),
        " are not given (NA), because other factors are not balanced over their levels; their p values ",
        "test coefficients that depend on what was dropped from the model.") else ""), m$center_note, paste0("p values: ", p_test, "."),
    if (!is.null(ct))
      paste0("Simple effects and pairwise contrasts use the variance components ",
             "of the full model, restricted to the rows of the two cells ",
             "compared (the model is not refitted); C1/C2 are not given for ",
             "them. Between-participants comparisons get C3 only."),
    paste0("C4 and C4_100 describe this design and the reference design of ",
           "100 trials per condition. For a power analysis use C4 at the ",
           "number of trials you plan, not C4_100 (unless you plan 100 trials)."),
    if (length(items))
      paste0("C1-C4 generalize over participants AND items (",
             paste(items, collapse = ", "), "). d values are shown only when ",
             "they equal the classical d_av or d_z, i.e. when no item ",
             "variance enters the pool (neither the items' error term nor ",
             "item noise from counterbalanced lists); otherwise only r is given."),
    if (m$family == "binomial")
      if (prob) paste0("Accuracy on the probability scale: differences in ",
                       "proportions correct, as readers see them. The ",
                       "participants' part is simulated from the fitted model ",
                       "(their own design rows, random effects drawn, about ",
                       "20,000 simulated participants, seed fixed); item parts, ",
                       "if any, use the delta method (q = ",
                       formatC(q, format = "f", digits = 4), "). Near ceiling ",
                       "the same log-odds effect gives smaller differences. ",
                       "scale = \"logodds\" gives the model's own scale.")
      else paste0("Accuracy on the log-odds (latent) scale, trial noise pi^2/3; ",
                  "values are not comparable to Gaussian analyses of proportions."),
    if (m$family == "clmm")
      paste0("Cumulative link model: latent scale, trial noise fixed at ",
             "pi^2/3. clmm fits random intercepts only, so C4 assumes that ",
             "participants and items do not differ in the effects."),
    "Random-effect covariances are used; very strong correlations (|r| near 1) signal a near-singular fit: check that the coefficients do not depend on it.")
  if (prob && !.inner && mean(m$fitted_p) > 0.95) {
    lo <- tryCatch(lme_eff_sizes(fit, id = id, data = data, ci = FALSE,
                                  scale = "logodds", html = FALSE,
                                  quiet = TRUE, .inner = TRUE)$effect_sizes,
                   error = function(e) NULL)
    if (!is.null(lo)) {
      lo <- lo[lo$coefficient %in% c("C3", "C4", "C4_100"), ]
      caveats <- c(caveats, paste0("Accuracy is close to ceiling (mean ",
        formatC(mean(m$fitted_p), format = "f", digits = 3), "): on the ",
        "probability scale effects are compressed. On the log-odds scale ",
        "(the model's own scale, less affected by the ceiling) the values ",
        "are: ", paste(sprintf("%s %s r = %s", lo$term, lo$coefficient,
                               formatC(lo$r, format = "f", digits = 3)),
                       collapse = "; "), "."))
    }
  }
  vc <- do.call(rbind, lapply(names(groups), function(g) {
    S <- groups[[g]]$S
    data.frame(group = g, term = colnames(S), variance = diag(S),
               sd = sqrt(diag(S)), n_levels = nlevels(groups[[g]]$f),
               stringsAsFactors = FALSE)
  }))
  vc <- rbind(vc, data.frame(group = "(trial noise)", term = if (m$family ==
           "gaussian") "residual" else "pi^2/3 (latent)", variance = m$sig2,
           sd = sqrt(m$sig2), n_levels = n))
  cors <- unlist(lapply(names(groups), function(g) {
    S <- groups[[g]]$S; if (ncol(S) < 2L) return(NULL)
    R <- suppressWarnings(stats::cov2cor(S)); out <- character(0)
    for (a in 1:(ncol(S) - 1L)) for (b in (a + 1L):ncol(S)) if (is.finite(R[a, b]))
      out <- c(out, sprintf("%s: %s with %s r = %.2f", g, colnames(S)[a],
                            colnames(S)[b], R[a, b]))
    out }))
  ## ---- safeguard power planning -------------------------------------------
  plan_tab <- NULL; plan_skipped <- character(0)
  if (isTRUE(plan) && !.inner && !isFALSE(ci)) {
    cl <- if (isTRUE(ci)) 0.95 else ci
    cand <- list()
    boot0 <- ci_method == "boot"            # percentile intervals: no df
    ppx <- function(p, inf) c(e = p[["e"]], Wid = p[["Wid"]], Tid = p[["Tid"]],
      ItW = p[["ItW"]], ItT = p[["ItT"]], K3 = p[["K3"]], K4 = p[["K4"]],
      K100 = p[["K100"]], N = p[["N"]], M = p[["M"]],
      k = (p[["trials_min"]] + p[["trials_max"]]) / 2,
      gate = as.numeric(isTRUE(inf$flags$gate)))
    ints <- character(0)
    for (t in names(info)) {
      inf <- info[[t]]; p <- parts[[t]]
      if (is.null(p) || length(inf$cols) != 1L) next
      typ <- if (inf$n_cells == 2L) "main" else if (inf$n_cells == 4L &&
               length(toks[[t]]) == 2L) "interaction" else next
      mixed <- isTRUE(inf$flags$mixed)
      kind <- if (isTRUE(inf$flags$between)) "between" else "within"
      row <- es[es$term == t & es$coefficient == if (kind == "within") "C4" else "C3", ]
      if (boot0) row$ci_df <- Inf
      lab <- if (typ == "main" && !is.na(inf$hi)) paste0(t, ": ", inf$hi, " - ", inf$lo)
             else if (typ == "interaction") paste0("interaction ",
               paste(toks[[t]], collapse = " x ")) else t
      cand[[length(cand) + 1L]] <- list(label = lab, type = typ, kind = kind, row = row,
        pp = ppx(p, inf), p = row$p[1], term = t, mixed = mixed)
      if (typ == "interaction") ints <- c(ints, t)
    }
    if (!is.null(ct)) for (k in seq_along(pl)) {
      pr <- pl[[k]]$pr
      kind <- if (identical(pr$ptype, "between")) "between" else "within"
      row <- ct[(k - 1L) * 3L + if (kind == "within") 2L else 1L, ]
      row$coefficient <- if (kind == "within") "C4" else "C3"
      if (boot0) row$ci_df <- Inf
      cand[[length(cand) + 1L]] <- list(label = pl[[k]]$label,
        type = if (length(toks[[pl[[k]]$source]]) == 1L) "pairwise" else "contrast",
        kind = kind, row = row, pp = pr$parts, p = row$p, term = pl[[k]]$source)
    }
    one <- function(cd, e_cap = NULL) .es2_plan_one(cd, cl, plan_conf, sesoi, alpha,
      plan_power, plan_trials, plan_items, plan_new_levels, e_cap)
    rows_ <- vector("list", length(cand))
    for (i in seq_along(cand)) if (cand[[i]]$type != "interaction") rows_[[i]] <- one(cand[[i]])
    ## interactions: pattern of the simple effects, and the cap that follows
    ## from the rule that, unless the effect reverses, an interaction cannot be
    ## larger than when the effect is present in one condition only
    ## (difference of simple effects <= 2 x main effect, safeguard values)
    for (i in seq_along(cand)) if (cand[[i]]$type == "interaction") {
      cd <- cand[[i]]; tk <- toks[[cd$term]]
      pats <- character(0); caps <- numeric(0); shorts <- character(0)
      for (A in tk) {
        B <- setdiff(tk, A)
        sel <- vapply(pl, function(z) z$source == cd$term &&
                      startsWith(z$label, paste0(A, ": ")), logical(1))
        if (sum(sel) != 2L) next
        est <- vapply(pl[sel], function(z) z$pr$est, numeric(1))
        at <- sub(".* at .* = ", "", vapply(pl[sel], function(z) z$label, ""))
        mi <- which(vapply(cand, function(z) z$type == "main" && z$term == A, logical(1)))
        if (!length(mi) || is.null(rows_[[mi]])) next
        mr <- rows_[[mi]]
        big <- which.max(abs(est)); sm <- 3L - big
        if (sign(est[1]) != sign(est[2]) && min(abs(est)) > 0.1 * max(abs(est))) {
          shorts <- c(shorts, paste0(A, ": reverses direction"))
          pats <- c(pats, paste0("the effect of ", A, " reversed direction (",
            .es2_fr(est[big], 3), " at ", B, " = ", at[big], ", ", .es2_fr(est[sm], 3),
            " at ", B, " = ", at[sm], ")"))
        } else {
          ratio <- abs(est[sm]) / abs(est[big])
          shorts <- c(shorts, if (ratio < 0.1) paste0(A, ": nearly absent at ", B, " = ", at[sm])
            else paste0(A, ": ", round(100 * ratio), "% as large at ", B, " = ", at[sm]))
          pats <- c(pats, if (ratio < 0.1) paste0("the effect of ", A, " was nearly absent at ",
              B, " = ", at[sm], " (", round(100 * ratio), "% of that at ", B, " = ", at[big], ")")
            else paste0("the effect of ", A, " at ", B, " = ", at[sm], " was ",
              round(100 * ratio), "% of that at ", B, " = ", at[big]))
          c_obs <- abs(est[1] - est[2]); d_obs <- abs(mean(est))
          if (c_obs > 0 && is.finite(mr$e_used) && mr$e_obs > 0) {
            d_s <- d_obs * sqrt(mr$e_used / mr$e_obs)
            ## e of the interaction is proportional to c^2
            caps <- c(caps, cd$pp[["e"]] * (2 * d_s / c_obs)^2)
          }
        }
      }
      cd$pattern <- paste(pats, collapse = "; ")
      rows_[[i]] <- one(cd, if (length(caps)) min(caps) else NULL)
      rows_[[i]]$pattern_short <- paste(shorts, collapse = "; ")
      if (!length(caps) && length(pats))
        rows_[[i]]$note <- paste0(c(if (nzchar(rows_[[i]]$note)) rows_[[i]]$note,
          "cross-over: no upper limit from the main effects"), collapse = "; ")
    }
    plan_tab <- do.call(rbind, rows_)
    if (!is.null(plan_tab)) {
      plan_skipped <- unique(plan_tab$effect[!is.finite(plan_tab$r) &
                                             plan_tab$type %in% c("main", "interaction")])
      plan_tab <- plan_tab[is.finite(plan_tab$r), , drop = FALSE]
      rownames(plan_tab) <- NULL; if (!nrow(plan_tab)) plan_tab <- NULL }
  }
  data_name <- tryCatch({
    dn <- if (inherits(fit, "merMod")) stats::getCall(fit)$data else fit$call$data
    if (is.null(dn)) NA_character_ else paste(deparse(dn), collapse = "")
  }, error = function(e) NA_character_)
  res <- structure(list(family = m$family, scale = if (m$family == "binomial")
                          scale else NA, id = id, items = items,
                        version = "Version 2.3", info = info, vc = vc,
                        data_file = if (is.null(data_file)) NA_character_ else data_file,
                        data_name = data_name, created = format(Sys.time(), "%Y-%m-%d %H:%M"),
                        re_cor = cors, n_obs = n,
                        n_participants = nlevels(groups[[id]]$f),
                        n_items = vapply(items, function(g)
                          nlevels(groups[[g]]$f), numeric(1)),
                        ci_method = if (isFALSE(ci)) "none" else ci_method,
                        ci_level = if (isTRUE(ci)) 0.95 else ci,
                        nsim = if (ci_method == "boot") nsim else NA,
                        mean_accuracy = if (m$family == "binomial")
                          mean(m$fitted_p) else NA,
                        call = m$call, marginal_R2 = r2_marg,
                        effect_sizes = es, contrasts = ct, parts = parts, notes = notes,
                        caveats = caveats, plan = plan_tab, plan_skipped = plan_skipped,
                        plan_settings = list(conf = plan_conf, sesoi = sesoi,
                          alpha = alpha, power = plan_power, new_levels = plan_new_levels)),
                   class = "lme_eff_sizes")
  if (!quiet) print(res, digits = digits)
  if (!isFALSE(html) && !is.null(html)) {
    stem <- if (isTRUE(html)) "lme_eff_sizes" else sub("\\.html?$", "", html)
    f1 <- paste0(stem, "_report.html"); f2 <- paste0(stem, "_expert.html")
    lme_eff_sizes_report(res, f1, digits = digits)
    lme_eff_sizes_expert(res, f2, digits = digits)
    res$html_files <- c(report = f1, expert = f2)
    if (!quiet) message("HTML reports written to: ", f1, " and ", f2)
    if (isTRUE(open) && interactive()) utils::browseURL(normalizePath(f1))
  }
  invisible(res)
}

.es2_zero_txt <- "slope variance 0: probably too high"
.es2_leak_txt <- "not given: empty cells, other factors not balanced (see note)"
.es2_lab <- c(C1 = "trial level, total", C2 = "trial level, within",
              C3 = "cell means, with participants' level", C4 = "cell means, within",
              C4_100 = "C4 at 100 trials per condition")

print.lme_eff_sizes <- function(x, digits = 3, ...) {
  f <- function(v) formatC(v, format = "f", digits = digits)
  cat(paste0("lme_eff_sizes (", x$version, ")"), "- family:", x$family,
      if (!is.na(x$scale)) paste0("(", x$scale, " scale)") else "",
      "- participants:", x$id,
      if (length(x$items)) paste0("- items: ", paste(x$items, collapse = ", "))
      else "", "\n")
  if (nzchar(x$call)) cat("Model:", x$call, "\n")
  cat("Marginal R^2 of the fixed part (benchmark):", f(x$marginal_R2), "\n")
  for (t in unique(x$effect_sizes$term)) {
    s <- x$effect_sizes[x$effect_sizes$term == t, ]
    cat("\n", t, "\n", sep = "")
    tab <- data.frame(coefficient = s$coefficient,
                      `what it is` = .es2_lab[s$coefficient],
                      r = round(s$r, digits), `CI low` = round(s$ci_low, digits),
                      `CI high` = round(s$ci_high, digits),
                      R2 = round(s$R2, digits), check.names = FALSE)
    if (all(is.na(s$r)) && any(is.finite(s$ci_low)))
      names(tab)[4:5] <- c("R2 CI low", "R2 CI high")
    if (!is.null(s$r_adj)) if (all(is.na(s$r))) tab$R2_adj <- round(s$R2_adj, digits) else
      tab$r_adj <- round(s$r_adj, digits)
    if (any(nzchar(s$flag))) tab$flag <- s$flag
    if (any(!is.na(s$d))) {
      tab$d <- round(s$d, digits)
      tab[["d as"]] <- ifelse(is.na(s$d_as), "", s$d_as)
    }
    print(tab, row.names = FALSE)
    p <- x$parts[[t]]
    if (!is.null(p) && !is.finite(p["reliability"]) &&
        any(grepl("^The model has no by-.*C4 and C4_100 assume", x$notes[[t]])))
      cat("  reliability of the participants' effects: not estimable (no participant slope)\n")
    if (!is.null(p) && is.finite(p["reliability"]))
      cat("  reliability of the participants' effects:", f(p["reliability"]),
          if (is.finite(p["reliability100"]))
            paste0("(at 100 trials per condition: ", f(p["reliability100"]), ")")
          else "", "\n")
    for (nn in x$notes[[t]]) cat("  WARNING:", nn, "\n")
  }
  if (!is.null(x$contrasts)) {
    cat("\nSimple effects and pairwise contrasts (C3 / C4 / C4_100):\n")
    ct <- x$contrasts
    for (src in unique(ct$source)) {
      s <- ct[ct$source == src, ]
      cat("\n", src, "\n", sep = "")
      tab <- data.frame(contrast = s$contrast, coefficient = s$coefficient,
                        r = round(s$r, digits), `CI low` = round(s$ci_low, digits),
                        `CI high` = round(s$ci_high, digits),
                        d = round(s$d, digits),
                        `d as` = ifelse(is.na(s$d_as), "", s$d_as),
                        note = s$note, check.names = FALSE)
      if (any(nzchar(s$flag))) tab$flag <- s$flag
      tab$contrast[duplicated(tab$contrast)] <- ""
      if (all(!nzchar(tab$note))) tab$note <- NULL
      print(tab, row.names = FALSE)
    }
  }
  cat("\nCaveats:\n")
  for (cv in x$caveats) cat(" -", cv, "\n")
  invisible(x)
}


## =============================================================================
## Reports: one for users (plain language, forest plot, text to paste into
## a results section) and one for experts / AI assistants (everything).
## =============================================================================

## APA-style numbers: r without leading zero, d with it
.es2_fr <- function(v, k = 2) ifelse(is.na(v), "NA",
  sub("^(-?)0\\.", "\\1.", formatC(v, format = "f", digits = k)))
.es2_fd <- function(v, k = 2) ifelse(is.na(v), "NA", formatC(v, format = "f", digits = k))
.es2_esc <- function(s) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", s)))
.es2_ci <- function(lo, hi) ifelse(is.na(lo), "", paste0("[", .es2_fr(lo), ", ", .es2_fr(hi), "]"))

## minimal JSON writer (base R; no package needed)
.es2_json <- function(x) {
  q <- function(s) paste0("\"", gsub("\n", "\\\\n", gsub("\"", "\\\\\"",
                                                         gsub("\\\\", "\\\\\\\\", s))), "\"")
  sc <- function(v) {
    if (length(v) == 0L) return("[]")
    if (is.logical(v)) out <- ifelse(is.na(v), "null", ifelse(v, "true", "false"))
    else if (is.numeric(v)) out <- ifelse(is.finite(v), format(v, digits = 8,
                                                              scientific = FALSE, trim = TRUE), "null")
    else out <- ifelse(is.na(v), "null", q(as.character(v)))
    if (length(out) == 1L && is.null(names(v))) out else
      if (!is.null(names(v)) && all(nzchar(names(v))))
        paste0("{", paste0(q(names(v)), ":", out, collapse = ","), "}")
      else paste0("[", paste(out, collapse = ","), "]")
  }
  if (is.data.frame(x)) {
    if (!nrow(x)) return("[]")
    return(paste0("[", paste(vapply(seq_len(nrow(x)), function(i)
      .es2_json(lapply(as.list(x[i, , drop = FALSE]), function(z) z[[1]])),
      character(1)), collapse = ","), "]"))
  }
  if (is.list(x)) {
    ## Empty named lists are JSON objects, not arrays. In particular, models
    ## without item factors must produce a valid empty n_items object.
    if (length(x) == 0L) return(if (is.null(names(x))) "[]" else "{}")
    if (!is.null(names(x)) && all(nzchar(names(x))))
      return(paste0("{", paste0(q(names(x)), ":", vapply(x, .es2_json, character(1)),
                                collapse = ","), "}"))
    return(paste0("[", paste(vapply(x, .es2_json, character(1)), collapse = ","), "]"))
  }
  if (is.null(x)) return("null")
  sc(x)
}

## forest plot as inline SVG. rows: data.frame(section, label, coefficient,
## r, lo, hi); one row per coefficient
.es2_fp <- function(p) ifelse(is.na(p), "", ifelse(p < .001, "p < .001",
  paste0("p = ", sub("^0\\.", ".", formatC(p, format = "f", digits = 3)))))
.es2_sig <- function(p, alpha = .05) is.finite(p) & p < alpha

## forest plot as inline SVG (values are in the table next to it).
## rows: data.frame(section, label, coefficient, r, lo, hi, p)
## why C4 / C4_100 are absent (shown in the table instead of a value)
.es2_btw_txt <- "not defined: between-participants variable"
.es2_slp_txt <- "not given: random slope missing (see Please note)"
.es2_btw <- function(rows) {
  w <- if (is.null(rows$why)) rep("", nrow(rows)) else rows$why
  ifelse(rows$coefficient %in% c("C4", "C4_100") & !is.finite(rows$R2) &
         !is.na(w), w, "")
}

.es2_forest <- function(rows) {
  rows <- rows[!is.na(rows$coefficient), , drop = FALSE]
  gone <- character(0)
  for (cf in unique(rows$coefficient))
    if (all(!is.finite(rows$r[rows$coefficient == cf]) &
            !is.finite(rows$R2[rows$coefficient == cf]))) gone <- c(gone, cf)
  rows <- rows[!(rows$coefficient %in% gone), , drop = FALSE]
  if (!nrow(rows)) return("")
  btw <- .es2_btw(rows)
  col <- c(C3 = "#2b6cb0", C4 = "#c05621", C4_100 = "#718096")
  vals <- c(rows$r, rows$lo, rows$hi, 0); vals <- vals[is.finite(vals)]
  step <- if (max(vals) - min(vals) > 0.9) 0.2 else 0.1
  xmin <- max(-1, floor(min(vals) / step - 1e-9) * step)
  xmax <- min(1, ceiling(max(vals) / step + 1e-9) * step)
  if (xmax - xmin < 0.2) { xmin <- max(-1, xmin - step); xmax <- min(1, xmax + step) }
  W <- 600; x0 <- 250; x1 <- 585; rh <- 21
  X <- function(v) x0 + (v - xmin) / (xmax - xmin) * (x1 - x0)
  y <- 46; items <- character(0)
  for (s in unique(rows$section)) {
    rs <- rows[rows$section == s, , drop = FALSE]
    items <- c(items, sprintf("<text x='4' y='%d' class='sec'>%s</text>", y + 4, .es2_esc(s)))
    y <- y + rh
    for (lb in unique(rs$label)) {
      rl <- rs[rs$label == lb, , drop = FALSE]
      items <- c(items, sprintf("<text x='12' y='%d' class='lab'>%s</text>",
                                y + 4 + (nrow(rl) - 1) * 7, .es2_esc(lb)))
      for (k in seq_len(nrow(rl))) {
        cc <- col[[rl$coefficient[k]]]; yy <- y + (k - 1) * 14
        sg <- .es2_sig(rl$p[k])
        if (is.finite(rl$r[k])) {
          if (is.finite(rl$lo[k]))
            items <- c(items, sprintf(paste0("<line x1='%.1f' x2='%.1f' y1='%d' y2='%d' ",
              "stroke='%s' stroke-width='2'/>"), X(rl$lo[k]), X(rl$hi[k]), yy, yy, cc))
          items <- c(items, sprintf(paste0("<circle cx='%.1f' cy='%d' r='4.5' fill='%s' ",
            "stroke='%s' stroke-width='1.6'><title>%s: r = %s %s %s</title></circle>"),
            X(rl$r[k]), yy, if (sg) cc else "white", cc, rl$coefficient[k],
            .es2_fr(rl$r[k]), .es2_ci(rl$lo[k], rl$hi[k]), .es2_fp(rl$p[k])))
        } else items <- c(items, sprintf("<text x='%d' y='%d' class='na'>%s</text>",
                                         x0 + 4, yy + 4, if (is.finite(rl$R2[k]))
          paste0(rl$coefficient[k], ": R\u00b2 = ", .es2_fr(rl$R2[k], 3),
                 " (several levels: no direction)")
          else if (nzchar(btw[rows$section == s & rows$label == lb][k]))
            paste0(rl$coefficient[k], ": ", btw[rows$section == s & rows$label == lb][k])
          else paste(rl$coefficient[k], "not available")))
      }
      y <- y + max(1, nrow(rl)) * 14 + 8
    }
  }
  H <- y + 34
  ticks <- seq(xmin, xmax + 1e-9, by = step)
  grid <- paste(vapply(ticks, function(tk) sprintf(paste0(
    "<line x1='%.1f' x2='%.1f' y1='34' y2='%d' class='%s'/>",
    "<text x='%.1f' y='%d' class='tick' text-anchor='middle'>%s</text>"),
    X(tk), X(tk), H - 26, if (abs(tk) < 1e-9) "zero" else "grid", X(tk), H - 10,
    .es2_fr(tk, 1)), character(1)), collapse = "")
  col <- col[setdiff(names(col), gone)]
  legend <- paste0(paste(vapply(seq_along(col), function(i) sprintf(paste0(
    "<circle cx='%d' cy='16' r='4.5' fill='%s'/><text x='%d' y='20' class='lab'>%s</text>"),
    x0 + (i - 1) * 85, col[i], x0 + 9 + (i - 1) * 85, names(col)[i]), character(1)),
    collapse = ""), sprintf(paste0("<circle cx='%d' cy='16' r='4.5' fill='white' stroke='#555' ",
    "stroke-width='1.6'/><text x='%d' y='20' class='lab'>not significant</text>"),
    x0 + length(col) * 85, x0 + length(col) * 85 + 9))
  paste0("<svg viewBox='0 0 ", W, " ", H, "' width='100%' xmlns='http://www.w3.org/2000/svg' role='img'>",
         "<style>.sec{font:600 13px sans-serif;fill:#222}.lab{font:12px sans-serif;fill:#333}",
         ".tick{font:11px sans-serif;fill:#666}.na{font:italic 11px sans-serif;fill:#999}",
         ".grid{stroke:#e5e5e5}.zero{stroke:#999;stroke-dasharray:3 3}</style>",
         legend, grid, paste(items, collapse = ""),
         sprintf("<text x='%d' y='%d' class='tick' text-anchor='middle'>r</text>",
                 (x0 + x1) %/% 2, H), "</svg>",
         if (length(gone)) paste0("<p class='small'>Not shown: ", paste(gone, collapse = ", "),
           " (not available for these effects; the reason is under <em>Please note</em>).</p>") else "")
}

## the same rows as a table (values easy to copy)
.es2_valtab <- function(rows) {
  rows <- rows[!is.na(rows$coefficient), , drop = FALSE]
  btw <- .es2_btw(rows)
  ## drop a coefficient that has no value anywhere, unless the table has to
  ## say why it is missing
  for (cf in unique(rows$coefficient)) {
    k <- rows$coefficient == cf
    if (all(!is.finite(rows$r[k]) & !is.finite(rows$R2[k])) && !any(nzchar(btw[k]))) {
      rows <- rows[!k, , drop = FALSE]; btw <- btw[!k]
    }
  }
  if (!nrow(rows)) return("")
  out <- character(0); sec_prev <- ""
  for (i in seq_len(nrow(rows))) {
    if (rows$section[i] != sec_prev) {
      out <- c(out, sprintf("<tr><td colspan='6' class='sec'>%s</td></tr>", .es2_esc(rows$section[i])))
      sec_prev <- rows$section[i]
    }
    first <- i == 1L || rows$label[i] != rows$label[i - 1L] || rows$section[i] != rows$section[i - 1L]
    nspan <- 1L
    if (first) while (i + nspan <= nrow(rows) && rows$label[i + nspan] == rows$label[i] &&
                      rows$section[i + nspan] == rows$section[i]) nspan <- nspan + 1L
    span <- if (nspan > 1L) sprintf(" rowspan='%d' class='span'", nspan) else " class='span'"
    pcell <- if (first) paste0("<td", sub("class='span'", "class='n span'", span), ">",
      gsub(" ", "", sub("^p ", "", sub("^p = ", "", .es2_fp(rows$p[i])))), "</td>") else ""
    out <- c(out, paste0("<tr", if (!.es2_sig(rows$p[i])) " class='ns'" else "", ">",
      if (first) paste0("<td", span, ">", .es2_esc(rows$label[i]), "</td>") else "",
      "<td>", rows$coefficient[i], "</td>",
      if (nzchar(btw[i])) paste0("<td colspan='3' class='small'><em>", btw[i],
                         "</em></td>", pcell, "</tr>") else paste0(
      "<td class='n'>", if (is.finite(rows$r[i])) .es2_fr(rows$r[i]) else
        if (is.finite(rows$R2[i])) paste0("R\u00b2 ", .es2_fr(rows$R2[i], 3)) else "&ndash;",
      "</td><td class='n'>", .es2_ci(rows$lo[i], rows$hi[i]),
      if (isTRUE(rows$wr[i] > 1.25) && is.finite(rows$lo[i])) "<sup>*</sup>" else "",
      "</td><td class='n'>",
      if (is.finite(rows$d[i])) paste0(.es2_fd(rows$d[i]), " <span class='small'>",
        rows$d_as[i], "</span>") else "", "</td>", pcell, "</tr>")))
  }
  star <- any(rows$wr > 1.25 & is.finite(rows$lo), na.rm = TRUE)
  grey <- any(!.es2_sig(rows$p))
  paste0("<table class='vals'><tr><th>effect</th><th></th><th>r</th><th>95% CI</th>",
         "<th>d</th><th>p</th></tr>", paste(out, collapse = ""), "</table>",
         if (grey) "<p class='small'>Grey rows: not significant (p &ge; .05).</p>" else "",
         if (star) paste0("<p class='small'><sup>*</sup> Approximate interval: the ",
           "uncertainty of the variance components widens it by more than 25%, so the ",
           "approximation matters more for this interval.</p>") else "")
}

## rows of one main term (C3, C4, C4_100)
.es2_rows <- function(es, term, section, label, inf = NULL) {
  s <- es[es$term == term & es$coefficient %in% c("C3", "C4", "C4_100"), ]
  fl <- if (is.null(inf)) list() else inf$flags
  why <- if (isTRUE(fl$between)) .es2_btw_txt else
    if ((isTRUE(fl$p_missing) && !isTRUE(fl$p_moments)) || isTRUE(fl$i_missing))
      .es2_slp_txt else ""
  data.frame(section = section, label = label, coefficient = s$coefficient,
             r = s$r, lo = s$ci_low, hi = s$ci_high, d = s$d, d_as = s$d_as,
             p = s$p, R2 = s$R2, why = why,
             wr = if (is.null(s$wald_ratio)) NA_real_ else s$wald_ratio,
             stringsAsFactors = FALSE)
}
## rows of contrasts
.es2_crows <- function(ct, section, label) {
  key <- paste(ct$source, ct$contrast)
  c3ok <- tapply(ct$coefficient == "C3" & is.finite(ct$R2), key, any)[key]
  c4na <- tapply(ct$coefficient == "C4" & !is.finite(ct$R2), key, any)[key]
  why <- ifelse(grepl("C4 and C4_100 not given", ct$note, fixed = TRUE), .es2_slp_txt,
         ifelse(c3ok & c4na, .es2_btw_txt, ""))
  data.frame(section = section, label = label,
  coefficient = ct$coefficient, r = ct$r, lo = ct$ci_low, hi = ct$ci_high, d = ct$d,
  d_as = ct$d_as, p = ct$p, R2 = ct$R2, why = why,
  wr = if (is.null(ct$wald_ratio)) NA_real_ else ct$wald_ratio,
  stringsAsFactors = FALSE)
}

## order: significant first (largest |C3| first), then the others
.es2_order <- function(p, size) order(!.es2_sig(p), -abs(ifelse(is.finite(size), size, 0)))

.es2_termdesc <- function(x, t) {
  inf <- x$info[[t]]
  if (!is.null(inf) && !is.na(inf$hi))
    return(paste0("the effect of ", t, " (", inf$hi, " minus ", inf$lo, ")"))
  if (grepl(":", t, fixed = TRUE)) return(paste0("the interaction ", gsub(":", " x ", t, fixed = TRUE)))
  paste0("the effect of ", t)
}
.es2_cap <- function(s) paste0(toupper(substring(s, 1, 1)), substring(s, 2))
.es2_scale_word <- function(x) switch(x$family,
  gaussian = "in the units of the dependent variable",
  binomial = if (identical(x$scale, "probability")) "in proportion correct" else "in log-odds",
  clmm = "on the latent (log-odds) scale", "")

## long description of a (significant) term
.es2_long <- function(x, t) {
  es <- x$effect_sizes; s <- es[es$term == t, ]; get <- function(cf) s[s$coefficient == cf, ]
  c3 <- get("C3"); c4 <- get("C4"); c100 <- get("C4_100"); inf <- x$info[[t]]; p <- x$parts[[t]]
  dd <- function(row) if (!is.na(row$d)) paste0(", ", row$d_as, " = ", .es2_fd(row$d)) else ""
  it <- length(x$items) > 0
  head <- .es2_cap(.es2_termdesc(x, t))
  if (!is.na(inf$diff)) head <- paste0(head, ", a difference of ",
    formatC(inf$diff, format = "fg", digits = 3), " ", .es2_scale_word(x), ",")
  head <- paste0(head, " was significant (", .es2_fp(c3$p), ").")
  if (is.na(c3$r)) {
    txt <- paste0(head, " It had R² = ", .es2_fr(c3$R2, 3), " relative to the variability of ",
                  "the condition means (C3)")
    ci2 <- function(w) if (is.finite(w$ci_low)) paste0(", ", round(100 * x$ci_level), "% CI [",
      .es2_fr(w$ci_low, 3), ", ", .es2_fr(w$ci_high, 3), "]") else ""
    txt <- paste0(txt, ci2(c3))
    if (!is.na(c4$R2)) txt <- paste0(txt, " and R² = ", .es2_fr(c4$R2, 3),
                                     " relative to the participants' variation in the effect (C4",
                                     ci2(c4), ")")
    return(paste0(txt, "."))
  }
  txt <- paste0(head, " Relative to the variability of the participants'", if (it) " and items'" else "",
    " condition means it was r = ", .es2_fr(c3$r), ", ", round(100 * x$ci_level), "% CI ",
    .es2_ci(c3$ci_low, c3$ci_high), dd(c3), " (C3)")
  if (!is.na(c4$R2)) {
    tr <- if (abs(p[["trials_min"]] - p[["trials_max"]]) < 0.5)
      formatC(p[["trials_min"]], format = "f", digits = 0) else
      paste0(formatC(p[["trials_min"]], format = "f", digits = 0), "–",
             formatC(p[["trials_max"]], format = "f", digits = 0))
    txt <- paste0(txt, "; relative to how much participants", if (it) " and items" else "",
      " differed in the effect it was r = ", .es2_fr(c4$r), " ", .es2_ci(c4$ci_low, c4$ci_high),
      dd(c4), " (C4), with on average ", tr, " trials per condition and participant")
    if (!is.na(c100$R2))
      txt <- paste0(txt, "; at a standard of 100 trials per condition, C4_100 = ",
                    .es2_fr(c100$r), " ", .es2_ci(c100$ci_low, c100$ci_high), dd(c100))
    if (is.finite(p[["reliability"]]))
      txt <- paste0(txt, " (reliability of the difference scores ", .es2_fr(p[["reliability"]]),
        if (is.finite(p[["reliability100"]])) paste0("; ", .es2_fr(p[["reliability100"]]),
          " with 100 trials per condition") else "", ")")
  }
  paste0(txt, ".")
}
## short description (non-significant term)
.es2_short <- function(x, t) {
  es <- x$effect_sizes; s <- es[es$term == t, ]
  c3 <- s[s$coefficient == "C3", ]; c4 <- s[s$coefficient == "C4", ]
  v <- if (!is.na(c3$r)) paste0("r = ", .es2_fr(c3$r), " ", .es2_ci(c3$ci_low, c3$ci_high), " (C3)")
       else paste0("R² = ", .es2_fr(c3$R2, 3), " (C3)")
  if (!is.na(c4$r) && !isTRUE(x$info[[t]]$flags$between))
    v <- paste0(v, ", ", .es2_fr(c4$r), " ", .es2_ci(c4$ci_low, c4$ci_high), " (C4)")
  paste0(.es2_termdesc(x, t), " (", v, ", ", .es2_fp(c3$p), ")")
}
## contrasts (simple effects or pairwise) of one source term, ordered
.es2_contrast_text <- function(x, t, intro) {
  ct <- x$contrasts; if (is.null(ct)) return("")
  s <- ct[ct$source == t, ]; if (!nrow(s)) return("")
  use <- if (any(s$coefficient == "C4" & !is.na(s$r))) "C4" else "C3"
  s <- s[s$coefficient == use, ]
  tg <- sub(":.*", "", s$contrast)
  andl <- function(v, w = "and") if (length(v) < 2L) v else
    paste0(paste(v[-length(v)], collapse = ", "), " ", w, " ", v[length(v)])
  one <- function(ss) {
    lab <- sub("^[^:]*: ", "", ss$contrast)
    where <- ifelse(grepl(" at ", lab), sub("^.* at ", "", lab), lab)
    what <- sub(" at .*$", "", lab[1])
    val <- paste0(where, " (r = ", .es2_fr(ss$r), " ", .es2_ci(ss$ci_low, ss$ci_high), ", ",
                  .es2_fp(ss$p), ")")
    sg <- .es2_sig(ss$p); o <- order(!sg, -abs(ss$r)); val <- val[o]; sg <- sg[o]
    paste0(if (any(grepl(" at ", lab))) paste0("The ", sub(":.*", "", ss$contrast[1]),
                                              " effect (", what, ")") else "The comparison",
      if (any(sg)) paste0(" was significant ", if (any(grepl(" at ", lab))) "at " else "for ",
                          andl(val[sg])) else "",
      if (any(sg) && any(!sg)) ", but not " else if (!any(sg)) " was not significant " else "",
      if (any(!sg)) paste0(if (any(grepl(" at ", lab))) "at " else "for ",
                           andl(val[!sg], "or")) else "", ".")
  }
  g <- unique(tg); anysig <- vapply(g, function(z) any(.es2_sig(s$p[tg == z])), logical(1))
  g <- g[order(!anysig)]
  paste0(intro, " (", use, "): ", paste(vapply(g, function(z) one(s[tg == z, ]), character(1)),
                                         collapse = " "))
}

## the full results text, ordered by importance
.es2_results <- function(x) {
  es <- x$effect_sizes; terms <- unique(es$term)
  info <- data.frame(term = terms, p = vapply(terms, function(t) es$p[es$term == t][1], numeric(1)),
    size = vapply(terms, function(t) { r <- es$R2[es$term == t & es$coefficient == "C3"]
      if (length(r) && is.finite(r)) sqrt(r) else 0 }, numeric(1)),
    cov = vapply(terms, function(t) is.na(es$R2[es$term == t & es$coefficient == "C3"]),
                 logical(1)), stringsAsFactors = FALSE)
  info <- info[.es2_order(info$p, info$size), ]
  sig <- info$term[.es2_sig(info$p) & !info$cov]
  ns <- info$term[!.es2_sig(info$p) & !info$cov]
  par <- character(0)
  for (t in sig) {
    a <- .es2_long(x, t)
    if (grepl(":", t, fixed = TRUE)) a <- paste(a, .es2_contrast_text(x, t, "Simple effects"))
    else if (!is.null(x$contrasts) && any(x$contrasts$source == t))
      a <- paste(a, .es2_contrast_text(x, t, "Pairwise comparisons"))
    par <- c(par, a)
  }
  if (length(ns)) {
    d <- vapply(ns, function(t) .es2_short(x, t), character(1))
    par <- c(par, paste0(if (length(sig)) "In contrast, " else "",
      if (length(d) == 1L) d else paste0(paste(d[-length(d)], collapse = ", "), " and ", d[length(d)]),
      if (length(d) == 1L) " was" else " were", " not significant",
      if (any(grepl(":", ns, fixed = TRUE))) " (simple effects of non-significant interactions are in the table)" else "",
      "."))
  }
  par[1] <- .es2_cap(par[1])
  for (i in seq_along(par)) par[i] <- .es2_cap(par[i])
  par
}
.es2_method_text <- function(x) {
  it <- if (length(x$items)) paste0(" and ", paste0(x$n_items, " ", x$items, collapse = ", ")) else ""
  ci <- switch(x$ci_method,
    wald = "approximate delta-method intervals that include the sampling uncertainty of the variance components",
    boot = paste0("percentile intervals from a parametric bootstrap with ", x$nsim, " refits"),
    none = "not computed")
  paste0("Standardized effect sizes were computed from the variance decomposition of the ",
         "mixed-effects model (lme_eff_sizes, ", x$version, ") fitted to ", x$n_obs,
         " observations from ", x$n_participants, " participants", it, ": ",
         x$call, ". C3 and C4 generalize over participants",
         if (length(x$items)) " and items" else "", "; confidence intervals are ", ci, ".")
}

## plain-language warnings
.es2_plain_warnings <- function(x) {
  w <- character(0)
  for (t in names(x$info)) {
    f <- x$info[[t]]$flags
    if (isTRUE(f$p_moments))
      w <- c(w, paste0(t, ": your model has no random slope for this effect over participants. ",
        "The program estimated from the data how much participants differ in the effect",
        if (isTRUE(f$p_zero)) " (the estimate is 0; with few trials per condition this estimate is imprecise)" else "",
        ". ", if (isTRUE(f$ci_wide)) paste0("The p value does not take these differences into account and is too ",
          "small; the confidence interval does, so it can include 0 although p < .05. Trust the interval more ",
          "than the p value. ") else "", "If you can, report a model that includes this slope."))
    else if (isTRUE(f$p_missing))
      w <- c(w, paste0(t, ": your model has no random slope for this effect over participants, ",
        "and how much participants differ in the effect could not be estimated from the data. ",
        "C4 and C4_100 are therefore not given: they would have to assume that all participants ",
        "show the same effect, and would be too high if they do not. Refit the model with this slope."))
    if (isTRUE(f$w_zero))
      w <- c(w, paste0(t, ": the variation of the participants in this effect was estimated as 0. ",
        "C4 and C4_100 then hold trial noise only and are probably too high; rely on C3."))
    if (isTRUE(f$leak))
      w <- c(w, paste0(t, ": some combinations of the conditions do not occur in the data, and the ",
        "other variables are not balanced over the levels of this one. The effect size would contain ",
        "their effects and is not given (NA). Be careful with the p value too; if possible, fit a model ",
        "without the terms that cannot be estimated."))
    if (isTRUE(f$i_missing))
      w <- c(w, paste0(t, ": your model has no random slope for this effect over items, ",
        "and how much items differ in the effect could not be estimated from the data. ",
        "C4 and C4_100 are therefore not given. Refit the model with this slope."))
  }
  ## why C4 / C4_100 are missing, in plain words
  es <- x$effect_sizes
  gate_t <- character(0); betw <- character(0)
  for (t in names(x$info)) {
    f <- x$info[[t]]$flags; p <- x$parts[[t]]
    c4 <- es$R2[es$term == t & es$coefficient == "C4"]
    c100 <- es$R2[es$term == t & es$coefficient == "C4_100"]
    if (isTRUE(f$between)) betw <- c(betw, t)
    else if (length(c4) && is.finite(c4) && !is.finite(c100) && !isTRUE(f$gate))
      gate_t <- c(gate_t, sprintf("%s (smallest condition: %s observations; on average %s per participant)",
        t, format(round(p[["cell_min"]])), formatC(p[["trials_min"]], format = "f", digits = 1)))
  }
  if (length(gate_t))
    w <- c(w, paste0("C4_100 was not calculated for ", paste(gate_t, collapse = "; "),
      ". C4_100 extrapolates to 100 trials per condition, which is only reliable from a ",
      "large enough data set: at least 1,600 observations per condition and on average at ",
      "least 20 per participant per condition. C4 itself, which describes your design, is ",
      "not affected. The same applies to the simple effects and comparisons without C4_100."))
  if (length(betw))
    w <- c(w, paste0(paste(betw, collapse = ", "), if (length(betw) == 1L) " is a" else " are",
      " between-participants effect", if (length(betw) > 1L) "s" else "",
      ": each participant is in one group only, so there is no C4 or C4_100; C3 is the ",
      "effect size to report (here the counterpart of Cohen's d for two independent groups, d_s)."))
  rc <- suppressWarnings(as.numeric(sub(".*r = ", "", x$re_cor)))
  if (any(abs(rc) >= 0.95, na.rm = TRUE))
    w <- c(w, paste0("Two random effects in your model correlate (almost) perfectly (",
      paste(x$re_cor[abs(rc) >= 0.95], collapse = "; "), "). This is a sign of a ",
      "'singular fit'. Check that the effect sizes hardly change when you refit the ",
      "model without that correlation, e.g. with (1 + x || participant)."))
  wr <- x$effect_sizes$wald_ratio
  if (x$ci_method == "wald" && any(wr > 1.25, na.rm = TRUE) && x$family != "clmm")
    w <- c(w, paste0("The confidence intervals are approximate. Before publishing, compute ",
      "bootstrap intervals as a check with lme_eff_sizes(fit, ci_method = \"boot\") (this refits the ",
      "model many times and can take a while)."))
  if (is.finite(x$mean_accuracy) && x$mean_accuracy > 0.95)
    w <- c(w, paste0("Accuracy is close to 100% (mean ", .es2_fr(x$mean_accuracy, 3),
      "), which compresses differences in proportions; the expert report gives the log-odds values."))
  unique(w)
}

.es2_css <- paste0(
  "body{font-family:-apple-system,Segoe UI,Helvetica,Arial,sans-serif;max-width:860px;",
  "margin:2em auto;padding:0 1em;color:#1f2933;line-height:1.5}",
  "h1{font-size:1.6em;margin-bottom:.2em}h2{margin-top:1.6em;border-bottom:1px solid #ddd;",
  "padding-bottom:.2em}table{border-collapse:collapse;margin:.6em 0;font-size:.93em}",
  "th,td{border:1px solid #ccc;padding:4px 9px;text-align:left}th{background:#f3f4f6}",
  "td.n{text-align:right;font-variant-numeric:tabular-nums}",
  ".cards{display:grid;grid-template-columns:repeat(3,1fr);gap:12px}",
  ".card{border:1px solid #d6dbe1;border-radius:8px;padding:10px 12px;background:#fafbfc}",
  ".card h3{margin:.1em 0 .3em;font-size:1.05em}.c3{border-top:4px solid #2b6cb0}",
  ".c4{border-top:4px solid #c05621}.c100{border-top:4px solid #718096}",
  ".paste{border:1px solid #9bb7d4;background:#f4f8fc;border-radius:6px;padding:10px 14px}",
  ".warn{border-left:4px solid #c05621;background:#fff7ed;padding:6px 12px;margin:.6em 0}",
  ".small{color:#555;font-size:.9em}code{font-size:.9em}",
  "button{font-size:.85em;margin:.3em 0;cursor:pointer}")


## ---- planning section of the user report ------------------------------------
.es2_Nfmt <- function(v) ifelse(is.na(v), "&ndash;", ifelse(v < 20,
  paste0(format(v), "<sup>*</sup>"), format(v, big.mark = ",")))
.es2_N2 <- function(z, stem, pw) {
  a <- z[[paste0(stem, pw[1])]]; b <- z[[paste0(stem, pw[2])]]
  if (is.na(a) && is.na(b)) return("&ndash;")
  paste0(.es2_Nfmt(a), " / ", .es2_Nfmt(b))
}
.es2_plan_rows <- function(x, types = c("main", "pairwise", "interaction")) {
  pt <- x$plan; if (is.null(pt) || !nrow(pt)) return(NULL)
  pt <- pt[pt$type %in% types, , drop = FALSE]; if (!nrow(pt)) return(NULL)
  pt[order(match(pt$type, c("main", "pairwise", "interaction", "contrast")), !.es2_sig(pt$p),
           -abs(pt$r)), ]
}
.es2_plan_notes <- function(z, ps) {
  c(if (isTRUE(z$floor_used)) paste0("safeguard below r = ", .es2_fr(ps$sesoi),
      "; the smallest effect of interest was used",
      if (!is.null(z$r_bound) && is.finite(z$r_bound)) paste0(" (the safeguard itself was ",
        .es2_fr(z$r_bound), "), so N is the number for any effect of that size, not for this one") else ""),
    if (isTRUE(z$capped)) paste0("capped: safeguard r was ", .es2_fr(z$r_safeguard)),
    if (isTRUE(z$dir0)) paste0("the 95% interval crosses zero: the direction of ",
      "the effect is not established; the numbers are planned for an effect of ",
      "the smallest size of interest in the observed direction"),
    if (nzchar(z$pattern_short)) paste0("observed pattern: ", z$pattern_short),
    if (nzchar(z$note)) z$note)
}
.es2_plan_html <- function(x) {
  pt <- .es2_plan_rows(x); if (is.null(pt)) return("")
  ps <- x$plan_settings; pw <- round(100 * ps$power)
  has100 <- any(!is.na(pt[[paste0("N100_", pw[1])]]))
  hasI <- any(pt$type == "interaction")
  m <- ps$new_levels
  head <- paste0("<tr><th>effect</th><th>observed r [95% CI]</th>",
    "<th>safeguard r</th><th>N for ", pw[1], "% / ", pw[2], "% power</th>",
    if (has100) "<th>same, 100 trials per condition</th>" else "",
    "<th>new factor, effect in one of ", m, " conditions: within / between participants (N for ",
    pw[1], "%)</th><th>note</th></tr>")
  rows <- vapply(seq_len(nrow(pt)), function(i) {
    z <- pt[i, ]
    nw <- z[[paste0("Nnew_within_", pw[1])]]; nb <- z[[paste0("Nnew_between_", pw[1])]]
    newc <- if (z$type == "interaction") "&ndash;" else
      paste0(.es2_Nfmt(nw), " / ", .es2_Nfmt(nb))
    paste0("<tr", if (!.es2_sig(z$p)) " class='ns'" else "", "><td>", .es2_esc(z$effect),
      " <span class='small'>(", z$coefficient, ")</span></td><td class='n'>",
      .es2_fr(z$r), " ", .es2_ci(z$ci_low, z$ci_high), "</td><td class='n'>",
      .es2_fr(z$r_used), if (isTRUE(z$capped)) "<sup>c</sup>" else "",
      if (isTRUE(z$floor_used)) "<sup>f</sup>" else "",
      if (isTRUE(z$dir0)) "<sup>d</sup>" else "",
      "</td><td class='n'>", .es2_N2(z, "N_", pw), "</td>",
      if (has100) paste0("<td class='n'>", .es2_N2(z, "N100_", pw), "</td>") else "",
      "<td class='n'>", newc, "</td><td class='small'>",
      .es2_esc(paste(.es2_plan_notes(z, ps), collapse = "; ")), "</td></tr>")
  }, character(1))
  paste0("<table class='vals plan'>", head, paste(rows, collapse = ""), "</table>",
    "<p class='small'>", if (any(!.es2_sig(pt$p))) "Greyed rows: not significant in this study. " else "",
    if (any(pt$floor_used %in% TRUE)) "<sup>f</sup> floor: the smallest effect of interest was used. " else "",
    if (any(pt$dir0 %in% TRUE)) "<sup>d</sup> the interval crosses zero: the direction of the effect is not established; the smallest effect of interest was used. " else "",
    if (any(pt$capped %in% TRUE)) "<sup>c</sup> capped (see below). " else "",
    "<sup>*</sup> Formally enough for this test, but a mixed-effects analysis needs ",
    "about 20 participants or more. Between-participants designs: total N over all groups.",
    if (any(is.finite(pt$items))) paste0(" The Ns assume the same number of items (",
      paste(unique(pt$items[is.finite(pt$items)]), collapse = "/"), ") and trials as now.") else "",
    "</p>")
}
.es2_plan_guide <- function(x) {
  pt <- .es2_plan_rows(x); if (is.null(pt)) return("")
  ps <- x$plan_settings; m <- ps$new_levels
  li <- c(
    "<li><b>You repeat this study and expect the effect to be at least as large as the safeguard value.</b> Use the column <em>N for 80% / 90% power</em> in the row of the effect you care most about; if the study is about several effects, take the largest N.</li>",
    if (any(!is.na(pt[[paste0("N100_", round(100 * ps$power[1]))]])))
      "<li><b>You can present more trials per condition.</b> The column <em>100 trials per condition</em> shows how many participants you need then. More trials mainly help when participants' responses are noisy; they do not reduce the differences between participants or items.</li>",
    paste0("<li><b>You add a new factor and expect the effect to be present in only one of its ",
      m, " conditions and absent in the other", if (m > 2) "s" else "", ".</b> Use the column <em>new factor</em> ",
      "(within participants if every participant does all conditions, between participants if each does one). ",
      "These numbers are a <em>minimum</em>: they assume the effect disappears completely. If you expect the effect ",
      "only to be smaller in the other condition, the interaction is smaller too: when it is expected to be half as large, about four times more participants are needed. ",
      "The within column assumes that participants do the full number of trials in every condition of the ",
      "new factor, i.e. a session ", if (m == 2) "twice" else paste(m, "times"), " as long; with the same session length (fewer trials per ",
      "condition) the advantage of the within design shrinks, and it disappears when the participants' ",
      "effects are mostly trial noise (low reliability).</li>"),
    if (any(pt$type == "interaction"))
      "<li><b>You want to replicate an interaction of this study.</b> Interactions are usually estimated with less precision and are more often overestimated than main effects, so even their safeguard value can be too optimistic. As long as the effect does not reverse direction, an interaction cannot be larger than when the effect is present in one condition only (the difference between the simple effects is then twice the main effect). The safeguard interaction is capped at that value (<sup>c</sup>). If you think the effect will be weaker in one condition rather than absent, plan for more participants than shown.</li>",
    "<li><b>Simple effects, interactions with more than one degree of freedom and three-way interactions</b> are in the expert report, together with the formulas.</li>")
  paste0("<p><b>Which number should I use?</b></p><ul class='guide'>", paste(li, collapse = ""), "</ul>")
}
.es2_plan_text <- function(x) {
  pt <- .es2_plan_rows(x); if (is.null(pt)) return(character(0))
  ps <- x$plan_settings; pw <- round(100 * ps$power)
  intro <- paste0("For power analyses we used safeguard effect sizes ",
    "(Perugini, Gallucci, & Costantini, 2014): the lower bound of the one-sided ",
    round(100 * ps$conf), "% confidence interval of C4 (effects within participants) or C3 ",
    "(effects between participants), with r = ", .es2_fr(ps$sesoi), " as the smallest ",
    "effect size of interest (Lakens, Scheel, & Isager, 2018), ALPHASYM = ", sub("^0", "", format(ps$alpha)), " (two-sided), ",
    "and the variance components of the present model",
    if (any(is.finite(pt$items))) ", so that both the number of participants and the number of items enter the computation." else ".",
    if (any(pt$type == "interaction")) paste0(" Because an interaction cannot exceed ",
      "the value it takes when the effect is present in only one condition (unless the effect ",
      "reverses), safeguard interactions were capped at that value.") else "")
  keep <- .es2_sig(pt$p)
  pt <- pt[keep, , drop = FALSE]
  if (!nrow(pt)) return(c(intro, "No effect was significant in this study; the table gives the numbers for effects of the safeguard size."))
  fmtN <- function(v) if (is.na(v)) NA_character_ else format(v, big.mark = ",")
  sent <- vapply(seq_len(nrow(pt)), function(i) {
    z <- pt[i, ]
    nm <- paste0("For ", if (z$type == "interaction") "the " else "", z$effect, " (safeguard r = ",
      .es2_fr(z$r_used),
      if (isTRUE(z$capped)) paste0(", capped from ", .es2_fr(z$r_safeguard)) else "",
      if (isTRUE(z$floor_used)) ", the smallest effect size of interest" else "",
      if (isTRUE(z$dir0)) ", the interval crosses zero so the direction of the effect is not established" else "",
      "; observed r = ", .es2_fr(z$r), ")")
    if (nzchar(z$note) && !is.na(z$max_power))
      return(paste0(nm, ", power is limited by the number of items: with ", z$items,
        " items it cannot exceed ", round(100 * z$max_power), "% however many participants ",
        "are tested; at least ", fmtN(z$items_needed), " items would be needed for ",
        pw[1], "% power."))
    Ns <- vapply(pw, function(p) fmtN(z[[paste0("N_", p)]]), "")
    small <- any(z[paste0("N_", pw)] < 20, na.rm = TRUE)
    txt <- paste0(nm, ", a study with ", formatC(z$trials, format = "f", digits = 0),
      " trials per condition", if (is.finite(z$items)) paste0(" and ", z$items, " items") else "",
      " needs ", Ns[1], " participants for ", pw[1], "% power and ", Ns[2], " for ", pw[2],
      "% power")
    n100 <- vapply(pw, function(p) fmtN(z[[paste0("N100_", p)]]), "")
    if (!any(is.na(n100)))
      txt <- paste0(txt, " (", n100[1], " and ", n100[2], " with 100 trials per condition)")
    nw <- fmtN(z[[paste0("Nnew_within_", pw[1])]])
    if (z$type %in% c("main", "pairwise") && !is.na(nw))
      txt <- paste0(txt, "; a study testing whether the effect is absent in one of ",
        ps$new_levels, " conditions of a new within-participants factor needs at least ", nw,
        " participants for ", pw[1], "% power (with ", formatC(z$trials, format = "f", digits = 0),
        " trials per condition in each condition of the new factor)")
    paste0(txt, if (small) "; with a mixed-effects analysis at least about 20 participants are advisable" else "", ".")
  }, character(1))
  c(intro, paste(sent, collapse = " "))
}

## -----------------------------------------------------------------------------
## report for users
## -----------------------------------------------------------------------------
## one line naming the data (file and data frame) and the date
.es2_dataline <- function(x) {
  parts <- c(if (!is.null(x$data_file) && !is.na(x$data_file))
               paste0("<strong>Data file:</strong> ", .es2_esc(x$data_file)),
             if (!is.null(x$data_name) && !is.na(x$data_name))
               paste0("<strong>Data frame:</strong> ", .es2_esc(x$data_name)),
             if (!is.null(x$created)) paste0("<strong>Created:</strong> ", x$created))
  if (length(parts)) paste0("<p>", paste(parts, collapse = " &nbsp;|&nbsp; "), "</p>") else ""
}
## reliability of the participants' effects (two-level effects within participants)
.es2_rel_html <- function(x) {
  rows <- character(0)
  for (t in names(x$parts)) {
    p <- x$parts[[t]]; inf <- x$info[[t]]
    if (is.null(p) || is.null(inf) || inf$n_cells != 2L || !is.finite(p[["reliability"]])) next
    lab <- if (!is.na(inf$hi)) paste0(t, ": ", inf$hi, " - ", inf$lo) else t
    tr <- if (abs(p[["trials_max"]] - p[["trials_min"]]) < 0.5)
      formatC(p[["trials_min"]], format = "f", digits = 0) else
      paste0(formatC(p[["trials_min"]], format = "f", digits = 0), "&ndash;",
             formatC(p[["trials_max"]], format = "f", digits = 0))
    rows <- c(rows, paste0("<tr><td>", .es2_esc(lab), "</td><td class='n'>", tr,
      "</td><td class='n'>", .es2_fr(p[["reliability"]]), "</td><td class='n'>",
      if (is.finite(p[["reliability100"]])) .es2_fr(p[["reliability100"]]) else "&ndash;",
      "</td></tr>"))
  }
  if (!length(rows)) return("")
  paste0("<h2>Reliability of the difference scores</h2>",
    "<p>How reliably does the study measure <em>individual differences</em> in the effect, ",
    "i.e. the share of the variance in the participants' observed effects (difference scores) ",
    "that reflects true differences between participants rather than trial noise? ",
    "Robust effects often have a low reliability, because all participants show more or less ",
    "the same effect (the reliability paradox; Hedge, Powell, &amp; Sumner, 2018). A high C4 ",
    "with a low reliability is therefore no contradiction: the effect is consistent, but the ",
    "study cannot rank participants on it. For research on individual differences, aim for a ",
    "reliability of .70 or more.</p>",
    "<table class='vals'><tr><th>effect</th><th>trials per condition</th><th>reliability</th>",
    "<th>at 100 trials per condition</th></tr>", paste(rows, collapse = ""), "</table>")
}

lme_eff_sizes_report <- function(x, file, digits = 3) {
  es <- x$effect_sizes
  terms <- unique(es$term)
  pt <- vapply(terms, function(t) es$p[es$term == t][1], numeric(1))
  sz <- vapply(terms, function(t) { r <- es$r[es$term == t & es$coefficient == "C3"]
    if (length(r) && is.finite(r)) abs(r) else 0 }, numeric(1))
  terms <- terms[.es2_order(pt, sz)]
  main_t <- terms[!grepl(":", terms, fixed = TRUE)]
  int_t <- terms[grepl(":", terms, fixed = TRUE)]
  lab_of <- function(t) if (!is.null(x$info[[t]]) && !is.na(x$info[[t]]$hi))
    paste0(t, ": ", x$info[[t]]$hi, " - ", x$info[[t]]$lo) else t
  figs <- character(0)
  block <- function(rows) paste0("<div class='figrow'><div class='fig'>", .es2_forest(rows),
                                 "</div><div class='tab'>", .es2_valtab(rows), "</div></div>")
  ordc <- function(sc) {                     # significant contrasts first, per source order
    key <- unique(sc$contrast)
    pk <- vapply(key, function(k) sc$p[sc$contrast == k][1], numeric(1))
    rk <- vapply(key, function(k) { r <- sc$r[sc$contrast == k & sc$coefficient == "C3"]
      if (length(r) && is.finite(r)) r else 0 }, numeric(1))
    sc[order(match(sc$contrast, key[.es2_order(pk, rk)])), ]
  }
  if (length(main_t)) {
    rows <- do.call(rbind, lapply(main_t, function(t) .es2_rows(es, t, "Main effects", lab_of(t), x$info[[t]])))
    if (!is.null(x$contrasts)) {
      pc <- x$contrasts[x$contrasts$source %in% main_t, ]
      if (nrow(pc)) { po <- ordc(pc)
        rows <- rbind(rows, .es2_crows(po, "Pairwise comparisons", po$contrast)) }
    }
    figs <- c(figs, block(rows))
  }
  for (t in int_t) {
    rows <- .es2_rows(es, t, paste0("Interaction ", gsub(":", " x ", t)), "interaction",
                      x$info[[t]])
    if (!is.null(x$contrasts)) {
      sc <- x$contrasts[x$contrasts$source == t, ]
      if (nrow(sc)) {
        tg <- sub(":.*", "", sc$contrast)
        anys <- vapply(unique(tg), function(z) any(.es2_sig(sc$p[tg == z])), logical(1))
        for (z in unique(tg)[order(!anys)]) {
          sz2 <- ordc(sc[tg == z, ])
          rows <- rbind(rows, .es2_crows(sz2, paste0("Simple effects of ", z),
                                         sub("^[^:]*: ", "", sz2$contrast)))
        }
      }
    }
    figs <- c(figs, block(rows))
  }
  paste_txt <- c(.es2_results(x), .es2_method_text(x))
  warns <- .es2_plain_warnings(x)
  html <- paste0(
    "<!DOCTYPE html><html><head><meta charset='utf-8'><title>Effect sizes: report</title>",
    "<style>", .es2_css,
    "body{max-width:1180px}.figrow{display:flex;flex-wrap:wrap;gap:18px;align-items:flex-start;",
    "margin:1em 0}.fig{flex:1 1 540px;min-width:420px}.tab{flex:1 1 480px}",
    "table.vals td.sec{font-weight:600;background:#f7f7f8}tr.ns td{color:#777}",
    ".narrow{max-width:860px}table.plan td{white-space:normal}ul.guide li{margin-bottom:.5em}table.plan td.small{max-width:18em;min-width:12em;white-space:normal !important}table.plan th{max-width:11em}table.vals{font-size:.86em}table.vals td{white-space:nowrap}",
    "table.vals td:first-child{white-space:normal}table.vals td.span{vertical-align:middle}</style></head><body>",
    "<div class='narrow'><h1>Standardized effect sizes</h1>", .es2_dataline(x),
    "<p class='small'>", .es2_esc(x$call), "<br>", x$n_participants, " participants",
    if (length(x$items)) paste0(", ", paste0(x$n_items, " ", x$items, collapse = ", ")) else "",
    ", ", x$n_obs, " observations. A detailed technical report is in the companion file ",
    "<em>_expert.html</em>.</p>",
    "<h2>What these numbers mean</h2>",
    "<p>An effect size says how large an effect is compared with the variability in the data. ",
    "All values are correlations (r): 0 means no effect, values closer to 1 (or -1) mean ",
    "larger effects. The sign follows the direction of the comparison. For two-level ",
    "comparisons the familiar Cohen's d is also given when it is the classical one.</p>",
    "<div class='cards'>",
    "<div class='card c3'><h3>C3: compared with how much people differ</h3>",
    "The effect relative to the variability of the participants' condition means: ",
    "how much they differ in overall level and in the effect",
    if (length(x$items)) " (plus the items' variation in the effect)" else "",
    ". The counterpart of Cohen's d<sub>av</sub>. <strong>Report it always</strong>: it ",
    "is the one to compare with other studies and the only one for effects between groups (there it is the counterpart of Cohen's d<sub>s</sub> for two independent groups).</div>",
    "<div class='card c4'><h3>C4: how consistently people show the effect in your study</h3>",
    "The effect relative to how much participants differ in it. The counterpart of ",
    "d<sub>z</sub> (paired t-test). It grows with the number of trials per condition, ",
    "so it describes <em>this</em> design. <strong>Report it for effects within participants</strong>, ",
    "with the number of trials; use it for power analyses of a study with the same number of trials.</div>",
    "<div class='card c100'><h3>C4_100: at 100 trials</h3>",
    "C4 as if each participant had done 100 trials per condition. <strong>Report it to ",
    "compare within-participant effects across studies</strong> with different numbers of trials ",
    "(not for power analyses unless you plan 100 trials).</div></div>",
    "<p class='small'>How large is large? Cohen's rough benchmarks for r are .10 (small), .30 (medium) ",
    "and .50 (large); most effects in psychology lie between .10 and .20. p values: ",
    if (identical(x$family, "gaussian")) "Satterthwaite t-tests (lmerTest) when available, otherwise " else "",
    "Wald tests of the model coefficients. C1 and C2 ",
    "(trial-level shares) are in the expert report.</p></div>",
    "<h2>The effect sizes</h2>",
    "<p class='small narrow'>Significant effects first. Each dot is an effect size, the line its ",
    round(100 * x$ci_level), "% confidence interval; open dots are not significant. Interactions ",
    "are shown with their simple effects: the effect of one variable at each level of the other, ",
    "which is usually the easiest way to see what the interaction means.</p>",
    paste(figs, collapse = ""),
    "<div class='narrow'>", .es2_rel_html(x),
    if (length(warns)) paste0("<h2>Please note</h2>", paste0("<div class='warn'>",
      .es2_esc(warns), "</div>", collapse = "")) else "",
    "<h2>Text for your results section</h2>",
    "<p class='small'>Ready to paste, significant effects first; it contains what a reader and a ",
    "meta-analyst need. Check the wording of the variable names.</p>",
    "<div class='paste' id='paste'>", paste0("<p>", .es2_esc(paste_txt), "</p>", collapse = ""),
    "</div><button onclick=\"navigator.clipboard.writeText(document.getElementById('paste').innerText)\">",
    "Copy text</button>",
    if (length(x$plan_skipped) && (is.null(x$plan) || !nrow(x$plan))) paste0(
      "<h2>Planning a follow-up study</h2><p>No power analysis is given for ",
      .es2_esc(paste(x$plan_skipped, collapse = "; ")), ": it would need C4, which is not ",
      "available (see <em>Please note</em>).</p>") else "",
    if (!is.null(x$plan) && nrow(x$plan)) paste0(
      "<h2>Planning a follow-up study</h2>",
      if (length(x$plan_skipped)) paste0("<p class='small'>No power analysis for ",
        .es2_esc(paste(x$plan_skipped, collapse = "; ")), ": it would need C4, which is ",
        "not available (see <em>Please note</em>).</p>") else "",
      "<p>An effect observed in one study is often larger than the true effect, and a ",
      "power analysis based on it then promises too much. The numbers below use a ",
      "<em>safeguard</em> effect size instead (Perugini, Gallucci, &amp; Costantini, 2014): ",
      "a value the true effect is likely to exceed ",
      "(the lower bound of a one-sided ", round(100 * x$plan_settings$conf),
      "% confidence interval), but never less than r = ", .es2_fr(x$plan_settings$sesoi),
      ", the smallest effect considered worth detecting (Lakens, Scheel, &amp; Isager, 2018).</p></div>", .es2_plan_html(x),
      "<div class='narrow'>", .es2_plan_guide(x),
      "<p class='small'>Text to paste:</p>",
      "<div class='paste' id='paste2'>", paste0("<p>", gsub("ALPHASYM", "&alpha;", .es2_esc(.es2_plan_text(x)), fixed = TRUE), "</p>",
        collapse = ""), "</div><button onclick=\"navigator.clipboard.writeText(",
      "document.getElementById('paste2').innerText)\">Copy text</button>",
      "<h2>References</h2><p class='small'>Lakens, D., Scheel, A. M., &amp; Isager, P. M. ",
      "(2018). Equivalence testing for psychological research: A tutorial. ",
      "<em>Advances in Methods and Practices in Psychological Science, 1</em>(2), 259&ndash;269. ",
      "<a href='https://doi.org/10.1177/2515245918770963'>https://doi.org/10.1177/2515245918770963</a></p>",
      "<p class='small'>Perugini, M., Gallucci, M., &amp; Costantini, G. ",
      "(2014). Safeguard power as a protection against imprecise power estimates. ",
      "<em>Perspectives on Psychological Science, 9</em>(3), 319&ndash;332. ",
      "<a href='https://doi.org/10.1177/1745691614528519'>https://doi.org/10.1177/1745691614528519</a></p>") else "",
    "</div></body></html>")
  writeLines(html, file, useBytes = TRUE)
  invisible(file)
}
## -----------------------------------------------------------------------------
## report for experts and AI assistants
## -----------------------------------------------------------------------------
lme_eff_sizes_expert <- function(x, file, digits = 3) {
  f <- function(v) ifelse(is.na(v), "NA", formatC(v, format = "g", digits = 5))
  tab <- function(df) {
    if (is.null(df) || !nrow(df)) return("<p>(none)</p>")
    paste0("<table><tr>", paste0("<th>", .es2_esc(names(df)), "</th>", collapse = ""),
      "</tr>", paste(vapply(seq_len(nrow(df)), function(i) paste0("<tr>",
        paste0("<td", ifelse(vapply(df, is.numeric, logical(1)), " class='n'", ""), ">",
               vapply(df, function(col) { v <- col[i]
                 if (is.numeric(v)) f(v) else .es2_esc(as.character(v)) }, character(1)),
               "</td>", collapse = ""), "</tr>"), character(1)), collapse = ""), "</table>")
  }
  es <- x$effect_sizes
  term_html <- vapply(unique(es$term), function(t) {
    s <- es[es$term == t, intersect(c("coefficient", "R2", "r", "ci_low", "ci_high", "d", "d_as",
                            "wald_ratio", "p", "df", "ci_df", "p_ci", "R2_adj", "r_adj", "flag"), names(es))]
    p <- x$parts[[t]]; inf <- x$info[[t]]
    paste0("<h3>", .es2_esc(t), "</h3>", tab(s),
      if (!is.null(p)) paste0("<p><strong>Pool components</strong> (analysis scale): ",
        paste0(names(p), " = ", f(p), collapse = "; "), "</p>") else "",
      if (!is.null(inf)) paste0("<p><strong>Per random factor</strong> (T: level ",
        "variance of a cell mean, cell-averaged; W: error stratum used in C2/C4; ",
        "estimated_from_data: method-of-moments addition):</p>", tab(inf$groups),
        "<p>cells: ", inf$n_cells, "; columns: ", .es2_esc(paste(inf$cols, collapse = ", ")),
        if (!is.na(inf$hi)) paste0("; contrast ", .es2_esc(inf$hi), " - ", .es2_esc(inf$lo),
                                    ", difference on the analysis scale ", f(inf$diff)) else "",
        "; flags: ", .es2_esc(paste(names(inf$flags), unlist(inf$flags), sep = "=",
                                    collapse = ", ")), "</p>") else "",
      if (length(x$notes[[t]])) paste0("<ul>", paste0("<li>", .es2_esc(x$notes[[t]]),
                                                       "</li>", collapse = ""), "</ul>") else "")
  }, character(1))
  defs <- paste0(
    "<table><tr><th></th><th>with the participants' overall level (C1: all random variation)</th>",
    "<th>within (only the variation in the effect)</th></tr>",
    "<tr><th>trial level</th><td>C1 = e / (e + T + s2)</td><td>C2 = e / (e + W + s2)</td></tr>",
    "<tr><th>cell means</th><td>C3 = e / (e + T3 + K3), T3 = T_participants + W_items</td><td>C4 = e / (e + W + K4); ",
    "C4_100 = e / (e + W + K100)</td></tr></table>",
    "<ul><li><strong>e</strong>: effect variance of the term on the plane of its cells, every ",
    "cell weighted equally (e = mu' Q mu, Q the equal-weight projection onto the term's ANOVA ",
    "pattern after its margins).</li>",
    "<li><strong>T</strong>: sum over all random factors of the variance of a unit's cell mean ",
    "(random-effect design averaged per cell, full covariance matrix, cell-averaged).</li>",
    "<li><strong>T3</strong> (C3, the d<sub>av</sub> analogue): the participants' part of T (variance of ",
    "their condition means: level and variation in the effect) plus the items' error strata ",
    "(W_items). Item intercepts enter C3 only as noise in K3 (counterbalanced items) or as error ",
    "term (a property of the items); they cancel otherwise.</li>",
    "<li><strong>W</strong>: sum over random factors of the term's error stratum (F1/F2 rule): ",
    "the projection of the units' random effects on the term's pattern when the term varies ",
    "within the factor; the factor's level variance when the term is constant within it ",
    "(between); for mixed terms, the projection on the varying part within blocks of cells ",
    "that share units.</li>",
    "<li><strong>s2</strong>: trial noise of one observation (sigma^2; pi^2/3 on latent ",
    "logit scales; mean p(1-p) on the probability scale).</li>",
    "<li><strong>K3, K4, K100</strong>: trial noise kept in the participants' cell means ",
    "(each participant's own counts, design cells weighted equally; K4 and K100 projected on the term's pattern; K100 at 100 ",
    "trials per cell), plus item noise that does not cancel (items seen by a participant in ",
    "one cell only).</li>",
    "<li>Single-effect rule: no other fixed effect enters any pool. Missing random slopes: ",
    "variance added by the method of moments from observed participant (or item, >= 10) ",
    "contrasts, floored at 0; the Gaussian participant version uses the pooled within-cell ",
    "variance as trial noise.</li>",
    "<li>Binomial, probability scale: participants' part simulated from the fitted model ",
    "(about 20,000 simulated participants, fixed seed), item parts by the delta method.</li>",
    "<li>d is reported only where it equals the classical value: C3 as d_av when the item share ",
    "of the pool (error term plus non-cancelling item noise in K3 / K4) is below 0.1%, C4 / C4_100 as d_z when additionally the term is within ",
    "participants.</li>",
    "<li>Intervals (default): computed for t = r / sqrt(1 - r^2) with the df of the test and converted to r: SE of the effect plus the pool's sampling variance ",
    "2 v^2 / (N - 1) per random factor (delta method); wald_ratio = this SE / plain Wald SE. ",
    "Bootstrap: lme4::bootMer, percentile. Terms with several contrast columns: interval for R2 from ",
    "the noncentrality limits of the term's F (or chi-square) test, plus the pool part.</li>",
    "<li>R2_adj, r_adj: e replaced by e (1 - 1/F), not below 0.</li>",
    "<li>Equal weights: the other factors of the design are averaged with equal weights for the ",
    "design's cells, covariates are held at their mean, and the noise of an equally weighted cell ",
    "mean is s2 sum(1/n) / J^2 over the J design cells of a participant. With empty cells the ",
    "trials are averaged instead.</li></ul>")
  json <- .es2_json(list(version = x$version, family = x$family, scale = x$scale,
    call = x$call, participant_factor = x$id, item_factors = as.list(x$items),
    n_obs = x$n_obs, n_participants = x$n_participants, n_items = as.list(x$n_items),
    ci = list(method = x$ci_method, level = x$ci_level, nsim = x$nsim),
    marginal_R2 = x$marginal_R2, variance_components = x$vc,
    random_effect_correlations = as.list(x$re_cor),
    effect_sizes = es, contrasts = x$contrasts,
    parts = lapply(x$parts, as.list),
    per_random_factor = lapply(x$info, function(i) i$groups),
    flags = lapply(x$info, function(i) i$flags),
    notes = x$notes, caveats = as.list(x$caveats), power_planning = x$plan,
    power_settings = x$plan_settings))
  html <- paste0(
    "<!DOCTYPE html><html><head><meta charset='utf-8'><title>Effect sizes: expert report</title>",
    "<style>", .es2_css, "</style></head><body>",
    "<h1>Effect sizes: expert report</h1>", .es2_dataline(x),
    "<p class='small'>lme_eff_sizes ", x$version, "; ", R.version.string, "; lme4 ",
    tryCatch(as.character(utils::packageVersion("lme4")), error = function(e) "?"), "; ",
    format(Sys.time(), "%Y-%m-%d %H:%M"), "</p>",
    "<h2>Model</h2><p><code>", .es2_esc(x$call), "</code></p>",
    "<p>family: ", x$family, if (!is.na(x$scale)) paste0(" (", x$scale, " scale)") else "",
    "; observations: ", x$n_obs, "; participant factor: ", .es2_esc(x$id), " (",
    x$n_participants, ")", if (length(x$items)) paste0("; item factors: ",
      .es2_esc(paste0(x$items, " (", x$n_items, ")", collapse = ", "))) else "",
    if (is.finite(x$mean_accuracy)) paste0("; mean fitted accuracy ", f(x$mean_accuracy)) else "",
    "; marginal R2 of the fixed part ", f(x$marginal_R2), ".</p>",
    "<h3>Variance components (model scale)</h3>", tab(x$vc),
    if (length(x$re_cor)) paste0("<p>Random-effect correlations: ",
      .es2_esc(paste(x$re_cor, collapse = "; ")), "</p>") else "",
    "<h2>Definitions</h2>", defs,
    "<h2>Results per term</h2>", paste(term_html, collapse = ""),
    "<h2>Simple effects and pairwise contrasts</h2>", tab(x$contrasts),
    "<h2>Safeguard power planning</h2>",
    "<p>Safeguard r = bound closest to zero of the one-sided ",
    if (!is.null(x$plan_settings)) round(100 * x$plan_settings$conf) else "", "% interval of C4 ",
    "(within) or C3 (between), floored at the SESOI (r = ",
    if (!is.null(x$plan_settings)) .es2_fr(x$plan_settings$sesoi) else "", "). ",
    "Converted to raw effect variance e_s = D r_s^2/(1 - r_s^2) with D the pool of the coefficient. ",
    "Noncentrality^2 = e_s / [P(k)/N + I/M]: P(k) = participants' part (within: Wid + K4 k0/k; ",
    "between: Tid + K3 k0/k), I = items' error term ItW, M items; Satterthwaite df; two-sided alpha; ",
    "noncentral t. If power cannot reach the target as N grows, the item ceiling is reported with the ",
    "number of items needed at that N.</p>",
    "<p><b>Interactions</b> (2x2, 1 df): planned like main effects with their own variance ",
    "components. Unless the simple effects reverse sign, |difference of simple effects| <= 2 |main effect| ",
    "(equality = effect present in one condition only, full attenuation). The safeguard interaction is ",
    "capped at 2x the safeguard main effect (smallest cap over the non-reversing factors; column capped, ",
    "r_used). With full attenuation and independent simple effects the interaction has the same power as ",
    "the main effect; partial attenuation (e.g. effect half as large in one condition) halves the ",
    "difference and needs about 4x the participants. In a mixed interaction (between x within) the participants' within ",
    "contrasts of two groups are compared: same formula, N - 2 df, N = total over the two groups. ",
    "Multi-df interactions are not planned here.</p>",
    "<p><b>New factor</b> (columns Nnew_*): a new factor with m = ",
    if (!is.null(x$plan_settings)) x$plan_settings$new_levels else 2,
    " levels, effect present in one level only, tested with the focused contrast (1, -1/(m-1), ...). ",
    "Within participants and items: variance x m/(m-1) for both parts, same trials per cell ",
    "(so a session m times as long; the participants' effects in the m conditions are taken as ",
    "independent, which is conservative when they correlate). ",
    "Between participants: participant part x m*m/(m-1) (participants split over m groups), item part ",
    "x m/(m-1). Simple effects in different conditions assumed independent (conservative; positive ",
    "correlations make the contrast more precise). General rule for any focused hypothesis: N relative to ",
    "the single simple effect = w'w/(w'mu)^2 for contrast weights w and expected pattern mu over the cells ",
    "of the moderator(s); e.g. effect in one cell of a 2x2 moderator space: focused contrast 4/3, ",
    "three-way interaction contrast (w = +-1) 4. Prefer the focused contrast over the omnibus or ",
    "three-way test when the hypothesis is 'only here'.</p>",
    tab(x$plan[, setdiff(names(x$plan), c("e_obs", "e_used", "main")), drop = FALSE]),
    "<h2>Caveats</h2><ul>", paste0("<li>", .es2_esc(x$caveats), "</li>", collapse = ""), "</ul>",
    "<h2>Machine-readable summary (JSON)</h2><pre style='white-space:pre-wrap;font-size:.8em'>",
    .es2_esc(json), "</pre>",
    "<script type='application/json' id='lme_eff_sizes'>", json, "</script>",
    "</body></html>")
  writeLines(html, file, useBytes = TRUE)
  invisible(file)
}
