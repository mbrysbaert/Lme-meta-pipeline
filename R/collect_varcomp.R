## Collect the variance components of every analysis into results/varcomp.csv:
## one row per study x analysis (gaussian / route), with the variances of the
## item intercepts, participant intercepts, participant and item slopes (summed),
## the residual (trial noise), the marginal R2 (fixed effects), and the
## random-effects structure that was fitted (fallback step), because a slope
## that had to be dropped leaves its variance in the residual.
## Usage: Rscript R/collect_varcomp.R
`%||%` <- function(a, b) if (is.null(a)) b else a
one <- function(x) if (length(x)) unname(x[[1]]) else NA
root <- if (file.exists("R/lme_eff_sizes.R")) "." else ".."
rows <- list()
for (f in list.files(file.path(root, "studies"), "^es_.*\\.rds$", recursive = TRUE, full.names = TRUE)) {
  e <- tryCatch(readRDS(f), error = function(err) NULL)
  if (is.null(e) || is.null(e$vc)) next
  vc <- e$vc
  study <- basename(dirname(f))
  is_int <- vc$term == "(Intercept)"
  grp <- function(g, int) sum(vc$variance[vc$group == g & (is_int == int)], na.rm = TRUE)
  info <- tryCatch(jsonlite::read_json(file.path(dirname(f), "run_info.json")), error = function(err) list())
  which_fit <- if (grepl("gaussian", f)) "gaussian" else "route"
  m <- info$models[[which_fit]]
  rows[[length(rows) + 1L]] <- data.frame(
    study = study, analysis = which_fit, family = one(e$family),
    n_obs = one(e$n_obs), n_participants = one(e$n_participants), n_items = one(e$n_items),
    var_item_int = grp(e$items %||% "item", TRUE),
    var_item_slopes = grp(e$items %||% "item", FALSE),
    var_participant_int = grp(e$id %||% "participant", TRUE),
    var_participant_slopes = grp(e$id %||% "participant", FALSE),
    var_residual = sum(vc$variance[vc$group == "(trial noise)"], na.rm = TRUE),
    marginal_R2 = one(e$marginal_R2),
    fallback_step = one(m$fallback_step),
    formula = one(m$formula),
    stringsAsFactors = FALSE)
}
out <- do.call(rbind, rows)
tot <- with(out, var_item_int + var_item_slopes + var_participant_int + var_participant_slopes + var_residual)
for (v in c("var_item_int", "var_item_slopes", "var_participant_int", "var_participant_slopes", "var_residual"))
  out[[sub("^var_", "share_", v)]] <- round(out[[v]] / tot, 4)
dir.create(file.path(root, "results"), showWarnings = FALSE)
utils::write.csv(out, file.path(root, "results", "varcomp.csv"), row.names = FALSE)
cat(nrow(out), "analyses written to results/varcomp.csv\n")
