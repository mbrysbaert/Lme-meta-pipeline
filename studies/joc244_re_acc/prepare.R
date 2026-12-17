## joc.244 re-analysis: the young-adult groups of Schuch & Konrad (2017; 32
## participants, E-xx) and Schuch (2016; 24 participants, Eneu-xx) pooled, as
## in the paper (N = 56). Both files have the same columns; Subject codes differ.
b <- aux$set2
stopifnot(identical(names(raw), names(b)))
data <- rbind(raw, b)
