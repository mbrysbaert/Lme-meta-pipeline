## joc.101: decide / intend stand side by side in one row per person -> one row per judgement
raw$id <- seq_len(nrow(raw))
z <- function(v) ifelse(is.na(v), 0, v)   # not selected = empty
data <- do.call(rbind, lapply(c("decide", "intend"), function(j) do.call(rbind, lapply(c("program", "emissions"), function(f)
  data.frame(id = raw$id, judgment = j, focus = f, resp = z(raw[[paste0(j, "_", f)]]))))))
