## joc.388 Exp 2: one row per participant and required response (every 240 s of clock time);
## columns TBPM<block>_<k> hold the response time on the clock (s), empty = no response.
## clock-speed group per participant: 1 = regular clock (the paper's control group), 2 = faster,
## 3 = slower; 4 = a second regular-clock group ("regular/ext." in the authors' Rmd), not in the paper.
## Which regular group is the control was settled by the paper's Table 3 (checks per minute, control:
## 1.5, 1.5, 1.9, 4.7 in block 1): group 4 checks far less (dry run of 22 Dec: mean 0.77 per minute).
g <- tapply(aux$web$Exp.Condition, aux$web$ID_participant, function(x) stats::na.omit(x)[1])
lab <- c("control", "faster", "slower", "regular2")
one <- function(b, k) data.frame(ID = raw$ID_participant, Block = c("first", "second")[b], occasion = k,
  dev = suppressWarnings(as.numeric(raw[[paste0("TBPM", b, "_", k)]]))  - 240 * k, stringsAsFactors = FALSE)
data <- rbind(do.call(rbind, lapply(1:2, function(k) one(1, k))),
              do.call(rbind, lapply(1:4, function(k) one(2, k))))
data$Clock <- unname(lab[g[as.character(data$ID)]])
data$done <- as.integer(!is.na(data$dev))
