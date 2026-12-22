## joc.351 Exp 1: were the participants whom the authors dropped (118 of 186) worse participants?
## Three questions, answered from the shared zip (22 Dec, asked by the author):
##  1. quality of the recognition test, kept vs dropped, on indicators that do NOT use the contested
##     effect (listening vs motor condition, whispering vs clapping);
##  2. the effects in each sample (everybody; headphone test passed; authors' sample; dropped);
##  3. how often a random choice of equally many participants gives an interaction as large.
a <- commandArgs(TRUE); zipf <- a[1]; out <- a[2]
suppressPackageStartupMessages({ library(lme4); library(readxl) })
set.seed(351)
td <- tempfile(); dir.create(td); utils::unzip(zipf, exdir = td)
fl <- list.files(td, recursive = TRUE, full.names = TRUE)
pick <- function(re) { x <- fl[grepl(re, fl) & !grepl("__MACOSX", fl)]; stopifnot(length(x) >= 1); x }
grp <- c(clap = "Clapping group", whisper = "Whispering group")
rows <- hear <- plv <- list()
for (g in names(grp)) {
  d <- utils::read.table(pick(paste0(grp[[g]], "/2AFC/data_exp_[^/]*[.]csv$")), sep = ";", header = TRUE, quote = "\"", comment.char = "",
                         fill = TRUE, check.names = FALSE, stringsAsFactors = FALSE, na.strings = c("", "NA"))
  d$g <- g; rows[[g]] <- d[, c("g", "Participant Private ID", "Event Index", "Local Date", "Participant Device Type", "randomiser-kn42", "Trial Number",
                               "Screen Name", "Zone Type", "Response", "Correct", "ANSWER", "Audio1", "Audio2")]
  h <- as.data.frame(suppressWarnings(read_excel(pick(paste0(grp[[g]], "/Hearing [Tt]est/.*xlsx$")), col_types = "text")))
  hear[[g]] <- h[, c("Participant Private ID", "Zone Type", "Response", "ANSWER")]
  plv[[g]] <- do.call(rbind, lapply(pick(paste0(grp[[g]], "/Synchronisation/.*xlsx$")), function(p) as.data.frame(read_excel(p))))
}
d <- do.call(rbind, rows); names(d) <- c("group", "id", "ev", "date", "device", "order", "trial", "screen", "zone", "resp", "correct", "answer", "a1", "a2")
d$id <- as.character(d$id)
h <- do.call(rbind, hear); names(h) <- c("id", "zone", "resp", "answer"); h <- h[h$zone %in% "response_button_text", ]
w1 <- function(x) sub("[^A-Z].*", "", toupper(trimws(x)))
h$id <- as.character(round(as.numeric(h$id))); hs <- tapply(w1(h$resp) == w1(h$answer), h$id, sum, na.rm = TRUE); hn <- table(h$id)
cat("headphone items per participant:"); print(table(hn)); cat("headphone score:"); print(table(hs))
p <- do.call(rbind, plv); p$id <- sub("^s_", "", p$Subject); cat("participants with an analysed recording:", length(unique(p$id)), "\n")

## recognition trials: Screen 5 = choice, Screen 6 = confidence
t <- d[d$zone %in% "response_button_text" & d$screen %in% "Screen 5", ]
cf <- d[d$zone %in% "response_button_text" & d$screen %in% "Screen 6", c("id", "trial", "resp")]; names(cf)[3] <- "conf"
cf <- cf[!duplicated(cf[1:2]), ]
t <- t[order(t$id, as.numeric(t$ev)), ]
t <- merge(t, cf, by = c("id", "trial"), all.x = TRUE, sort = FALSE); t <- t[order(t$id, as.numeric(t$ev)), ]
t$set <- ifelse(t$a1 %in% paste0(c("BEDA", "GODI", "KULA", "BEGO", "KUDA", "LADI"), ".wav"), 2, 1); o <- sub("order ", "", t$order)
t$cond <- ifelse((o %in% c("1", "4") & t$set == 2) | (o %in% c("2", "3") & t$set == 1), "listen", "motor")
t$target <- ifelse(t$answer == "word 1", t$a1, t$a2); t$correct <- as.numeric(t$correct)
mins <- function(x) { z <- as.numeric(as.POSIXct(x, format = "%d/%m/%Y %H:%M", tz = "UTC")); diff(range(z, na.rm = TRUE)) / 60 }
dur <- tapply(d$date, d$id, mins); err <- tapply(grepl("No source|loading delay", d$resp), d$id, sum)
q <- do.call(rbind, lapply(split(t, t$id), function(x) { r <- rle(x$resp); cw <- x$conf %in% "I remember it"; gu <- x$conf %in% "I guessed"
  data.frame(id = x$id[1], group = x$group[1], device = x$device[1], trials = nrow(x), headphone = unname(hs[x$id[1]]), recording = x$id[1] %in% p$id,
    acc_listen = mean(x$correct[x$cond == "listen"]), acc_motor = mean(x$correct[x$cond == "motor"]),
    side_bias = abs(mean(x$resp == "word 1") - .5), longest_run = max(r$lengths), guessed = mean(gu),
    acc_when_confident = if (any(cw)) mean(x$correct[cw]) else NA, same_confidence = max(table(x$conf)) / nrow(x),
    minutes = unname(dur[x$id[1]]), audio_errors = unname(err[x$id[1]]), stringsAsFactors = FALSE) }))
q$passed <- !is.na(q$headphone) & q$headphone >= 5
q$kept <- q$passed & q$recording
q$status <- ifelse(q$kept, "kept", ifelse(!q$passed, "failed headphone test", "passed, no usable recording"))
cat("\nstatus by group:\n"); print(table(q$status, q$group)); cat("recording but headphone test failed:", sum(q$recording & !q$passed), "\n")
cat("device:\n"); print(table(q$status, q$device))
ind <- c("trials", "acc_listen", "side_bias", "longest_run", "guessed", "acc_when_confident", "same_confidence", "minutes", "audio_errors")
L <- split(q, q$status)
tab <- do.call(rbind, lapply(ind, function(v) { k <- L[["kept"]][[v]]; one <- function(s) { x <- L[[s]][[v]]; tt <- suppressWarnings(stats::wilcox.test(x, k)); c(mean(x, na.rm = TRUE), tt$p.value) }
  a1 <- one("failed headphone test"); a2 <- one("passed, no usable recording")
  data.frame(indicator = v, kept = mean(k, na.rm = TRUE), failed_headphone = a1[1], p_vs_kept = a1[2], no_recording = a2[1], p_vs_kept2 = a2[2]) }))
tab[-1] <- lapply(tab[-1], signif, 3); cat("\nquality indicators (means; Wilcoxon p against kept):\n"); print(tab, row.names = FALSE)
utils::write.csv(tab, file.path(out, "quality.csv"), row.names = FALSE)
cat("\nlistening-only accuracy against chance (.5), t test:\n")
for (s in names(L)) { x <- stats::t.test(L[[s]]$acc_listen, mu = .5); cat(sprintf("  %-28s M = %.3f [%.3f, %.3f], p = %.2g, n = %d\n", s, x$estimate, x$conf.int[1], x$conf.int[2], x$p.value, nrow(L[[s]]))) }
## careless responding, any of: one side on > 90% of trials; run of 12 or more; chance or below in the
## easier listening stream AND one confidence answer throughout
q$careless <- q$side_bias > .4 | q$longest_run >= 12 | (q$acc_listen <= .5 & q$same_confidence == 1)
cat("\ncareless by status:\n"); print(table(q$status, q$careless))

## 2. effects per sample
t$C <- ifelse(t$cond == "listen", .5, -.5); t$G <- ifelse(t$group == "whisper", .5, -.5); t <- merge(t, q[c("id", "status", "passed", "kept", "recording", "careless")], by = "id")
S <- list(everybody = rep(TRUE, nrow(t)), `not careless` = !t$careless, `headphone test passed` = t$passed, `authors' sample` = t$kept, `all dropped` = !t$kept,
          `failed headphone test` = !t$passed, `passed, no recording` = t$status == "passed, no usable recording")
eff <- do.call(rbind, lapply(names(S), function(s) { x <- t[S[[s]], ]; n <- tapply(x$id, x$group, function(i) length(unique(i)))
  m <- suppressMessages(suppressWarnings(glmer(correct ~ C * G + (1 | id) + (1 | target), x, binomial, control = glmerControl(optimizer = "bobyqa")))); k <- summary(m)$coefficients
  mm <- tapply(x$correct, list(x$group, x$cond), mean)
  data.frame(sample = s, n_clap = n[["clap"]], n_whisper = n[["whisper"]], clap_listen = mm["clap", "listen"], clap_motor = mm["clap", "motor"], whisper_listen = mm["whisper", "listen"], whisper_motor = mm["whisper", "motor"],
    b_condition = k["C", 1], p_condition = k["C", 4], b_interaction = k["C:G", 1], se_interaction = k["C:G", 2], p_interaction = k["C:G", 4]) }))
eff[4:12] <- lapply(eff[4:12], signif, 3); cat("\neffects per sample (glmer, random intercepts):\n"); print(eff, row.names = FALSE)
utils::write.csv(eff, file.path(out, "effects.csv"), row.names = FALSE)
t$K <- ifelse(t$kept, .5, -.5); m3 <- suppressWarnings(glmer(correct ~ C * G * K + (1 | id) + (1 | target), t, binomial, control = glmerControl(optimizer = "bobyqa")))
cat("\ndoes the interaction differ between kept and dropped participants?\n"); print(round(summary(m3)$coefficients[c("C:K", "C:G:K"), ], 4))

## 3. random selections of the same size, from everybody
q$diff <- q$acc_listen - q$acc_motor; W <- q$diff[q$group == "whisper"]; C0 <- q$diff[q$group == "clap"]
nk <- table(q$group[q$kept]); obs <- mean(q$diff[q$kept & q$group == "whisper"]) - mean(q$diff[q$kept & q$group == "clap"])
sim <- replicate(20000, mean(sample(W, nk[["whisper"]])) - mean(sample(C0, nk[["clap"]])))
cat(sprintf("\ninteraction (difference of differences): everybody %.3f, authors' sample %.3f\nrandom samples of %d + %d: mean %.3f, SD %.3f; as large as the authors': %.4f\n",
            mean(W) - mean(C0), obs, nk[["clap"]], nk[["whisper"]], mean(sim), stats::sd(sim), mean(sim >= obs)))
