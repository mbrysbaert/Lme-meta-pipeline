## joc.510: total dwell time per trial on one interest area, as in the authors' totalDwellTime_analysis_lmer_BF.r
## (sum of the fixations from sentence onset to the end of the trial; trials without a look at the area have no value)
d <- raw[raw$speed %in% c("slow", "fast") & raw$CURRENT_FIX_INTEREST_AREA_LABEL %in% "Goal", ]
d$CURRENT_FIX_DURATION <- as.numeric(d$CURRENT_FIX_DURATION)
a <- stats::aggregate(CURRENT_FIX_DURATION ~ RECORDING_SESSION_LABEL + sentence + speed + scene, data = d, FUN = sum)
a$logdwell <- log(a$CURRENT_FIX_DURATION)
data <- a
