#' Control How Progress is Reported
#'
#' @param \ldots One or more progression handlers, specified as functions,
#' handler names (character strings), or a mix of such. Strings may hold
#' comma-separated handler names.
#'
#' @param append (logical) If FALSE, the specified progression handlers
#' replace the current ones, otherwise they are appended to them.
#'
#' @param on_missing (character) If `"error"`, an error is thrown if one of
#' the progression handlers does not exist.  If `"warning"`, a warning
#' is produced and the missing handler is ignored.  If `"ignore"`, the
#' missing handler is ignored.
#'
#' @param default The default progression calling handler to use if none
#' are set.
#'
#' @param global If TRUE, then the global progression handler is enabled.
#' If FALSE, it is disabled.  If NA, then TRUE is returned if it is enabled,
#' otherwise FALSE.
#' Enabling or disabling it requires that there are no condition handlers
#' active, which is a limitation of R's `globalCallingHandlers()`.
#' For example, it cannot be done via [base::tryCatch()],
#' [base::withCallingHandlers()], or [base::suppressMessages()], or
#' from within a package's `.onLoad()` or `.onAttach()` function.
#' Trying to do so results in an error.
#'
#' @param reset If TRUE, the progression handlers are reset to what they
#' were when the \pkg{progressr} package was loaded, e.g. as set by
#' option \option{progressr.handlers} being set before the package was
#' loaded. If none were set, the default handler is used.
#'
#' @return (invisibly) the previous list of progression handlers set.
#' If no arguments are specified, then the current set of progression
#' handlers is returned.
#' If `global` is specified, then TRUE is returned if the global progression
#' handler is enabled, otherwise FALSE.
#' If both handlers and `global` are specified, then the previous list of
#' progression handlers is returned.
#' If `reset = TRUE`, then the previous list of progression handlers is
#' returned.
#'
#' @details
#' This function provides a convenient alternative for getting and setting
#' option \option{progressr.handlers}.
#'
#' @section For package developers:
#' **IMPORTANT: Setting progression handlers is a privilege that should be
#' left to the end user. It should not be used by R packages, whose only task
#' is to _signal_ progress updates, not to decide if, when, and how progress
#' should be reported.**
#'
#' If you have to set or modify the progression handlers inside a function,
#' please make sure to undo the settings afterward.  If not, you will break
#' whatever progression settings the user already has for other purposes
#' used elsewhere.  To undo your settings, you can do:
#'
#' ```r
#' old_handlers <- handlers(c("beepr", "progress"))
#' on.exit(handlers(old_handlers), add = TRUE)
#' ```
#'
#' It is not possible for a package to enable global progression
#' handling when it is loaded or attached, i.e. by calling
#' `handlers(global = TRUE)` in `.onLoad()` or `.onAttach()`. This is
#' because R always calls those functions via `tryCatch()`, and R does
#' not allow global calling handlers to be registered when there are
#' condition handlers active. Instead, enabling global progression
#' handling is up to the end user, e.g. in their \file{~/.Rprofile}
#' startup file, as explained below.
#'
#' @section Configuring progression handling during R startup:
#' A convenient place to configure the default progression handler and to
#' enable global progression reporting by default is in the \file{~/.Rprofile}
#' startup file.  For example, the following will (i) cause your interactive
#' R session to use global progression handler by default, and (ii) report
#' progress via the \pkg{progress} package when in the terminal and via the
#' RStudio Jobs progress bar when in the RStudio Console.
#' To configure this, add
#' the following to your \file{~/.Rprofile} startup file:
#'
#' ```r
#' if (interactive() && requireNamespace("progressr", quietly = TRUE)) {
#'   ## Enable global progression updates
#'   if (getRversion() >= 4) progressr::handlers(global = TRUE)
#'
#'   ## In RStudio Console, or not?
#'   if (Sys.getenv("RSTUDIO") == "1" && !nzchar(Sys.getenv("RSTUDIO_TERM"))) {
#'     options(progressr.handlers = progressr::handler_rstudio)
#'   } else {
#'     options(progressr.handlers = progressr::handler_progress)
#'   }
#' }
#' ```
#'
#' @example incl/handlers.R
#'
#' @export
handlers <- function(..., append = FALSE, on_missing = c("error", "warning", "ignore"), default = handler_txtprogressbar, global = NULL, reset = FALSE) {
  stop_if_not(
    is.logical(append) && length(append) == 1L && !is.na(append),
    is.null(global) || (is.logical(global) && length(global) == 1L),
    is.logical(reset), length(reset) == 1L, !is.na(reset)
  )
  on_missing <- match.arg(on_missing)
  args <- list(...)
  nargs <- length(args)

  ## Reset to the handlers set when the package was loaded?
  if (reset) {
    if (nargs > 0L) {
      stop("Argument 'reset' must not be combined with progression handlers specified via '...'")
    }
    if (append) {
      stop("Argument 'reset' must not be combined with 'append = TRUE'")
    }
    old_handlers <- options(progressr.handlers = .package[["handlers"]][[1L]])[[1]]
    if (is.null(old_handlers)) old_handlers <- list()

    ## Only touch the global progression handler if explicitly requested
    if (!is.null(global) && !is.na(global)) {
      if (isTRUE(global)) {
        handlers(on_missing = on_missing)
        register_global_progression_handler(action = "add")
      } else {
        register_global_progression_handler(action = "remove")
      }
    }
    return(invisible(old_handlers))
  }

  if (nargs == 0L) {
    ## Get the current set of progression handlers?
    if (is.null(global)) {
      ## Parse and expand R option 'progressr.handlers', if set
      value <- getOption("progressr.handlers", default)
      if (is.character(value)) {
        if (any(nzchar(trim(value)))) {
          handlers(value, on_missing = on_missing)
        } else {
          options(progressr.handlers = list())
        }
        value <- getOption("progressr.handlers", default)
      }
      ## Always return a list
      if (!is.list(value) && !is.null(value)) value <- list(value)
      return(value)
    }

    ## Check, register, or reset global calling handlers?
    if (is.na(global)) {
      return(register_global_progression_handler(action = "query"))
    }
    action <- if (isTRUE(global)) "add" else "remove"
    if (action == "add") {
      ## Resolve R option 'progressr.handlers' with strings into progression
      ## handler functions. This also asserts they exist.
      handlers(on_missing = on_missing)
    }
    return(invisible(register_global_progression_handler(action = action)))
  }

  ## Was a list specified?
  if (nargs == 1L && is.vector(args[[1]])) {
    args <- args[[1]]
  }

  ## Expand comma-separated handler names into separate elements, e.g.
  ## "cli,beepr" becomes c("cli", "beepr")
  orig_names <- names(args)
  expanded <- list()
  expanded_names <- if (!is.null(orig_names)) character(0) else NULL
  for (kk in seq_along(args)) {
    arg <- args[[kk]]
    if (is.character(arg) && length(arg) == 1L && grepl(",", arg, fixed = TRUE)) {
      parts <- trim(strsplit(arg, split = ",", fixed = TRUE)[[1]])
      parts <- parts[nzchar(parts)]
      expanded <- c(expanded, as.list(parts))
      if (!is.null(expanded_names)) {
        expanded_names <- c(expanded_names, rep("", times = length(parts)))
      }
    } else {
      expanded <- c(expanded, list(arg))
      if (!is.null(expanded_names)) {
        expanded_names <- c(expanded_names, orig_names[kk])
      }
    }
  }
  args <- expanded
  if (!is.null(expanded_names)) names(args) <- expanded_names

  handlers <- list()

  names <- names(args)
  for (kk in seq_along(args)) {
    handler <- args[[kk]]
    stop_if_not(length(handler) == 1L)
    
    if (is.character(handler)) {
      name <- handler
      name2 <- sprintf("handler_%s", name)
      
      handler <- NULL
      if (exists(name2, mode = "function")) {
        handler <- get(name2, mode = "function")
      }
      
      if (is.null(handler)) {
        if (exists(name, mode = "function")) {
          handler <- get(name, mode = "function")
        }
      }
      
      if (is.null(handler)) {
        if (on_missing == "error") {
          stop("No such progression handler found: ", sQuote(name))
	} else if (on_missing == "warning") {
          warning("Ignoring non-existing progression handler: ", sQuote(name))
	}
        next
      }
    } else {
      name <- NULL
    }
    stop_if_not(is.function(handler), length(formals(handler)) >= 1L)

    ## Validate?
    validator <- attr(handler, "validator")
    if (is.function(validator)) {
      is_valid <- validator()
      if (!is_valid) next
    }

    if (!is.null(name)) names[kk] <- name
    handlers[[kk]] <- handler
  }
  stop_if_not(is.list(handlers))
  names(handlers) <- names

  ## Drop non-existing handlers
  keep <- vapply(handlers, FUN.VALUE = FALSE, FUN = is.function)
  handlers <- handlers[keep]

  if (append) {
    current <- getOption("progressr.handlers", list())
    if (length(current) > 0L) handlers <- c(current, handlers)
  }

  old_handlers <- options(progressr.handlers = handlers)[[1]]
  if (is.null(old_handlers)) old_handlers <- list()

  if (!is.null(global)) {
    if (!is.na(global)) {
      action <- if (isTRUE(global)) "add" else "remove"
      register_global_progression_handler(action = action)
    }
  }
  
  invisible(old_handlers)
}
