## joc.263 Exp 2: one row per parity digit from the wide RTparityK /
## RepCorrParityK columns (K = digit position in the 12-s parity phase).
ks <- sort(as.integer(sub("RTparity", "", grep("^RTparity[0-9]+$", names(raw), value = TRUE))))
keep <- c("NumSujet", "Block", "Span", "Index", "RepCorrTrial")
data <- do.call(rbind, lapply(ks, function(k) {
  d <- raw[, keep]
  d$position <- k
  d$rt <- suppressWarnings(as.numeric(raw[[paste0("RTparity", k)]]))
  d$correct <- suppressWarnings(as.integer(raw[[paste0("RepCorrParity", k)]]))
  d[!is.na(d$rt), ]
}))
