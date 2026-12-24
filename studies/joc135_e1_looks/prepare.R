## joc.135: looks to the critical object and to the distractors, computed from the fixation reports. The authors' time-course
## matrices count only trials with a fixation on the object, so that their trial and subject numbers can shift; not used here.
## Window 200-1050 ms after the onset of the critical word (the authors' 50-ms bins 200 to 1000).
looks <- function(x) {   # x: id, trial, item, type, colour, s, e (relative to the word), roi (targ, dist, other)
  x$ov <- pmax(0, pmin(x$e, 1049) - pmax(x$s, 200) + 1) / 850
  k <- paste(x$id, x$trial); one <- x[!duplicated(k), ]; kk <- paste(one$id, one$trial)
  s <- function(r) { v <- tapply(x$ov * (x$roi == r), k, sum); as.numeric(v[kk]) }
  base <- one[c("id", "trial", "item", "type", "colour")]
  rbind(data.frame(base, object = "dist", look = s("dist") / 3), data.frame(base, object = "targ", look = s("targ")))
}
a <- as.character(raw$CURRENT_FIX_INTEREST_AREA_LABEL)
data <- looks(data.frame(id = raw$participant, trial = raw$trial, item = raw$critical_onset, type = ifelse(raw$condition == "exp", "competitor", "referent"), colour = "none",
  s = raw$CURRENT_FIX_START - raw$critical_onset, e = raw$CURRENT_FIX_END - raw$critical_onset,
  roi = ifelse(a == "TARGET", "targ", ifelse(grepl("^dist", a), "dist", "other"))))
