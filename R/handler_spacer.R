#' Progression Handler: Progress Reported as Spacer Lines in the Terminal
#'
#' A progression handler that prints horizontal spacer lines with a timestamp
#' and elapsed time in the terminal, inspired by the \command{spacer} CLI tool.
#' A spacer line is printed when progression starts, when it finishes or is
#' interrupted, and whenever a progression update arrives after at least
#' `after` seconds since the previous progression event.
#'
#' @inheritParams make_progression_handler
#'
#' @param after (numeric) Minimum number of seconds since the previous
#' progression event before printing a spacer line on an update.
#' If `0`, a spacer line is printed on every update.
#'
#' @param symbol (character string) The character symbol used to draw the
#' horizontal spacer line. The default is `"\\u2501"` (heavy horizontal box
#' drawing character) when the current locale supports UTF-8, otherwise `"-"`.
#'
#' @param width (numeric) Total character width of the spacer line.
#'
#' @param padding (integer) Number of blank lines to print before and after
#' each spacer line.
#'
#' @param file (connection) A [base::connection] to where output should be sent.
#'
#' @param \ldots Additional arguments passed to [make_progression_handler()].
#'
#' @return A function of class `progression_handler` that takes a
#' [progression] condition as its first and only argument.
#'
#' @details
#' Because R is single-threaded and progression handlers are only invoked
#' synchronously when a [progression] condition is signaled, this handler
#' prints a spacer line when the next progression event arrives after a
#' pause of at least `after` seconds, rather than asynchronously during
#' the pause. Zero-amount ("I'm alive") progression updates are ignored.
#'
#' Since each spacer is printed as a complete line without carriage-return
#' overwriting, this handler works well in non-interactive batch logs and
#' alongside other console output.
#'
#' @example incl/handler_spacer.R
#'
#' @section Appearance:
#' 
#' An example of how this progress handler renders with `-` as the symbol.
#'
#' ```text
#' ---------- 2026-12-14 20:53:11 ----------
#' ------- 2026-12-14 20:53:14 (+3.0s) -------
#' ------- 2026-12-14 20:53:16 (+2.0s) -------
#' ```
#'
#' @references
#' * `spacer` CLI tool: \url{https://github.com/samwho/spacer}
#'
#' @importFrom utils flush.console
#' @export
handler_spacer <- function(after = 1.0, symbol = NULL, width = getOption("width", 80L), padding = 0L, file = stderr(), interval = 5.0, intrusiveness = getOption("progressr.intrusiveness.debug", 0), target = "terminal", ...) {
  after <- as.numeric(after)
  stop_if_not(is.numeric(after), length(after) == 1L, !is.na(after), after >= 0)

  if (is.null(symbol)) {
    symbol <- if (isTRUE(l10n_info()[["UTF-8"]])) "\u2501" else "-"
  }
  stop_if_not(is.character(symbol), length(symbol) == 1L, !is.na(symbol))

  width <- as.integer(width)
  stop_if_not(is.integer(width), length(width) == 1L, !is.na(width), width >= 1L)

  padding <- as.integer(padding)
  stop_if_not(is.integer(padding), length(padding) == 1L, !is.na(padding), padding >= 0L)

  reporter <- local({
    t_prev <- NULL
    t_spacer <- NULL

    emit_spacer <- function(time, elapsed = NULL) {
      line <- format_spacer(
        time = time,
        elapsed = elapsed,
        symbol = symbol,
        width = width,
        padding = padding
      )
      cat(line, sep = "", file = file)
      flush.console()
    }

    list(
      reset = function(...) {
        t_prev <<- NULL
        t_spacer <<- NULL
      },

      hide = function(...) NULL,

      unhide = function(...) NULL,

      initiate = function(config, state, ...) {
        t <- Sys.time()
        t_prev <<- t
        t_spacer <<- t
        if (!state$enabled) return()
        emit_spacer(t, elapsed = NULL)
      },

      update = function(config, state, progression, ...) {
        ## Ignore "I'm alive" updates (amount == 0)
        if (isTRUE(progression$amount == 0)) return()

        t <- Sys.time()
        if (is.null(t_prev)) t_prev <<- t
        if (is.null(t_spacer)) t_spacer <<- t
        dt_prev <- as.numeric(difftime(t, t_prev, units = "secs"))
        t_prev <<- t
        if (!state$enabled) return()

        ## Avoid printing a duplicate spacer right before auto-finish
        if (isTRUE(config$auto_finish) &&
            !is.null(config$max_steps) &&
            state$step == config$max_steps &&
            !is.null(progression$amount) &&
            progression$amount > 0) {
          return()
        }

        if (dt_prev >= after) {
          dt_spacer <- as.numeric(difftime(t, t_spacer, units = "secs"))
          emit_spacer(t, elapsed = dt_spacer)
          t_spacer <<- t
        }
      },

      interrupt = function(config, state, ...) {
        t <- Sys.time()
        if (state$enabled) {
          dt_spacer <- if (is.null(t_spacer)) NULL else as.numeric(difftime(t, t_spacer, units = "secs"))
          emit_spacer(t, elapsed = dt_spacer)
        }
        t_prev <<- NULL
        t_spacer <<- NULL
      },

      finish = function(config, state, ...) {
        t <- Sys.time()
        if (state$enabled) {
          dt_spacer <- if (is.null(t_spacer)) NULL else as.numeric(difftime(t, t_spacer, units = "secs"))
          emit_spacer(t, elapsed = dt_spacer)
        }
        t_prev <<- NULL
        t_spacer <<- NULL
      }
    )
  })

  make_progression_handler("spacer", reporter, interval = interval, intrusiveness = intrusiveness, target = target, ...)
}


format_elapsed <- function(secs) {
  secs <- as.numeric(secs)
  if (secs >= 86400) {
    sprintf("%.1fd", secs / 86400)
  } else if (secs >= 3600) {
    sprintf("%.1fh", secs / 3600)
  } else if (secs >= 60) {
    sprintf("%.1fm", secs / 60)
  } else {
    sprintf("%.1fs", secs)
  }
}


format_spacer <- function(time, elapsed = NULL, symbol = "-", width = 80L, padding = 0L) {
  label <- format(time, format = "%Y-%m-%d %H:%M:%S")
  if (!is.null(elapsed)) {
    label <- sprintf("%s (+%s)", label, format_elapsed(elapsed))
  }

  symbol_w <- nchar(symbol)
  avail <- width - nchar(label) - 2L
  if (symbol_w > 0L && avail >= 2L * symbol_w) {
    left_n <- (avail %/% 2L) %/% symbol_w
    right_n <- (avail - left_n * symbol_w) %/% symbol_w
    line <- paste0(strrep(symbol, left_n), " ", label, " ", strrep(symbol, right_n))
  } else {
    line <- label
  }

  pad <- if (padding > 0L) strrep("\n", padding) else ""
  paste0(pad, line, "\n", pad)
}
