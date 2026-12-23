## How many participants of the RT analyses fall below several accuracy limits? Counts per analysis only.
## Usage: Rscript scripts/accuracy_survey.R todo.txt out.csv      (workflow accuracy_survey.yml)
source("R/run_experiment.R"); options(acc_survey = TRUE)
a <- commandArgs(TRUE); dirs <- readLines(a[1]); out <- NULL
for (s in dirs[nzchar(dirs)]) {
  options(acc_last = NULL)
  r <- tryCatch(suppressWarnings(suppressMessages(run_experiment(s, mode = "dry"))), error = function(e) list(status = "error"))
  x <- getOption("acc_last"); if (is.null(x)) { message("no accuracy: ", s, " ", r$status); next }
  v <- x$acc[!is.na(x$acc)]; ch <- x$chance; at <- function(l) sum(v <= l + 1e-9)
  out <- rbind(out, data.frame(id = basename(s), chance = ch, n = length(v), mean = round(mean(v), 3), median = round(stats::median(v), 3),
    now = at(ch + .10), above40 = at(ch + .4 * (1 - ch)), above50 = at(ch + .5 * (1 - ch)), above60 = at(ch + .6 * (1 - ch)),
    le70 = at(.70), le75 = at(.75), le80 = at(.80)))
  write.csv(out, a[2], row.names = FALSE)
}
