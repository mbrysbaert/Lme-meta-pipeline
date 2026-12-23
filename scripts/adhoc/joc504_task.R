## joc.504: which part of a file is the reactive and which the predictive task, and what `ins` means
a <- commandArgs(TRUE)
d <- read.csv(a[1]); d$row <- seq_len(nrow(d)); d$part <- ceiling(d$row / 324)
n <- function(x) suppressWarnings(as.numeric(as.character(x)))
q <- d[d$trial_type != "question", ]
f <- function(x) round(mean(n(x), na.rm = TRUE), 3)
for (k in split(q, paste(q$part, q$block))) {
  hi <- (k$tone == "hi") == (k$targ_pos == "right"); r <- mean(hi[k$trial <= 40]) > .5
  un <- hi != r; s <- cut(k$trial, c(0, 27, 53, 80))
  cat("part", k$part[1], "block", k$block[1], "| ins", unique(k$ins), "env", unique(k$env), "| n", nrow(k), "iti", f(k$iti),
      "isi", f(n(k$isi_end) - n(k$isi_start)), "sound-stim", f(n(k$stim_start) - n(k$sound_start)), "stim-resp", f(n(k$resp_start) - n(k$stim_start)),
      "resp window", f(n(k$resp_end) - n(k$resp_start)), "| correct", f(k$correct), "rt", f(k$trial_rt), "rt sd", round(sd(n(k$trial_rt)), 3),
      "| resp matches target", f(as.character(k$trial_resp) == as.character(k$targ_pos)),
      "| unexpected per section", tapply(un, s, sum), "| exp column agrees", f((k$trial_type == "unexp") == un), "\n")
}
print(d[d$trial_type == "question", c("part", "block", "ins", "env", "trial", "trial_resp", "correct")])
