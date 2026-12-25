# corer

> A planned CLI to pick the fields you need out of one JSON document. A corer is the kitchen tool that takes the core
> out of an apple.

**Status: not built, and archived.** On 2026-12-26 it was decided that corer will not be built, and the repository was
archived. What is here is only a skeleton: it prints its help and its version, and answers everything else with an
error. To pick fields out of one JSON document, use [`jq`](https://github.com/jqlang/jq). To ask a question of a table,
use [quern](https://github.com/akira-toriyama/quern).

## Why it is not built

- **It would not make Claude better.** With plain JavaScript, or with `fx` (an existing JSON tool that runs JavaScript
  expressions on `goja`), Claude was no more correct than with `jq`, and spent no less effort.
- **Friendlier errors had little to fix.** Errors were about 1% of past `jq` calls.
- **Built on JavaScript, it would be `fx` again.** The expressions would be the same. Only the manners could differ:
  reading any number of files, a way to pass values in, stopping at once on a missing file, `jq`'s order of arguments.
  None of them showed up in Claude's correctness.
- **One reason was left: a tool of one's own, to keep fixing.** With `jq` and `fx` already there, that alone is not
  enough.

## What was measured

Three rounds of tests, on 2026-12-25. Claude wrote every expression.

| Test | What was counted | Result |
|---|---|---|
| Prototype | Runs where a prototype that reads `jq`'s expressions and stops at a missing key did better than `jq` (15 tasks × Opus 5.6 and Sonnet 5.6: 30 runs a tool) | None. It stopped 18 times, each time on a key that may rightly be absent. Mistyped keys: none |
| Prototype | Effort, prototype against `jq` | 113 against 92 Bash calls; 64,776 against 56,811 tokens written |
| Prototype | Right `jq` commands that stopped at a missing key when run on the prototype | 57 of 241 (24%) |
| Five ways | Answers that Opus and Sonnet got right the first time, across `jq` (with and without an explanation), plain JavaScript, JavaScript with `es-toolkit`, JavaScript with small extensions, and Python | All 2,088. Correctness was at its ceiling, so no difference could show |
| Five ways | Comparisons that crossed the line for "better than `jq`", set before measuring | 0 of 40 |
| Five ways | Tokens written in short tasks, plain JavaScript against `jq` | 11% more (95% interval: 6% to 17%) |
| Review | Right the first time, short / long expressions (Opus 5.5 and Sonnet 5.5, 144 answers each) | `jq` 144 / 144, JavaScript 144 / 143, `fx` 144 / 142 |
| Review | Length of an expression against `jq`'s, short / long | JavaScript 9% / 17% longer, `fx` 20% / 28% longer |
| Review | Past calls that ended in a `jq` error | 1.1% (184 of 17,074, a lower bound) |
| Review | A rule that stops only the most common of those errors, a named key read on an array (69 times) | It stopped 4 of 521 right answers and caught nothing |

In JavaScript, that most common mistake gives `undefined` and exits 0: a failure that `jq` stops would pass in silence.

**The strongest case for building it anyway**: it would be cheap. A trial wrapper that runs JavaScript on `goja` was 70
lines, and 516 of the 521 right JavaScript answers ran on it unchanged. `gojq`, the Go implementation of `jq`
(v0.12.16), is 9,929 lines without its tests. With so little to lose, wanting a tool to keep fixing could be reason
enough. The decision was still not to build it.

## If it is ever rebuilt

The review's advice, as a place to start, not a decided design:

- Start from plain JavaScript. `es-toolkit`, a leading `.`, and the `x => …` form can come later without breaking
  expressions that work now.
- Decide these seven first, because each is hard to change later without breaking commands that work:
  1. **Output**: a string without quotes, anything else as JSON. `-c` prints one line. No result prints `undefined`.
  2. **Arguments** in `jq`'s order: the expression, then any number of files. `-s`, `-n`, `--arg name value`. Accept
     `-r` and do nothing with it, so that a `jq` habit does not break a command.
  3. **The document is named `$`.**
  4. **A missing key and a read past `null`** behave as JavaScript does. Add no rule that stops them.
  5. **Integers above `2^53` are not rounded**: read them as `BigInt`. It was the only place where a JavaScript answer
     was silently wrong.
  6. **The order of numeric keys**: decide at the start whether to keep it.
  7. **Engine**: `goja` is the advice, with medium confidence. `quickjs` (`modernc`) makes a smaller binary, 5.6 MB
     against 10.8 MB, but its `localeCompare` sorts differently from Node's.
- Do not follow how `fx` is written. Its `-r` means something else, and its arguments come in the reverse of `jq`'s
  order. That is where the tests stumbled most.

## The full records

They are on a private task board, so these links open only for its owner. The sections above stand without them.

- [The prototype test](https://github.com/akira-toriyama/projects/blob/f7010bf2074235f250626fbd905ffa2f81a3e8ac/.furrow/bodies/t-hdfy.md)
- [The five ways compared, and the review](https://github.com/akira-toriyama/projects/blob/f7010bf2074235f250626fbd905ffa2f81a3e8ac/.furrow/bodies/t-k3pe.md)

## What was planned

corer was to take one JSON document on standard input and give back only the fields asked for. It was to share the
work with quern, which reads JSON with SQL:

| What you want | Tool |
|---|---|
| The open pull requests, newest first: rows of a table, filtered and sorted | quern |
| The version and the license in a `package.json`: some fields of one document | corer; now `jq` |

Two things were to count most: that Claude Code finds it easy to use, and that an error says what to do next, as one
line of JSON on stderr in the same form as an error of quern.

## License

[MIT](LICENSE)
