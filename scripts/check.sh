#!/bin/sh
# check.sh — the full local verification, runnable with no TTY. It mirrors what
# CI enforces (build.yml and govulncheck.yml). Like CI, it leaves GOTOOLCHAIN
# unset so go honors go.mod's `toolchain` line.
#
# Differences from CI:
#   + gofmt               (CI has no format step)
#   - go-bite             (needs a pull request's base and head)
#   - the other OS        (CI runs Linux and macOS)
#   - govulncheck when it is not installed: it is skipped with a line that
#     says so
# golangci-lint is never skipped: lint.sh builds the version that CI runs.
set -eu
cd "$(dirname "$0")/.."

echo "→ go mod tidy -diff && go mod verify"
go mod tidy -diff
go mod verify

echo "→ go build"
go build ./...

echo "→ go vet"
go vet ./...

echo "→ gofmt"
fmt_out="$(gofmt -l .)"
if [ -n "$fmt_out" ]; then
  printf '%s\n' "$fmt_out"
  echo "gofmt: files need formatting" >&2
  exit 1
fi

echo "→ go test -race"
go test -race ./...

sh scripts/lint.sh

echo "→ build binary for live checks"
go build -o bin/corer ./cmd/corer

if command -v govulncheck >/dev/null 2>&1; then
  echo "→ govulncheck (source and binary)"
  govulncheck ./...
  govulncheck -mode binary bin/corer
else
  echo "→ govulncheck (skipped — not installed; CI runs it)"
fi

sh scripts/smoke.sh bin/corer
echo "✓ all checks passed"
