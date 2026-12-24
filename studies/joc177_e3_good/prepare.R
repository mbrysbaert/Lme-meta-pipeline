## joc.177: one file per participant, one row per game round; ratings for self, teammate and two opponents -> one row per rating.
## As in the authors' scripts: result reversed for the opponents (they win when the participant's team loses).
idc <- intersect(c("participant_id", "Prolific_ID"), names(raw))[1]
raw$id <- as.character(raw[[idc]])
num <- function(v) suppressWarnings(as.numeric(as.character(v)))
d <- raw[!is.na(num(raw$scoreSelf)) & !is.na(num(raw$ratingGood)), ]
## people who took part twice: the file with most rounds
n <- table(d$.source); d$nr <- as.numeric(n[d$.source]); d <- d[order(-d$nr), ]
d <- d[d$.source == d$.source[match(d$id, d$id)], ]
who <- c(self = "", ingroup = "Team", out1 = "Opp1", out2 = "Opp2")
long <- do.call(rbind, lapply(c("Good", "Bad"), function(q) do.call(rbind, lapply(names(who), function(w) data.frame(id = d$id, src = d$.source, nr = d$nr, round = if ("GameRound" %in% names(d)) d$GameRound else 1,
  question = q, who = w, focus = sub("[12]$", "", w), res = as.character(d$result), penalty = num(d$penaltySelf), rating = num(d[[paste0("rating", q, who[[w]])]]), agent = c(self = "human", ingroup = "team_agent", out1 = "opp1_agent", out2 = "opp2_agent")[[w]])))))

for (cc in c("team_agent", "opp1_agent", "opp2_agent")) { i <- long$agent == cc; long$agent[i] <- rep(as.character(d[[cc]]), length.out = sum(i)) }
long$agent <- ifelse(grepl("human|person", long$agent, ignore.case = TRUE), "human", "robot")
long$focus[long$focus == "out"] <- "outgroup"
long <- long[!is.na(long$rating), ]
o <- long$focus == "outgroup"; long$res[o] <- ifelse(long$res[o] == "Win", "Lose", "Win")
## the authors' selection: more than 15 penalties, or SD of the ratings more than 2 SD (between people) below the overall SD; incomplete games
sdp <- tapply(long$rating, long$id, sd); pen <- tapply(long$penalty, long$id, max, na.rm = TRUE)
nr <- tapply(long$nr, long$id, max); sdall <- sd(sdp[long$id])
long$keep <- as.logical((pen <= 15 & sdp >= sd(long$rating) - 2 * sdall & nr >= 30)[long$id])
## rating minus the mean rating for oneself in the same round block, question and result
k <- paste(long$id, long$round, long$question, long$res); s <- long$who == "self"
m <- tapply(long$rating[s], k[s], mean); long$rating <- long$rating - as.numeric(m[k]); long <- long[!s, ]
data <- long
