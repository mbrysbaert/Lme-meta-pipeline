## response type and correctness of the preceding trial (authors' syntax: LAG after sorting by participant and trial)
raw <- raw[order(raw$Subject, raw$Trial), ]
n <- nrow(raw); same <- c(FALSE, raw$Subject[-1] == raw$Subject[-n])
lag1 <- function(x) ifelse(same, c(NA, x[-n]), NA)
raw$prevCondition <- lag1(as.numeric(raw$Condition)); raw$prevACC <- lag1(as.numeric(raw$ACC))
if ("Stimulus" %in% names(raw)) raw$StimRep <- as.numeric(lag1(as.numeric(raw$Stimulus)) == as.numeric(raw$Stimulus))
data <- raw
