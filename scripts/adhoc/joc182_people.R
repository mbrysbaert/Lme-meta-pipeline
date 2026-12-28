## Second part of joc182_ids. joc.182 Exp 1a-1d: 96 files, 95 values of uniqueID (author, 28 Dec): are two data sets the same? If not, they count as two people; is there an outlier person?
## People are named by experiment and file number; no ids are printed.
options(width = 200)
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
s <- yaml::read_yaml("studies/joc182_e1/spec.yaml"); F <- s$data$files
D <- lapply(F, function(z) { f <- tempfile(); for (k in 1:4) { ok <- try(utils::download.file(z$url, f, mode = "wb", quiet = TRUE), silent = TRUE); if (!inherits(ok, "try-error")) break; Sys.sleep(5) }
  d <- utils::read.csv(f); attr(d, "md5") <- unname(tools::md5sum(f)); d })
nm <- sub("^data/([0-9]+)_search_(1[a-d])\\.csv$", "\\2-\\1", vapply(F, `[[`, "", "file")); names(D) <- nm; ex <- substr(nm, 1, 2)
id <- lapply(D, function(d) unique(d$uniqueID)); id1 <- vapply(id, function(z) as.character(z[1]), "")

twice <- names(which(table(id1) > 1)); pr <- which(id1 %in% twice)
P <- combn(length(D), 2); age <- vapply(D, function(d) as.character(d$age[1]), ""); gen <- vapply(D, function(d) as.character(d$gender[1]), "")
sec("same age and gender", { same <- age[P[1, ]] == age[P[2, ]] & gen[P[1, ]] == gen[P[2, ]]; dif <- ex[P[1, ]] != ex[P[2, ]]
  cat("share of pairs of files from different experiments with the same age and gender:", round(mean(same[dif]), 3), " number of different ages:", length(unique(age)), "\n") })
sec("ids shared with Experiments 2 and 3 of the paper", for (e in c("e2a", "e2b", "e3a", "e3b")) { z <- yaml::read_yaml(paste0("studies/joc182_", e, "/spec.yaml")); u <- z$data$files; if (is.null(u)) u <- list(z$data)
  i <- unlist(lapply(u, function(w) { f <- tempfile(); utils::download.file(w$url, f, mode = "wb", quiet = TRUE); d <- utils::read.csv(f); unique(d$uniqueID) }))
  cat(e, ": files", length(u), " ids", length(unique(i)), " also in Exp 1:", sum(unique(i) %in% as.numeric(id1)), "\n") })
A <- do.call(rbind, lapply(seq_along(D), function(i) { d <- D[[i]]; r <- d[d$response_made == 1, ]; ok <- r[r$acc == 1 & r$rt >= .2 & r$rt <= 3, ]
  data.frame(who = nm[i], shape = d$shape_type[1], hist = d$color_history[1], fast = 100 * mean(r$rt < .2), slow = 100 * mean(r$rt > 3), acc = 100 * mean(r$acc), cap = 1000 * diff(as.numeric(tapply(ok$rt, factor(ok$distractor, c("absent", "present")), mean)))) }))
sec("cells", print(aggregate(cbind(cap, acc) ~ shape + hist, A, function(x) round(c(mean = mean(x), sd = sd(x)), 1))))
A$S <- ifelse(A$shape == "heterogeneous", .5, -.5); A$H <- ifelse(A$hist == "variable", .5, -.5)
co <- function(a) { k <- summary(lm(cap ~ S * H, a))$coefficients; c(cap = k[1, 1], cap.p = k[1, 4], capxS = k[2, 1], capxS.p = k[2, 4], capxH = k[3, 1], capxH.p = k[3, 4]) }
fl <- c("1a-11", "1a-13", "1a-16", "1a-18", "1b-10", "1b-15", "1b-16", "1d-3", "1d-10", "1d-13")
sec("capture effect per person (present - absent, ms), as in the focal effects: capture, x Shape, x History", { al <- co(A); print(round(al, 4))
  cat("without the 10 flagged people\n"); print(round(co(A[!A$who %in% fl, ]), 4)); cat("without the two files that share an id\n"); print(round(co(A[-pr, ]), 4))
  L <- t(vapply(seq_len(nrow(A)), function(i) co(A[-i, ]), numeric(6))); cat("leaving out each of the 96 people in turn: range\n"); print(round(apply(L, 2, range), 4))
  m <- lm(cap ~ S * H, A); r <- rstudent(m); o <- order(-abs(r))[1:5]; cat("largest studentized residuals (Bonferroni limit", round(qt(1 - .025 / nrow(A), nrow(A) - 5), 2), ")\n"); print(data.frame(who = A$who[o], capture = round(A$cap[o], 1), residual = round(r[o], 2), cook = round(cooks.distance(m)[o], 3)), row.names = FALSE)
  cat("flagged people: responses < 200 ms and > 3000 ms (%), accuracy\n"); z <- A[A$who %in% fl, c("who", "fast", "slow", "acc")]; z[-1] <- round(z[-1], 1); print(z, row.names = FALSE); cat("lowest accuracy of all:", round(min(A$acc), 1), "\n") })
