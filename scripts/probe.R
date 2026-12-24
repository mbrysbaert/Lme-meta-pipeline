# Describe a downloaded file (or members of a zip) as plain text.
# Usage: Rscript scripts/probe.R <file> [member-regex]
args <- commandArgs(TRUE)
path <- args[1]
member <- if (length(args) > 1) args[2] else ""
## member = "count:<group column>:<id column>": also print the number of distinct ids per group
## (e.g. participants per between-subject code), then describe the file itself
count_spec <- NULL
## "count:<group>:<id>@<member-regex>" applies the count to a zip member
if (startsWith(member, "count:")) {
  parts <- strsplit(sub("^count:", "", member), "@", fixed = TRUE)[[1]]
  count_spec <- strsplit(parts[1], ":")[[1]]
  member <- if (length(parts) > 1) parts[2] else ""
}

sniff <- function(p) {
  b <- readBin(p, "raw", 8)
  if (length(b) >= 2 && b[1] == as.raw(0x50) && b[2] == as.raw(0x4b)) return("zip")
  if (length(b) >= 2 && b[1] == as.raw(0x1f) && b[2] == as.raw(0x8b)) return("gzip")  # .rds
  if (length(b) >= 6 && all(b[1:6] == as.raw(c(0xfd, 0x37, 0x7a, 0x58, 0x5a, 0x00)))) return("gzip")  # xz-compressed R file
  if (length(b) >= 3 && rawToChar(b[1:3]) == "BZh") return("gzip")  # bzip2-compressed R file
  if (length(b) >= 4 && rawToChar(b[1:4]) %in% c("RDX2", "RDX3", "RDA2", "RDA3")) return("rdata_raw")  # uncompressed .RData
  if (length(b) >= 4 && rawToChar(b[1:4]) == "%PDF") return("pdf")
  if (length(b) >= 4 && rawToChar(b[1:4]) %in% c("$FL2", "$FL3")) return("sav")
  "other"
}

show_table <- function(d) {
  cat(nrow(d), "rows x", ncol(d), "columns\n")
  for (nm in names(d)) {
    v <- d[[nm]]
    u <- unique(v[!is.na(v)])
    cat(sprintf("  %-30s %-10s %6d distinct: %s\n", nm, class(v)[1], length(u),
                substr(iconv(paste(head(u, 6), collapse = ", "), "latin1", "UTF-8", sub = "?"), 1, 80)))
  }
  cat("First rows:\n"); print(utils::head(d, 6))
  if (!is.null(count_spec) && all(count_spec %in% names(d))) {
    cat("Distinct", count_spec[2], "per", count_spec[1], ":\n")
    tb <- tapply(d[[count_spec[2]]], d[[count_spec[1]]], function(x) length(unique(x))); writeLines(paste(names(tb), tb, sep = " : "))
  }
}

describe <- function(p, label) {
  cat("\n==== ", label, "\n", sep = "")
  ext <- tolower(tools::file_ext(label))
  kind <- sniff(p)
  res <- try({
    if (kind == "rdata_raw" && ext == "") ext <- "rdata"
    if (kind == "gzip" && ext == "" && inherits(try(readRDS(p), silent = TRUE), "try-error")) {
      ext <- "rdata"   # an unlabelled compressed R workspace (.RData), not a single .rds object
    }
    if (ext %in% c("rds") || (kind == "gzip" && ext == "")) {
      o <- readRDS(p)
      if (is.list(o) && !is.null(o$full_model)) o <- o$full_model  # afex::mixed
      if (inherits(o, "merMod")) { cat("Fitted model:", deparse(stats::formula(o)), "\nModel frame:\n"); o <- stats::model.frame(o) }
      if (is.data.frame(o)) show_table(o) else str(o, max.level = 2, list.len = 40)
    } else if (ext %in% c("rdata", "rda")) {
      e <- new.env(); nms <- load(p, envir = e)
      for (n in nms) { cat("-- object", n, "\n"); o <- e[[n]]
        if (is.data.frame(o)) show_table(o) else str(o, max.level = 2, list.len = 40) }
    } else if (ext %in% c("xlsx", "xls")) {
      for (s in readxl::excel_sheets(p)) { cat("-- sheet", s, "\n"); show_table(as.data.frame(readxl::read_excel(p, sheet = s))) }
    } else if (ext == "mat" || identical(readBin(p, "raw", 6), charToRaw("MATLAB"))) {
      m <- R.matlab::readMat(p); str(m, max.level = 6, list.len = 40)
    } else if (ext == "sav" || kind == "sav") {
      d <- haven::read_sav(p)
      for (nm in names(d)) { lb <- attr(d[[nm]], "labels"); if (!is.null(lb)) cat("labels", nm, ":", paste(names(lb), "=", lb, collapse = "; "), "\n") }
      show_table(as.data.frame(d))
    } else if (ext == "docx") {
      # the text of word/document.xml, one paragraph per line (no pandoc needed)
      td <- tempfile(); utils::unzip(p, "word/document.xml", exdir = td)
      x <- paste(readLines(file.path(td, "word/document.xml"), warn = FALSE, encoding = "UTF-8"), collapse = "")
      x <- gsub("</w:p>", "\n", x); x <- gsub("<w:tab/>", "\t", x); x <- gsub("<[^>]+>", "", x)
      cat(head(strsplit(x, "\n")[[1]], 800), sep = "\n")
    } else if (ext %in% c("doc", "odt", "rtf")) {
      cat(system2("timeout", c("120", "pandoc", shQuote(p), "-t", "plain"), stdout = TRUE), sep = "\n")
    } else if (ext %in% c("sps", "r", "rmd", "qmd", "md", "py", "do", "sas", "m", "jasp", "syntax", "json", "xml", "html")) {
      cat(head(readLines(p, warn = FALSE), 700), sep = "\n")   # code and notes: the text itself
    } else if (ext == "pdf" || kind == "pdf") {
      cat(head(system2("pdftotext", c("-layout", shQuote(p), "-"), stdout = TRUE), 400), sep = "\n")
    } else {
      b <- readBin(p, "raw", 2)
      enc <- if (length(b) == 2 && b[1] == as.raw(0xff) && b[2] == as.raw(0xfe)) "UTF-16LE" else "UTF-8"
      con <- file(p, encoding = enc); L <- readLines(con, n = 200, warn = FALSE); close(con)
      cat("Encoding:", enc, "\nFirst lines (raw):\n"); cat(substr(head(L, 6), 1, 300), sep = "\n")
      # the header is the first line with many separators (E-Prime exports start with two other lines)
      sep <- if (sum(grepl("\t", L)) > sum(grepl(",", L))) "\t" else ","
      k <- which(lengths(regmatches(L, gregexpr(sep, L))) >= 5)[1]
      if (!is.na(k)) {
        cat("\nHeader on line", k, "; separator", if (sep == "\t") "tab" else "comma", "\n")
        d <- utils::read.table(p, sep = sep, header = TRUE, skip = k - 1, fileEncoding = enc, quote = "\"",
                               comment.char = "", fill = TRUE, check.names = FALSE, nrows = 20000)
        show_table(d)
      }
    }
  }, silent = TRUE)
  if (inherits(res, "try-error")) cat("ERROR:", conditionMessage(attr(res, "condition")), "\n")
}

if (sniff(path) == "zip" && !grepl("\\.(docx|xlsx|odt)$", member, ignore.case = TRUE)) {
  all <- utils::unzip(path, list = TRUE)$Name
  cat("Zip with", length(all), "members\n")
  sel <- if (nzchar(member)) grep(member, all, value = TRUE) else character(0)
  if (!length(sel)) { cat(head(all, 300), sep = "\n"); quit(save = "no") }
  dir.create(td <- tempfile())
  for (m in head(sel, 12)) { utils::unzip(path, m, exdir = td); describe(file.path(td, m), m) }
} else {
  describe(path, if (nzchar(member)) member else basename(path))
}
