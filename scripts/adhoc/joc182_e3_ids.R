## joc.182 Exp 3a and 3b: more values of uniqueID than files (29 in 24, 25 in 24). One person with two ids? People are named by file number.
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
for (e in c("e3a", "e3b")) { F <- yaml::read_yaml(paste0("studies/joc182_", e, "/spec.yaml"))$data$files
  D <- lapply(F, function(z) { f <- tempfile(); utils::download.file(z$url, f, mode = "wb", quiet = TRUE); utils::read.csv(f) }); names(D) <- sub(".*/([0-9]+)_.*", "\\1", vapply(F, `[[`, "", "file"))
  k <- vapply(D, function(d) length(unique(d$uniqueID)), 1L); cat("\n####", e, ": files", length(D), " files with two or more ids:", sum(k > 1), " ids in two or more files:", sum(table(unlist(lapply(D, function(d) unique(d$uniqueID)))) > 1), "\n")
  for (i in which(k > 1)) { d <- D[[i]]; g <- match(d$uniqueID, unique(d$uniqueID)); cat("\nfile", names(D)[i], " rows", nrow(d), " subject numbers", length(unique(d$subject)), " ages", length(unique(d$age)), " genders", length(unique(d$gender)), "\n")
    print(table(id = g, history = d$color_history)); cat("first and last row of each id:", paste(tapply(seq_along(g), g, function(z) paste(range(z), collapse = "-")), collapse = ", "), "| median RT (ms):", round(1000 * tapply(d$rt, g, median, na.rm = TRUE)), "\n") }
  cat("\nfiles with one id: rows per level of history\n"); print(table(vapply(D[k == 1], function(d) paste(table(d$color_history), collapse = " + "), ""))) }
