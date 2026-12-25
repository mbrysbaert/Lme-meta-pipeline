## joc.420: the 34 learners of dataL2rev.txt are added to the 112 people of DatiNovelWords_L1L2.txt (paper: 146).
## Their file has no pseudo-word type; it is taken from the main file by the item itself (not by its number).
rev <- aux[["rev"]]; k <- unique(raw[c("item", "type")])
rev$type <- k$type[match(rev$item, k$item)]
if (anyNA(rev$type)) stop("items without a type: ", paste(head(unique(rev$item[is.na(rev$type)]), 20), collapse = ", "))
co <- c("sub", "group", "item", "lexicality", "type", "resp_corr", "resp_rt")
data <- rbind(raw[co], rev[co])
