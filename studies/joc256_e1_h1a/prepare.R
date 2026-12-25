## change in liking (post - pre) per participant and food image; training type from the post-training trial code
code <- "^(go|nogo|untr)_R_Liking$"
num <- function(x) suppressWarnings(as.numeric(as.character(x)))
pre <- raw[raw$trialcode == "UFS_VAS_Liking", ]; post <- raw[grepl(code, raw$trialcode), ]
m <- match(paste(post$.source, post$stimulusitem1), paste(pre$.source, pre$stimulusitem1))
post$Training <- sub(code, "\\1", post$trialcode)
post$change <- num(post$response) - num(pre$response)[m]
data <- post[!is.na(post$change), ]
