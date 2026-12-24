## joc.93: one row per person -> one row per lift. Column endings: first letter = label, second = mass (H heavy, L light);
## Pre_ ratings follow the first letter (8, 9 vs 5, 6), ratings after lifting the second.
long <- function(v, k) do.call(rbind, lapply(c("HH", "HL", "LH", "LL"), function(cc) data.frame(
  participant = raw$Participant, trial = k, label = ifelse(substr(cc, 1, 1) == "H", "heavy_label", "light_label"),
  mass = ifelse(substr(cc, 2, 2) == "H", "heavy", "light"),
  value = suppressWarnings(as.numeric(as.character(raw[[if (k == 0) paste0(v, "_", cc) else paste0(v, "_", k, "_", cc)]]))))))
r <- do.call(rbind, lapply(1:10, function(k) long("Rating", k)))
data <- do.call(rbind, lapply(split(r, r$participant), function(x) { x$value <- (x$value - mean(x$value, na.rm = TRUE)) / sd(x$value, na.rm = TRUE); x }))
