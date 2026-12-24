## authors' cleaning (leavis_ex1_code.R, leavis_ex2_dt_code.R): instructions and practice out, repeated responses to one pulse out,
## the word of a trial copied to the row of the pulse ("vts") that follows it
d <- raw
d <- d[!grepl("Familiarization|Instructions|Tactile|sample|start|P|change|end", d$Block), ]
s <- as.character(d$Stim); s[is.na(s)] <- ""; N <- length(s)
for (i in 1:(N - 2)) { if (s[i + 1] == s[i]) s[i + 1] <- "deleterow"; if (s[i + 2] == s[i]) s[i + 2] <- "deleterow" }
d$Stim <- s; d <- d[s != "deleterow", ]
w <- which(grepl("words|AV|A-only", d$Trial)); w <- w[w < nrow(d)]
d$Word <- NA; d$Word[w + 1] <- sub("[.].*", "", sub(".*, *", "", d$Stim[w]))
d <- d[d$Trial == "vts", ]
d$SNR <- ifelse(grepl("SNR10|easy", d$Block), "easy", "hard")
d$Modality <- ifelse(grepl("AV", d$Block), "AV", "audio")
d$acc <- as.numeric(d$Error == "C")
data <- d
