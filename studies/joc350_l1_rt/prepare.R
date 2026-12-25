## joc.350: the paper pools the web-based and the lab-based samples of each group (testing
## modality as a factor in its models). Subject numbers restart per file, so they are prefixed.
cols <- c("subj", "group", "lexicality", "morphType", "relatedness", "target", "rt", "responseaccuracy")
a <- raw[, cols]; a$modality <- "online"
b <- aux$lab[, cols]; b$modality <- "lab"
data <- rbind(a, b)
data$subj <- paste(data$modality, data$subj, sep = "_")
data$group <- sub("online$", "", data$group)
data$lexicality <- toupper(data$lexicality)
