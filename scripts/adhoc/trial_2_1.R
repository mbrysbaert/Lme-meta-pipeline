## Trial of lme_eff_sizes 2.1 on real data (author, 26 Dec 2026). Run by trial_2_1.yml in a
## temporary copy of the repository; the results in studies/ are not touched.
## Every model is fitted once by the unchanged runner; 2.0 and 2.1 then get the same fit.
## Usage: Rscript trial_2_1.R <repository> <temporary copy> <output folder>
suppressPackageStartupMessages({ library(lme4); library(lmerTest) })
a <- commandArgs(trailingOnly = TRUE); repo <- a[1]; tmp <- a[2]; out <- a[3]
v20 <- new.env(); v21 <- new.env()
sys.source(file.path(repo, "R/lme_eff_sizes.R"), v20); sys.source(file.path(repo, "R/dev/lme_eff_sizes_2.1.R"), v21)
setwd(tmp); source("R/lme_eff_sizes.R"); source("R/run_experiment.R")
tab <- NULL; chk <- NULL; note <- NULL
for (s in basename(list.dirs("studies", recursive = FALSE))) {
  dir <- file.path("studies", s); st <- readRDS(file.path(repo, dir, "es_gaussian.rds"))
  r <- tryCatch(run_experiment(dir, force = TRUE), error = function(e) conditionMessage(e))
  for (k in c("gaussian", "route")) {
    ff <- file.path(dir, paste0("fit_", k, ".rds")); if (!file.exists(ff)) next
    f <- readRDS(ff); q <- function(v) tryCatch(suppressMessages(suppressWarnings(v$lme_eff_sizes(f, id = "participant", html = FALSE, quiet = TRUE))), error = function(e) conditionMessage(e))
    o <- list(q(v20), q(v21)); if (any(vapply(o, is.character, TRUE))) { note <- c(note, paste(s, k, "ERROR", unlist(Filter(is.character, o)))); next }
    x <- o[[1]]$effect_sizes; y <- o[[2]]$effect_sizes; b <- fixef(f)
    tab <- rbind(tab, data.frame(study = s, model = k, term = x$term, coefficient = x$coefficient, r_20 = x$r, lo_20 = x$ci_low, hi_20 = x$ci_high, p_20 = x$p,
      r_21 = y$r, lo_21 = y$ci_low, hi_21 = y$ci_high, p_21 = y$p, r_adj_21 = y$r_adj, R2_20 = x$R2, R2_21 = y$R2, flag = y$flag))
    if (k == "gaussian") { S <- st$effect_sizes; j <- match(paste(x$term, x$coefficient), paste(S$term, S$coefficient))
      chk <- rbind(chk, data.frame(study = s, n_stored = st$n_obs, n_now = o[[1]]$n_obs, largest_difference_r_stored_vs_20 = max(abs(S$r[j] - x$r), na.rm = TRUE))) }
    note <- c(note, paste0(s, " ", k, ": ", grep("empty cells", o[[2]]$caveats, value = TRUE)))
  }
}
num <- vapply(tab, is.numeric, TRUE); tab[num] <- lapply(tab[num], signif, 5)
write.csv(tab, file.path(out, "terms.csv"), row.names = FALSE); write.csv(chk, file.path(out, "check_stored.csv"), row.names = FALSE)
writeLines(c(note, ""), file.path(out, "notes.txt")); print(chk); cat(note, sep = "\n")
