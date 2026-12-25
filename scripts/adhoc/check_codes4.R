## Coding check, group A (25 Dec), second look: joc.368 immediate-recall files (FreePair5) and the authors' scripts; joc.245 delayed recall conditional on free (IFR) or serial (ISR) recall
options(width = 170)
get <- function(u) { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1); f <- tempfile(); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
pm <- function(d, dv, by, id) { s <- aggregate(d[[dv]], d[c(by, id)], mean, na.rm = TRUE); aggregate(list(mean = s$x), s[by], function(x) c(m = mean(x), n = length(x))) }
for (p in c("Experiment 1/FreePair5_data.rda", "Experiment 2/FreePair5_2_data.rda")) { cat("\n########", p, "\n"); try({ e <- new.env(); load(get(paste0("osf:spkhb:/", p)), e)
  for (n in ls(e)) { d <- as.data.frame(e[[n]]); cat("--", n, dim(d), "\n"); str(d, vec.len = 3)
    if (all(c("WMload", "LTMload") %in% names(d))) { print(table(d$WMload, d$LTMload, if ("pairtype" %in% names(d)) d$pairtype else 1, useNA = "ifany")); a <- grep("^ACC|^acc|corr", names(d), value = TRUE)[1]; i <- grep("^ID$|^id$|subj", names(d), value = TRUE)[1]
      if (!is.na(a) && !is.na(i)) { d$y <- as.numeric(as.character(d[[a]])); print(pm(d, "y", intersect(c("setsize", "WMload", "LTMload", "pairtype"), names(d)), i)) } } } }) }
for (p in c("Experiment 1/Analysis_Exp1.R", "Experiment 2/Analysis_Exp2.R")) { cat("\n########", p, "\n"); try(cat(substr(readLines(get(paste0("osf:spkhb:/", p)), warn = FALSE), 1, 220)[1:130], sep = "\n")) }
cat("\n######## 245\n"); try({ d <- read.csv(get("https://osf.io/download/yg8bw/")); d <- d[!is.na(d$DFR), ]; print(table(d$exp, paste("IFR", d$IFR_input, "ISR", d$ISR)))
  for (k in c("IFR_input", "ISR")) for (x in 1:5) { g <- d[d$exp == x & d[[k]] == 1, ]; g$f <- if (x < 5) g$ro else g$ft; s <- aggregate(DFR ~ f + cl + id, g, mean); cat("\n", k, "Exp", x, "\n"); print(aggregate(DFR ~ f + cl, s, mean)); if (x < 5) print(unlist(lapply(summary(aov(DFR ~ factor(f) * factor(cl) + Error(factor(id) / (factor(f) * factor(cl))), s))[-1], function(z) c(F = z[[1]][1, 4], p = z[[1]][1, 5])))) } })
