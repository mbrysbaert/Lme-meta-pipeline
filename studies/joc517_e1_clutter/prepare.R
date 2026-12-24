## Level of every sequence from the authors' condition table: SequenceName = Sequence_Label
k <- aux[["conditions"]]
i <- match(raw$SequenceName, paste(k$Sequence, k$Label, sep = "_"))
if (anyNA(i)) stop("sequence without condition: ", paste(head(unique(raw$SequenceName[is.na(i)])), collapse = ", "))
data <- cbind(raw, Concept = k$Concept[i], Level = k$Level[i],
              Item = paste(k$Sequence[i], k$Orientation[i]))   # the same target sequence occurs at every level
