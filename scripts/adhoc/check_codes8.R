## Coding check: joc.420, is resp_corr reversed for the novel derivations (correct_key = "word")? Authors' script and counts (16815 correct trials)
options(width = 170); suppressPackageStartupMessages(library(lme4))
get <- function(u) { if (startsWith(u, "osf:")) u <- tail(system(paste("python3 scripts/osf_url.py", shQuote(u)), intern = TRUE), 1); f <- tempfile(); utils::download.file(u, f, mode = "wb", quiet = TRUE); f }
V <- "?view_only=7bc2f6e47e4c4cd98e4065c475f901fd"
l <- readLines(get(paste0("osf:mpfdy", V, ":/Analysis_L1_L2_code_REVIEW.r")), warn = FALSE); i <- c(18:110, 133:150, 296:345); i <- i[nzchar(trimws(l[i]))]; cat(paste0(i, ": ", substr(l[i], 1, 190)), sep = "\n")
a <- read.delim(get(paste0("https://osf.io/download/nvr6j/", V))); b <- read.delim(get(paste0("https://osf.io/download/ka97p/", V)))
k <- unique(a[c("item", "type")]); b$type <- k$type[match(b$item, k$item)]; a$f <- "main"; b$f <- "rev"; a$f[a$group == "L1"] <- "main L1"
co <- c("f", "sub", "group", "item", "lexicality", "type", "key", "correct_key", "resp_corr", "resp_rt"); d <- rbind(a[co], b[co])
print(ftable(table(d$f, d$lexicality, d$correct_key))); print(table(consistent = d$resp_corr == (d$key == d$correct_key), d$f)); print(round(prop.table(table(paste(d$f, d$lexicality), d$key), 1), 3))
d <- d[d$lexicality != "word", ]; d$rej <- as.numeric(d$key == "f"); cat("trials", nrow(d), "| up to 10 s", sum(d$resp_rt <= 10), "(paper 21732) | correct as in the file", sum(d$resp_rt <= 10 & d$resp_corr == 1), "| rejections (key f)", sum(d$resp_rt <= 10 & d$rej), "(paper 16815)\n")
print(round(tapply(d$rej, d[c("group", "type")], mean), 3))
x <- d[d$resp_rt <= 10 & d$rej == 1, ]; x$l <- log(x$resp_rt); print(round(tapply(x$resp_rt, x[c("group", "type")], mean), 3)); m <- lmer(l ~ group * type + (1 | sub) + (1 | item), x); print(anova(m)); print(anova(lmer(l ~ group * type + (1 | sub) + (1 | item), x[abs(scale(resid(m))) < 2.5, ])))
