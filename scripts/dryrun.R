## Dry run: reads, prepares, filters and codes the data of the given experiments without fitting a
## mixed model, and prints one short block per experiment (to be read by Claude, so kept compact).
## Usage: Rscript scripts/dryrun.R <file with one study folder per line>
## Checks: errors; participants vs the paper; empty or thin cells; implausible RTs; and a crude
## effect (ordinary least squares on participant x cell means) with its sign against the prediction.
source("R/run_experiment.R")
dirs <- readLines(commandArgs(TRUE)[1]); dirs <- dirs[nzchar(dirs)]
## data$manual: no download address, so the file is not here; checked by hand in Claude's workspace
dirs <- Filter(function(s) { sp <- tryCatch(yaml::read_yaml(file.path(s, "spec.yaml")), error = function(e) list())
  !(isTRUE(sp$data$manual) && !file.exists(file.path(s, sp$data$file))) }, dirs)
num <- function(x) formatC(x, digits = 3, format = "g")
one <- function(s) {
  r <- tryCatch(suppressWarnings(suppressMessages(run_experiment(s, mode = "dry"))),
                error = function(e) list(status = "error", error = conditionMessage(e)))
  id <- basename(s)
  if (!identical(r$status, "ok")) {
    cat("\n## ", id, ": ERROR\n", sub(" \\[stage: ([^;]*);.*", " [\\1]", r$error), "\n", sep = "")
    if (length(r$diag$columns)) cat("columns:", paste(utils::head(r$diag$columns, 40), collapse = " | "), "\n")
    cat("rows read", r$diag$rows_read %||% NA, "/ prepared", r$diag$rows_prepared %||% "-", "/ after filter", r$diag$rows_after_filter %||% NA,
        "; dv values:", paste(r$diag$dv_values, collapse = ", "), "\n")
    return(FALSE)
  }
  d <- r$data; np <- nlevels(d$participant); warn <- character(0)
  one_level <- Filter(function(f) length(unique(d[[f]])) < 2, r$factors)
  if (length(one_level)) {
    cat("\n## ", id, ": ERROR\nonly one level left in the data: ", paste(vapply(one_level, function(f) paste0(f, " = ", d[[f]][1]), ""), collapse = "; "),
        " (label of the other level wrong, or removed by the filter)\n", sep = "")
    return(FALSE)
  }
  rep <- r$spec$reported; pn <- suppressWarnings(as.numeric(rep$n %||% NA))
  if (!is.na(pn) && abs(np - pn) / pn > .05) warn <- c(warn, sprintf("n %d vs paper %g", np, pn))
  cells <- stats::aggregate(list(mean = d$dv), d[r$factors], mean)
  n <- as.data.frame(table(d[r$factors])); if (length(r$factors) == 1) names(n)[1] <- r$factors
  if (any(n$Freq == 0)) warn <- c(warn, paste(sum(n$Freq == 0), "empty design cells"))
  if (max(n$Freq) > 5 * max(1, min(n$Freq))) warn <- c(warn, "very unequal cells")
  if (identical(r$spec$dv_type, "rt")) { m <- r$log$rt_median_correct
    if (is.null(m) || is.na(m) || m < 250 || m > 5000) warn <- c(warn, paste("median RT", m, "ms: unit?")) }
  if (identical(r$spec$dv_type, "accuracy") && (mean(d$dv) < .1 || mean(d$dv) > .98)) warn <- c(warn, sprintf("mean accuracy %.3f: coding or ceiling?", mean(d$dv)))
  loss <- 1 - r$log$rows_out / max(1, r$log$rows_in); if (loss > .35) warn <- c(warn, sprintf("%.0f%% of trials removed", 100 * loss))
  pm <- stats::aggregate(list(dv = d$dv), d[c("participant", r$factors)], mean)
  for (f in r$factors) contrasts(pm[[f]]) <- contrasts(d[[f]])
  co <- stats::coef(stats::lm(stats::as.formula(paste("dv ~", paste(r$factors, collapse = "*"))), pm))
  names(co) <- vapply(names(co), function(k) { p <- strsplit(k, ":", fixed = TRUE)[[1]]
    for (f in r$factors) if (nlevels(d[[f]]) == 2) p[p == paste0(f, levels(d[[f]])[2])] <- f
    paste(sort(p), collapse = ":") }, "")
  cat("\n## ", id, ": ok", if (length(warn)) paste0("  !! ", paste(warn, collapse = "; ")), "\n", sep = "")
  cat("rows ", r$diag$rows_read, " -> ", r$diag$rows_after_filter, " -> ", nrow(d), "; participants ", r$log$participants_in, " -> ", np,
      "; items ", if ("item" %in% names(d)) nlevels(d$item) else "-", if (!is.null(r$log$accuracy_retained)) paste0("; accuracy ", num(r$log$accuracy_retained)),
      "; within: ", paste(r$within_participants, collapse = ","), "\n", sep = "")
  if (nrow(cells) <= 12) cat("cells: ", paste0(do.call(paste, c(lapply(cells[r$factors], as.character), sep = "/")), " ", num(cells$mean), collapse = " | "), "\n", sep = "")
  else for (f in r$factors) { a <- tapply(d$dv, d[[f]], mean); cat("cells ", f, ": ", paste(names(a), num(a), collapse = " | "), "\n", sep = "") }
  for (t in r$focal) { k <- paste(sort(strsplit(t, ":", fixed = TRUE)[[1]]), collapse = ":")
    cat("  ", t, ": ", if (k %in% names(co)) paste0("crude b = ", num(co[[k]]), if (!is.na(co[[k]]) && co[[k]] < 0) " (against the coded prediction)") else "more than 1 df", "\n", sep = "") }
  if (!is.null(rep$statistic)) cat("  paper: ", substr(rep$statistic, 1, 220), "\n", sep = "")
  TRUE
}
cat("# Dry run ", format(Sys.time(), "%Y-%m-%d %H:%M"), " UTC, ", length(dirs), " experiments\n", sep = "")
ok <- vapply(dirs, one, TRUE)
cat("\nTOTAL: ", sum(ok), " ok, ", sum(!ok), " with errors", if (any(!ok)) paste0(": ", paste(basename(dirs[!ok]), collapse = ", ")), "\n", sep = "")
