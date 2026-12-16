## joc.161: truth ratings (ANON_ratings) joined to the sessions kept by the
## authors (ANON_sessions$keep, ANON_phases$keep) and to the presentation lists.
## A statement is "repeated" when it was in the list's phase-1 exposure
## (categorization) set; phase 1-4 = immediately, 1 day, 1 week, 1 month.
kb <- function(x) x %in% c(TRUE, "True", "TRUE")
s <- aux$sessions; s <- s[kb(s$keep), c("ID", "list_id")]
ph <- aux$phases; ph <- ph[kb(ph$keep), c("ID", "phase_id")]
pl <- aux$lists
ex <- unique(pl[pl$task == "categorization", c("list_id", "stim_id")]); ex$exposed <- 1L
d <- merge(raw, s, by = "ID")
d <- merge(d, ph, by = c("ID", "phase_id"))
d <- merge(d, ex, by = c("list_id", "stim_id"), all.x = TRUE)
d$repetition <- ifelse(is.na(d$exposed), "new", "repeated")
d$interval <- c("immediate", "1day", "1week", "1month")[d$phase_id]
d$rating <- as.integer(round(d$trating))
data <- d[!is.na(d$rating), ]
