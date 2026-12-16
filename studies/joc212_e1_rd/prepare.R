## joc.212: |dRD| = absolute difference between the response duration (RTUp,
## ms) of trial n and trial n-1 within subject and block; both trials correct.
raw <- raw[order(raw$Subject, raw$Block, raw$Trial), ]
prev <- ave(raw$RTUp, raw$Subject, raw$Block, FUN = function(x) c(NA, head(x, -1)))
raw$absdRD <- abs(raw$RTUp - prev)
data <- raw[!is.na(raw$absdRD) & raw$OK == 1 & raw$OKN1 == 1 & raw$RTUp > 0 & prev > 0, ]
