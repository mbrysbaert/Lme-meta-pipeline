## joc.495 Exp 3: the group is missing for part of the people in this file; taken from their relatedness judgements
rj <- aux[["rj"]]; g <- rj[!is.na(rj$Group) & nzchar(as.character(rj$Group)), ]
own <- as.character(raw$Group); own[!own %in% c("Sleep", "Wake")] <- NA
from_rj <- as.character(g$Group)[match(raw$ID, g$ID)]
if (any(own != from_rj, na.rm = TRUE)) stop("group differs between the two files")
raw$Group <- ifelse(is.na(own), from_rj, own)
data <- raw[!is.na(raw$Group), ]
