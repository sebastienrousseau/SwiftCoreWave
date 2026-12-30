<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# ADR 0002: Check the Package With Stock Swift Tools

- **Status**: Accepted
- **Date**: 2026-12-30

## Context

The L3 standard asks for documentation, API, install, fuzz and reproducibility
checks in CI. The usual Swift packages for these (a DocC plugin, a linter
plugin) would be the first or second dependency of SwiftCoreWave, and every consumer
would resolve them too.

## Decision

- Use what the toolchain ships: `swift package diagnose-api-breaking-changes`
  for the public API, `docc convert --warnings-as-errors` for the reference,
  and AddressSanitizer for the fuzz corpus.
- Write the rest as small scripts in `Scripts/`, using Bash and the Python
  standard library.
- Give every check a `make` target. CI calls the targets, so `make check` on a
  Mac with Xcode runs what CI runs.
- Look up advisories at OSV.dev, because Swift has no audit command.
- Record the dependencies in `Scripts/dependency-baseline.json`, which may only
  shrink.

## Consequences

Consumers resolve no extra package. The scripts are ours to maintain, and they
exist in the same form in SwiftCore, SwiftCoreGames and SwiftCoreWave.
