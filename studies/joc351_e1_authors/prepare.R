## joc.351 Exp 1, authors' sample: participants with at least 5 of 6 headphone-screening items correct
## (01_HearingTest.R) and an analysed recording of the motor task (participant list of the PLV files,
## 03_2AFC_data.R: "participants included for PLV analysis").
h <- rbind(aux$hear_clap[c("Participant Private ID", "Zone Type", "Response", "ANSWER")],
           aux$hear_whisper[c("Participant Private ID", "Zone Type", "Response", "ANSWER")])
h <- h[h$`Zone Type` %in% "response_button_text", ]
w1 <- function(x) sub("[^A-Z].*", "", toupper(trimws(x)))
score <- tapply(w1(h$Response) == w1(h$ANSWER), as.character(h$`Participant Private ID`), sum, na.rm = TRUE)
keep <- intersect(names(score)[score >= 5], sub("^s_", "", aux$plv$Subject))
data <- raw[as.character(raw$`Participant Private ID`) %in% keep, ]
