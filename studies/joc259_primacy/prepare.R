## one row per memory probe: accuracy and RT stand on separate rows of the files
d <- raw[raw$Type %in% paste0("P", 1:4), ]
k <- paste(d$sample, d$SessionID, d$Date, d$Time, d$Trial_type, d$Trial_order, d$Trial_id, d$Type)
a <- d[d$Res_var == "acc", ]; r <- d[d$Res_var == "rt", ]
a$rt <- as.numeric(r$Res_val)[match(k[d$Res_var == "acc"], k[d$Res_var == "rt"])]
a$acc <- as.integer(as.numeric(a$Res_val) == 1)
a$person <- paste(a$sample, a$SessionID)
a$probe <- paste(a$Trial_type, a$Trial_id, a$Type)
a$Pool <- c(MTurk = "mturk", prolific = "prolific", Student_online = "student_web", Student_inperson = "student_lab")[sub("[.]xlsx$", "", a$.source)]
a$Instruction <- ifelse(a$Trial_type == "Compliance", "disruption", "regular")
a$Position <- ifelse(as.character(a$Pos) == "1", "first", "later")
data <- a
