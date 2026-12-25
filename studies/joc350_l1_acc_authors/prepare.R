## joc.350: the paper pools the web-based and the lab-based samples of each group (testing
## modality as a factor in its models). Subject numbers restart per file, so they are prefixed.
cols <- c("subj", "group", "lexicality", "morphType", "relatedness", "target", "rt", "responseaccuracy")
a <- raw[, cols]; a$modality <- "online"
b <- aux$lab[, cols]; b$modality <- "lab"
data <- rbind(a, b)
data$subj <- paste(data$modality, data$subj, sep = "_")
data$group <- sub("online$", "", data$group)
data$lexicality <- toupper(data$lexicality)
## people left out by the authors (their ID numbers; online ID = subj + 999, which gives their 94 people
## and their 17 responses outside 300-3000 ms)
id <- c(a$subj + 999, aux$lab$ID)
data$out <- id %in% c(102, 108, 119, 120, 137, 141, 142, 144, 147, 162, 163, 1001, 1002, 1004, 1015:1019, 1024, 1033, 1035,
                      1042, 1044, 1046, 1048, 1050, 1052, 1054, 1059, 1060, 1064)
