// Command corer picks the fields you need out of one JSON document on standard
// input.
//
// All logic lives in internal/{cli,version}; main only maps the CLI's resolved
// exit code to the process.
package main

import (
	"os"

	"github.com/akira-toriyama/corer/internal/cli"
)

func main() {
	os.Exit(cli.Execute())
}
