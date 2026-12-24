e2 <- aux[["e2"]]
k <- intersect(names(raw), names(e2))
data <- rbind(cbind(raw[, k], lang = "within"), cbind(e2[, k], lang = "across"))
data$pp <- paste(data$lang, data$ID)
