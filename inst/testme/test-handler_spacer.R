library(progressr)
options(progressr.enable = TRUE)

message("handler_spacer ...")

message("- internal helpers ...")
format_elapsed <- progressr:::format_elapsed
format_spacer <- progressr:::format_spacer

stopifnot(
  identical(format_elapsed(0), "0.0s"),
  identical(format_elapsed(5.24), "5.2s"),
  identical(format_elapsed(90), "1.5m"),
  identical(format_elapsed(7200), "2.0h"),
  identical(format_elapsed(86400 * 1.5), "1.5d")
)

t0 <- as.POSIXct("2026-12-14 20:53:11", tz = "UTC")
line <- format_spacer(t0, symbol = "-", width = 41L, padding = 0L)
print(line)
stopifnot(
  endsWith(line, "\n"),
  nchar(sub("\n$", "", line)) == 41L,
  grepl("^-+ 2026-12-14 20:53:11 -+\n$", line)
)

line <- format_spacer(t0, elapsed = 3.2, symbol = "=", width = 50L, padding = 0L)
print(line)
stopifnot(
  nchar(sub("\n$", "", line)) == 50L,
  grepl("^=+ 2026-12-14 20:53:11 \\(\\+3\\.2s\\) =+\n$", line)
)

## Narrow width falls back to label only
line <- format_spacer(t0, elapsed = 1.0, symbol = "-", width = 10L, padding = 0L)
stopifnot(identical(line, "2026-12-14 20:53:11 (+1.0s)\n"))

## Padding adds blank lines before and after
line <- format_spacer(t0, symbol = "-", width = 30L, padding = 1L)
stopifnot(startsWith(line, "\n"), endsWith(line, "\n\n"))


message("- handlers('spacer') discovery ...")
h <- handler_spacer()
stopifnot(inherits(h, "spacer_progression_handler"))
old <- handlers("spacer")
cur <- handlers()
handlers(old)
stopifnot(length(cur) == 1L, identical(names(cur), "spacer"))


message("- after = 0 prints on initiate, each intermediate update, and finish (no duplicate on auto-finish) ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 0, interval = 0, symbol = "-", width = 50L, file = con, enable = TRUE)
with_progress({
  p <- progressor(3)
  for (kk in 1:3) p()
}, handlers = h)
close(con)
lines <- readLines(file)
file.remove(file)
print(lines)
## initiate + step 1 + step 2 + finish (step 3 auto-finishes without duplicate)
stopifnot(
  length(lines) == 4L,
  !grepl("\\(\\+", lines[1]),
  all(grepl("\\(\\+[0-9]+\\.[0-9]s\\)", lines[-1]))
)


message("- large 'after' suppresses rapid updates, still prints initiate and finish ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 60, symbol = "-", width = 50L, file = con, enable = TRUE)
with_progress({
  p <- progressor(5)
  for (kk in 1:5) p()
}, handlers = h)
close(con)
lines <- readLines(file)
file.remove(file)
print(lines)
stopifnot(
  length(lines) == 2L,
  !grepl("\\(\\+", lines[1]),
  grepl("\\(\\+", lines[2])
)


message("- pause exceeding 'after' triggers spacer ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 0.05, interval = 0, symbol = "-", width = 50L, file = con, enable = TRUE)
with_progress({
  p <- progressor(3)
  p()
  Sys.sleep(0.03)
  p(amount = 0)  ## "I'm alive" update must not reset timer or emit a spacer
  Sys.sleep(0.03)
  p()
  p()
}, handlers = h)
close(con)
lines <- readLines(file)
file.remove(file)
print(lines)
## initiate + pause before step 2 (0.06s >= 0.05s despite amount = 0) + finish
stopifnot(length(lines) == 3L)


message("- amount = 0 updates are ignored even when after = 0 ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 0, interval = 0, symbol = "-", width = 50L, file = con, enable = TRUE)
with_progress({
  p <- progressor(2)
  p(amount = 0)
  p()
  p(amount = 0)
  p()
}, handlers = h)
close(con)
lines <- readLines(file)
file.remove(file)
print(lines)
## initiate + step 1 + finish (amount = 0 updates ignored)
stopifnot(length(lines) == 3L)


message("- padding = 1L ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 60, symbol = "-", width = 50L, padding = 1L, file = con, enable = TRUE)
with_progress({
  p <- progressor(2)
  p()
  p()
}, handlers = h)
close(con)
lines <- readLines(file)
file.remove(file)
print(lines)
## Each of the 2 spacers has 1 blank line before and 1 blank line after => 6 lines
stopifnot(length(lines) == 6L, identical(lines[c(1, 3, 4, 6)], rep("", 4L)))


message("- interrupt, hide, unhide, shutdown, reset ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 60, symbol = "-", width = 50L, file = con, enable = TRUE)
h(progression(type = "initiate", steps = 5, auto_finish = TRUE, progressor_uuid = "uuid-1", progression_index = 1L))
h(progression(type = "update", amount = 1, progressor_uuid = "uuid-1", progression_index = 2L))
h(progressr:::control_progression("hide"))
h(progressr:::control_progression("unhide"))
h(progressr:::control_progression("interrupt", message = "Interrupt message"))
h(progressr:::control_progression("shutdown"))
h(progressr:::control_progression("reset"))
close(con)
lines <- readLines(file)
file.remove(file)
print(lines)
## initiate + interrupt + shutdown (finish)
stopifnot(length(lines) >= 2L)


message("- enable = FALSE produces no output ...")
file <- tempfile()
con <- file(file, open = "w")
h <- handler_spacer(after = 0, symbol = "-", width = 50L, file = con, enable = FALSE)
with_progress({
  p <- progressor(2)
  p()
  p()
}, handlers = h)
close(con)
stopifnot(file.size(file) == 0L)
file.remove(file)


message("- default interval is 5.0 seconds ...")
stopifnot(identical(formals(handler_spacer)$interval, 5.0))

message("- argument validation ...")
res <- tryCatch(handler_spacer(after = -1), error = identity)
stopifnot(inherits(res, "error"))
res <- tryCatch(handler_spacer(width = 0L), error = identity)
stopifnot(inherits(res, "error"))
res <- tryCatch(handler_spacer(padding = -1L), error = identity)
stopifnot(inherits(res, "error"))

message("handler_spacer ... done")
