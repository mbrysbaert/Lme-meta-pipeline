## headers and values carry literal quotes in these .txt files: strip them
names(raw) <- gsub("^X\\.|\\.$", "", gsub("[\"']", "", names(raw)))
for (v in names(raw)) if (is.character(raw[[v]])) raw[[v]] <- gsub("\"", "", raw[[v]])
raw$serpos <- as.integer(raw$serpos); data <- raw
