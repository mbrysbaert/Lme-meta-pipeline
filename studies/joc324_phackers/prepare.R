## joc.324: the authors' item file lost 2 of the 88 people (their script drops two header rows that this raw file
## does not have). Long format from the raw file: one row per person, Tweet and time.
it <- grep("(Pre|Post)_1$", names(raw), value = TRUE, ignore.case = TRUE)
data <- do.call(rbind, lapply(it, function(k) data.frame(ResponseId = raw$ResponseId, Condition = raw$Condition, item = k, rating = as.numeric(raw[[k]]))))
data$Time <- ifelse(grepl("pre_1$", data$item, ignore.case = TRUE), "pre", "post")
data$tweet <- tolower(sub("[.]?(Pre|Post)_1$", "", data$item, ignore.case = TRUE))
data$tweet[data$tweet == "imo.tomlee"] <- "imp.tomlee"; data$tweet[data$tweet == "pol.rapidup"] <- "pol.equaliq"   # same Tweet, other name afterwards
data$Truth <- ifelse(grepl("^real", data$tweet), "real", "fake")
data <- data[!is.na(data$rating), ]
