## joc.122: numbers are padded with blanks; test block codes from the authors' Description.txt
names(raw)[1:8] <- c("Stim", "Day", "Speed", "Block", "Trial", "RT", "Required", "Performed")
for (v in c("Day", "Speed", "Block", "Trial", "RT", "Required", "Performed")) raw[[v]] <- suppressWarnings(as.numeric(trimws(raw[[v]])))
raw$SOR <- c("Sitting", "0%", "50%", "75%", "Earlier", "Later")[raw$Block]
raw$Speed <- paste0("v", raw$Speed)
raw$Correct <- ifelse(is.na(raw$Required), NA, ifelse(is.na(raw$Performed), 0, as.integer(raw$Required == raw$Performed)))
raw$Match <- ifelse(raw$Required == 1, "match", "nonmatch")
data <- raw[!is.na(raw$Required), ]
