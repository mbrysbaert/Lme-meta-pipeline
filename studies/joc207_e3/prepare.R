## joc.207 Exp 3: one row per trial with correct1-5; reshaped to one row per
## serial position.
L <- lapply(1:5, function(p) data.frame(id = raw$id, trial = raw$trial,
  cond = raw$cond, pos = p, correct = raw[[paste0("corr", p)]]))
data <- do.call(rbind, L)
