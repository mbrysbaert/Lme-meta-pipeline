## joc.511: diagnosis from participant_info.csv; task transition of the voluntary trials rebuilt as in the
## authors' 01_preprocessing.Rmd (first trial of every phase has none)
d <- raw[order(raw$subjectID, raw$trialnr), ]
info <- aux[["info"]]
d$Diagnosis <- info$group[match(d$subjectID, info$subjectID)]
d$rt <- suppressWarnings(as.numeric(d$rt))
lag1 <- function(x) c(NA, x[-length(x)])
key <- paste(d$subjectID, d$block, d$phase)
prev <- lag1(as.character(d$task)); prev[key != lag1(key)] <- NA
d$switched <- as.numeric(prev != d$task)
d$Transition <- ifelse(is.na(prev), NA, ifelse(d$switched == 1, "switch", "repeat"))
data <- d
