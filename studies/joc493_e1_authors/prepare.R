## joc.493: the authors' sample (175 of 244), rebuilt from Study1_Analysis_Code.R
o <- raw[as.character(raw$trial_number) == "1" & !is.na(raw$trial_number), ]
tr <- raw[!is.na(raw$response), ]
m <- tapply(tr$response_time, tr$sub, mean, na.rm = TRUE)
drop <- unique(c(o$sub[which(o$practice_response < 3.5)], o$sub[which(o$seriousness_response == "Helemaal niet ernstig")],
                 as.integer(names(m)[abs(m - mean(m)) > 3 * sd(m)])))
data <- raw[!(raw$sub %in% drop), ]
