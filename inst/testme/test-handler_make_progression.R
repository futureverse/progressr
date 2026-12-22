library(progressr)

options(progressr.debug = TRUE)

message("make_progression_handler() ...")

my_handler <- function(symbol = "*", file = stderr(), target = "terminal", ...) {
  reporter <- local({
    list(
      update = function(config, state, progression, ...) {
        if (state$enabled && progression$amount != 0) cat(file = file, symbol)
      }
    )
  })

  make_progression_handler("my_handler", reporter, ...)
}

h1 <- my_handler()
print(h1)
stopifnot(
  inherits(h1, "progression_handler"),
  identical(attr(class(h1), "package", exact = TRUE), "progressr")
)

h2 <- my_handler(enable = FALSE)
print(h2)

## Regression test: amount = 0 updates must not reset the 'interval' timer
options(progressr.debug = FALSE)
steps_seen <- integer(0L)
h3 <- make_progression_handler(
  "interval_test",
  reporter = list(
    update = function(config, state, progression, ...) {
      if (progression$amount > 0) steps_seen <<- c(steps_seen, state$step)
    }
  ),
  interval = 0.08,
  enable = TRUE
)
with_progress({
  p <- progressor(3)
  Sys.sleep(0.05)
  p()            ## step 1 at ~0.05s (< 0.08s => skipped)
  Sys.sleep(0.05)
  p(amount = 0)  ## alive tick at ~0.10s (must not push interval timer forward)
  Sys.sleep(0.01)
  p()            ## step 2 at ~0.11s (>= 0.08s since initiate => must fire)
  p()
}, handlers = h3)
stopifnot(is.element(steps_seen, 2L))

message("make_progression_handler() ... done")
