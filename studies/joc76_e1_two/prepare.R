## Lazarus text files read as one column (V1): some header lines (which block was random in what), then one line per trial
v <- trimws(raw$V1); src <- raw$.source
hd <- function(key) { i <- grepl(paste0("^", key), v); tapply(as.numeric(sub(".*[ :]", "", v[i])), src[i], function(x) x[1]) }
i <- grepl("^FO_SOA", v)
m <- strsplit(v[i], " *; *")
g <- function(k) suppressWarnings(as.numeric(vapply(m, function(x) x[k], "")))
data <- data.frame(id = src[i], trial = g(3), block = g(4), soa = g(5), RTa = g(9), RTb = g(10), eA = g(13), eB = g(14))
off <- 1   # header counts blocks from 0
s <- data$id; b <- data$block - off
data$SOARandom <- b == hd("SOARandomBlock")[s]; data$StimRandom <- b == hd("SequenceRandomBlock")[s]; data$BothRandom <- b == hd("BothRandomBlock")[s]
data$SeqTest <- FALSE
data$BlockType <- ifelse(data$SOARandom, "ranSOA_seqStim", ifelse(data$StimRandom, "seqSOA_ranStim", ifelse(data$BothRandom, "ranSOA_ranStim", ifelse(data$SeqTest, "seqSOA_seqStim", NA))))
data$accA <- 1 - data$eA; data$accB <- 1 - data$eB
