## joc.157 Study 1: one row per person, one column per triplet (code of the strategy) -> long
sub <- raw[["Subject"]]; tr <- setdiff(names(raw), "Subject")
g <- lapply(tr, function(k) {
  z <- as.integer(regmatches(k, gregexpr("[1-9]", k))[[1]][1:3])
  if (anyNA(z)) return(NULL)
  dir <- if (all(diff(z) > 0)) "Ascending" else if (all(diff(z) < 0)) "Descending" else "Mixed"
  data.frame(Subject = sub, Triplet = paste(z, collapse = " "), Direction = dir,
             Distance = if (diff(range(z)) == 2) "1" else "2", memory = as.integer(raw[[k]] == 1))
})
data <- do.call(rbind, g)
data <- data[!is.na(data$memory), ]
