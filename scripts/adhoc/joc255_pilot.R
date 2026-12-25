## joc.255 pilot (E-Prime): which blocks belong to which mapping, and what the trial codes mean
a <- commandArgs(TRUE)
d <- utils::read.table(a[1], sep = "\t", header = TRUE, quote = "", comment.char = "", fill = TRUE, check.names = FALSE, stringsAsFactors = FALSE)
cat(nrow(d), "x", ncol(d), " subjects", length(unique(d$Subject)), "\n")
sh <- function(...) print(table(..., useNA = "ifany"))
sh(d[["Procedure[Trial]"]], d$BlockNr); sh(d$BlockType, d$BlockNr); sh(d$TrialTransition, d$Accuracy)
for (v in c("TaskChoice", "TaskChoice_NEW", "ForcedTask", "LagTaskChoice", "Procedure[Block]", "Procedure[LogLevel5]", "Running[Trial]")) { cat(v, "\n"); print(head(sort(table(d[[v]], useNA = "ifany"), decreasing = TRUE), 12)) }
print(summary(as.numeric(d$SOA))); print(summary(as.numeric(d$ReactionTime))); print(head(d[, c("Subject", "BlockNr", "TrialNr", "TaskChoice", "TrialTransition", "SOA", "ReactionTime", "Accuracy", "TotalRepetition", "Repetitioncounter")], 25))
g <- d[d$BlockType == 1 & d$TrialTransition %in% c(0, 1) & d$Accuracy == 1, ]
print(aggregate(as.numeric(g$TrialTransition), list(half = as.numeric(g$BlockNr) > 7), mean))
