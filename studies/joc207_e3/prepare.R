## headers and values carry literal quotes in these .txt files: strip them
names(raw) <- gsub("^X\\.|\\.$", "", gsub("[\"']", "", names(raw)))
for (v in names(raw)) if (is.character(raw[[v]])) raw[[v]] <- gsub("\"", "", raw[[v]])
## joc.207 Exp 3: one row per trial with correct1-5; reshaped to one row per
## serial position.
L <- lapply(1:5, function(p) data.frame(id = raw$id, trial = raw$trial,
  cond = raw$cond, pos = p, correct = as.integer(raw[[paste0("corr", p)]])))
data <- do.call(rbind, L)
