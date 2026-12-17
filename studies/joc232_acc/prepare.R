## joc.232: E-Prime export; names like Condition[Trial] are normalised.
names(raw) <- gsub("[^A-Za-z0-9]+", "_", names(raw))
d <- raw[!is.na(raw$Condition_Trial_) & raw$Condition_Trial_ %in% c("congruent", "incongruent") &
         raw$Running_Block_ == "StroopBlockCounterbalance", ]
d$correct <- as.integer(d$StroopSlide_RESP_Trial_ == d$CorrectResp_Trial_)
d$rt <- as.numeric(d$StroopSlide_RT_Trial_)
d$congruency <- d$Condition_Trial_
d$list <- ifelse(d$Running_Trial_ == "ListemitKontingenz", "MC", "PC50")
d$word <- d$StroopWord_Trial_
data <- d
