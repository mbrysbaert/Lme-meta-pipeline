## joc.101: decide / intend stand side by side in one row per person -> one row per judgement
raw$id <- seq_len(nrow(raw))
z <- function(v) ifelse(is.na(v), 0, v)   # not selected = empty
data <- rbind(data.frame(raw, judgment = "decide", resp = z(raw$decide)), data.frame(raw, judgment = "intend", resp = z(raw$intend)))
