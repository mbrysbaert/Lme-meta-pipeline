## joc.393 Exp 1: one row per participant with 41 ratings (understanding-<device>);
## long format, one row per participant and device, as in the authors' preprocess().
v <- grep("^understanding-", names(raw), value = TRUE)
stopifnot(length(v) == 41)
data <- do.call(rbind, lapply(v, function(x) data.frame(
  id = raw$id, condition = raw$condition, device = sub("^understanding-", "", x),
  rating = suppressWarnings(as.numeric(as.character(raw[[x]]))), stringsAsFactors = FALSE)))
data <- data[!is.na(data$rating), ]
