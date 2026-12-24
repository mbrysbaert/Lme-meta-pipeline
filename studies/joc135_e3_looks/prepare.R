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
on <- aux[["onsets"]]; cl <- function(v) gsub("[^A-Za-z0-9_.]", "", as.character(v))
onset <- as.numeric(on$critical_onset)[match(cl(raw$TargetWord), cl(on$TargetWord))]
type <- ifelse(grepl("^filler", cl(raw$TargetWord)), "referent", "competitor")
X <- raw$X; Y <- raw$Y; l <- X >= 141 & X <= 371; r <- X >= 653 & X <= 883; u <- Y >= 77 & Y <= 307; b <- Y >= 461 & Y <= 691
aoi <- ifelse(l & u, 1, ifelse(r & u, 2, ifelse(r & b, 3, ifelse(l & b, 4, 0)))); aoi[is.na(aoi)] <- 0
data <- looks(data.frame(id = raw$participant, trial = raw$TRIAL_INDEX, item = cl(raw$TargetWord), type = type, colour = ifelse(grepl("_color", raw$target), "color", "line"),
  s = raw$CURRENT_FIX_START - onset, e = raw$CURRENT_FIX_END - onset, roi = ifelse(aoi == 0, "other", ifelse(aoi == raw$p1, "targ", "dist"))))
