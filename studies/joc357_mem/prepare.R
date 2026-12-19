## joc.357: each row holds both memory tests for one painting: building on the museum map
## (MuseoAccuracy, allocentric) and section of the room (FrameAccuracy, egocentric).
## Long format: one row per painting and memory type, as in the authors' glmer.
a <- raw; a$MemoryType <- "allocentric"; a$correct <- a$MuseoAccuracy
b <- raw; b$MemoryType <- "egocentric";  b$correct <- b$FrameAccuracy
data <- rbind(a, b)
data$PerspectiveL <- ifelse(data$Perspective == 1, "first", "third")
