## joc.395 (vs): repetition vs alternation of the critical attribute between trial n-1 and n,
## within participant and block, as defined in the paper; practice block, the first two trials of
## each block and post-error trials removed.
data <- raw
data <- data[order(data$ID, data$blocknr, data$trialnr), ]
data$attr <- ifelse(data$stimtype %in% c('blue', 'red'), 'color', ifelse(data$stimtype %in% c('triangle', 'circle'), 'form', NA))
grp <- paste(data$ID, data$blocknr)
prev <- function(x) ave(seq_along(x), grp, FUN = function(i) c(NA, head(i, -1)))
pi <- prev(data$attr)
data$prev_attr <- data$attr[pi]
data$prev_correct <- data$correct[pi]
data$pos <- ave(seq_along(grp), grp, FUN = seq_along)
data$Sequence <- ifelse(is.na(data$attr) | is.na(data$prev_attr), NA,
                        ifelse(data$attr == data$prev_attr, "repetition", "alternation"))
data$StimType <- data$attr
keep <- !as.logical(data$warmup) & data$pos > 2 & as.logical(data$prev_correct) %in% TRUE & !is.na(data$Sequence)
data <- data[keep, ]
data$correct01 <- as.integer(as.logical(data$correct))
