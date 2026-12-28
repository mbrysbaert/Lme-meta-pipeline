## joc.182 Exp 1a-1d: 96 files, 95 values of uniqueID (author, 28 Dec): are two data sets the same? If not, they count as two people; is there an outlier person?
## People are named by experiment and file number; no ids are printed.
options(width = 200)
if (!requireNamespace("yaml", quietly = TRUE)) install.packages("yaml", repos = "https://packagemanager.posit.co/cran/__linux__/noble/latest", quiet = TRUE)
sec <- function(n, e) { cat("\n########", n, "\n"); try(e) }
s <- yaml::read_yaml("studies/joc182_e1/spec.yaml"); F <- s$data$files
D <- lapply(F, function(z) { f <- tempfile(); for (k in 1:4) { ok <- try(utils::download.file(z$url, f, mode = "wb", quiet = TRUE), silent = TRUE); if (!inherits(ok, "try-error")) break; Sys.sleep(5) }
  d <- utils::read.csv(f); attr(d, "md5") <- unname(tools::md5sum(f)); d })
nm <- sub("^data/([0-9]+)_search_(1[a-d])\\.csv$", "\\2-\\1", vapply(F, `[[`, "", "file")); names(D) <- nm; ex <- substr(nm, 1, 2)
id <- lapply(D, function(d) unique(d$uniqueID)); id1 <- vapply(id, function(z) as.character(z[1]), "")

sec("files", { cat("columns:", names(D[[1]]), "\n"); cat("files:", length(D), " values of uniqueID:", length(unique(unlist(id))), " files with more than one id:", sum(lengths(id) > 1), "\n")
  print(table(rows = vapply(D, nrow, 1L), experiment = ex)); cat("identical files (md5):", sum(duplicated(vapply(D, attr, "", "md5"))), "\n") })
twice <- names(which(table(id1) > 1)); pr <- which(id1 %in% twice)
sec("files that share an id", { cat(nm[pr], "\n"); n <- as.numeric(id1)
  cat("steps between the ids of successive files, per experiment (0 or an odd step = a slip?):\n"); for (e in unique(ex)) cat(e, ":", diff(n[ex == e]), "\n")
  cat("number just before / after the shared id used by another file:", (as.numeric(twice) - 1) %in% n, (as.numeric(twice) + 1) %in% n, "\n") })
sec("are the two the same data?", { a <- D[[pr[1]]]; b <- D[[pr[2]]]; m <- min(nrow(a), nrow(b)); cat("rows:", nrow(a), nrow(b), "\n")
  for (v in intersect(names(a), names(b))) { x <- a[[v]][1:m]; y <- b[[v]][1:m]; const <- length(unique(x)) == 1 && length(unique(y)) == 1
    cat(sprintf("%-24s same value in the same row: %.3f%s\n", v, mean(x == y | (is.na(x) & is.na(y)), na.rm = TRUE), if (const) if (identical(as.character(x[1]), as.character(y[1]))) "  (constant, the same)" else "  (constant, different)" else "")) }
  cat("RT values (4 decimals) of the first that also occur in the second:", round(mean(round(a$rt, 4) %in% round(b$rt, 4), na.rm = TRUE), 3), " correlation of RT by row:", round(cor(a$rt[1:m], b$rt[1:m], use = "complete.obs"), 3), "\n") })
sec("the same comparison for all pairs of files: largest shares of equal RTs in the same row", { P <- combn(length(D), 2)
  q <- apply(P, 2, function(k) { x <- D[[k[1]]]$rt; y <- D[[k[2]]]$rt; m <- min(length(x), length(y)); mean(x[1:m] == y[1:m], na.rm = TRUE) }); o <- order(-q)[1:5]
  print(data.frame(first = nm[P[1, o]], second = nm[P[2, o]], share = round(q[o], 4))) })

per <- do.call(rbind, lapply(seq_along(D), function(i) { d <- D[[i]]; r <- d[d$response_made == 1, ]; ok <- r[r$acc == 1, ]; t <- ok$rt * 1000; k <- t >= 200 & t <= 3000; z <- ok[k, ]; t <- t[k]
  data.frame(who = nm[i], exp = ex[i], shared = i %in% pr, trials = nrow(d), no_response = 100 * mean(d$response_made != 1), acc = 100 * mean(r$acc), outside = 100 * mean(!k), median = median(t), sd = sd(t),
    capture = mean(t[z$distractor == "present"]) - mean(t[z$distractor == "absent"])) }))
sec("levels of distractor", print(table(D[[1]]$distractor)))
if (all(is.nan(per$capture))) { u <- sort(unique(D[[1]]$distractor)); cat("capture computed as", u[2], "-", u[1], "\n")
  per$capture <- vapply(D, function(d) { z <- d[d$response_made == 1 & d$acc == 1 & d$rt >= .2 & d$rt <= 3, ]; 1000 * diff(as.numeric(tapply(z$rt, z$distractor, mean))) }, 0) }
sec("outlier persons: robust z = (value - median) / MAD within the experiment; flagged when |z| > 3.5", { V <- c("no_response", "acc", "outside", "median", "sd", "capture")
  Z <- sapply(V, function(v) ave(per[[v]], per$exp, FUN = function(x) (x - median(x)) / max(mad(x), 1e-9))); Z[, "no_response"][per$no_response < 2] <- 0; Z[, "outside"][per$outside < 2] <- 0
  cat("medians per experiment\n"); print(aggregate(per[V], per["exp"], function(x) round(median(x), 1)))
  cat("the files that share an id: values, then z\n"); print(cbind(per[pr, 1:2], round(per[pr, V], 1)), row.names = FALSE); print(round(Z[pr, ], 1))
  f <- which(apply(abs(Z) > 3.5, 1, any)); cat("flagged:", length(f), "of", nrow(per), "\n"); if (length(f)) { print(cbind(per[f, 1:4], round(per[f, V], 1)), row.names = FALSE); rownames(Z) <- per$who; print(round(Z[f, , drop = FALSE], 1)) } })
