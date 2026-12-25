## Coding check, group E (25 Dec 2026): sheets of the workbooks read without a sheet name, and the
## files of joc.375 Exp 1 (behavioural .mat, given as zip) and Exp 3 (raw csv), never coded before.
a <- commandArgs(TRUE)
get <- function(u, f) { system2("curl", c("-sSL", "--retry", "3", "-o", f, shQuote(u))); f }
fs <- "https://ndownloader.figshare.com/files/"
wb <- c(j20e1 = paste0(fs, "10584622"), j20e2 = paste0(fs, "10584619"), j36 = paste0(fs, "9684046"),
        j48e1 = paste0(fs, "13458164"), j48e2.xls = paste0(fs, "13458167"),
        j148e1 = "https://osf.io/download/adhj6/", j148e2 = "https://osf.io/download/j8ckv/",
        j329 = "https://osf.io/download/vb5a8/")
for (n in names(wb)) {
  f <- get(wb[[n]], file.path("tmp_adhoc", if (grepl("xls$", n)) n else paste0(n, ".xlsx")))
  cat("== workbook", n, "\n")
  try(for (s in readxl::excel_sheets(f)) {
    x <- suppressMessages(as.data.frame(readxl::read_excel(f, sheet = s, .name_repair = "minimal")))
    cat(sprintf("[%s] %d x %d: %s\n", s, nrow(x), ncol(x), substr(paste(names(x), collapse = " | "), 1, 220)))
    if (n == "j36" && nrow(x) > 100 && all(c("Condition", "Rating") %in% names(x)))
      print(aggregate(Rating ~ ., x[, intersect(names(x), c("Condition", "Passive-type", "Adjunct-type", "Rating"))],
                      function(v) c(n = length(v), m = mean(as.numeric(v), na.rm = TRUE))))
  })
}
cat("== joc.375 Exp 3\n")
f <- get("https://osf.io/download/qvckx/", "tmp_adhoc/e3.csv")
l <- readLines(f, warn = FALSE); h <- grep("uniqueSubID", l)
cat("header lines at", h, "of", length(l), "\n"); for (i in h) cat(substr(l[i], 1, 700), "\n")
cat("quotes per header block; fields:\n")
parts <- Map(function(b, e) try(read.csv(text = l[b:e], check.names = TRUE, colClasses = "character")), h, c(h[-1] - 1, length(l)))
need <- c("uniqueSubID", "Version", "phase", "trialType", "target_type", "distractorValue", "instructType", "rt", "correct")
ok <- lapply(parts, function(p) if (all(need %in% names(p))) p[p$trialType != "" & p$correct != "", need] else { cat("missing:", setdiff(need, names(p)), "\n"); NULL })
d <- do.call(rbind, ok); cat(nrow(d), "trials,", length(unique(d$uniqueSubID)), "people\n")
d$rt <- as.numeric(d$rt); d$ok <- d$correct == "1"
print(table(d$correct, useNA = "a")); print(table(table(d$uniqueSubID)))
u <- aggregate(cbind(n = 1, acc = ok, late = correct == "99") ~ phase + trialType + distractorValue + instructType, d, function(v) c(length(v), mean(v))[2])
k <- aggregate(rt ~ phase + trialType + distractorValue + instructType, d[d$ok & d$rt > 150, ], function(v) c(n = length(v), m = mean(v)))
print(k); print(u)
cat("== joc.375 Exp 1\n")
dir.create("tmp_adhoc/e1"); unzip(a[1], exdir = "tmp_adhoc/e1"); z <- list.files("tmp_adhoc/e1", recursive = TRUE, full.names = TRUE)
print(basename(z))
s <- z[!grepl("\\.(mat|csv|xlsx)$", z)]
for (q in s) { cat("---", q, "\n"); cat(substr(readLines(q, warn = FALSE), 1, 170)[1:260], sep = "\n") }
m <- R.matlab::readMat(z[grepl("[.]mat$", z)][1])
show <- function(x, nm, d = 0) {
  cat(strrep("  ", d), nm, ": ", class(x)[1], " [", paste(if (is.null(dim(x))) length(x) else dim(x), collapse = " x "), "]", sep = "")
  if (is.list(x)) { cat("\n"); n <- dimnames(x)[[1]]; if (is.null(n)) n <- seq_along(x)
    if (d < 5) for (i in seq_len(min(length(x), 60))) show(x[[i]], n[i], d + 1)
  } else cat("  ", paste(utils::head(format(as.vector(x)), 6), collapse = ", "), "\n")
}
for (n in names(m)) show(m[[n]], n)
