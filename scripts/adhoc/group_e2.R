## Coding check, group E: joc.375 Exp 3, the header lines with a stray quotation mark, and the people who are
## in the raw file but not in the authors' final table (60 of 96).
get <- function(u, f) { system2("curl", c("-sSL", "--retry", "3", "-o", f, shQuote(u))); f }
l <- readLines(get("https://osf.io/download/qvckx/", "tmp_adhoc/e3.csv"), warn = FALSE)
fin <- as.data.frame(readxl::read_excel(get("https://osf.io/download/pmqjx/", "tmp_adhoc/fin.xlsx")))
h <- grep("uniqueSubID", l); odd <- h[grepl('"', substr(l[h], 1, 12))]
for (i in odd) { cat("ODD", i, "\n"); for (j in 1) cat(substr(gsub("[A-Za-z0-9]{20,}", "<id>", l[i + 0:2]), 1, 150), sep = "\n"); cat("nfields:", lengths(strsplit(l[i], ",")), "\n") }
l <- gsub('^"?rt"+,', "rt,", l)
e <- c(h[-1] - 1, length(l)); need <- c("uniqueSubID", "phase", "trialType", "target_type", "distractorValue", "instructType", "rt", "correct", "DateTime")
d <- do.call(rbind, Map(function(b, e) { p <- try(read.csv(text = c(l[b:e], ""), colClasses = "character"), silent = TRUE)
  if (inherits(p, "try-error") || !all(need %in% names(p))) { cat("block", b, "not read\n"); return(NULL) }
  p <- p[, need]; p[p$trialType %in% as.character(0:6) & p$correct %in% c("0", "1", "99"), ] }, h, e))
d$rt <- as.numeric(d$rt); d$ok <- d$correct == "1"; d$fin <- d$uniqueSubID %in% fin$uniqueSubID
s <- do.call(rbind, by(d, d$uniqueSubID, function(p) data.frame(fin = p$fin[1], n = nrow(p), acc = mean(p$ok[p$correct != "99"]), to = mean(p$correct == "99"), fast = mean(p$rt < 150, na.rm = TRUE), rt = mean(p$rt[p$ok]), date = substr(p$DateTime[1], 1, 9))))
cat("people", nrow(s), "in final table", sum(s$fin), "of", nrow(fin), "\n")
print(aggregate(cbind(n, acc, to, fast, rt) ~ fin, s, function(v) round(quantile(v, c(0, .25, .5, .75, 1)), 2)))
print(table(s$date, s$fin))
for (g in c(TRUE, FALSE)) { q <- d[d$fin == g & d$correct != "99", ]; cat("in final table:", g, "\n")
  a <- aggregate(cbind(acc = ok) ~ phase + trialType + instructType, q, mean); b <- aggregate(rt ~ phase + trialType + instructType, q[q$ok & q$rt > 150, ], mean)
  print(merge(b, a)) }
