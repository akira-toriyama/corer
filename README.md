# corer

> Pick the fields you need out of one JSON document. A corer is the kitchen tool that takes the core out of an apple.

**Status: a skeleton.** corer cannot read any expression yet. It prints its help and its version, and answers everything
else with an error. How an expression is written is not decided.

## What corer is for

corer takes one JSON document on standard input and gives back only the fields that you ask for.
[quern](https://github.com/akira-toriyama/quern) reads JSON too, with SQL. To choose between them, ask whether what you
want is a question to a table:

| What you want | Tool |
|---|---|
| The open pull requests, newest first: rows of a table, filtered and sorted | quern |
| The version and the license in a `package.json`: some fields of one document | corer |

corer is to be able to change a document, and to search one whose shape you do not know, but its design is not centred on
them.

Two things count most in the design:

- **Claude Code finds it easy to use.** It is the main user.
- **An error says what to do next.** It is one line of JSON on stderr, in the same form as an error of quern.

## The contract is `corer --help`

It lists what the build you have can do, the form of an error, and the exit codes.

## Development

```sh
sh scripts/check.sh                      # build / vet / gofmt / test -race / lint / smoke
git config core.hooksPath scripts/hooks  # once per clone: commit-msg runs `glyph lint --stdin`
glyph lint --range origin/main..HEAD     # before pushing: the check CI runs
```

Commits follow the fleet
[commit convention](https://github.com/akira-toriyama/.github/blob/main/CONTRIBUTING.md);
this repository's `glyph.toml` is its machine-readable form.

## License

[MIT](LICENSE)
