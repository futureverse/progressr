# Progression Handler: Progress Reported as Spacer Lines in the Terminal

A progression handler that prints horizontal spacer lines with a
timestamp and elapsed time in the terminal, inspired by the `spacer` CLI
tool. A spacer line is printed when progression starts, when it finishes
or is interrupted, and whenever a progression update arrives after at
least `after` seconds since the previous progression event.

## Usage

``` r
handler_spacer(
  after = 1,
  symbol = NULL,
  width = getOption("width", 80L),
  padding = 0L,
  file = stderr(),
  interval = 5,
  intrusiveness = getOption("progressr.intrusiveness.debug", 0),
  target = "terminal",
  ...
)
```

## Arguments

- after:

  (numeric) Minimum number of seconds since the previous progression
  event before printing a spacer line on an update. If `0`, a spacer
  line is printed on every update.

- symbol:

  (character string) The character symbol used to draw the horizontal
  spacer line. The default is `"\\u2501"` (heavy horizontal box drawing
  character) when the current locale supports UTF-8, otherwise `"-"`.

- width:

  (numeric) Total character width of the spacer line.

- padding:

  (integer) Number of blank lines to print before and after each spacer
  line.

- file:

  (connection) A
  [base::connection](https://rdrr.io/r/base/connections.html) to where
  output should be sent.

- interval:

  (numeric) The minimum time (in seconds) between successive progression
  updates from this handler.

- intrusiveness:

  (numeric) A non-negative scalar on how intrusive (disruptive) the
  reporter to the user.

- target:

  (character vector) Specifies where progression updates are rendered.

- ...:

  Additional arguments passed to
  [`make_progression_handler()`](https://progressr.futureverse.org/reference/make_progression_handler.md).

## Value

A function of class `progression_handler` that takes a
[progression](https://progressr.futureverse.org/reference/progression.md)
condition as its first and only argument.

## Details

Because R is single-threaded and progression handlers are only invoked
synchronously when a
[progression](https://progressr.futureverse.org/reference/progression.md)
condition is signaled, this handler prints a spacer line when the next
progression event arrives after a pause of at least `after` seconds,
rather than asynchronously during the pause. Zero-amount ("I'm alive")
progression updates are ignored.

Since each spacer is printed as a complete line without carriage-return
overwriting, this handler works well in non-interactive batch logs and
alongside other console output.

## Appearance

An example of how this progress handler renders with `-` as the symbol.

## References

- `spacer` CLI tool: <https://github.com/samwho/spacer>

## Examples

``` r
handlers("spacer")
with_progress({ y <- slow_sum_p(1:10) })
#> M: Added value 1
#> M: Added value 2
#> M: Added value 3
#> M: Added value 4
#> M: Added value 5
#> M: Added value 6
#> M: Added value 7
#> M: Added value 8
#> M: Added value 9
#> M: Added value 10
print(y)
#> [1] 55
```
