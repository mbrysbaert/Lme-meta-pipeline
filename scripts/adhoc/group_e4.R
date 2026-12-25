## Coding check, group E: joc.459 (does statementId belong to the statement shown? which of the two do type and feedback follow?)
## and joc.401 (people with very low accuracy: keys reversed, or no answer?). Counts only.
get <- function(u, f) { f <- file.path("tmp_adhoc", f); system2("curl", c("-sSL", "--retry", "3", "-o", f, shQuote(u))); f }
d <- read.csv(commandArgs(TRUE)[1]); cat(names(d), "\n"); print(table(d$sender)); 
d <- d[d$filter == "included", ]
for (p in unique(d$sender)) { x <- d[d$sender == p & d$statementId != "" & !is.na(d$statementId), ]; if (nrow(x) < 100) next
  k <- tapply(x$statementId, x$statement, function(v) length(unique(v)))
  cat("\n[", p, "]", nrow(x), "rows, ids", length(unique(x$statementId)), "statements", length(k), "; ids per statement:", paste(names(table(k)), table(k), sep = "x"), "\n")
  x$P <- substr(x$statementId, 1, 1); x$T <- substr(x$statementId, 2, 2)
  if ("type" %in% names(x)) print(table(id = x$P, type = x$type)); if ("feedback" %in% names(x)) print(table(id = x$T, feedback = x$feedback)) }
s <- d[d$sender != "Feedback Test" & d$statementId != "", ]; m <- d[d$sender == "Feedback Test", ]
one <- unique(d$id)[1]; for (p in unique(d$sender)) { x <- d[d$id == one & d$sender == p, intersect(c("sender", "statementId", "statement", "type", "feedback", "fbResp", "status"), names(d))]; x$statement <- substr(x$statement, 1, 45); print(head(x, 4), row.names = FALSE) }
w <- read.csv(get("https://osf.io/download/fhywn/", "w.csv")); w <- w[w$Type_trial == "experiment" & !(w$Catch_trials %in% "catch"), ]
a <- aggregate(cbind(cue = probecue_resp.corr, neutral = Neutralcue_resp.corr, probe = probe_resp.corr) ~ Participant, w, mean, na.action = na.pass, na.rm = TRUE)
z <- aggregate(cbind(probe = probe_resp.corr) ~ Participant, w[w$probecue_resp.corr %in% 1 & w$Neutralcue_resp.corr %in% 1, ], function(v) c(length(v), mean(v)))
a <- a[order(a$probe), ]; cat("\njoc401: mean accuracy per person, lowest 16 (no ids)\n"); print(round(head(a[, -1], 16), 2), row.names = FALSE); cat("RT missing share:", round(mean(is.na(w$probe_resp.rt)), 3), "; per person, lowest 10:", round(tapply(is.na(w$probe_resp.rt), w$Participant, mean)[as.character(a$Participant)][1:10], 2), "\n")
