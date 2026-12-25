## Coding check, group E (25 Dec 2026): screens all specs for signs of a coding error, without fitting.
## Usage: Rscript scripts/coding_audit.R todo.txt   (dryrun.yml, input script = coding_audit)
## Writes counts only: results/audit_cells.csv (dv and accuracy per design cell), audit_flags.csv (NOT in results/: details may hold file names with participant ids; author, 24 Dec):
##   level   accuracy below .4 at one level of a column while the rest is above .7 (joc.420)
##   key     items with accuracy <= .1 at one level of a column and >= .9 at another (joc.448)
##   item    items with accuracy <= .1 while the median item is above .7
##   person  people with accuracy <= .25 while the median person is above .75 (mapping reversed?)
##   stack   item code stands for one text within each stacked file but for different texts across files (joc.350)
##   itemtext  item code stands for several texts (any source)
x <- readLines("R/run_experiment.R")
k <- grep(".diag$rows_after_filter <- nrow(raw)", x, fixed = TRUE); stopifnot(length(k) == 1)
x <- append(x, "    options(audit_raw = raw)", k)
eval(parse(text = x), envir = globalenv())
dirs <- readLines(commandArgs(TRUE)[1]); dirs <- dirs[nzchar(dirs)]
cells <- "results/audit_cells.csv"; flags <- "audit_flags.csv"   # printed in the run log only after masking; never committed
cat("id,dv_type,cell,n,dv,accuracy\n", file = cells); cat("id,check,column,detail\n", file = flags)
q <- function(s) paste0('"', gsub('"', "'", s), '"')
flag <- function(id, c, col, det) cat(id, c, q(col), q(det), sep = ",", file = flags, append = TRUE, fill = FALSE) + cat("\n", file = flags, append = TRUE)
flag <- function(id, c, col, det) cat(paste(id, c, q(col), q(det), sep = ","), "\n", sep = "", file = flags, append = TRUE)
nd <- function(v) length(unique(v[!is.na(v)]))
audit <- function(s) {
  id <- basename(s); options(audit_raw = NULL)
  r <- tryCatch(suppressWarnings(suppressMessages(run_experiment(s, mode = "dry"))), error = function(e) list(status = "error", error = conditionMessage(e)))
  raw <- getOption("audit_raw"); sp <- yaml::read_yaml(file.path(s, "spec.yaml")); cm <- sp$columns
  if (is.null(raw) || !identical(r$status, "ok")) { flag(id, "error", "", substr(r$error %||% "no data", 1, 150)); if (is.null(raw)) return() }
  acc_col <- cm$accuracy %||% (if (identical(sp$dv_type, "accuracy")) cm$dv)
  acc <- if (!is.null(acc_col)) suppressWarnings(as_num01(raw[[acc_col]])) else NULL
  if (!is.null(acc) && !all(acc %in% c(0, 1, NA))) acc <- NULL
  if (identical(r$status, "ok")) {
    d <- r$data; key <- do.call(paste, c(lapply(d[r$factors], as.character), sep = "/"))
    a <- NULL
    if (!is.null(acc)) { fr <- lapply(sp$factors, function(f) as.character(raw[[f$column %||% f$name]])); a <- tapply(acc, do.call(paste, c(fr, sep = "/")), mean, na.rm = TRUE) }
    m <- tapply(d$dv, key, mean); n <- table(key)
    cat(paste(id, sp$dv_type, q(names(m)), n[names(m)], signif(m, 4), if (is.null(a)) "" else round(a[names(m)], 3), sep = ","), sep = "\n", file = cells, append = TRUE); cat("\n", file = cells, append = TRUE)
  }
  nds <- vapply(raw, nd, 1); low <- setdiff(names(raw)[nds >= 2 & nds <= 8], acc_col)
  if (!is.null(acc) && isTRUE(mean(acc, na.rm = TRUE) > .6)) {
    for (v in low) { t <- tapply(acc, as.character(raw[[v]]), mean, na.rm = TRUE); n <- table(as.character(raw[[v]]))[names(t)]
      b <- which(t < .4 & n > .03 * nrow(raw)); if (length(b) && length(b) < length(t) && max(t, na.rm = TRUE) > .7) flag(id, "level", v, paste0(names(t), "=", round(t, 2), " (", n, ")", collapse = " ")) }
    p <- tapply(acc, as.character(raw[[cm$participant]]), mean, na.rm = TRUE)
    if (stats::median(p, na.rm = TRUE) > .75 && any(p <= .25, na.rm = TRUE)) flag(id, "person", cm$participant, sprintf("%d of %d people <= .25", sum(p <= .25, na.rm = TRUE), length(p)))
    its <- unique(c(cm$item, names(raw)[nds >= 4 & nds <= 1000 & vapply(raw, is.character, TRUE)]))
    its <- its[!vapply(its, function(v) max(tapply(as.character(raw[[cm$participant]]), as.character(raw[[v]]), nd)) < 2, TRUE)]   # file names, dates: one person each
    for (it in setdiff(its, c(cm$participant, ".source", cm$dv, acc_col, low))) {
      i <- as.character(raw[[it]]); t <- tapply(acc, i, mean, na.rm = TRUE); n <- tapply(!is.na(acc), i, sum)
      if (identical(it, cm$item) || nd(raw[[cm$participant]]) > 3) {
        b <- which(t <= .1 & n >= 8); if (length(b) && stats::median(t, na.rm = TRUE) > .7) flag(id, "item", it, paste0(length(b), " of ", length(t), ": ", paste(utils::head(names(b), 8), collapse = "; ")))
        for (v in low) { u <- tapply(acc, list(i, as.character(raw[[v]])), mean, na.rm = TRUE); w <- table(i, as.character(raw[[v]])); u[w[rownames(u), colnames(u)] < 4] <- NA
          mn <- suppressWarnings(apply(u, 1, min, na.rm = TRUE)); mx <- suppressWarnings(apply(u, 1, max, na.rm = TRUE)); b <- which(mn <= .1 & mx >= .85 & is.finite(mn))
          if (length(b) && length(b) < .6 * nrow(u)) flag(id, "key", paste(it, "x", v), paste0(length(b), " of ", nrow(u), ": ", paste(utils::head(names(b), 6), collapse = "; "))) }
      }
    }
  }
  if (!is.null(cm$item)) { i <- as.character(raw[[cm$item]]); ni <- nd(i)
    tx <- names(raw)[nds >= max(5, .4 * ni) & nds <= 6 * ni & vapply(raw, function(v) is.character(v) || is.factor(v), TRUE)]
    for (v in setdiff(tx, c(cm$item, cm$participant, ".source", cm$dv))) {
      m <- tapply(as.character(raw[[v]]), i, nd); many <- mean(m > 1)
      src <- raw[[".source"]]
      if (!is.null(src) && nd(src) > 1) { w <- tapply(as.character(raw[[v]]), paste(src, i), nd)
        if (mean(w <= 1) > .9 && many > .1) flag(id, "stack", paste(cm$item, "->", v), sprintf("%d files; %.0f%% of %d items have several values across files, %.0f%% within", nd(src), 100 * many, ni, 100 * mean(w > 1)))
      } else if (many > 0 && ni > 5) flag(id, "itemtext", paste(cm$item, "->", v), sprintf("%.0f%% of %d items have several of %d values", 100 * many, ni, nds[[v]]))
    } }
}
for (s in dirs) { try(audit(s)); gc(FALSE) }
