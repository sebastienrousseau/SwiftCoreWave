<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Policies

## Minimum toolchain policy

| Toolchain | Minimum | Tested in CI | Raised by |
| :--- | :--- | :--- | :--- |
| Swift | 6.2 (`swift-tools-version`) | 6.2 and 6.4 on Linux, the current Xcode on macOS | A release that says so under **Changed** |
| Platforms | iOS 17, macOS 14, tvOS 17, watchOS 10; everything but file decoding also builds on Linux | macOS and Linux run the tests | A release that says so under **Changed** |
| Python (checks only) | 3.10 | The runner's own version | Never affects users of the package |

The minimum is raised only when a release needs something newer, never as
housekeeping.

## API policy

- `make api` compares the public API with the last release and fails on any
  change that would stop existing code from compiling.
- A break needs an entry in [MIGRATION.md](MIGRATION.md) and an ADR. A rename
  keeps the old name, marked deprecated, for at least one release.
- Every public symbol has a comment; `make docs` fails without one.

## Coverage and fuzzing

- The tests cover at least 80% of functions and lines; CI fails below that.
- ClusterFuzzLite fuzzes the WAV parser, the header validator, the decimator and the level meter on pull requests and every day.
- `make fuzz-replay` runs every input in `fuzz/corpus/` under AddressSanitizer.
  An input that finds a bug is added there with its fix.

## Packaging

SwiftCoreWave is a library that reads audio and prepares waveforms and ships no program. Swift
packages are distributed as source through SwiftPM, which builds them in the
project that uses them. So there is no binary, container image, system package
(deb, rpm, Homebrew, Nix), shell completion or man page, and nothing for
Repology to track: they do not apply. A release carries the source archive, an
SPDX bill of materials, checksums and build provenance, and `make reproducible`
proves the archive can be built again byte for byte.
