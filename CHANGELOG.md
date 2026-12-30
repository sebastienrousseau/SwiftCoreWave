# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.0.9] - 2026-12-30

### Added

- **Linux support for everything but file decoding**: the WAV codec, header validation, waveforms, metering and resampling now build and are tested without AVFoundation.
- **The WAV parser and header validator are fuzzed**: the old fuzz target called no library code.
- **One command runs every check**: `make check` compares the public API with the last release, runs the README's own code in a new package, replays the fuzz corpus and rebuilds the release archive byte for byte. CI runs the same targets.
- `WaveVersion.current`, which CI keeps equal to the released version.
- A comment on every public symbol (55 had none), checked by `make docs`.
- CodeQL analysis of the Swift and workflow code.
- Migration guide, toolchain and packaging policies, issue forms, and a dependency baseline that may only shrink.
- Releases verify the signed tag before building, and carry an SPDX bill of materials.

### Changed

- **The package offers the library only**: the sample app is no longer a product that projects using the package could see. `swift run SwiftCoreWaveSample` still works here.
- SwiftCore is required as 0.0.5 up to, not including, 0.1.0; the open range picked a stray, older `v0.2.0` tag.
- The README follows the portfolio template, with the type names the code has.

### Deprecated

- `audioWaveLibVersion`, which said 0.0.3; use `WaveVersion.current`.

### Fixed

- README, metadata and documents still used the package's old name, AudioWaveLib, its old types and platforms it no longer supports.
- `actionlint` findings no longer pass unnoticed.

## [0.0.8] - 2026-12-18

- First release as SwiftCoreWave, continuing AudioWaveLib: `WaveAudioSession` replaces `AudioWaveLibProvider`.

## [0.0.3] - 2026-10-13

### Added

- Canonical README documentation conforming to repository gold standards.
- Project governance documentation including AGENTS.md, SECURITY.md, and DEVELOPMENT.md.

### Changed

- Updated version constant and test expectations to 0.0.3.
- Aligned documentation license pointers with dual Apache-2.0 OR MIT grants.

## [0.0.2] - 2026-10-13

### Added

- Chunked memory allocation with configurable memory pressure handling.
- Autoreleasepool cleanup and thread-safe copy-on-write semantics.
- Comprehensive batch processing and waveform visualization examples.
- Dual licensing under Apache-2.0 OR MIT with aligned SPDX identifiers.

### Fixed

- Resolved data race conditions on sample data via NSLock synchronization.
- Guarded chunk processing loop against zero-frame reads.
- Synchronized processing task cancellation checks across queues.
- Resolved SwiftLint violations across source and test files.

## [0.0.1] - 2024-06-05

### Added

- Initial release of AudioWaveLib.
- AVFoundation audio file processing for waveform visualizations across Apple platforms.
