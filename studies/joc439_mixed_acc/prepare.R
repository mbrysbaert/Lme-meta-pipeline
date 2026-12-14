# Adapted from the authors' studies/cpl8/R/prepare-data.R and exclude-data.R
# (github.com/methexp/cpl-public). Receives `raw` (the stacked raw files) and
# leaves the trial table in `data`. Only file handling and labelling were
# changed; the coding of regularity, context and exclusions is theirs.
data <- raw[order(raw$sid, raw$tid, seq_len(nrow(raw))), ]
data$error <- as.logical(data$error)
data$tix <- (data$tid - 1L) %% 144L + 1L
data$block_number <- data$bid
data$deadline_exceeded <- data$response_time > data$response_deadline

data <- split(data, data$sid) |>
  lapply(function(x) {
    x$first_response <- !duplicated(x$tid)
    x
  }) |>
  do.call(what = "rbind")
data <- subset(data, first_response)

n <- nrow(data); i <- seq_len(n - 1L) + 1L; j <- seq_len(n - 1L)
data$previous_error <- NA; data$previous_error[i] <- data$error[j]; data$previous_error[data$tix == 1L] <- NA
data$previous_response_location <- NA; data$previous_response_location[i] <- data$response_location[j]
data$previous_response_location[data$tix == 1L] <- NA
data$previous_stimulus_location <- NA; data$previous_stimulus_location[i] <- data$stimulus_location[j]
data$previous_stimulus_location[data$tix == 1L] <- NA

data <- split(data, data$sid) |>
  lapply(FUN = function(x) {
    regular_stimulus_location <-
      table(x$previous_stimulus_location, x$stimulus_location) |>
      apply(MARGIN = 1L, which.max)
    x$stimulus_location_regularity <- regular_stimulus_location[x$previous_stimulus_location] == x$stimulus_location
    x
  }) |>
  do.call(what = "rbind")

data$block_pair <- floor((data$block_number - 1L) / 2) + 1
data$context <- "random"
data$context[
  (data$material_order == "regular first" & data$block_number %% 2 == 1) |
    (data$material_order == "random first" & data$block_number %% 2 == 0)
] <- "deterministic"
data$context[data$material == "probabilistic"] <- "probabilistic"
data$regularity <- ifelse(data$stimulus_location_regularity, "regular", "nonregular")

## the authors' participant exclusions (exclude-data.R)
agg <- aggregate(cbind(error_rate = error, deadline_exceeded = deadline_exceeded) ~ block_pair + sid,
                 data = data, FUN = mean, na.rm = TRUE, na.action = na.pass)
too_slow <- unique(subset(agg, (deadline_exceeded > .3) & block_pair > 1)$sid)
too_many_errors <- unique(subset(agg, error_rate > .5 & block_pair > 1)$sid)
incomplete_data <- c(6, 84)
lablog_excludes <- c(8, 21, 26, 34)
data <- subset(data, sid > 5 &   # response times were rounded to whole seconds
  !(sid %in% too_slow) & !(sid %in% too_many_errors) &
  !(sid %in% incomplete_data) & !(sid %in% lablog_excludes))
data$error_num <- as.integer(data$error)
data$correct <- 1L - data$error_num
data <- as.data.frame(data)
