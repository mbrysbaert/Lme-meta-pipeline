## Coding check of 25 Dec, group D: joc.448 Exp 3, answer key of EHEMALS, EINST, EINSTMALS (0% correct with the right key, 100% with the left key)
options(width = 170); r <- function(x) round(x, 3); suppressPackageStartupMessages(library(lme4))
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
cf <- function(m) print(r(summary(m)$coef))
gl <- function(f, d) glmer(f, d, family = binomial, control = glmerControl(optimizer = "bobyqa"))
script <- function(u, re, n = 40) { l <- readLines(get(u), warn = FALSE); i <- grep(re, l); cat(paste0(i, ": ", substr(trimws(l[i]), 1, 200))[seq_len(min(n, length(i)))], sep = "\n") }

for (j in 1:3) sec(paste("448 Exp", j), { d <- read.csv(get(c("https://osf.io/download/uvgje/", "https://osf.io/download/mfkqx/", "https://osf.io/download/3wtnu/")[j]), check.names = FALSE, encoding = "UTF-8"); names(d) <- make.names(names(d)); d$tt <- if (j == 1) d$time_category else d$TimeType
  x <- d[d$Response %in% c("q", "p") & d$Screen.Name == "word" & d$tt %in% c("past", "future"), ]; x$id <- factor(x$Participant.Private.ID); print(table(x$Block, x$Answer, useNA = "ifany"))
  k <- aggregate(Answer ~ id + Block, x, function(v) names(sort(-table(v)))[1]); names(k)[3] <- "key"; cat("keys per person:", table(table(k$id)), "| two different keys:", mean(tapply(k$key, k$id, function(v) length(unique(v)) == 2)), "\n"); x <- merge(x, k)
  cat("answer in the file differs from the key of the block:\n"); print(table(x$Stimulus[x$Answer != x$key], x$key[x$Answer != x$key])); x$ok <- as.numeric(x$Response == x$key); cat("Correct in the file = own score:", mean(x$ok == x$Correct), "\n"); s <- x[x$Stimulus %in% c("EHEMALS", "EINST", "EINSTMALS"), ]; if (nrow(s)) print(r(tapply(s$ok, list(s$Stimulus, s$Response), mean)))
  x$C <- ifelse(x$tt == "future", .5, -.5); x$S <- ifelse(x$Response == "p", .5, -.5); x <- x[x$Reaction.Time >= 200, ]
  for (v in c("Correct", "ok")) { cat("accuracy scored by", v, "\n"); print(r(tapply(x[[v]], list(x$tt, x$Response), mean))); x$a <- x[[v]]; cf(gl(a ~ C * S + (1 | id) + (1 | Stimulus), x)); z <- x[x$a == 1, ]; cat("RT\n"); print(r(tapply(z$Reaction.Time, list(z$tt, z$Response), mean))); cf(lmer(log(Reaction.Time) ~ C * S + (1 | id) + (1 | Stimulus), z)) } })
