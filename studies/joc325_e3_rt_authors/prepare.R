## joc.325 Exp 3: the authors' sample, rebuilt from the criteria in the paper
p <- as.character(raw$participant)
main <- !is.na(raw$validity) & !is.na(raw$cue_file)
hit <- !is.na(raw[["Resp.keys"]])
catch <- main & grepl("_catch$", raw$validity)
rate <- function(sel, x) { r <- tapply(x[sel], p[sel], mean); r }
fa <- rate(catch, hit); miss <- rate(main & !catch, !hit)
dg <- grep("^digit_main", names(raw), value = TRUE)[1]
ky <- grep("^Main_attention_check_resp[^.]*[.]keys$", names(raw), value = TRUE)[1]
stopifnot(!is.na(dg), !is.na(ky))
att <- !is.na(raw[[dg]]) & !is.na(raw[[ky]])
right <- ifelse(as.numeric(raw[[dg]]) %% 2 == 0, "e", "o") == raw[[ky]]
bad <- rate(att, !right)
ids <- unique(p[main])
keep <- ids[!(ids %in% names(fa)[fa > 0.25]) & !(ids %in% names(miss)[miss > 0.10]) & !(ids %in% names(bad)[bad > 1/3])]
data <- raw[p %in% keep, , drop = FALSE]
