## joc.504: task (from tone to gratings 0.8 s in the reactive and 1.8 s in the predictive task, where the response
## comes before the gratings; `ins` True = true information, checked with the counts of unexpected trials), section of the block (1-27, 28-53, 54-80) and the tone-location rule of the first half of the block
raw$part <- ceiling(ave(seq_len(nrow(raw)), raw$.source, FUN = seq_along) / 324)
d <- raw[raw$trial_type != "question", ]
d$trial <- as.numeric(d$trial)
num <- function(x) suppressWarnings(as.numeric(as.character(x)))   # some files hold text in the time columns
isi <- num(d$stim_start) - num(d$sound_start)
half <- paste(d$.source, d$part)   # the tasks follow each other, 324 rows each; the interval is missing on 2 trials
isi <- ave(isi, half, FUN = function(x) stats::median(x, na.rm = TRUE))
d$Task <- ifelse(isi > 1.3, "predictive", "reactive")
d$Environment <- ifelse(d$env == "vol", "reversal", "stable")
d$Prior <- ifelse(tolower(as.character(d$ins)) == "true", "true", "false")
d$Phase <- ifelse(d$trial <= 27, "initial", ifelse(d$trial <= 53, "middle", "last"))
d$bl <- paste(d$.source, d$Task, d$block)
d <- d[order(d$bl, d$trial), ]
high_right <- (d$tone == "hi") == (d$targ_pos == "right")
rule <- tapply(high_right[d$trial <= 40], d$bl[d$trial <= 40], mean)   # share of high tone - right target, first half
r <- as.numeric(rule[d$bl])
d$Expected <- ifelse(high_right == (r > 0.5), "expected", "unexpected")
resp_ok <- d$trial_resp %in% c("left", "right")
d$choice <- ifelse(resp_ok, as.numeric(((d$tone == "hi") == (d$trial_resp == "right")) == (r > 0.5)), NA)
## switch: a choice that differs from the choices on each of the four preceding trials of the block
d$switched <- NA_real_
for (i in split(seq_len(nrow(d)), d$bl)) if (length(i) > 4) for (k in 5:length(i)) {
  p <- d$choice[i[(k - 4):(k - 1)]]; now <- d$choice[i[k]]
  if (!anyNA(c(p, now))) d$switched[i[k]] <- as.numeric(all(p != now))
}
d$rtms <- num(d$trial_rt) * 1000
data <- d
