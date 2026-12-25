## joc.153 Exp 2, authors' sample: at least 60% correct over all trials (LetterSearch_Analysis_Experiment-2.R, lines 40-45); 97 of 131 people
m <- tapply(raw$acc, raw$Subject, mean)
data <- raw[as.character(raw$Subject) %in% names(m)[m >= .6], ]
if (length(unique(data$Subject)) != 97) stop("not the 97 people of the paper")
