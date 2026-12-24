## The parts of a web page's own scripts that say how its public files are downloaded (joc.344, ResearchBox)
a <- commandArgs(TRUE)
t <- paste(readLines(a[1], warn = FALSE), collapse = " ")
cat(nchar(t), "characters\n")
g <- function(p, n) { x <- unique(regmatches(t, gregexpr(p, t, perl = TRUE))[[1]]); cat("##", p, length(x), "\n"); for (y in utils::head(x, n)) cat("-", gsub("\\s+", " ", y), "\n") }
g("(?i).{0,250}(ajax|fetch\\(|XMLHttpRequest|window\\.location|form action).{0,350}", 14)
g("[A-Za-z0-9_/.:-]+\\.php[^\"' <>)]{0,60}", 40)
g("(?i).{0,120}(captcha|terms of use|sign in to download|cc-by|license).{0,120}", 8)
