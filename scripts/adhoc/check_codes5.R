## Coding check, groups A/B (25 Dec): counts and means of joc.388, 53, 77, 250, 261, 350, 167; downloads its files itself, start it with any address
options(width = 170); r <- function(x) round(x, 3)
get <- function(u, ext = "") { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1)
  f <- tempfile(fileext = ext); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
pm <- function(d, dv, by, id) { s <- aggregate(d[[dv]], d[c(by, id)], mean, na.rm = TRUE); aggregate(list(mean = s$x), s[by], function(x) c(m = mean(x), n = length(x))) }   # mean of participant means
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
xl <- function(u) as.data.frame(readxl::read_excel(get(u, ".xlsx"), guess_max = 50000))
src <- function(u, pat) { l <- readLines(get(u), warn = FALSE); i <- grep(pat, l); print(length(l)); cat(paste0(i, ": ", substr(l[i], 1, 230)), sep = "\n") }
library(lme4)

sec("388 Exp 1", { t1 <- xl("https://osf.io/download/3rnpv/"); t2 <- xl("https://osf.io/download/gx9hj/"); q <- xl("https://osf.io/download/wxn9d/"); b1 <- xl("https://osf.io/download/yuw85/"); b2 <- xl("https://osf.io/download/d7rpx/")
  g <- tapply(b2$Exp.Condition, b2$ID_participant, function(x) na.omit(x)[1]); lab <- c("faster", "slower", "control")
  lng <- function(x, b) do.call(rbind, lapply(1:20, function(k) data.frame(id = x$ID_participant, Block = b, min = (k - 1) %% 4 + 1, task = (k - 1) %/% 4 + 1, n = as.numeric(x[[paste0("m", k)]]))))
  a <- rbind(lng(t1, 1), lng(t2, 2)); a$n[is.na(a$n)] <- 0
  cnt <- function(x, col, b) { x <- x[x$PM_TASK %in% 1:5 & x$QUARTERS %in% 1:4, ]; z <- aggregate(list(o = as.numeric(x[[col]])), x[c("ID_participant", "PM_TASK", "QUARTERS")], sum, na.rm = TRUE); names(z) <- c("id", "task", "min", "o"); z$Block <- b; z }
  o <- rbind(cnt(b1, "T_monit1", 1), cnt(b2, "T_monit2", 2)); m <- merge(a, o, all = TRUE); m$Clock <- lab[g[as.character(m$id)]]
  cat("T_monit values\n"); print(table(b1$T_monit1, useNA = "ifany")[1:6]); print(table(b2$T_monit2, useNA = "ifany")[1:6]); cat("same as authors' table:", mean(m$n == m$o, na.rm = TRUE), sum(is.na(m$n)), sum(is.na(m$o)), "\n"); print(aggregate(cbind(n, o) ~ Block, m, mean))
  det <- q$ID_participant[q$TBPM.manipDET %in% 1]; ill <- q$ID_participant[q$Psychopathology %in% 1 | q$Medicaments %in% 1 | q$Neurology %in% 1]
  print(table(clock = lab[g[as.character(q$ID_participant)]], detected = q$ID_participant %in% det, ill = q$ID_participant %in% ill))
  f <- function(k, tx) { cat("\n--", tx, length(unique(k$id)), "\n"); print(pm(k, "n", c("Block", "Clock"), "id")); s <- aggregate(n ~ id + Block + Clock, k, mean); w <- reshape(s, idvar = c("id", "Clock"), timevar = "Block", direction = "wide"); w$d <- w$n.2 - w$n.1; print(table(w$Clock)); print(t.test(d ~ Clock, w, var.equal = TRUE)); print(sort(r(w$d))[c(1:4, (nrow(w) - 3):nrow(w))]) }
  k <- m[m$Clock %in% c("faster", "slower"), ]; f(k, "everybody"); f(k[!k$id %in% ill, ], "no ill"); f(k[!k$id %in% c(det, ill), ], "authors") })

for (e in 2:3) sec(paste("53 file", e), { load(get(c("", "https://osf.io/download/rz2qh/?view_only=131cbcc73fce4abfbfc34375819ecaad", "https://osf.io/download/cqnaf/?view_only=131cbcc73fce4abfbfc34375819ecaad")[e])); d <- input
  n <- d[d$signal == "nosignal", ]; print(table(n$correct, n$resp)); print(table(n$correct, n$miss)); print(table(d$correct, d$signal)); print(aggregate(rt ~ correct, n, function(x) c(mean(x), range(x)))); print(tapply(as.character(d$subject), d$condition, function(x) length(unique(x))))
  g <- n[n$correct == 2 & n$rt > 0, ]; print(pm(g, "rt", c("type", "condition"), "subject")); print(pm(g, "rt", c("type", "distract"), "subject")); n$err <- n$correct == 1; print(pm(n[n$miss == 0, ], "err", c("type", "condition"), "subject")); print(pm(n, "miss", c("type", "condition"), "subject")); print(aggregate(correct ~ type + signal, d, length)) })
sec("53 scripts", for (n in c("behavioural_preprocess", "nosignal")) src(paste0("osf:kydw6?view_only=131cbcc73fce4abfbfc34375819ecaad:/Experiment_1/Software/Behavioural/ECG_LearningDistract002_", n, ".R"), "correct|condition|instruct|miss|rt *[<>]"))

sec("77", { d <- xl("https://osf.io/download/xch6g/"); print(readxl::excel_sheets(get("https://osf.io/download/xch6g/", ".xlsx"))); print(table(d$ID, d$target_feature)); print(table(d$breath_technique, d$target_feature)); names(d)[10:11] <- c("rt", "ok")
  g <- d[d$ok == "correct" & d$rt > 200 & d$rt < 3000, ]; g$l <- log10(g$rt); print(pm(g, "rt", c("breath_technique", "target_feature"), "ID")); print(pm(g, "rt", c("target_visibility", "target_feature", "set_size"), "ID")); print(pm(g, "rt", c("breath_technique", "target_visibility"), "ID"))
  g$F <- ifelse(g$target_feature == "shape", "orientation", g$target_feature); for (v in c("present", "absent")) { s <- aggregate(l ~ ID + breath_technique + F + set_size, g[g$target_visibility == v, ], mean); for (k in 1:4) s[[k]] <- factor(s[[k]]); cat(v, "\n"); print(summary(aov(l ~ breath_technique * F * set_size + Error(ID / (breath_technique * F * set_size)), s))) } })

sec("250", { d <- read.csv(get("https://osf.io/download/jzsnu/?view_only=854d125c524a4f7b944576c95c655395")); print(table(d$group, d$training)); print(summary(d$rt)); print(table(table(d$participant)))
  t <- d[d$rt >= 100 & d$rt <= 2500, ]; print(nrow(t)); print(tapply(t$rt, t$training, function(x) c(mean(x), sd(x)))); print(aggregate(rt ~ training + group, t, mean)); print(aggregate(rt ~ training + group, d[d$rt > 200 & d$rt < 3000, ], mean))
  t$tr <- ifelse(t$training == "NO", .5, -.5); t$g21 <- ifelse(t$group == 2, .67, -.33); t$g31 <- ifelse(t$group == 3, .67, -.33); t$l <- log(t$rt)
  a <- lmer(l ~ tr * g21 + tr * g31 + set + (1 + tr + g31 || participant) + (1 + tr || item), t); print(r(summary(a)$coef)); z <- t[abs(scale(resid(a))) < 3, ]; print(nrow(z)); print(r(summary(update(a, data = z))$coef)); print(tapply(z$rt, z$training, mean)); print(aggregate(rt ~ training + group, z, mean)) })

for (e in 1:2) sec(paste("261 Exp", e), { p <- function(f) readRDS(get(sprintf("osf:avfbx:/results/Experiment %d/%s", e, f))); m <- p("OnlineAntiEye_EffectDelay_m1_SEC.rds"); if (inherits(m, "mixed")) m <- m$full_model; if (is.list(m) && !isS4(m)) m <- m[[1]]
  print(formula(m)); print(r(summary(m)$coef)); d <- model.frame(m); names(d)[1] <- "y"; d$y <- as.numeric(as.character(d$y)); print(table(d$AECompatibility, d$AEDelay2)); print(pm(d, "y", c("AECompatibility", "AEDelay2"), "Subject")); print(pm(d, "y", "AECompatibility", "Subject"))
  d$c <- ifelse(d$AECompatibility == "R-E compatible", .5, -.5); d$t <- ifelse(d$AEDelay2 == "800 ms", .5, -.5)
  for (f in list(y ~ c * t + (1 | Subject), y ~ c * t + (1 + c + t || Subject), y ~ c * t + (1 + c * t || Subject), y ~ c * t + (1 + c * t | Subject))) { print(f[[3]]); print(r(summary(glmer(f, d, family = binomial, control = glmerControl("bobyqa")))$coef)) } })

sec("350", { V <- "?view_only=688e8ce2d84b4088b357e7ba1a5b4192"; a <- xl(paste0("https://osf.io/download/whdyx/", V)); b <- xl(paste0("https://osf.io/download/6ae8f802f078d2f4c7a9557e/", V)); names(a)[20] <- "add"; names(b)[grep("additional", names(b))] <- "add"
  co <- c("subj", "group", "lexicality", "morphType", "relatedness", "itemN", "rt", "responseaccuracy", "language", "add", "prime", "target"); a <- a[, co]; b <- b[, co]; a$mod <- "online"; b$mod <- "lab"; a$add <- as.character(a$add); d <- rbind(a, b); d$subj <- paste(d$mod, d$subj); d$group <- sub("online", "", d$group); d$lexicality <- toupper(d$lexicality)
  u <- d[!duplicated(d$subj), ]; print(table(u$group, u$add, u$mod, useNA = "ifany")); print(table(u$language, u$group, useNA = "ifany")); print(table(table(d$subj))); print(table(tapply(d$group, d$subj, function(x) length(unique(x))))); w <- d[d$lexicality == "RW", ]
  print(table(w$morphType, w$relatedness, w$group)); x <- unique(w[c("morphType", "relatedness", "prime", "target")]); for (k in unique(w$morphType)) print(head(x[x$morphType == k, ][order(x$target[x$morphType == k]), ], 6), row.names = FALSE); print(table(rowSums(table(x$target, x$relatedness) > 0))); print(table(table(x$target)))
  nw <- tapply(d$responseaccuracy[d$lexicality == "NW"], d$subj[d$lexicality == "NW"], mean); print(r(sort(nw)[1:14])); w$dup <- duplicated(w[c("subj", "target")]); print(sum(w$dup))
  g <- w[w$responseaccuracy == 1 & w$rt > 300 & w$rt < 3000 & nw[w$subj] >= .5, ]; print(tapply(g$subj, g$group, function(x) length(unique(x)))); print(pm(g, "rt", c("relatedness", "morphType", "group"), "subj")); print(aggregate(rt ~ relatedness + morphType + group + mod, g, mean)); g$inv <- -1000 / g$rt; g$R <- ifelse(g$relatedness == "unrel", .5, -.5)
  fit <- function(h, tx) { cat("\n--", tx, length(unique(h$subj)), "people\n"); m <- lmer(inv ~ R * morphType + (1 + R || subj) + (1 | target), h); m <- update(m, data = h[abs(scale(resid(m))) < 2.5, ]); print(r(summary(m)$coef)); print(car0(m)) }
  car0 <- function(m) anova(update(m, . ~ . - R:morphType, REML = FALSE), update(m, REML = FALSE)); fit(g[g$group == "L1", ], "L1 all"); fit(g[g$group == "L1" & !g$add %in% c("yes", "IN"), ], "L1 without additional language (lab)"); fit(g[g$group == "L2", ], "L2") })
sec("350 script", src("osf:cqkw3?view_only=688e8ce2d84b4088b357e7ba1a5b4192:/Raw Data and Analysis Script/PseudoCompound_All_OSF.R", "filter|subset|additional|exclud|remov|!=|%in%|read"))

sec("167", { d <- read.csv(get("https://osf.io/download/8cgvz/")); u <- unique(d[c("Participant", "condition")]); print(table(u$condition)); print(table(table(u$Participant))); print(table(table(d$Participant))); print(table(d$Early)); d$s <- d$Self.1._Or_Cozmo.2.
  d <- d[order(d$Participant, d$condition, d$Block_Number, d$Trial_Number), ]; h <- d$Chose_Higher_Prob_Square; inc <- ifelse(d$Trial_Number == 1, h, h - c(0, head(h, -1))); print(table(increment = inc, chose = d$chose.yes.no, useNA = "ifany")); print(aggregate(Win.1._Or_Lose.0. ~ chose.yes.no, d[d$Win.1._Or_Lose.0. >= 0, ], mean))
  g <- d[d$Early == 0, ]; print(nrow(g)); print(pm(g, "chose.yes.no", "condition", "Participant")); print(pm(g, "chose.yes.no", c("condition", "s"), "Participant")); print(r(tapply(g$chose.yes.no, list(g$condition, g$Trial_Number), mean)))
  s <- aggregate(chose.yes.no ~ Participant + condition, g, mean); print(anova(lm(chose.yes.no ~ condition, s))); g$k <- relevel(factor(g$condition), "cozmo"); g$lt <- log(g$Trial_Number); g$self <- as.numeric(g$s == 1)
  print(r(summary(glmer(chose.yes.no ~ lt * k + lt * self + k * self + (1 | Participant), g, family = binomial, control = glmerControl("bobyqa")))$coef)); print(r(summary(glmer(chose.yes.no ~ lt + k * self + (1 | Participant) + (1 | Participant:Block_Number), g, family = binomial, control = glmerControl("bobyqa")))$coef)) })
