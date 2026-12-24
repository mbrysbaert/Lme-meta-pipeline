## The authors' participants (01_preprocessing.Rmd and the demographics script): not in earlier studies (README),
## first run only (320 trials), <= 20 trials without a task, accuracy >= .65 in both tasks, voluntary switch rate
## >= .20, < 3 failed attention checks, diagnosis confirmed, AQ fits the group (autism >= 26, control <= 32)
earlier <- c("3wtvh9lqqz4v4qw4hq9s5vq6", "44rh44tmsm4r53rz6mhq6434", "44rt4l33lq5vqvwrvshq94qw", "45r4w4w94slzz5qscc6v4wms", "45rhq5zv3s4qschs6vh3r4mh", "45rq4z5wqh4vsl5cl6zqs45c", "46r34h9tqw9vrshhw96qc4zr", "49r5qzlq695ssvhzz639l4zl", "49r64m9sqmlc9t5wq69tq463", "49r64w5r69rlhvc5l3wq346l", "4cr54hh64vw6rm6whsmqc4lt", "4mr6q4wzhltzrch3tr5w64h4", "4qrw45m36s6h9mq6v6lqh4rt", "4rr5qw4tvmmt3cqww3ltm4lq", "4rrm4tcchtl49z3w3z63h4v6", "4rrw4vlw3mrs9v533ztqt4tq", "4vrlqrs33966tcv49s3ss4v5", "4wr34mvl3qr69l9zsl9qc4sz", "4zr54q9v5t3ctc5hrtlql4sl", "54tzz44zm4q5hqwcvtqrttvt", "66tmzww45vw9c4h39c4r6rq6", "69thlzq3366qhql653rwrzqs", "6vrm99wzvh35rzsrvwwtrczt", "6ztt3vwh555rqqwt9vstqsmz", "96rh6lv4h464rz9t469mzs63", "h5rsvsrhs9hr3zhtwvv6vqsl", "hwtm4zl36ctw34rll3zq6wr4", "hzrrmr5wvqtzh55cl3swl43m", "lltv564rqmcvzqq9c3s5lmr9", "qrrzt3mq4ztmmztzszmqsm4s", "zctt4r36mszzrq93954sr996")
d <- raw[as.character(raw$block) != "practice", ]
d$subjectID[grepl("undefined", d$subjectID)] <- "h9t56l94s3cqc649r3tz39ch"
d <- d[stats::ave(seq_len(nrow(d)), d$subjectID, FUN = seq_along) <= 320 & !(d$subjectID %in% earlier), ]
d$task[d$task %in% "NULL"] <- NA
nomiss <- tapply(is.na(d$task), d$subjectID, sum) <= 20
acc <- tapply(suppressWarnings(as.numeric(as_num01(d$correct))), list(d$subjectID, d$task), mean, na.rm = TRUE)
okacc <- apply(acc, 1, function(z) all(z >= .65, na.rm = TRUE))
v <- d[d$phase == "voluntary", ]
v <- v[order(v$subjectID, v$trialnr), ]
p <- c(NA, as.character(v$task)[-nrow(v)]); k <- paste(v$subjectID, v$block); p[k != c("", k[-length(k)])] <- NA
okvsr <- tapply(p != v$task, v$subjectID, mean, na.rm = TRUE) >= .2
q <- aux[["ques"]]; info <- aux[["info"]]
aq <- q$aq_tot_bin[match(info$subjectID, q$subjectID)]
aq[info$subjectID %in% q$subjectID[q$attention_fails >= 3]] <- NA
dg <- info[, grepl("^diagnosis[0-9]+$", names(info)), drop = FALSE]
asd <- Reduce(`|`, lapply(dg, function(z) grepl("Autism Spectrum", z))) | grepl("confirmed in", info$comments)
okq <- info$subjectID[!is.na(aq) & ((info$group == "autism" & asd & aq >= 26) | (info$group == "control" & !asd & aq <= 32)) &
                        !is.na(info$age) & !is.na(info$gender) & !is.na(info$ICAR_total)]
yes <- function(z) names(z)[z %in% TRUE]
keep <- Reduce(intersect, list(yes(nomiss), yes(okacc), yes(okvsr), as.character(okq)))
message("authors' sample: ", length(keep), " (", paste(names(table(info$group[info$subjectID %in% keep])), table(info$group[info$subjectID %in% keep]), collapse = ", "), ")")
raw <- d[d$subjectID %in% keep, ]

## joc.511: diagnosis from participant_info.csv; task transition of the voluntary trials rebuilt as in the
## authors' 01_preprocessing.Rmd (first trial of every phase has none)
d <- raw[order(raw$subjectID, raw$trialnr), ]
info <- aux[["info"]]
d$Diagnosis <- info$group[match(d$subjectID, info$subjectID)]
d$rt <- suppressWarnings(as.numeric(d$rt))
lag1 <- function(x) c(NA, x[-length(x)])
key <- paste(d$subjectID, d$block, d$phase)
prev <- lag1(as.character(d$task)); prev[key != lag1(key)] <- NA
d$switched <- as.numeric(prev != d$task)
d$Transition <- ifelse(is.na(prev), NA, ifelse(d$switched == 1, "switch", "repeat"))
data <- d
