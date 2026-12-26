## test_examples.R ---------------------------------------------------------------
## The unchanged runner (R/run_experiment.R) on the four example sets, once with
## 2.0 and once with 2.1 as R/lme_eff_sizes.R, each in a temporary copy of R/ and
## examples/. Shows that the runner accepts 2.1 and what changes. (The results
## stored in examples/ are compared with a fresh run of 2.0.)
## Run from the root: Rscript R/dev/test_examples.R
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
root <- getwd(); sets <- c("toy", "sim_2x2/rt", "sim_2x2/accuracy", "sim_2x2/rating")
go <- function(file, lab) {
  tmp <- file.path(tempdir(), lab); dir.create(tmp)
  file.copy(file.path(root, c("R", "examples")), tmp, recursive = TRUE); unlink(file.path(tmp, "R/dev"), recursive = TRUE)
  file.copy(file.path(root, file), file.path(tmp, "R/lme_eff_sizes.R"), overwrite = TRUE)
  setwd(tmp); on.exit(setwd(root)); env <- new.env(); sys.source("R/lme_eff_sizes.R", env); sys.source("R/run_experiment.R", env)
  for (nm in sets) suppressMessages(suppressWarnings(env$run_experiment(file.path("examples", nm), force = TRUE)))
  tmp
}
A <- go("R/lme_eff_sizes.R", "v20"); B <- go("R/dev/lme_eff_sizes_2.1.R", "v21"); out <- NULL
for (nm in sets) for (f in c("es_gaussian.rds", "es_route.rds")) {
  if (!file.exists(file.path(root, "examples", nm, f))) next
  s <- readRDS(file.path(root, "examples", nm, f)); a <- readRDS(file.path(A, "examples", nm, f)); b <- readRDS(file.path(B, "examples", nm, f))
  stopifnot(a$version == "Version 2.0", b$version == "Version 2.1")
  x <- a$effect_sizes; y <- b$effect_sizes; k <- x$coefficient %in% c("C3", "C4") & is.finite(x$r)
  out <- rbind(out, data.frame(set = paste(nm, sub("es_(.*).rds", "\\1", f)), n_stored = s$n_obs, n_now = a$n_obs, term = x$term, coef = x$coefficient,
    r_stored = s$effect_sizes$r, r_2.0 = x$r, r_2.1 = y$r, p_2.0 = x$p, p_2.1 = y$p, lo_2.0 = x$ci_low, lo_2.1 = y$ci_low, hi_2.0 = x$ci_high, hi_2.1 = y$ci_high)[k, ])
}
write.csv(out, "R/dev/out/test_examples.csv", row.names = FALSE); options(width = 190)
print(cbind(out[1:5], round(out[-(1:5)], 4)), row.names = FALSE)
