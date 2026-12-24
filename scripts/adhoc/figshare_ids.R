## Numbers of files and article on a figshare page (private link): what is needed for a download address
a <- commandArgs(TRUE)
t <- paste(readLines(a[1], warn = FALSE), collapse = " ")
cat(nchar(t), "characters\n")
g <- function(p) unique(regmatches(t, gregexpr(p, t, perl = TRUE))[[1]])
print(head(g("ndownloader[^\"\\\\ ]{0,120}"), 20))
print(head(g(".{0,80}\\.(csv|sav|xlsx|xls|zip|dta|rds|RData).{0,120}"), 20))
print(head(g("[^0-9][0-9]{7,8}[^0-9]"), 30))
print(head(g("(articleId|fileId|\"files\"|downloadUrl).{0,200}"), 20))
