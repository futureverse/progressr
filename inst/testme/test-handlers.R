library(progressr)

message("handlers() ...")

## The handlers set when the package was loaded
hs_initial <- hs <- handlers()
print(hs)

for (kk in seq_along(hs)) {
  h <- hs[[kk]]
  print(h)
  handler <- h()
  print(handler)
}


hs <- handlers("txtprogressbar")
print(hs)

for (kk in seq_along(hs)) {
  h <- hs[[kk]]
  print(h)
  handler <- h()
  print(handler)
}

hs <- handlers("handler_txtprogressbar")
print(hs)

message("handlers(reset = TRUE) ...")

## Set something else, and then reset
old <- handlers("cli")
stopifnot(identical(unname(handlers()), list(handler_cli)))
res <- handlers(reset = TRUE)
stopifnot(is.list(res), length(res) == 1L, identical(unname(res)[[1]], handler_cli))
stopifnot(identical(handlers(), hs_initial))

## An already reset state is not an error, and it is idempotent
res <- handlers(reset = TRUE)
stopifnot(identical(handlers(), hs_initial))

## Resets also an empty set of handlers
handlers(list())
stopifnot(length(handlers()) == 0L)
handlers(reset = TRUE)
stopifnot(identical(handlers(), hs_initial))

## Cannot be combined with handlers or 'append'
res <- tryCatch(handlers("cli", reset = TRUE), error = identity)
stopifnot(inherits(res, "error"))
res <- tryCatch(handlers(append = TRUE, reset = TRUE), error = identity)
stopifnot(inherits(res, "error"))
stopifnot(identical(handlers(), hs_initial))

## Invalid values
for (value in list(NA, NULL, "yes", c(TRUE, FALSE))) {
  res <- tryCatch(handlers(reset = value), error = identity)
  stopifnot(inherits(res, "error"))
}

## Does not touch the global progression handler
if (getRversion() >= "4.0.0") {
  old_global <- handlers(global = NA)
  on.exit(handlers(global = old_global), add = TRUE)

  handlers("txtprogressbar", global = TRUE)
  handlers(reset = TRUE)
  stopifnot(handlers(global = NA) == TRUE)
  stopifnot(identical(handlers(), hs_initial))

  handlers(reset = TRUE, global = FALSE)
  stopifnot(handlers(global = NA) == FALSE)
}

message("handlers(reset = TRUE) ... DONE")

message("handlers() - exceptions ...")

## Will as a side-effect set an empty list of handlers()
res <- handlers("non-existing-handler", on_missing = "ignore")
res <- handlers()
stopifnot(is.list(res), length(res) == 0L)

res <- tryCatch({
  handlers("non-existing-handler", on_missing = "warning")
}, warning = identity)
stopifnot(inherits(res, "warning"))

res <- tryCatch({
  handlers("non-existing-handler", on_missing = "error")
}, error = identity)
stopifnot(inherits(res, "error"))


message("handlers() - exceptions ... DONE")

message("handlers(..., global = TRUE) ...")
if (getRversion() >= "4.0.0") {
  old_global <- handlers(global = NA)
  on.exit(handlers(global = old_global), add = TRUE)
  
  handlers(global = FALSE)
  stopifnot(handlers(global = NA) == FALSE)
  
  handlers("txtprogressbar", global = TRUE)
  stopifnot(handlers(global = NA) == TRUE)
  
  handlers("txtprogressbar", global = FALSE)
  stopifnot(handlers(global = NA) == FALSE)

  handlers(global = TRUE)
  handlers("txtprogressbar", global = FALSE)
  stopifnot(handlers(global = NA) == FALSE)

  ## Comma-separated handler names combined with global = TRUE
  handlers("cli,txtprogressbar", global = TRUE)
  hs <- handlers()
  stopifnot(is.list(hs), length(hs) == 2L,
            identical(hs[[1]], handler_cli), identical(hs[[2]], handler_txtprogressbar))
  stopifnot(handlers(global = NA) == TRUE)
  handlers(global = FALSE)

  ## Informative error when called with condition handlers on the stack
  stopifnot(!handlers(global = NA))
  res <- tryCatch(handlers(global = TRUE), error = identity)
  print(res)
  stopifnot(inherits(res, "error"), grepl("tryCatch()", conditionMessage(res), fixed = TRUE))
  stopifnot(!handlers(global = NA))

  res <- tryCatch(withCallingHandlers(handlers(global = TRUE), warning = identity), error = identity)
  stopifnot(inherits(res, "error"), grepl("withCallingHandlers()", conditionMessage(res), fixed = TRUE))
  stopifnot(!handlers(global = NA))

  res <- try(suppressWarnings(handlers(global = TRUE)), silent = TRUE)
  stopifnot(inherits(res, "try-error"))
  stopifnot(!handlers(global = NA))

  ## Mimic calling it from a package's .onLoad(), which loadNamespace()
  ## calls via local function runHook()
  runHook <- function(hookname, env, libname, pkgname) {
    tryCatch(handlers(global = TRUE), error = identity)
  }
  res <- runHook(".onLoad", env = emptyenv(), libname = tempdir(), pkgname = "teeny")
  print(res)
  stopifnot(inherits(res, "error"), grepl(".onLoad()", conditionMessage(res), fixed = TRUE), grepl("teeny", conditionMessage(res), fixed = TRUE))
  stopifnot(!handlers(global = NA))

  ## Mimic calling it from within a 'knitr' document
  oopts <- options(knitr.in.progress = TRUE)
  res <- tryCatch(handlers(global = TRUE), error = identity)
  options(oopts)
  print(res)
  stopifnot(inherits(res, "error"), grepl("before rendering", conditionMessage(res), fixed = TRUE))
  stopifnot(!handlers(global = NA))

  ## No condition handlers are established by tryCatch(..., finally)
  tryCatch(handlers(global = TRUE), finally = NULL)
  stopifnot(handlers(global = NA))

  ## Adding when already registered is a no-op, which is fine
  tryCatch(handlers(global = TRUE), error = identity)
  stopifnot(handlers(global = NA))

  res <- tryCatch(handlers(global = FALSE), error = identity)
  stopifnot(inherits(res, "error"), grepl("global = FALSE", conditionMessage(res), fixed = TRUE))
  stopifnot(handlers(global = NA))

  handlers(global = FALSE)
  stopifnot(!handlers(global = NA))

  ## Removing when not registered is a no-op, which is fine
  tryCatch(handlers(global = FALSE), error = identity)
  stopifnot(!handlers(global = NA))
}
message("handlers(..., global = TRUE) ... DONE")

message("handlers() - option value is an all-whitespace string ...")

old <- options(progressr.handlers = "   ")
res <- handlers()
stopifnot(is.list(res), length(res) == 0L)
options(old)

message("handlers() - option value is an all-whitespace string ... done")


message("handlers() - named arguments and comma-separated names ...")

handlers(first = "cli,beepr", second = handler_void)
res <- handlers()
stopifnot(is.list(res), length(res) == 3L)
stopifnot(identical(res[[1]], handler_cli))
stopifnot(identical(res[[2]], handler_beepr))
stopifnot(identical(res[[3]], handler_void))
stopifnot(identical(names(res), c("cli", "beepr", "second")))

message("handlers() - named arguments and comma-separated names ... done")


message("handlers() - handler with a FALSE validator is dropped ...")

dummy <- function(...) NULL
attr(dummy, "validator") <- function() FALSE
handlers(dummy, handler_void, on_missing = "ignore")
res <- handlers()
stopifnot(is.list(res), length(res) == 1L)
stopifnot(identical(res[[1]], handler_void))

message("handlers() - handler with a FALSE validator is dropped ... done")


message("handlers() - append = TRUE ...")

handlers(handler_void)
res <- handlers(handler_debug, append = TRUE)
stopifnot(is.list(res), length(res) == 1L, identical(res[[1]], handler_void))
res <- handlers()
stopifnot(is.list(res), length(res) == 2L,
          identical(res[[1]], handler_void), identical(res[[2]], handler_debug))

message("handlers() - append = TRUE ... done")


message("handlers() ... DONE")

