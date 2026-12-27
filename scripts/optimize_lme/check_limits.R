## The RT limits of optimize_lme against the pipeline's rule, on made-up data (fast, typical, slow, very slow; scores that are not RTs)
suppressMessages(source("R/run_experiment.R")); suppressMessages(source("R/dev/optimize_lme.R")); set.seed(1); wd <- tempdir(); setwd(wd)
D <- expand.grid(participant = factor(1:12), item = factor(1:16), A = factor(c("a", "b")))
for (m in c(280, 650, 1500, 5000, 22000)) {
  D$RT <- m * exp(rnorm(nrow(D), 0, .5)) * ifelse(runif(nrow(D)) < .03, 6, 1); D$accuracy <- rbinom(nrow(D), 1, .93)
  ex <- apply_exclusions(transform(D, dv = RT), list(dv_type = "rt", exclusions = list(standard = TRUE)))
  z <- capture.output(r <- suppressWarnings(suppressMessages(optimize_lme(D, col_part = "participant", col_item = "item", col_dv = "RT", col_acc = "accuracy", factors = "A",
       covariates = character(0), family_choice = "gaussian", accuracy_analysis = FALSE, confirm_call = FALSE, bayes_arbiter = FALSE, save_model = FALSE, log_runtime = FALSE, show_progress = FALSE))))
  b <- sub(".*bounds \\[(.*)\\] ms.*", "\\1", grep("^DV plausibility", z, value = TRUE))
  cat(m, "| pipeline", ex$log$rt_min_used, ex$log$rt_max_used, nrow(ex$data), "| optimize_lme", b, nrow(r$m1$data), "|", if (nrow(ex$data) == nrow(r$m1$data)) "same" else "DIFFERENT", "\n")
}
D$auc <- 260 * exp(rnorm(nrow(D), 0, .5)); z <- capture.output(suppressWarnings(suppressMessages(optimize_lme(D[c("participant", "item", "A", "auc")], col_part = "participant", col_item = "item", col_dv = "auc", col_acc = "",
  factors = "A", covariates = character(0), confirm_call = FALSE, bayes_arbiter = FALSE, save_model = FALSE, log_runtime = FALSE, show_progress = FALSE)))); cat(grep("^DV plausibility", z, value = TRUE), "\n")
cat(grep("Outliers were defined|adjusted boxplot method", unlist(lapply(list.files(wd, "report.html$", full.names = TRUE), readLines)), value = TRUE) |> length(), "report line(s) on outliers\n")
