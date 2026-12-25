## Coding check of 25 Dec, group C and joc.472, 153: joc.472, 135, 351, 415, 420 (34 people in a second file), 477, 153
options(width = 170); r <- function(x) round(x, 3); suppressPackageStartupMessages(library(lme4))
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
cf <- function(m) print(r(summary(m)$coef))
gl <- function(f, d) glmer(f, d, family = binomial, control = glmerControl(optimizer = "bobyqa"))
script <- function(u, re, n = 40) { l <- readLines(get(u), warn = FALSE); i <- grep(re, l); cat(paste0(i, ": ", substr(trimws(l[i]), 1, 200))[seq_len(min(n, length(i)))], sep = "\n") }

sec("472 Exp 1", { d <- read.csv(get("https://osf.io/download/fhbnx/"), check.names = FALSE); full <- unique(d$exp_subject_id[d$Task_Nr == 6])
  d <- d[d$Task_Nr == 4 & !is.na(d$Trial_Id), ]; d$L <- substr(d$Block_Name, 1, 2); d$D <- ifelse(d$Trial_Id <= 12, "personal", "impersonal")
  d$u <- as.numeric(d[["moral decision initial"]] == "utilitarian"); d$id <- factor(d$exp_subject_id); d$it <- factor(d$Trial_Id)
  for (k in 1:2) { x <- if (k == 1) d else d[d$exp_subject_id %in% full, ]; cat(c("everybody", "completed")[k], length(unique(x$id)), "people\n"); print(aggregate(u ~ D + L, x, function(v) c(r(mean(v)), length(v))))
    x$Dp <- ifelse(x$D == "personal", .5, -.5); x$Lf <- ifelse(x$L == "ES", .5, -.5)
    cat("people only (paper)\n"); cf(gl(u ~ Lf * Dp + (1 | id), x)); cat("+ items\n"); cf(gl(u ~ Lf * Dp + (1 | id) + (1 | it), x)) }
  cat("share utilitarian per dilemma\n"); print(r(tapply(d$u, d$Trial_Id, mean))) })

run135 <- function(e, u, on) { env <- new.env(); env$raw <- read.csv(get(u), sep = "\t", check.names = FALSE); env$aux <- list(onsets = on); sys.source(sprintf("studies/joc135_e%d_looks/prepare.R", e), env); env$data }
on <- read.csv(get("https://osf.io/download/yn2gq/"), sep = "\t")
for (e in 1:3) sec(paste("135 Exp", e), { d <- run135(e, c("https://osf.io/download/wq7ku/", "https://osf.io/download/ua2t7/", "https://osf.io/download/b9am8/")[e], on)
  t <- d[d$object == "targ", ]; cat(length(unique(d$id)), "people; trials per person", range(table(t$id)), "\n"); print(table(t$type, t$colour))
  m <- aggregate(look ~ object + colour + type, d, mean); m$look <- r(m$look); print(m); print(r(tapply(d$look, d$object, function(x) mean(x > 0))))
  w <- merge(d[d$object == "targ", ], d[d$object == "dist", ], by = c("id", "trial", "item", "type", "colour")); w$diff <- w$look.x - w$look.y
  if (e > 1) { a <- aggregate(diff ~ id + colour + type, w, mean); for (ty in unique(a$type)) { q <- a[a$type == ty, ]; q <- q[order(q$id), ]; z <- t.test(q$diff[q$colour == "color"], q$diff[q$colour == "line"], paired = TRUE); cat(ty, "colour minus line", r(z$estimate), "t", r(z$statistic), "p", r(z$p.value), "\n") } } })

rd <- function(p) utils::read.table(p, sep = ";", header = TRUE, quote = "\"", comment.char = "", fill = TRUE, check.names = FALSE, stringsAsFactors = FALSE, na.strings = c("", "NA"))
for (e in 1:2) sec(paste("351 Exp", e), { td <- tempfile(); dir.create(td); utils::unzip(get(c("https://osf.io/download/kn6u4/", "https://osf.io/download/ynsg4/")[e], ".zip"), exdir = td)
  fl <- grep("__MACOSX", grep("2AFC/data_exp_[^/]*[.]csv$", list.files(td, recursive = TRUE, full.names = TRUE), value = TRUE), invert = TRUE, value = TRUE); print(sub(td, "", fl, fixed = TRUE))
  sp <- yaml::read_yaml(c("studies/joc351_e1/spec.yaml", "studies/joc351_e2/spec.yaml")[e])$data
  d <- do.call(rbind, lapply(fl, function(f) { x <- rd(f); x$.source <- basename(f); for (k in sp$derive) x[[k$name]] <- eval(parse(text = k$expr), x); x <- x[with(x, eval(parse(text = sp$filter))), ]; x[c("Participant Private ID", "Condition", "Group", "Target", "Correct", "SetN", "Order", ".source")] }))
  names(d)[1] <- "id"; d <- d[!is.na(d$id), ]; print(table(unique(d[c("id", ".source", "Group")])[c(".source", "Group")])); s <- aggregate(as.numeric(Correct) ~ id + Condition + Group, d, mean); names(s)[4] <- "x"; print(aggregate(x ~ Condition + Group, s, function(v) c(M = r(mean(v)), n = length(v))))
  print(table(unique(d[c("id", "Order")])$Order)); print(table(tapply(d$Condition, d$id, function(v) paste(sort(table(v)), collapse = "/")))) })

sec("415", for (e in 1:4) { d <- read.csv(get(c("https://osf.io/download/zxc27/", "https://osf.io/download/967d2/", "https://osf.io/download/hxkyf/", "https://osf.io/download/ypk3m/")[e])); cat("\nExp", e, "trials per person", range(table(d$random_ID)), "\n")
  d$a <- as.numeric(as.logical(d[[if (e < 3) "accurate" else "correct"]])); d$t <- d[[if (e < 3) "trial_rt" else "rt"]]; if (e < 3) { print(table(d$coherence, d$difficulty_cue)); d <- d[d$coherence != .3, ] }
  print(aggregate(a ~ reward_cue + difficulty_cue, d, function(v) c(r(mean(v)), length(v)))); print(aggregate(t ~ reward_cue + difficulty_cue, d[d$a == 1, ], function(v) c(r(mean(v)), length(v))))
  d$R <- ifelse(d$reward_cue == "high", .5, -.5); d$D <- ifelse(d$difficulty_cue == "easy", .5, -.5)
  cat("accuracy, slope of difficulty only (paper)\n"); cf(gl(a ~ R * D + (1 + D | random_ID), d)); if (e == 2) { cat("all slopes\n"); m <- gl(a ~ R * D + (1 + R * D | random_ID), d); cf(m); print(VarCorr(m)); cat("singular", isSingular(m), "\n") }
  if (e > 2) { cat("log RT, people intercepts\n"); cf(lmer(log(t) ~ R * D + (1 | random_ID), d[d$a == 1 & d$t > 0, ])) } })

sec("420", { V <- "?view_only=7bc2f6e47e4c4cd98e4065c475f901fd"; a <- read.delim(get(paste0("https://osf.io/download/nvr6j/", V))); b <- read.delim(get(paste0("https://osf.io/download/ka97p/", V)))
  p <- read.delim(get(paste0("https://osf.io/download/myn5v/", V))); print(table(p$group)); print(names(b)); print(range(table(b$sub)))
  k <- unique(a[c("itemID", "item", "lexicality", "type")]); cat("items", nrow(k), "| rev items not found by name", length(setdiff(b$item, k$item)), "| same number, other name", sum(!paste(b$itemID, b$item) %in% paste(k$itemID, k$item)), "\n"); print(head(setdiff(b$item, k$item), 20))
  b$type <- k$type[match(b$item, k$item)]; print(table(b$lexicality, b$type, useNA = "ifany")); a$f <- "main"; b$f <- "rev"; co <- c("f", "sub", "group", "item", "lexicality", "type", "resp_corr", "resp_rt"); d <- rbind(a[co], b[co])
  print(table(unique(d[c("f", "sub", "group")])[c("f", "group")])); d <- d[d$lexicality != "word", ]; print(aggregate(cbind(resp_corr, resp_rt) ~ f + type + group, d, function(v) r(mean(v)))); x <- d[d$resp_rt <= 10 & d$resp_corr == 1 & d$resp_rt > 0, ]; cat("correct, up to 10 s:", nrow(x), "(paper 16815)\n")
  x$l <- log(x$resp_rt); print(aggregate(resp_rt ~ type + group, x, function(v) r(mean(v)))); m <- lmer(l ~ group * type + (1 | sub) + (1 | item), x); print(anova(m)); x <- x[abs(scale(resid(m))) < 2.5, ]; print(anova(lmer(l ~ group * type + (1 | sub) + (1 | item), x)))
  script(paste0("osf:mpfdy", V, ":/Analysis_L1_L2_code_REVIEW.r"), "read|subset|filter|rbind|merge|lmer|resp_corr") })

sec("477", { d <- NULL; for (y in 2020:2021) { f <- get(sprintf("https://datastorre.stir.ac.uk/bitstream/11667/238/%d/study%%20summary%%20results%%20%d.xlsx", y - 2019, y), ".xlsx"); for (s in grep("^ *[Ss]ummary", readxl::excel_sheets(f), value = TRUE)) { x <- as.data.frame(suppressMessages(readxl::read_excel(f, s, col_types = "text"))); x$.source <- as.character(y); x$.sheet <- s
    miss <- setdiff(names(d), names(x)); if (!is.null(d)) { x[miss] <- NA_character_; d[setdiff(names(x), names(d))] <- NA_character_ }; d <- rbind(d, x[if (is.null(d)) names(x) else names(d)]) } }
  env <- new.env(); env$raw <- d; sys.source("studies/joc477_s1_remember/prepare.R", env); x <- env$data; for (v in intersect(c("task", "METADATA", "response", "Remenber response", "Remember response", "Correct", "time out", "Timed Out"), names(d))) { cat(v, ""); print(table(d[[v]], d$.source)) }
  p <- unique(data.frame(y = substr(x$id, 1, 4), p = x$Picture)); cat("pictures per year", table(p$y), "in both", length(intersect(p$p[p$y == 2020], p$p[p$y == 2021])), "\n"); print(colSums(is.na(x[c("conf", "acc", "Remembering", "Pair", "Picture")])))
  g <- aggregate(cbind(acc, rem = Remembering == "yes", n = 1) ~ id, x, mean); out <- g$id[g$rem == 1 | g$acc < .3]; cat("dropped as in the paper:", length(out), "\n"); z <- x[!x$id %in% out, ]
  for (w in list(x, z)) { cat(length(unique(w$id)), "people", nrow(w), "trials\n"); print(aggregate(cbind(conf, acc) ~ Pair, w, function(v) c(r(mean(v)), length(v)))); print(r(tapply(w$conf, w[c("Remembering", "Accuracy")], mean))); print(table(w$Remembering))
    print(r(summary(lm(conf ~ acc * I(Remembering == "yes"), w))$coef)); w$A <- w$acc - .5; w$R <- ifelse(w$Remembering == "yes", .5, -.5); cf(lmer(conf ~ A * R + (1 | id) + (1 | Picture), w)) } })

for (e in 1:2) sec(paste("153 Exp", e), { d <- read.table(get(c("https://osf.io/download/rx8sc/", "https://osf.io/download/u8ey6/")[e]), header = TRUE); d$Grade <- factor(d$Grade, c("3", "5", "Adults")); print(tapply(d$Subject, d$Grade, function(x) length(unique(x))))
  g <- tapply(d$Grade, d$Subject, function(x) as.character(x[1])); rule <- list(all = d, target = d[d$TrialStatus == "Target", ], present = d[d$LetterPresence == "Present", ])
  for (n in names(rule)) { q <- 1 - tapply(rule[[n]]$acc, rule[[n]]$Subject, mean); for (c0 in c(.4, .5, .6)) cat(n, "errors >", c0, ":", table(factor(g[names(q)[q > c0]], levels(d$Grade))), "\n") }
  script(sprintf("osf:yvtna:/LetterSearch_Analysis_Experiment-%d.R", e), "read|subset|filter|exclu|%in%|acc|lmer", 45)
  t <- d[d$TrialStatus == "Target", ]; q <- 1 - tapply(t$acc, t$Subject, mean); t <- t[!t$Subject %in% names(q)[q > .6], ]; cat("kept on target errors <= .6:", length(unique(t$Subject)), "\n"); t$err <- 100 * (1 - t$acc)
  print(r(tapply(t$err, t[c("Grade", "AffixStatus", "Position")], mean))); u <- t[t$acc == 1 & t$rt > 200, ]; print(r(tapply(u$rt, u[c("Grade", "AffixStatus", "Position")], mean)))
  for (k in c("AffixStatus", "Position", "Grade")) { t[[k]] <- factor(t[[k]]); contrasts(t[[k]]) <- contr.sum(nlevels(t[[k]])) }
  m <- gl(acc ~ AffixStatus * Position * Grade + (1 | Subject) + (1 | Item), t); m0 <- gl(acc ~ (AffixStatus + Position + Grade)^2 + (1 | Subject) + (1 | Item), t); print(anova(m0, m)) })
