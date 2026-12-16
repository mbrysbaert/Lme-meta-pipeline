## headers and values carry literal quotes in these .txt files: strip them
names(raw) <- gsub("^X\\.|\\.$", "", gsub("[\"']", "", names(raw)))
for (v in names(raw)) if (is.character(raw[[v]])) raw[[v]] <- gsub("\"", "", raw[[v]])
## joc.207 Exp 1: one row per trial with presented (Sol1-5) and recalled
## (Rsp1-5) words; reshaped to one row per serial position, correct = word
## recalled in its own position. Trial number = row order within participant.
raw$trial <- ave(raw$id, raw$id, FUN = seq_along)
L <- lapply(1:5, function(p) data.frame(id = raw$id, trial = raw$trial,
  Similarity = raw$Similarity, pos = p, word = raw[[paste0("Sol", p)]],
  correct = as.integer(raw[[paste0("Sol", p)]] == raw[[paste0("Rsp", p)]])))
data <- do.call(rbind, L)
