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
nm <- function(v) sub("_(color|line)[.]bmp$", "", as.character(v))
target <- sub("[.]wav$", "", sub("^(fillertarget|target)_", "", cl(raw$TargetWord)))
o <- nm(raw$FixPosN)
data <- looks(data.frame(id = raw$Subject, trial = raw$TrianNum, item = cl(raw$TargetWord), type = type, colour = ifelse(grepl("_color", raw$fig1), "color", "line"),
  s = raw$FixStart - onset, e = raw$FixEnd - onset, roi = ifelse(o == "background", "other", ifelse(o == target, "targ", "dist"))))
