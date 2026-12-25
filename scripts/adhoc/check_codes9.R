## Coding check of 25 Dec, group D: joc.196, 271, 324, 342, 357, 448, 463 (is Exp 1 in the second project?), 494, 514
options(width = 170); r <- function(x) round(x, 3); suppressPackageStartupMessages(library(lme4))
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
cf <- function(m) print(r(summary(m)$coef))
gl <- function(f, d) glmer(f, d, family = binomial, control = glmerControl(optimizer = "bobyqa"))
script <- function(u, re, n = 40) { l <- readLines(get(u), warn = FALSE); i <- grep(re, l); cat(paste0(i, ": ", substr(trimws(l[i]), 1, 200))[seq_len(min(n, length(i)))], sep = "\n") }

for (e in 1:2) sec(paste("196 Exp", e), { d <- read.csv(get(c("https://osf.io/download/3psaz/", "https://osf.io/download/e9yd7/")[e])); print(table(d$nChances, d$chance))
  x <- d[d$chance == 1, ]; cat(length(unique(x$subject)), "people; trials per person", range(table(x$subject)), "\n"); print(aggregate(cbind(correctness, grade, passed = grade >= 6) ~ nChances + chance, d, function(v) r(mean(v))))
  p <- reshape(aggregate(correctness ~ subject + nChances, x, mean), idvar = "subject", timevar = "nChances", direction = "wide"); print(t.test(p[[2]], p[[3]], paired = TRUE)[c("statistic", "p.value")]) })
sec("196 study time Exp 1", { d <- read.csv(get("https://osf.io/download/6pfjm/")); d <- d[d$chance == 1, ]; b <- aggregate(currLearningTime ~ subject + test + nChances, d, max); g <- aggregate(currLearningTime ~ subject + nChances, b, mean)
  print(aggregate(currLearningTime ~ nChances, g, function(v) c(mean(v), sd(v), length(v)))) ; print(aggregate(itemTime ~ nChances, d, mean)) })

sec("271", { e <- new.env(); load(get("https://osf.io/download/uzxj2/"), e); d <- get(ls(e)[1], envir = e); d$same <- as.character(d$IT1) == as.character(d$IT2); print(table(d$same, d$rubric, d$Experiment))
  print(aggregate(cbind(accuracy, RT) ~ same + Experiment, d, function(v) r(mean(v)))); print(r(tapply(d$RT, d$Experiment, sd))); print(range(table(d$Subject)))
  d$P <- ifelse(d$Experiment == 1, .5, -.5); d$S <- ifelse(d$same, .5, -.5); d$pair <- paste0(d$IT1, d$IT2); cat("key pressed agrees with accuracy", mean((d$Key == d$rubric) == (d$accuracy == 1)), "\n")
  cat("people only\n"); cf(gl(accuracy ~ P * S + (1 | Subject), d)); cat("people + pairs\n"); cf(gl(accuracy ~ P * S + (1 | Subject) + (1 | pair), d))
  g <- aggregate(accuracy ~ Subject + S + P, d, mean); w <- merge(g[g$S > 0, ], g[g$S < 0, ], by = "Subject"); cat("by person\n"); print(t.test(w$accuracy.x - w$accuracy.y ~ w$P.x)[c("statistic", "p.value", "estimate")]) })

sec("324", { d <- read.csv(get("https://osf.io/download/wfzdq/")); print(tapply(d$ResponseId, d$group, function(v) length(unique(v)))); d$Time <- ifelse(grepl("Pre_[0-9]+$", d$item), "pre", ifelse(grepl("Post_[0-9]+$", d$item), "post", NA))
  d$tw <- tolower(sub("[.]?(Pre|Post)_[0-9]+$", "", d$item)); d$pre <- sub("[.].*", "", d$tw); print(table(d$pre, d$type)); print(table(d$group, d$Time, useNA = "ifany")); print(tapply(d$tw, d$group, function(v) length(unique(v))))
  cat("tweets seen both before and after by one person:", sum(duplicated(unique(d[c("ResponseId", "tw", "Time")])[c("ResponseId", "tw")])), "| rows per person", range(table(d$ResponseId)), "\n")
  cat("rows per person, time and type\n"); print(table(table(d$ResponseId, d$Time, d$type)))
  for (g in unique(d$group)) { x <- d[d$group == g & !is.na(d$rating), ]; m <- aggregate(rating ~ ResponseId + Condition + Time + type, x, mean); print(r(tapply(m$rating, m[c("Condition", "Time", "type")], mean)))
    w <- reshape(transform(m, k = paste(Time, type))[c("ResponseId", "Condition", "k", "rating")], idvar = c("ResponseId", "Condition"), timevar = "k", direction = "wide"); y <- (w[["rating.pre True"]] - w[["rating.post True"]]) - (w[["rating.pre False"]] - w[["rating.post False"]])
    a <- t.test(y ~ w$Condition, var.equal = TRUE); cat(g, nrow(w), "three-way F =", r(a$statistic^2), "p =", r(a$p.value), "\n") }
  u <- read.csv(get("https://osf.io/download/j43fm/")); i <- unique(d$ResponseId[d$group == "teambikes"]); cat("bikes raw", nrow(u), "not in the item file", sum(!u$ResponseId %in% i), "\n"); z <- u[!u$ResponseId %in% i, ]; cat("their missing values per row", rowSums(is.na(z) | z == ""), "| others", range(rowSums(is.na(u[u$ResponseId %in% i, ]) | u[u$ResponseId %in% i, ] == "")), "\n"); print(names(u)[18:102]) 
  l <- read.csv(get("https://osf.io/download/82gm7/")); print(head(l, 3)); w <- read.csv(get("https://osf.io/download/gqwn2/")); print(names(w)); if ("group" %in% names(w)) print(table(w$group))
  script("osf:9v3kh:/Exploratory Analyses/combining_itemlevel_data.R", ".") })

for (k in c("3ky98", "ka3gz", "tgdhr")) sec(paste("342", k), { d <- read.table(get(paste0("https://osf.io/download/", k, "/")), header = TRUE); cat(length(unique(d$subject_id)), "people", nrow(d), "trials\n"); print(aggregate(retention_accuracy ~ object_type, d, function(v) c(r(mean(v)), length(v))))
  cf(gl(retention_accuracy ~ object_type + (1 | subject_id) + (1 | target_word_ret), d)) })

sec("357", { d <- as.data.frame(readxl::read_excel(get("https://osf.io/download/yw2sh/", ".xlsx"))); x <- rbind(data.frame(d[c("ID", "Stimuli", "Perspective", "TimeToFind")], M = "allo", a = d$MuseoAccuracy), data.frame(d[c("ID", "Stimuli", "Perspective", "TimeToFind")], M = "ego", a = d$FrameAccuracy))
  print(readxl::excel_sheets(get("https://osf.io/download/yw2sh/", ".xlsx"))); cat("museum response = museum agrees with accuracy", mean((d$Museo == d$Museo_Response) == (d$MuseoAccuracy == 1)), "\n"); print(table(table(d$ID, d$Perspective)))
  print(r(tapply(x$a, x[c("Perspective", "M")], mean))); print(r(tapply(x$a, x$Perspective, mean))); print(r(tapply(x$a, x$M, mean))); print(range(table(unique(d[c("Stimuli", "Perspective")])$Stimuli))) })

sec("448 Exp 1", { d <- read.csv(get("https://osf.io/download/uvgje/"), check.names = FALSE); x <- d[d$time_category %in% c("past", "future") & d$Response %in% c("q", "p") & !grepl("pr", d[["Screen Name"]]) & !grepl("pr", d$display) & d$Block != "Catch", ]
  names(x) <- make.names(names(x)); cat(length(unique(x$Participant.Private.ID)), "people", nrow(x), "trials; per person", range(table(x$Participant.Private.ID)), "\n"); print(table(x$Response, x$time_category)); print(tapply(x$Stimulus, x$time_category, function(v) length(unique(v))))
  load(get("https://osf.io/download/67eb8609ad63ebe3bdb2512c/"), e <- new.env()); y <- get(ls(e)[1], envir = e); str(y, vec.len = 2, give.attr = FALSE); cat("authors' people in ours", mean(unique(y$ppt_id) %in% x$Participant.Private.ID), "\n")
  z <- x[x$Participant.Private.ID %in% y$ppt_id & x$Correct == 1 & x$Reaction.Time >= 200, ]; cat("same people, correct, > 200:", nrow(z), "\n"); print(aggregate(Reaction.Time ~ time_category + Response, z, function(v) r(mean(v))))
  y$cat <- x$time_category[match(y$Stimulus, x$Stimulus)]; k <- unique(x[c("Stimulus", "time_category")]); cat("words", nrow(k), "\n"); sc <- intersect(names(y), c("Response", "response_side", "Response_Side", "Response.Side")); if (length(sc)) print(aggregate(y$Reaction.Time, y[c("cat", sc[1])], function(v) c(r(mean(v)), length(v))))
  for (j in 2:3) { f <- new.env(); load(get(sprintf("osf:zcwfs:/04_Comparison across experiments/01_RT/RT_data_cleaned_Exp%d.RData", j)), f); q <- get(ls(f)[1], envir = f); cat("Exp", j, dim(q), "people", length(unique(q$ppt_id)), "\n"); print(names(q)); cat("words also in Exp 1", mean(unique(q$Stimulus) %in% k$Stimulus), "of", length(unique(q$Stimulus)), "\n"); q$cat <- k$time_category[match(q$Stimulus, k$Stimulus)]; print(table(q$cat, useNA = "ifany")); s2 <- intersect(names(q), sc); if (length(s2)) print(aggregate(q$Reaction.Time, q[c("cat", s2[1])], function(v) c(r(mean(v)), length(v)))) } })

sec("463", { rd <- function(g) { z <- get(paste0("osf:", g, ":/Data"), ".zip"); p <- tempfile(); utils::unzip(z, exdir = p); f <- list.files(p, "csv$", recursive = TRUE, full.names = TRUE); cat(length(f), "files\n"); do.call(rbind, lapply(f, function(k) { a <- read.csv(k); a[c("vpno", "seno", "tID", "conditionStimulus", "eyeMovementType", "eyeMovementType_replay", "cmbSacN", "sacNumber", "spaKey", "timeIntervals", "differenceDeg", "tarAmp")] })) }
  for (g in c("nzjtw", "t27kb")) { d <- rd(g); cat("####", g, length(unique(d$vpno)), "people", nrow(d), "rows; same tID twice", sum(duplicated(d$tID)), "\n"); print(ftable(table(d$eyeMovementType, d$conditionStimulus, seen = d$spaKey, estimate = !is.na(d$timeIntervals)))); x <- d[!is.na(d$timeIntervals) & d$conditionStimulus %in% c("active", "replay"), ]
    print(ftable(table(x$eyeMovementType, x$eyeMovementType_replay, x$conditionStimulus, x$cmbSacN))); print(quantile(x$timeIntervals, c(0, .01, .05, .5, .95, .99, 1)))
    for (v in unique(x$eyeMovementType)) { q <- x[x$eyeMovementType == v, ]; cat(v, "\n"); h <- aggregate(timeIntervals ~ vpno + conditionStimulus, q, mean); print(aggregate(timeIntervals ~ conditionStimulus, h, function(u) c(r(mean(u)), r(sd(u)), length(u)))); cf(lmer(timeIntervals ~ conditionStimulus + (1 + conditionStimulus | vpno), q)) } }
  script("osf:nzjtw:/Analysis/mainAnalysis_Microsaccades_Agency.Rmd", "timeInterval|filter\\(|subset\\(|lmer\\(", 90) })

sec("494", { z <- get("https://osf.io/download/tsg87/", ".zip"); m <- utils::unzip(z, list = TRUE)$Name; m <- m[grepl("(^|/)Experiment 2/input/raw_data_all[.]csv$", m)]; d <- read.csv2(unz(z, m), check.names = FALSE); d$RespRel <- ifelse(d$prime.RESP == d$probe_farbe, "RR", "RC"); print(table(d$prime_feedback, useNA = "ifany"))
  d$F <- ifelse(d$prime_feedback == "positiv", "positive", ifelse(d$prime_feedback == "reagiere schneller" | (grepl("^negativ", d$prime_feedback) & !grepl("Person", d$prime_feedback)), "negative", NA)); x <- d[!is.na(d$F) & d$probe.RESP != "falsche Person" & d$prime.RESP != "falsche Person", ]
  cat(length(unique(x$Subject)), "people", nrow(x), "rows; per person", range(table(x$Subject)), "\n"); x$rt <- as.numeric(x$probeReleaseRt); x$acc <- as.numeric(x$probe.ACC); print(table(x$prime.RESP, x$probe_farbe)); print(table(x$priming, x$RespRel)); cat("correct = response equals colour:", mean((x$probe.RESP == x$probe_farbe) == (x$acc == 1)), "\n")
  y <- x[x$acc == 1 & x$rt > 300 & x$rt < 1500, ]; print(aggregate(rt ~ F + priming + RespRel, y, function(v) r(mean(v)))); print(aggregate(1 - acc ~ F + priming + RespRel, x, function(v) r(100 * mean(v)))); same <- (x$prime_wort == x$probe_wort); if (length(same)) print(table(x$priming, same)); print(names(d)[1:60]) })

sec("514", { u <- "https://osf.io/download/tucr9/?view_only=ffbc2a43791b44c18bc4d5ef35171cfb"; f <- get(u, ".xlsx"); print(readxl::excel_sheets(f)); d <- as.data.frame(readxl::read_excel(f)); print(table(d$Response_key, d$Response_real, d$Accuracy_trial)); x <- d[d$Accuracy_trial == 1, ]; cat("errors", r(1 - mean(d$Accuracy_trial)), "\n")
  print(aggregate(RT_raw ~ Word_type + Response_key, x, function(v) c(r(mean(v)), length(v)))); x$W <- c(past = -1, neutral = 0, future = 1)[x$Word_type]; x$K <- ifelse(x$Response_key == "left", -1, 1); x$A <- x$Age - mean(x$Age); x$P <- x$Physical_activity - mean(x$Physical_activity)
  cat("paper: b = -0.0043, t = -0.73\n"); cf(lmer(RT_log10 ~ W * K * A * P + (1 | Part) + (1 | Stim), x)); y <- x[x$W != 0, ]; cat("past / future only\n"); cf(lmer(RT_log10 ~ W * K + (1 | Part) + (1 | Stim), y)); script("osf:vak8w:/Analyses.qmd", "contrasts|scale\\(|_c |mutate|\\* |\\(1", 40) })
