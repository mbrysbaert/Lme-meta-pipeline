## joc.344: one file per participant with the target trials; as in the authors' Analyses_Fig2.py: correct = answer equals the tone,
## RT = recorded time minus the interval before the target (missing when there was no answer or it came before the tone)
data <- raw
data$id <- substr(data$.source, 1, 4)
data$sdms <- paste0("sd", c(per = 0, gaus25 = 25, gaus50 = 50, gaus75 = 75, gaus100 = 100, gaus150 = 150)[as.character(data$Distribution)])
data$acc <- as.numeric(data$stimtype == data$resp)
data$RTms <- as.numeric(data$rt) * 1000 - as.numeric(data$ITI)
data$RTms[data$RTms <= 0] <- NA
