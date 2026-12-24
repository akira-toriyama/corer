#!/bin/sh
# smoke.sh <binary> — the built binary's CLI contract, asserted on the real
# process. build.yml's extras job and scripts/check.sh both call it, so an
# assertion added here runs in both.
set -eu
BIN="${1:?usage: sh scripts/smoke.sh <binary>}"
case "$BIN" in
  /*) ;;
  *) BIN="$(pwd)/$BIN" ;;
esac

echo "→ smoke: --version / --help"
"$BIN" --version >/dev/null
"$BIN" --help >/dev/null

# rejects <kind> <argument>: the binary exits 2, writes nothing to stdout, and
# writes one line of JSON of that kind to stderr. Each command runs twice, once
# to capture stdout and once to capture stderr, so there is no temporary file.
rejects() {
  rc=0
  out="$("$BIN" "$2" 2>/dev/null </dev/null)" || rc=$?
  if [ "$rc" -ne 2 ]; then
    echo "  expected exit 2 for 'corer $2', got $rc" >&2
    exit 1
  fi
  if [ -n "$out" ]; then
    echo "  'corer $2' wrote to stdout: $out" >&2
    exit 1
  fi
  err="$("$BIN" "$2" 2>&1 >/dev/null </dev/null)" || true
  if [ "$(printf '%s\n' "$err" | wc -l)" -ne 1 ]; then
    echo "  'corer $2' wrote more than one line to stderr: $err" >&2
    exit 1
  fi
  case "$err" in
    '{"error":{"kind":"'"$1"'","retryable":false,"exit":2,'*'}}') ;;
    *)
      echo "  'corer $2' wrote to stderr: $err" >&2
      exit 1
      ;;
  esac
}

echo "→ smoke: an unknown flag exits 2 with a JSON error on stderr"
rejects usage --no-such-flag

echo "→ smoke: an expression exits 2 with a JSON error on stderr"
rejects unsupported-syntax title
