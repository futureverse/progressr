# Changelog

## Version 1.2.0

CRAN release: 2026-12-21

### New Features

- Add argument `reset` to
  [`handlers()`](https://progressr.futureverse.org/reference/handlers.md).
  Use `handlers(reset = TRUE)` to reset the progression handlers to what
  they were when the **progressr** package was loaded.

- Add
  [`handler_spacer()`](https://progressr.futureverse.org/reference/handler_spacer.md),
  which prints horizontal spacer lines with a timestamp and elapsed time
  in the terminal whenever progression starts, finishes, is interrupted,
  or pauses for at least `after` seconds between updates.

- Add
  [`handler_terminal_title()`](https://progressr.futureverse.org/reference/handler_terminal_title.md),
  which reports progress in the title of the terminal window or tab,
  e.g. `[ 42%] 21/50 | ETA 00:12 | message`, with a spinner.

- `progressor`, `progression`, `progression_handler`, and
  `progress_aggregator` objects now have attribute
  `package = "progressr"` set on their `class` attribute, following the
  same convention as S4 classes (`methods::packageSlot(class(x))`).

- `handlers(global = FALSE)` is a no-op when there is no global
  progression handler to remove. Previously, it failed when called with
  condition handlers active on the call stack.

### Bug Fixes

- [`progress_aggregator()`](https://progressr.futureverse.org/reference/progress_aggregator.md)
  did not relay the `amount` and `message` of the progressions it
  collected, so zero-amount (“I’m alive”) updates, e.g. from
  [`slow_sum()`](https://progressr.futureverse.org/reference/slow_sum_p.md),
  were counted as one step each. This made the progress bar fill up too
  early. Thanks to Moritz Lell for the fix.

- Progression handlers with `interval > 0` could wait too long between
  updates when zero-amount (“I’m alive”) progress updates were signaled
  in between. Similarly, `enable_after` could be delayed when the first
  step was reached before `enable_after` seconds had passed.

- `handlers(global = TRUE)` and `handlers(global = FALSE)` now gives an
  informative error message when not supported. For example, it cannot
  be set within [`tryCatch()`](https://rdrr.io/r/base/conditions.html)
  or [`withCallingHandlers()`](https://rdrr.io/r/base/conditions.html),
  which happens automatically in Rmarkdown, knitr, and Quarto documents,
  but also during package load. When called from within a ‘knitr’,
  ‘rmarkdown’, or ‘quarto’ document, the error message suggests enabling
  global progress handling before rendering the document.

## Version 1.1.0

CRAN release: 2026-10-18

### Significant Changes

- `digest` is no longer a hard dependency. The package now uses
  `tools::md5sum(bytes = ...)`, which is available in R (\>= 4.5.0), to
  generate unique IDs for R objects. For older versions of R, it uses
  `tools::md5sum(files = ...)` via a temporary file, which does not add
  much overhead because these internal IDs are not generated frequently.
  For the time being,
  [`digest::digest()`](https://eddelbuettel.github.io/digest/man/digest.html)
  is still used for older versions of R, if **digest** is installed.

### New Features

- Add
  [`handler_callback()`](https://progressr.futureverse.org/reference/handler_callback.md)
  that calls a user-defined hook function on every progression update,
  e.g. to forward progress to logging, GUIs, or other external systems
  not natively supported by **progressr**.

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  now supports specifying progression handlers as comma-separated
  strings, e.g. `handlers("cli,beepr")`.

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  now supports specifying a list mixed with names of progression
  handlers and explicit handler functions,
  e.g. `handlers(list("cli,debug", handler_beepr()))`.

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  now always parses, expands, and incorporates the progression handlers
  specified by R option `progressr.handlers`. As a side effect, unknown
  handlers are reported on sooner, if
  [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  is called.

- Add support for environment variable `R_PROGRESSR_HANDLERS` to set R
  option `progressr.handlers` when package is loaded.

### Documentation

- Clarify that progress updates relayed via the file system can be
  delayed, or only arrive all at once. This can happen on system when
  standard output redirected to file is buffered.

### Bug Fixes

- Package failed to load on R (\< 4.0.0). This was due to a regression
  introduced in **progressr** 0.16.0 (2025-09-10).

- When using `handlers(global = TRUE)`, interrupted (e.g. Ctrl-C)
  progress could produce a noisy warning on spurious “received a
  progression ‘update’ request …” That is now muffled.

## Version 1.0.0

CRAN release: 2026-07-04

### Significant Changes

- Changed the package license to permissive Apache License (\>= 2).

### New Features

- Add
  [`handler_tutorial()`](https://progressr.futureverse.org/reference/handler_tutorial.md)
  useful for benchmarking and illustrating sequential and parallel
  processing, e.g. `handlers("tutorial")` and
  `handlers("tutorial", "newline")`.

- [`handler_cli()`](https://progressr.futureverse.org/reference/handler_cli.md)
  gained argument `type` to choose from a predefined set of
  [`cli::cli_progress_bar()`](https://cli.r-lib.org/reference/cli_progress_bar.html)
  `format` strings.

- [`handler_progress()`](https://progressr.futureverse.org/reference/handler_progress.md)
  gained argument `type` to choose from a predefined set of
  [`progress::progress_bar()`](http://r-lib.github.io/progress/reference/progress_bar.md)
  `format` strings.

- Renamed
  [`slow_sum()`](https://progressr.futureverse.org/reference/slow_sum_p.md)
  to
  [`slow_sum_p()`](https://progressr.futureverse.org/reference/slow_sum_p.md)
  and added
  [`slow_sqrt_p()`](https://progressr.futureverse.org/reference/slow_sum_p.md).
  Added new basic
  [`slow_sum()`](https://progressr.futureverse.org/reference/slow_sum_p.md)
  and
  [`slow_sqrt()`](https://progressr.futureverse.org/reference/slow_sum_p.md).

## Version 0.19.0

CRAN release: 2026-03-31

### New Features

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  gained support for specifying both progression handlers and enabling
  the global progression handler in one call,
  e.g. `handlers("beepr", "cli", global = TRUE)`.

### Performance

- [`handler_cli()`](https://progressr.futureverse.org/reference/handler_cli.md)
  no longer forces a display update after every tick, instead relying on
  **cli** itself to decide how often to refresh the display. This
  results in much better performance.

### Bug Fixes

- Buffering and flushing of standard output (stdout) would cause a
  progress bar in the terminal to overwrite flush output that did not
  include a newline. Although it was technically flushed, it would be
  invisible in the terminal. Now buffered stdout is only flushed up
  until the last newline, keeping the remaining output buffered until it
  is safe to flush.

### Deprecated and Defunct

- Remove `progress()`, which has been defunct since **progressr** 0.10.0
  (2021-12-18).

## Version 0.18.0

CRAN release: 2025-11-06

### New Features

- Add [`length()`](https://rdrr.io/r/base/length.html) for `progressor`
  objects, which enables using
  [`seq_along()`](https://rdrr.io/r/base/seq.html) and
  [`seq()`](https://rdrr.io/r/base/seq.html) on progressors.

### Beta Features

- Add experimental support for `progressor(..., finalize = TRUE)`, which
  will cause the progressor to signal a progression ‘shutdown’ condition
  when the progressor is garbage collected. This can serve as a backstop
  in yet-to-be-observed cases where a progressor did not shut down
  properly leaving for instance active sinks behind. For now,
  `finalize = FALSE` is the default.

### Bug Fixes

- It was not possible to create more than one progressor in a
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  call, resulting in additional progressors being ignored. Also,
  warnings on “with_progress() received a progression ‘initiate’
  request” were produced with **progressr** 0.17.0 (2025-10-15).

## Version 0.17.0

CRAN release: 2025-10-15

### New Features

- Now also
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  warns about receiving progress updates after the progressor has
  finished. Previously, only the global ‘progression’ handler would do
  this.

### Bug Fixes

- Using
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  together with `handlers(global = TRUE)` would produce a warning on
  “Received a progression ‘update’ request (…) but is not listening to
  this progressor”.

- Shiny apps running as background jobs in RStudio could fail with an
  error “object ‘RStudio.Version’ of mode ‘function’ was not found”.
  This error occurred sporadically.

## Version 0.16.0

CRAN release: 2025-09-19

### New Features

- Add
  [`handler_slowdown()`](https://progressr.futureverse.org/reference/handler_slowdown.md)
  for slowing down a full progress run a certain amount of time (in
  seconds).

### Workarounds

- RStudio v2025.05.0 introduced new default handlers for messages and
  warnings for the RStudio Console, which came with a bug causing
  console output to stop working in some cases. This bug was fixed in
  RStudio v2025.05.1. If you run v2025.05.0, **progressr** implements a
  workaround.

### Documentation

- Replace the long, single introductory vignette with eight separate
  vignettes.

### Bug Fixes

- Package failed to load in the Positron environment due to an “object
  ‘RStudio.Version’ of mode ‘function’ was not found” error.

- In Positron, messages produced while progress is reported were
  prepended by a newline to standard output, even when there is no
  stdout buffered. This is due to a bug in Positron, which this version
  of the package works around.

## Version 0.15.1

CRAN release: 2024-11-22

### Bug Fixes

- Renamed
  [`handler_rpushbullet()`](https://progressr.futureverse.org/reference/handler_rpushbullet.md)
  argument `device` to `devices`.

- Fixed thinko bug in `example("handler_ntfy")`.

## Version 0.15.0

CRAN release: 2024-10-29

### New Features

- Add
  [`handler_ntfy()`](https://progressr.futureverse.org/reference/handler_ntfy.md)
  for reporting on progress via the Ntfy.sh Messaging Service using the
  **ntfy** package.

### Bug Fixes

- [`withProgressShiny()`](https://progressr.futureverse.org/reference/withProgressShiny.md)
  could produce an \`if (config\$max_steps ==

  0\) : … argument is of length zero\` error.

- `handlers(new_handlers)` would return `NULL`, instead of
  [`list()`](https://rdrr.io/r/base/list.html), if there were no prior
  handlers set.

- `handler_cli(..., format_done = "...", clear = TRUE)` would not render
  the `format_done` message, if set.

## Version 0.14.0

CRAN release: 2023-08-10

### New Features

- Progress reporting may be terminated by an interrupt (e.g. user
  presses Ctrl-C, or the process is interrupted externally), or a
  run-time error. When this happens, the most recent progress update is
  preserved (e.g. a progress bar in the terminal remains), and an
  informative message is displayed (if the progress handler supported
  it). In previous versions, the preservation of the progress and the
  output of the message happened only for interrupts. In this version,
  this happens also for errors.

### Miscellaneous

- The `progressr.options` help page is now listed in the help index.

### Bug Fixes

- The ‘cli’, ‘pbcol’, ‘pbmclapply’, ‘progress’, and ‘txtprogressbar’
  handlers did not redraw the progress bar if there was an interrupt,
  which made it a hit or miss whether it was displayed after the
  interruption.

## Version 0.13.0

CRAN release: 2023-01-10

### Significant Changes

- Now the ‘shiny’ and ‘filesize’ handlers are enabled by default.
  Previously, they were only enabled in interactive mode, but as these
  are frequently used also in non-interactive mode, it’s less confusing
  if they’re always enabled, e.g. Shiny applications are often run via a
  Shiny servers. These handlers can be disabled by setting R option
  `progressr.enable` to FALSE.

- Option `progressr.intrusiveness.auditory` has been renamed to
  `progressr.intrusiveness.audio`.

### New Features

- Add
  [`handler_rpushbullet()`](https://progressr.futureverse.org/reference/handler_rpushbullet.md)
  for reporting on progress via the Pushbullet Messaging Service using
  the **RPushbullet** package.

- Now also ‘beepr’, ‘debug’, ‘filesize’, ‘notifier’, ‘rpushbullet’,
  ‘shiny’, ‘tkprogressbar’, and ‘winprogressbar’ handlers report on
  interrupts.

- Now progress updates of type “finish” supports also updating the
  progress state, e.g. you can do `p(amount = 1.0, type = "finish")`
  whereas previously you had to do `p(amount = 1.0)` and then
  `p(type = "finish")` resulting in two progress conditions being
  signaled.

### Bug Fixes

- When using multiple progression handlers, it would only be first one
  that was updated as the progressor completed, whereas any following
  ones would not receive that last update.

- The ‘cli’ handler would output a newline when completed.

- The ‘cli’ handler did not handle zero-length progressors resulting in
  `Error in rep(chr_complete, complete_len) : invalid 'times' argument`
  when the progressor completed.

- The ‘cli’ handler did not work when the **cli** package was configured
  to report on progress via **progressr**, i.e. when setting
  `options(cli.progress_handlers = "progressr")`.

## Version 0.12.0

CRAN release: 2022-12-13

### Significant Changes

- Now
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  and
  [`without_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  disable the global progress handler temporarily while running to avoid
  progress updates being handled twice. Previously, it was, technically,
  possible to have two different progress handlers intertwined.

### New Features

- Add
  [`handler_cli()`](https://progressr.futureverse.org/reference/handler_cli.md)
  for rendering progress updates via the **cli** package and its
  [`cli::cli_progress_bar()`](https://cli.r-lib.org/reference/cli_progress_bar.html).

- Now
  [`handler_progress()`](https://progressr.futureverse.org/reference/handler_progress.md)
  creates a **progress** progress bar that is always rendered by forcing
  `progress::progress_bar$new(..., force = TRUE)`.

- [`handler_txtprogressbar()`](https://progressr.futureverse.org/reference/handler_txtprogressbar.md)
  gained support for ANSI-colored `char` ASCII and Unicode symbols.

### Miscellaneous

- Now
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  asserts that the number of active “output” sinks is the same on exit
  as on enter, and that the last one closed is the one that was created.
  If not, an informative error message is produced.

- Now all progress handlers assert that the number of active “output”
  sinks is the same on exit as on enter.

- Code that relied on the superseded **crayon** package has now been
  updated to use the **cli** package.

### Bug Fixes

- Using
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  while the global progress handler was enabled could result in errors
  for the **cli** handler, and possibly for other progression handlers
  developed in the future. Because of this,
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  and
  [`without_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  now disables the global progress handler temporarily while running.

- The `pbmclapply()` handler went from 0 to 100% in one step, because we
  forgot to set the maximum value.

## Version 0.11.0

CRAN release: 2022-09-02

### New Features

- When using a ‘winprogressbar’ or a ‘tkprogressbar’ handler,
  progression messages updates the `label` component of the progress
  panel. Now, it is also possible to update the `title` component based
  on progression messages. How the `title` and `label` components are
  updated and from what type of progression message is configured via
  the new `inputs` argument. For example,
  `inputs = list(title = "sticky_message", label = "message")` causes
  progression messages to update the `label` component and sticky ones
  to update both. For backward compatible reasons, the default is
  `inputs = list(title = NULL, label = "message")`.

- Now the demo function
  [`slow_sum()`](https://progressr.futureverse.org/reference/slow_sum_p.md)
  also outputs “sticky” messages.

### Miscellaneous

- Avoid nested `<em>` tags in HTML-generated help pages.

## Version 0.10.1

CRAN release: 2022-06-03

### New Features

- Now **plyr** (\>= 1.8.7) supports **progressr** also for parallel
  processing,
  e.g. `y <- plyr::llply(X, slow_sum, .parallel = TRUE, .progress = "progressr")`.

### Bug Fixes

- The ‘plyr’ progress plugin stopped working with **progressr** 0.8.0.

- Warnings on stray `progression` conditions could appear with an empty
  message.

## Version 0.10.0

CRAN release: 2021-12-19

### Significant Changes

- Now interrupts are detected, which triggers the progress handlers to
  terminate nicely, e.g. a progress bar in the terminal will stay as-is
  instead of being cleared.

### Bug Fixes

- A progressor that signaled progress beyond 100% prevented any further
  progressors in the same environment reporting on progress.

- It was not possible to reuse handlers of type ‘progress’ more than
  once, because they did not fully reset themselves when finished.

- The ‘pbcol’ progression handler did not respect `clean = FALSE`.

### Deprecated and Defunct

- Function `progress()` is defunct in order to re-use it for other
  purpose. It is unlikely that anyone really used this function, but if
  you did, then use `cond <- progression()` to create a `progression`
  condition and then use
  `withRestart(signalCondition(cond), muffleProgression = function(p) NULL)`
  to signal it.

## Version 0.9.0

CRAN release: 2021-09-24

### Performance

- The progressor function created by
  [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  no longer inherits objects from the calling environment, which would,
  for instance, result in those objects to be exported to parallel
  workers together with the progressor function, which in turn would
  come with large time and memory costs.

- [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  no longer records the call stack for progressions by default, because
  that significantly increases the size of these condition objects,
  e.g. instead of being 5 kB it may be 500 kB. If a large number of
  progress updates are signaled and collected, as done, for instance, by
  futures, then the memory consumption on the collecting end could
  become very large. The large sizes would also have a negative impact
  on the performance in parallelization with futures because of the
  extra overhead of transferring these extra large conditions from the
  parallel workers back to the main R session. These issues has been
  there since **progressr** 0.7.0 (December 2020). To revert to the
  previous behavior, use `progressor(..., trace = TRUE)`.

### New Features

- [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  gained argument `trace` to control whether or not the call stack
  should be recorded in each `progression` condition.

- Now [`print()`](https://rdrr.io/r/base/print.html) for `progressor`
  functions and `progression` conditions reports also on the size of the
  object, i.e. the number of bytes it requires when serialized, for
  instance, to and from a parallel worker.

### Bug Fixes

- Registered progression handlers would report on progress also when in
  a *forked* parallel child process, e.g. when using
  [`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html).
  This would give a false impression that **progressr** updates would
  work when using
  [`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html),
  which is not true. Note however, that it does indeed work when using
  the future ‘multicore’ backend, which uses forks.

## Version 0.8.0

CRAN release: 2021-06-10

### Significant Changes

- Creating a new
  [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  will now automatically finish an existing progressor, if one was
  previously created in the same environment. The previous behavior was
  to give an error (see below bug fix).

- `R_PROGRESSR_*` environment variables are now only read when the
  **progressr** package is loaded, where they set the corresponding
  `progressr.*` option. Previously, some of these environment variables
  were queried by different functions as a fallback to when an option
  was not set. By only parsing them when the package is loaded, it
  decreases the overhead in functions, and it clarifies that options can
  be changed at runtime whereas environment variables should only be set
  at startup.

- When using
  [`withProgressShiny()`](https://progressr.futureverse.org/reference/withProgressShiny.md),
  progression messages now update the `detail` component of the Shiny
  progress panel. Previously, it updated the `message` component. This
  can be configured via new `inputs` argument.

### New Features

- [`withProgressShiny()`](https://progressr.futureverse.org/reference/withProgressShiny.md)
  gained argument `inputs`, which can be used to control whether or not
  Shiny progress components `message` and `detail` should be updated
  based on the progression message, e.g.
  `inputs = list(message = "sticky_message", detail = "message")` will
  cause progression messages to update the `detail` component and sticky
  ones to update both.

- Now supporting zero-length progressors,
  e.g. `p <- progressor(along = x)` where `length(x) == 0`.

- Add `handlers("rstudio")` to report on progress in the RStudio Console
  via the RStudio Job interface.

### Beta Features

- As an alternative to specifying the relative amount of progress, say,
  `p(amount = 2)`, it is now possible to also specify the absolute
  amount of progress made this far, e.g. `p(step = 42)`. Argument
  `amount` has no effect when argument `step` is specified. WARNING:
  Argument `step` should only be used when in full control of the order
  when this `progression` condition is signaled. For example, it must
  not be signaled as one of many parallel progress updates signaled
  concurrently, because we cannot guarantee the order these progressions
  arrive.

### Bug Fixes

- In **progressr** 0.7.0, any attempt to use more than one progressor
  inside a function or a [`local()`](https://rdrr.io/r/base/eval.html)
  call would result in: “Error in assign(”…progressor”, value = fcn,
  envir = envir) : cannot change value of locked binding for
  …progressor.”

### Deprecated and Defunct

- Function `progress()` is deprecated in order to re-use it for other
  purpose. It is unlikely that anyone really used this function, but if
  you did, then use `cond <- progression()` to create a `progression`
  condition and then use
  `withRestart(signalCondition(cond), muffleProgression = function(p) NULL)`
  to signal it.

## Version 0.7.0

CRAN release: 2020-12-11

### Significant Changes

- The user can now use `handlers(global = TRUE)` to enable progress
  reports everywhere without having to use
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md).
  This only works in R (\>= 4.0.0) because it requires global calling
  handlers.

- [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  now reports on progress from multiple consecutive progressors,
  e.g. `with_progress({ a <- slow_sum(1:3); b <- slow_sum(1:3) })`.

- A progressor must not be created in the global environment unless
  wrapped in
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  or
  [`without_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  call. Ideally, a progressor is created within a function or a
  [`local()`](https://rdrr.io/r/base/eval.html) environment.

- Package now requires R (\>= 3.5.0) in order to protect against
  interrupts.

### New Features

- [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  gained argument `enable` to control whether or not the progressor
  signals `progression` conditions. It defaults to option
  `progressr.enable` so that progress updates can be disabled globally.
  The `enable` argument makes it easy for package developers who already
  provide a `progress = TRUE/FALSE` argument in their functions to
  migrate to the **progressr** package without having to change their
  existing API, e.g. the setup becomes
  `p <- progressor(along = x, enabled = progress)`. The
  [`p()`](https://rstudio.github.io/htmltools/reference/builder.html)
  function created by `p <- progressor(..., enable = FALSE)` is an empty
  function with near-zero overhead.

- Now
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  and
  [`without_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  returns the value of the evaluated expression.

- The progression message can now be created dynamically based on the
  information in the `progression` condition. Specifically, if `message`
  is a function, then that function will called with the `progression`
  condition as the first argument. This function should return a
  character string. Importantly, it is only when the progression handler
  receives the progression update and calls `conditionMessage(p)` on it
  that this function is called.

- [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  gained argument `message` to set the default message of all
  progression updates, unless otherwise specified.

- [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  gained argument `on_exit = TRUE`.

- Now the `progress` handler shows also a spinner by default.

- Add the ‘pbcol’ handler, which renders the progress as a colored
  progress bar in the terminal with any messages written in the front.

- Progression handlers now return invisibly whether or not they are
  finished.

### Bug Fixes

- Zero-amount progress updates never reached the progress handlers.

- Argument `enable` for
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  had no effect.

## Version 0.6.0

CRAN release: 2020-05-19

### Significant Changes

- Now
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  makes sure that any output produced while reporting on progress will
  not interfere with the progress output and vice versa, which otherwise
  is a common problem with progress frameworks that output to the
  terminal, e.g. progress-bar output is interweaved with printed
  objects. In contrast, when using **progressr** we can use
  [`message()`](https://rdrr.io/r/base/message.html) and
  [`print()`](https://rdrr.io/r/base/print.html) as usual regardless of
  progress being reported or not.

### New Features

- Signaling `progress(msg, class = "sticky")` will cause the message to
  be sticky, e.g. for progress bars outputting to the terminal, the
  message will be “pushed” above the progress bar.

- [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  gained argument `delay_terminal` whose default will be automatically
  inferred from inspecting the currently set handlers and whether they
  output to the terminal or not.

- Arguments `delay_stdout` and `delay_conditions` for
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  is now agile to the effective value of the `delay_terminal` argument.

- Now handler_nnn() functions pass additional arguments in `...` to the
  underlying progress-handler backend,
  e.g. `handler_progress(width = 40L)` will set up
  `progress::progress_bar$new(width = 40L)`.

- Add environment variables `R_PROGRESSR_CLEAR`, `R_PROGRESSR_ENABLE`,
  `R_PROGRESSR_ENABLE_AFTER`, `R_PROGRESSR_TIMES`, and
  `R_PROGRESSR_INTERVAL` for controlling the default value of the
  corresponding `progressr.*` options.

### Bug Fixes

- Limiting the frequency of progress reporting via handler arguments
  `times`, `interval` or `intrusiveness` did not work and was
  effectively ignored.

- The `progress` handler, which uses
  [`progress::progress_bar()`](http://r-lib.github.io/progress/reference/progress_bar.md),
  did not support colorization of the `format` string when done by the
  `crayon` package.

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  did not return invisible (as documented).

- Argument `target` was ignored for all handler functions.

- Argument `interval` was ignored for
  [`handler_debug()`](https://progressr.futureverse.org/reference/handler_debug.md).

- The class of `handler_<nnn>()` functions were all
  `reset_progression_handler` rather than `<nnn>_progression_handler`.
  The same bug caused the reported `name` field to be `"reset"` rather
  than `"<nnn>"`.

## Version 0.5.0

CRAN release: 2020-04-17

### New Features

- Add ‘void’ progression handler.

### Bug Fixes

- Only the last of multiple progression handlers registered was used.

## Version 0.4.0

CRAN release: 2020-01-23

### Significant Changes

- All progression handler functions have been renamed from
  `<name>_handler()` to `handler_<name>()` to make it easier to use
  autocompletion on them.

## Version 0.3.0

### New Features

- [`progressor()`](https://progressr.futureverse.org/reference/progressor.md)
  gained arguments `offset` and `scale`, and `transform`.

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  gained argument `append` to make it easier to append handlers.

### Bug Fixes

- A `progression` condition with `amount = 0` would not update the
  message.

## Version 0.2.1

### Bug Fixes

- `winprogressbar_handler()` would produce error “invalid ‘Label’
  argument”.

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  did not return a list if the ‘default’ handler was returned.

## Version 0.2.0

### Significant Changes

- Renamed `withProgress2()` to
  [`withProgressShiny()`](https://progressr.futureverse.org/reference/withProgressShiny.md).

### New Features

- [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  gained argument `default` specifying a progression handler to be
  returned if none is set.

## Version 0.1.5

### New Features

- Add `withProgress2()`, which is a plug-in backward compatibility
  replacement for
  [`shiny::withProgress()`](https://rdrr.io/pkg/shiny/man/withProgress.html)
  wrapped in
  [`progressr::with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  where the the “shiny” progression handler is by default added to the
  list of progression handlers used.

- Add `demo("mandelbrot", package = "progressr")`.

### Bug Fixes

- Package could set `.Random.seed` to NULL, instead of removing it,
  which in turn would produce a warning on “‘.Random.seed’ is not an
  integer vector but of type ‘NULL’, so ignored” when the next random
  number was generated.

## Version 0.1.4

### New Features

- Add support for `progressor(along = ...)`.

## Version 0.1.3

### New Features

- Now it is possible to send “I’m still here” progression updates by
  setting the progress step to zero, e.g. `progress(amount = 0)`. This
  type of information can for instance be used to update a progress bar
  spinner.

- Add utility function
  [`handlers()`](https://progressr.futureverse.org/reference/handlers.md)
  for controlling option `progressr.handlers`.

- Progression handlers’ internal state now has a sticky `message` field,
  which holds the most recent, non-empty progression `message` received.

## Version 0.1.2

### New Features

- [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  gained arguments `enable` and `interval` as an alternative to setting
  corresponding options `progressr.*`.

- Now option `progressr.interval` defaults to 0.0 (was 0.5 seconds).

- Added print() for `progression_handler` objects.

### Bug Fixes

- `with_progress(..., delay_conditions = "condition")`, introduced in
  **progressr** 0.1.0, would also capture conditions produced by
  progression handlers,
  e.g. [`progress::progress_bar()`](http://r-lib.github.io/progress/reference/progress_bar.md)
  output would not be displayed until the very end.

## Version 0.1.1

### New Features

- [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  now captures standard output and conditions and relay them at then
  end. This is done in order to avoid interweaving such output with the
  output produced by the progression handlers. This behavior can be
  controlled by arguments `delay_stdout` and `delay_condition`.

## Version 0.1.0

### New Features

- Now a `progression` condition is identified from the R session UUID,
  the progressor UUID, the incremental progression index, and the
  progression timestamp.

### Bug Fixes

- A progressor object that was exported to the same external R process
  multiple times would produce `progression` conditions that was
  non-distinguishable from those previously exported. Adding a timestamp
  to the `progression` condition makes them distinguishable.

## Version 0.0.6

### New Features

- Add [`print()`](https://rdrr.io/r/base/print.html) for `progression`
  conditions and `progressor` functions.

- Now the progressors record more details on the session information.
  This information is passed along with all `progression` conditions as
  part of the internal owner information.

## Version 0.0.5

### New Features

- Add filesize_handler progression handler.

- Add support for `times = 1L` for progression handlers which when used
  will cause the progression to only be presented upon completion (=
  last step).

- The `shutdown` control_progression signaled by
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md)
  on exit now contains the `status` of the evaluation. If the evaluation
  was successful, then `status = "ok"`, otherwise `"incomplete"`.
  Examples of incomplete evaluations are errors and interrupts.

## Version 0.0.4

### New Features

- Add
  [`utils::winProgressBar()`](https://rdrr.io/r/utils/winProgressBar.html)
  progression handler for MS Windows.

- Add support for silent sounds for
  [`beepr::beep()`](https://rdrr.io/pkg/beepr/man/beep.html).

- Add option `progressr.enable`, which defaults to
  [`interactive()`](https://rdrr.io/r/base/interactive.html).

### Software Quality

- TESTS: Increased package test coverage of progression handlers by
  running all code except the last step that calls the backend, which
  may not be installed or supported on the current platform,
  e.g. **tcltk**, **beepr**, and **notifier**.

### Bug Fixes

- Precreated progression handlers could only be used once.

- `with_progress(..., cleanup = TRUE)` requires a `withRestart()` such
  that also “shutdown” progressions can be muffled.

## Version 0.0.3

### New Features

- Add argument `enable_after` for progression handlers.

- Now `with_progress(..., cleanup = TRUE)` will signal a generic
  “shutdown” progression at the end that will trigger all progression
  handlers to finish up regardless of whether all steps have been taken
  or not.

- Now progressions originating from an unknown source are ignored.

- The default output format of the
  [`progress::progress_bar()`](http://r-lib.github.io/progress/reference/progress_bar.md)
  progression handler is now `":percent :bar :message"`.

- The
  [`tcltk::tkProgressBar()`](https://rdrr.io/r/tcltk/tkProgressBar.html)
  progression handler now displays the progression message.

- Now the `progression` condition itself is passed to the progression
  reporter functions.

- Add ‘debug_handler’ for prototyping and debugging purposes.

- Add ‘newline_handler’ to add newlines between output of multiple
  handlers.

- Argument `intrusiveness` may now be zero. Previously it had to be a
  strictly positive value.

- Add
  [`without_progress()`](https://progressr.futureverse.org/reference/with_progress.md) -
  which causes all `progression` conditions to be muffled and ignored.

### Bug Fixes

- Progressor functions could produce `progression` conditions that had
  the same identifiers and therefore would be considered duplicates such
  that progression handlers would ignore them.

- It was an error if a progression took a step big enough to skip more
  than the next milestone.

- Progression handlers now keep the internal `step` field within \[0,
  max_steps\] in case of a too big progression step is taken.

- Progression updates received after progression handler is finished
  would keep increasing the internal step field.

## Version 0.0.2

### Significant Changes

- Renamed restart `consume_progression` to `muffleProgression` to align
  with restarts `muffleMessage` and `muffleWarning` in base R.

### New Features

- Add a plyr-compatible “progress bar” named
  [`progress_progressr()`](https://progressr.futureverse.org/reference/progress_progressr.md).

- Add option `progressr.clear`.

- Visual progression handler will now always render the complete update
  state when `clear` is FALSE.

- Now progression handlers ignore a re-signaled `progression` condition
  if it has already been processed previously.

- Now each `progression` condition holds unique identifiers for the R
  session and for the progressor that produced the condition. It also
  contains an unique index per progressor that is incremented whenever a
  new `progression` condition is created.

## Version 0.0.1

### Significant Changes

- First decent prototype of this package and the idea behind it.

- Make `auto_done = TRUE` the default.

## Version 0.0.0-9004

### New Features

- Add argument `auto_done` to automatically have progress updates also
  signal “done” as soon as the last step has been reached.

- Made `amount` the first argument of progressors to avoid having to
  specify it by name if progressing with an amount other than the
  default `amount = 1.0`.

- Add argument `clear` to control whether progress reporter should clear
  its output upon completion. The default is to do this, where
  supported.

- Add progress update handler based on
  [`pbmcapply::progressBar()`](https://rdrr.io/pkg/pbmcapply/man/progressBar.html).

- Each achieved step is now timestamped.

- Add option `progressr.debug`.

## Version 0.0.0-9003

### New Features

- Add `intrusiveness` parameter that specifies how intrusive/disruptive
  a certain progress reporter is. For instance, an auditory reporter is
  relatively more disruptive than a visual progress bar part of the
  status bar.

- Simplified the API for creating new types of progress reporters.

## Version 0.0.0-9002

### New Features

- Add
  [`progressor()`](https://progressr.futureverse.org/reference/progressor.md).

- Add
  [`progress_aggregator()`](https://progressr.futureverse.org/reference/progress_aggregator.md).

## Version 0.0.0-9001

### New Features

- Add progress update handlers based on
  [`utils::txtProgressBar()`](https://rdrr.io/r/utils/txtProgressBar.html),
  [`tcltk::tkProgressBar()`](https://rdrr.io/r/tcltk/tkProgressBar.html),
  `cat("\a")`,
  [`progress::progress_bar()`](http://r-lib.github.io/progress/reference/progress_bar.md),
  [`beepr::beep()`](https://rdrr.io/pkg/beepr/man/beep.html), and
  `notifier::notify()`.

- Add
  [`with_progress()`](https://progressr.futureverse.org/reference/with_progress.md).

- Add options `progressr.handlers` for settings default progress
  handlers.

- Add `progressr.times` for controlling the number of times progress
  updates are rendered.

- Add `progressr.interval` for controlling the minimum number of seconds
  that needs to elapse before reporting on the next update.

## Version 0.0.0-9000

### New Features

- Add `progress()` to create and signal `progression` condition.

- Add
  [`progression()`](https://progressr.futureverse.org/reference/progression.md)
  to create `progression` condition.
