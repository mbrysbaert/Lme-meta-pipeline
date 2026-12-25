## Coding check, group E: labels in joc.329 Exp 2 and the text format of joc.122; counts in joc.78, 39, 207, 501
get <- function(u, f) { f <- file.path("tmp_adhoc", f); system2("curl", c("-sSL", "--retry", "3", "-o", f, shQuote(u))); f }
x <- as.data.frame(readxl::read_excel(get("https://osf.io/download/vb5a8/", "a.xlsx"), sheet = "Experiment2"))
for (v in c("Condition", "Match", "accuracy", "Langgroup", "Mapping", "Type", "PresentationTime")) { cat(v, ":"); print(head(table(x[[v]], useNA = "a"), 8)) }
cat("people", length(unique(x$participant)), "\n")
print(aggregate(rawrt ~ Type + Mapping + Langgroup, x, mean))
f <- get("https://zenodo.org/api/records/4028441/files/Subject_01_CognitiveTask.txt/content", "s.txt")
cat("joc122:\n"); for (s in readLines(f, 3)) cat(encodeString(s), "\n")
for (e in 1:4) { d <- read.csv(get(paste0("https://osf.io/download/", c("drp8x", "kndzp", "gkws4", "fsngh")[e]), paste0("d", e)))
  if (ncol(d) < 5) d <- read.table(paste0("tmp_adhoc/d", e), header = TRUE)
  cat("joc78 Exp", e, ": people", length(unique(d$PPN)), " people with both DUMMY values", sum(tapply(d$DUMMY, d$PPN, function(v) length(unique(v))) > 1), "\n")
  print(table(DUMMY = d$DUMMY, COMP = d$COMP)); if (!is.null(d$N_COMP)) print(table(COMP = d$COMP, N_COMP = d$N_COMP))
  q <- d[d$CORR == 1 & d$RT > 200 & d$RT < 2000, ]
  print(round(with(q, tapply(RT, list(DUMMY = DUMMY, BLOCK = BLOCK, COMP = COMP), mean)))) 
  print(round(with(q, tapply(RT, list(DUMMY = DUMMY, LETTER = LETTER, ORIENT = ORIENT, COMP = COMP), length))))
}
d <- read.csv(get("https://osf.io/download/caz9g/", "j39.csv")); cat("joc39 e2 people", length(unique(d$ID)), "\n"); print(summary(as.vector(table(d$ID))))
print(table(substr(as.character(d$ID), 1, 2)[!duplicated(d$ID)])); print(summary(tapply(1 - d$error, d$ID, mean)))
d <- read.table(get("https://osf.io/download/gt9hn/", "j207"), header = TRUE); cat("joc207 e2 people", length(unique(d[[1]])), "\n")
for (u in c("5w29f", "7r96f")) { d <- read.csv(get(paste0("https://osf.io/download/", u, "/"), u)); r <- d[tolower(d$read) %in% c("true", "false"), ]
  k <- tapply(tolower(r$read) == "true", r$prolific_id, mean); cat("joc501", u, "people", length(unique(d$prolific_id)), "with decisions", length(k), "variable", sum(k > 0 & k < 1), "\n") }
