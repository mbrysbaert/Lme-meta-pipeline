## Which experiments need a run? Prints the shard list for the analyse workflow (GITHUB_OUTPUT format).
## Usage: Rscript scripts/stale.R <folder> <force TRUE/FALSE> <max shards>
a <- commandArgs(TRUE); force <- identical(a[2], "TRUE"); k <- as.integer(a[3])
suppressMessages(source("R/run_experiment.R"))
dirs <- sort(dirname(list.files(a[1], "^spec\\.yaml$", recursive = TRUE, full.names = TRUE)))
need <- vapply(dirs, function(s) {
  if (force) return(TRUE)
  if (file.exists(file.path(s, "TIMEOUT"))) return(FALSE)
  ## data$manual (joc.344): the file has no download address and is analysed by hand in Claude's workspace
  sp <- tryCatch(yaml::read_yaml(file.path(s, "spec.yaml")), error = function(e) list())
  if (isTRUE(sp$data$manual) && !file.exists(file.path(s, sp$data$file))) return(FALSE)
  !identical(tryCatch(run_experiment(s, mode = "check"), error = function(e) "stale"), "skipped")
}, TRUE)
todo <- dirs[need]
message(length(todo), " of ", length(dirs), " experiments to run: ", paste(basename(todo), collapse = " "))
sh <- if (length(todo)) split(todo, rep_len(seq_len(min(k, length(todo))), length(todo))) else list()
cat("shards=", as.character(jsonlite::toJSON(unname(vapply(sh, paste, "", collapse = " ")))), "\n", sep = "")
cat("any=", if (length(todo)) "true" else "false", "\n", sep = "")
