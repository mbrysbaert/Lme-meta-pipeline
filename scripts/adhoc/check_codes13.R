## joc.448 Exp 3: the paper's own accuracy model (time position 1-9 x side, authors' people) with the answer key of the file and with the right key
options(width = 170); r <- function(x) round(x, 3); suppressPackageStartupMessages(library(lme4))
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
cf <- function(m) print(r(summary(m)$coef))
gl <- function(f, d) glmer(f, d, family = binomial, control = glmerControl(optimizer = "bobyqa"))
script <- function(u, re, n = 40) { l <- readLines(get(u), warn = FALSE); i <- grep(re, l); cat(paste0(i, ": ", substr(trimws(l[i]), 1, 200))[seq_len(min(n, length(i)))], sep = "\n") }

sec("448 Exp 3 accuracy", { script("osf:zcwfs:/03_Experiment 3 - Time judgment/Accuracy_processing_Experiment_3.R", "glmer|time_position|response_side|cbPalette|sd\\(|< *200|random|Correct|merge|contrasts", 45)
  e <- new.env(); load(get("osf:zcwfs:/04_Comparison across experiments/02_Accuracy/Accuracy_data_cleaned_Exp3.RData"), e); y <- base::get(ls(e)[1], envir = e); cat("authors' cleaned file:", nrow(y), "trials,", length(unique(y$ppt_id)), "people,", length(unique(y$Stimulus)), "words\n")
  f <- get("https://osf.io/download/674e3cd69fc6a104a0f45408/"); p <- read.csv(f, sep = if (grepl(";", readLines(f, 1, warn = FALSE))) ";" else ",", encoding = "UTF-8", colClasses = "character"); names(p) <- c("Stimulus", "time_position"); p$tp <- as.numeric(sub(",", ".", p$time_position)); d <- read.csv(get("https://osf.io/download/3wtnu/"), check.names = FALSE, encoding = "UTF-8"); names(d) <- make.names(names(d))
  x <- d[d$Response %in% c("q", "p") & d$Screen.Name == "word" & d$display == "trial" & d$TimeType %in% c("past", "future") & d$Participant.Private.ID %in% y$ppt_id & d$Reaction.Time >= 200, ]; x$id <- factor(x$Participant.Private.ID)
  m <- ave(x$Reaction.Time, x$id); s <- ave(x$Reaction.Time, x$id, FUN = sd); x <- x[abs(x$Reaction.Time - m) <= 3 * s, ]; x$tp <- p$tp[match(x$Stimulus, p$Stimulus)]; cat("words without position:", unique(x$Stimulus[is.na(x$tp)]), "\n"); x <- x[!is.na(x$tp), ]; x$tp <- x$tp - mean(x$tp)
  x$S <- ifelse(x$Response == "p", .5, -.5); x$right <- as.numeric(x$Response == ifelse(x$Block == "B", "p", "q")); bad <- c("EHEMALS", "EINST", "EINSTMALS"); cat(nrow(x), "trials,", length(unique(x$id)), "people,", length(unique(x$Stimulus)), "words\n")
  sh <- function(n, z, v) { z$a <- z[[v]]; f <- summary(gl(a ~ tp * S + (1 | id) + (1 | Stimulus), z))$coef["tp:S", ]; cat(sprintf("%-45s OR = %.3f z = %.2f p = %.3g\n", n, exp(f[1]), f[3], f[4])) }
  sh("key of the file (paper: 1.879, 15.26)", x, "Correct"); sh("right key", x, "right"); sh("key of the file, without the 3 words", x[!x$Stimulus %in% bad, ], "Correct") })
