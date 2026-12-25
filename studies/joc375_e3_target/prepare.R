## joc.375 Exp 3: raw file = one table per person, each with its own header line, read here as plain lines.
## Only the people of the authors' final table (author, 25 Dec 2026): 30 of its 60 are in this file; the
## other 63 people in it come from an earlier version in which the coloured-target trials went wrong.
l <- raw[[1]]; l <- l[!is.na(l)]
h <- grep("uniqueSubID", l); e <- c(h[-1] - 1, length(l))
need <- c("uniqueSubID", "phase", "trialType", "rt", "correct")
data <- do.call(rbind, Map(function(b, z) {
  p <- try(read.csv(text = c(l[b:z], ""), colClasses = "character"), silent = TRUE)
  if (inherits(p, "try-error") || !all(need %in% names(p))) return(NULL)
  p <- p[, need]; p[p$trialType %in% as.character(0:6) & p$correct %in% c("0", "1", "99"), ]
}, h, e))
data <- data[data$uniqueSubID %in% aux$final$uniqueSubID, ]
data$rt <- as.numeric(data$rt); data$correct01 <- as.integer(data$correct == "1")
data$Trial <- c("0" = "low", "1" = "low", "2" = "high", "3" = "high", "4" = "target low", "5" = "target high", "6" = "baseline")[data$trialType]
