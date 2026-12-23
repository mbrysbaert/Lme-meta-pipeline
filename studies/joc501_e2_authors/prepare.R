## joc.501: one row per chapter, the decision to read joined with the pretest score of the same chapter
raw$read <- tolower(as.character(raw$read))
key <- paste(raw$prolific_id, raw$knowledge_section)
pre <- raw[raw$experiment_part %in% "pretest" & !is.na(raw$nr_correct), ]
dec <- raw[raw$read %in% c("true", "false") & !is.na(raw$knowledge_section), ]
stopifnot(nrow(pre) > 0, nrow(dec) > 0)
dec <- dec[!duplicated(paste(dec$prolific_id, dec$knowledge_section)), ]
i <- match(paste(dec$prolific_id, dec$knowledge_section), paste(pre$prolific_id, pre$knowledge_section))
dec$Known <- c("0%", "33%", "67%", "100%")[pre$nr_correct[i] + 1]
dec$choice <- as.numeric(dec$read == "true")
## the authors' (preregistered) sample: people who read at least once and skipped at least once
m <- tapply(dec$choice, dec$prolific_id, mean); dec <- dec[dec$prolific_id %in% names(m)[m > 0 & m < 1], ]
data <- dec[!is.na(dec$Known), ]
