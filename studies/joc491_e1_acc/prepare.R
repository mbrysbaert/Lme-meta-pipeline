## joc.491: contingency of the current and preceding response pair and the last occurrence, rebuilt from the raw file
## following the authors' SPSS syntax ("data preparation neu.sps")
d <- raw[order(raw$ID, raw$INDEX), ]
d$block <- 1 + (d$INDEX > 300) + (d$INDEX > 600)
key <- paste(d$ID, d$block)
lag1 <- function(x) c(NA, x[-length(x)])
first <- !duplicated(key)
d$pos <- as.character(d$POSITION)
d$prev <- lag1(d$pos); d$prev[first] <- NA
d$ok <- toupper(as.character(d$CORRECT)) == "TRUE"
hi <- ifelse(d$prev == "A", as.character(d$FROM_A_HI), ifelse(d$prev == "B", as.character(d$FROM_B_HI), as.character(d$FROM_C_HI)))
d$CL <- ifelse(is.na(d$prev), NA, ifelse(d$pos == hi, "high", "low"))
d$PCL <- lag1(d$CL); d$PCL[first] <- NA
## a pair counts as correct when both of its responses were correct
d$pair_ok <- d$ok & c(TRUE, d$ok[-nrow(d)])
d$ER <- NA_character_
g <- paste(key, d$prev); use <- !is.na(d$prev)
for (i in split(which(use), g[use])) if (length(i) > 1) {
  a <- i[-1]; b <- i[-length(i)]
  d$ER[a] <- ifelse(!d$pair_ok[b], NA, ifelse(d$pos[a] == d$pos[b], "same", "different"))
}
d$acc <- as.numeric(d$ok)
data <- d
