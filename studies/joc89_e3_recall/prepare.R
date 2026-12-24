## authors' cleaning (leavis_ex3_recall_code.R): the noise row before a list gives the SNR; the last two words of a list are not scored
s <- as.character(raw$Stim); k <- grepl("noise", s)
last <- cummax(ifelse(k, seq_along(s), 0)); last[last == 0] <- NA
raw$SNR <- ifelse(grepl("10", s[last]), "easy", "hard")
d <- raw[!is.na(raw$Word) & raw$Word != "" & raw$Recall %in% c("0", "1"), ]
d <- d[!(d$Length == d$ItemNum | d$Length == d$ItemNum + 1), ]
d$Modality <- ifelse(d$modality == "mov", "AV", "audio"); d$rec <- as.numeric(d$Recall)
data <- d
