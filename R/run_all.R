## run_all.R --------------------------------------------------------------------
## Runs every experiment under a folder (default: studies/) and collects the
## meta-analysis table. Experiments whose data, spec, lme_eff_sizes and runner
## are unchanged are skipped (their cached results are reused).
##
## Usage (from the repository root):
##   Rscript R/run_all.R              # studies/
##   Rscript R/run_all.R examples     # another folder
##   Rscript R/run_all.R studies --force
## -----------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
base <- if (length(args) && !startsWith(args[1], "--")) args[1] else "studies"
force <- "--force" %in% args

source("R/run_experiment.R")

dirs <- dirname(list.files(base, pattern = "^spec\\.yaml$", recursive = TRUE, full.names = TRUE))
## --tables-only: no fitting, only rebuild the tables from cached results (used by the workflow,
## whose loop already fitted each experiment under the 100-minute cap). Experiments with a TIMEOUT
## marker are never fitted here unless --force.
tables_only <- "--tables-only" %in% args
status <- vapply(dirs, function(s) {
  if (tables_only) return("skipped")
  if (file.exists(file.path(s, "TIMEOUT")) && !force) return("skipped")
  tryCatch(run_experiment(s, force = force, quiet = FALSE), error = function(e) "error")
}, "")

dir.create("results", showWarnings = FALSE)
tabs <- lapply(dirs, function(s) {
  f <- file.path(s, "results.csv")
  if (!file.exists(f)) return(NULL)
  x <- utils::read.csv(f, stringsAsFactors = FALSE)
  ## sample: "standard" (our rules) or "authors" (a second analysis of the same data on the authors'
  ## participants). Pool only ONE of the two per experiment.
  sp <- yaml::read_yaml(file.path(s, "spec.yaml"))
  x$sample <- sp$sample %||% "standard"
  ## random_start: "no_item_slopes" = exception agreed by the author, started without by-item slopes
  x$random_start <- sp$random_start %||% "maximal"
  x
})
tabs <- Filter(Negate(is.null), tabs)
if (length(tabs)) {
  meta <- do.call(rbind, tabs)
  utils::write.csv(meta, file.path("results", paste0("meta_table_", basename(base), ".csv")),
                   row.names = FALSE)
}
log <- do.call(rbind, lapply(dirs, function(s) {
  i <- tryCatch(jsonlite::read_json(file.path(s, "run_info.json")), error = function(e) list())
  data.frame(study = s, status = i$status %||% NA, error = i$error %||% "",
             date = i$date %||% NA, stringsAsFactors = FALSE)
}))
utils::write.csv(log, file.path("results", paste0("run_log_", basename(base), ".csv")), row.names = FALSE)
cat(sprintf("%d experiments: %d ok, %d skipped, %d errors\n", length(dirs),
            sum(status == "ok"), sum(status == "skipped"), sum(status == "error")))
