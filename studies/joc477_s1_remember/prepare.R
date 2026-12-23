## joc.477 Study 1: one summary sheet per participant, column names differ between sheets and workbooks
pick <- function(...) { v <- rep(NA_character_, nrow(raw))
  for (n in intersect(c(...), names(raw))) v <- ifelse(is.na(v), as.character(raw[[n]]), v)
  v }
d <- data.frame(id = paste(raw$.source, raw$.sheet), Picture = pick("pictures", "image 1"),
                Pair = pick("task", "METADATA"), conf = as.numeric(pick("conf")), acc = as.numeric(pick("Correct")),
                timeout = pick("time out", "Timed Out"),
                Response = pick("response", "Remenber response", "Remember response"), stringsAsFactors = FALSE)
d$Pair <- gsub("[^ABX-]", "", d$Pair)            # A-A' and A-B' without the quotation mark
d$Remembering <- ifelse(grepl("YES", d$Response), "yes", ifelse(grepl("NO", d$Response), "no", NA))
d$Accuracy <- ifelse(d$acc == 1, "correct", "incorrect")
data <- d[!(d$timeout %in% "1"), ]                # no recognition decision on these trials
