## joc.393 Exp 2: the ratings of the 41 devices stand in one block of columns per condition
## (Teleo-k(U), Mech-k(U), Cont-k(U); one name is misspelt "Telelo-2(U)"), empty for the other
## two groups. Long format as in the authors' analysis.r (1 = functional, 2 = mechanistic,
## 3 = control); the scale labels "Not at all1", "Somewhat4", "Extremely Well7" -> 1, 4, 7.
v <- names(raw)[grepl("(U)", names(raw), fixed = TRUE)]
stopifnot(length(v) == 123)
cond <- c("functional", "mechanistic", "control")[as.numeric(raw$Condition)]
data <- do.call(rbind, lapply(v, function(x) data.frame(
  id = raw$ResponseId, condition = cond,
  block = ifelse(grepl("^Tel", x), "functional", ifelse(grepl("^Mech", x), "mechanistic", "control")),
  device = paste0("d", gsub("[^0-9]", "", x)),
  rating = suppressWarnings(as.numeric(gsub("[^0-9]", "", as.character(raw[[x]])))),
  stringsAsFactors = FALSE)))
data <- data[!is.na(data$rating), ]
stopifnot(all(data$condition == data$block))
