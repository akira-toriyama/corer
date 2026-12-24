# CLAUDE.md — corer

corer は、1 件の JSON から要る項目だけを取り出す CLI（Go）。今あるのは骨組みだけで、式はまだ何も読めない。

## 最初に読む

- task は furrow の board（private の [akira-toriyama/projects](https://github.com/akira-toriyama/projects)）にある。
  GitHub の issue は使わない。
- 決まったことと、その根拠は、epic `e-j0bt` の本文にある。実装の前に読む。式の書き方は検証中（`t-pb56`）で、
  決まるまでは、README にも `--help` にも書かない。
- この repo は public。board の中身（task の本文、過去の session から集めた式）を、ここに写さない。

## 設計で重く見ること

- **Claude Code が使いやすい。** 主な使い手は Claude Code。
- **エラーが親切。** 形は [quern](https://github.com/akira-toriyama/quern) と同じ、stderr の 1 行の JSON。`kind` の
  名前も、意味が同じなら quern のものを使う。
- **できないことを、できるように見せない。** 読めない式には、エラーで答える。
- quern と住み分ける。表への質問として言えるもの（行の絞り込み、並べ替え、件数）は quern、1 件の JSON から項目を
  取り出すことは corer が受け持つ。

## 配置（依存の向き: cmd → cli → version。version は repo の中の何も import しない）

- `cmd/corer/main.go` — `os.Exit(cli.Execute())` だけ。
- `internal/cli` — 引数、stream、エラーの形、exit code の契約。exit code と `kind` は定数で、`corer --help` がその
  定数から出す。
- `internal/version` — build の版（ldflags で注入し、無ければ VCS の stamp）。

層の契約の正本は、各 package の冒頭の doc comment。

## 規約

- 確認は `sh scripts/check.sh`。CI との違いは、その冒頭のコメントにある。binary の確認は `scripts/smoke.sh` に
  足す。`check.sh` と `build.yml` の両方がそれを呼ぶ。
- golangci-lint の版は `build.yml` の `golangci-lint-version` の行だけが持つ。`scripts/lint.sh` がその行を読み、
  同じ版を build して使う。初回は `~/.cache/corer` に書くので、サンドボックスの外で動かす。
- テストは stdlib だけで書く（testify も `t.Parallel()` も使わない）。
- commit の規約は [CONTRIBUTING.md](https://github.com/akira-toriyama/.github/blob/main/CONTRIBUTING.md) と
  `glyph.toml`。push の前に `glyph lint --range origin/main..HEAD` をかける。
- 先頭に `Canonical standard file managed by fleet-sync` とあるファイルは編集しない。hub の `.github` repo が
  上書きする。`build.yml` と `govulncheck.yml` はこの repo のもの。
