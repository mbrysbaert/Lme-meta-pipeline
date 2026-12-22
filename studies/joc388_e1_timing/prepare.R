## joc.388 Exp 1: one row per participant and required response (every 240 s of clock time);
## columns TBPM<block>_<k> hold the response time on the clock (ms), empty = no response.
## clock-speed group per participant (block-2 file): 1 = faster, 2 = slower, 3 = regular clock
## (labels of the authors' DataAnalysis.Rmd); the paper's Exp 1 compares faster and slower
g <- tapply(aux$b2$Exp.Condition, aux$b2$ID_participant, function(x) stats::na.omit(x)[1])
lab <- c("faster", "slower", "control")
one <- function(b, k) data.frame(ID = raw$ID_participant, Block = c("first", "second")[b], occasion = k,
  dev = suppressWarnings(as.numeric(raw[[paste0("TBPM", b, "_", k)]])) / 1000 - 240 * k, stringsAsFactors = FALSE)
data <- rbind(do.call(rbind, lapply(1:5, function(k) one(1, k))),
              do.call(rbind, lapply(1:5, function(k) one(2, k))))
data$Clock <- unname(lab[g[as.character(data$ID)]])
data$done <- as.integer(!is.na(data$dev))
