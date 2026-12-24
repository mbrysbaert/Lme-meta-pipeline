## Which trials change when the lower RT limit goes from max(200, median / 6) (22 Dec) to max(100, median / 4) (24 Dec)?
## Reads and codes the data twice, fits nothing. Usage: Rscript scripts/limit_effect.R <file with one study folder per line>
## Output: results/lower_limit_effect.csv
source("R/run_experiment.R")
dirs <- readLines(commandArgs(TRUE)[1]); dirs <- dirs[nzchar(dirs)]
out <- lapply(dirs, function(s) {
  if (!identical(yaml::read_yaml(file.path(s, "spec.yaml"))$dv_type, "rt")) return(NULL)
  g <- function(rule) { options(rt_lower_rule = rule)
    tryCatch(suppressWarnings(suppressMessages(run_experiment(s, mode = "dry"))), error = function(e) list(status = conditionMessage(e))) }
  a <- g("22 Dec"); b <- g("24 Dec")
  if (!identical(a$status, "ok") || !identical(b$status, "ok"))
    return(data.frame(id = basename(s), median = NA, lower_old = NA, lower_new = NA, n_old = NA, added = NA, removed = NA, people_old = NA, people_new = NA,
                      status = substr(gsub("[\r\n,\"]", " ", paste(a$status, b$status)), 1, 150)))
  ra <- rownames(a$data); rb <- rownames(b$data)
  data.frame(id = basename(s), median = a$log$rt_median_correct, lower_old = a$log$rt_min_used, lower_new = b$log$rt_min_used, n_old = length(ra),
             added = length(setdiff(rb, ra)), removed = length(setdiff(ra, rb)), people_old = nlevels(a$data$participant), people_new = nlevels(b$data$participant), status = "ok")
})
utils::write.csv(do.call(rbind, out), "results/lower_limit_effect.csv", row.names = FALSE)
