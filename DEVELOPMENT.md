<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Development

## Prerequisites

- Swift 6.2 or newer. The tests and the documentation need Xcode on a Mac, or
  a swift.org toolchain on Linux: the Command Line Tools have neither XCTest
  nor DocC.
- Python 3.10 or newer and Node.js, for the checks.
- Or the development container in `.devcontainer/`, which has Swift 6.2.

## Commands

`make help` lists every task. `make check` runs what CI runs:

| Target | What it proves |
| :--- | :--- |
| `make hygiene` | The README follows the template, links resolve, versions agree, and no dependency was added |
| `make advisories` | No pinned package has a published advisory |
| `make lint` and `make lint-markdown` | Swift and Markdown style |
| `make coverage` | The tests pass and cover at least 80% of functions and lines |
| `make api` | The public API still accepts code written for the last release |
| `make docs` | Every public symbol is documented and DocC gives no warning |
| `make install-check` | The README's Install and Quick Start build and run in a new package |
| `make fuzz-replay` | Every saved fuzz input passes under AddressSanitizer |
| `make reproducible` | Two clones give the same release archive |

`make demo` renders `.github/demo.gif` from `.github/demo.tape` with
[VHS](https://github.com/charmbracelet/vhs).

## Releases

Work happens on `feat/v<next-version>`; versions move by `0.0.1`. The newest
heading of `CHANGELOG.md` is the version, and `Scripts/check-version.py` fails
when another file disagrees. A signed tag starts `release.yml`, which verifies
the signature against `KEYS.asc` before it builds anything.
