## first button press (or time-out) at the picture probe after Sentence 3, critical narratives (authors' script)
names(raw) <- gsub("[^A-Za-z0-9]+", ".", names(raw))
d <- raw[raw$Trial.type %in% "Critical" & raw$Screen.Name %in% "Experimental-probe" & raw$Zone.Type %in% c("response_keyboard", "timelimit_screen"), ]
d <- d[d$Timed.Out %in% 1 | d$Attempt %in% 1, ]
d$person <- d$Participant.Private.ID
d$rtms <- suppressWarnings(as.numeric(d$Reaction.Time))
d$corr <- ifelse(d$Timed.Out %in% 1, 0L, as.integer(d$Correct %in% 1))
d$Ambiguity <- unname(c("Amb" = "ambiguous", "sem-Unamb" = "item_matched", "Unamb" = "set_matched")[d$Condition])
data <- d[!is.na(d$Ambiguity) & d$person != 4328166, ]
