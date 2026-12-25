## coding of the authors' dataPreprocessing_online.py: trialtype I...R = ignored repetition, I...C = its control;
## context repeated = same context sound in prime and probe; RT minus 0.828 s; probes after a correct prime only
num <- function(x) suppressWarnings(as.numeric(x))
d <- raw[!is.na(num(raw$primecontext)) & num(raw$primecontext) > 0, ]
nctx <- tapply(d$primecontext, d$.source, function(x) length(unique(x)))
cat("contexts per person: "); print(table(nctx, useNA = "ifany"))
d$Variability <- ifelse(nctx[d$.source] > 2, "high", "low")
tt <- as.character(d$trialtype)
d$TrialType <- ifelse(grepl("^I.*R$", tt), "ignored_repetition", ifelse(grepl("^I.*C$", tt), "control", NA))
d$Context <- ifelse(num(d$primecontext) == num(d$probecontext), "repeated", "changed")
d$rtms <- (num(d[["probestimuliresponse.rt"]]) - 0.828) * 1000
d$corr <- as.integer(num(d[["probestimuliresponse.corr"]]) == 1)
data <- d[!is.na(d$TrialType) & num(d[["primestimmuliresponse.corr"]]) %in% 1, ]
