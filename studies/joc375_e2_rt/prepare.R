## joc.375 Exp 2: the three Prolific batches have different column sets (stacking by file
## failed); keep the columns the analysis needs and stack them.
need <- c("uniqueSubID", "Version", "phase", "distractorValue", "instructType", "rt", "correct")
grab <- function(x) { for (n in setdiff(need, names(x))) x[[n]] <- NA; x[, need] }
data <- rbind(grab(raw), grab(aux$b3), grab(aux$bf))
