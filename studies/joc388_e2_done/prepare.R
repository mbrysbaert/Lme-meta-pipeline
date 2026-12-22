## joc.388 Exp 2: one row per participant and required response (every 240 s of clock time);
## columns TBPM<block>_<k> hold the response time on the clock (s), empty = no response.
## clock-speed group per participant: 2 = faster, 3 = slower, 4 = regular external clock (the
## control group); 1 = regular, self-regulated, not in the paper (labels of the authors' Rmd)
g <- tapply(aux$web$Exp.Condition, aux$web$ID_participant, function(x) stats::na.omit(x)[1])
lab <- c("self", "faster", "slower", "control")
one <- function(b, k) data.frame(ID = raw$ID_participant, Block = c("first", "second")[b], occasion = k,
  dev = suppressWarnings(as.numeric(raw[[paste0("TBPM", b, "_", k)]]))  - 240 * k, stringsAsFactors = FALSE)
data <- rbind(do.call(rbind, lapply(1:2, function(k) one(1, k))),
              do.call(rbind, lapply(1:4, function(k) one(2, k))))
data$Clock <- unname(lab[g[as.character(data$ID)]])
data$done <- as.integer(!is.na(data$dev))
