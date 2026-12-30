<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

<p align="center">
  <img src="https://cloudcdn.pro/swiftcorewave/v1/logos/swiftcorewave.svg" alt="SwiftCoreWave logo" width="128" />
</p>

<h1 align="center">SwiftCoreWave</h1>

<p align="center">
  Reads audio samples in Swift and turns them into waveforms and level meters.
</p>

<p align="center">
  <a href="https://github.com/sebastienrousseau/SwiftCoreWave/actions"><img src="https://img.shields.io/github/actions/workflow/status/sebastienrousseau/SwiftCoreWave/ci.yml?style=for-the-badge&logo=github" alt="Build" height="28" /></a>
  <a href="https://swift.org/package-manager/"><img src="https://img.shields.io/badge/SwiftPM-compatible-fc8d62?style=for-the-badge&logo=swift" alt="SwiftPM" height="28" /></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/sebastienrousseau/SwiftCoreWave"><img src="https://img.shields.io/ossf-scorecard/github.com/sebastienrousseau/SwiftCoreWave?style=for-the-badge&label=OpenSSF%20Scorecard&logo=openssf" alt="OpenSSF Scorecard" height="28" /></a>
  <a href="https://www.bestpractices.dev/projects/18105"><img src="https://www.bestpractices.dev/projects/18105/badge" alt="OpenSSF Best Practices" height="28" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0%20OR%20MIT-blue.svg?style=for-the-badge" alt="License: Apache-2.0 OR MIT" height="28" /></a>
  <a href="docs/POLICIES.md"><img src="https://img.shields.io/badge/Swift-6.2%2B-93450a.svg?style=for-the-badge&logo=swift" alt="Swift 6.2+" height="28" /></a>
</p>

<p align="center">
  <img src="https://cloudcdn.pro/swiftcorewave/v1/images/demo-0.0.9.gif" alt="Terminal showing the Quick Start program of SwiftCoreWave and its output" width="100%" />
</p>

---

## Contents

**Getting started**

- [Install](#install): add the package with SwiftPM
- [Requirements](#requirements): platforms and the minimum toolchain
- [Quick Start](#quick-start): a program that runs as it is

**The SwiftCoreWave ecosystem**

- [The SwiftCoreWave ecosystem](#the-swiftcorewave-ecosystem): the packages around it

**Library reference**

- [Capabilities at a glance](#capabilities-at-a-glance): what each type is for
- [Ecosystem comparison](#ecosystem-comparison): what has and has not been compared
- [Benchmarks](#benchmarks): what is measured
- [Features](#features): what to expect from it
- [Configuration](#configuration): what can be set
- [Examples](#examples): more code

**Operational**

- [When not to use SwiftCoreWave](#when-not-to-use-swiftcorewave): limitations
- [Development](#development): one command for every check
- [Security](#security): reporting and supply chain
- [Documentation](#documentation): all reference documents
- [Stability guarantees](#stability-guarantees): what may change
- [License](#license): Apache-2.0 or MIT

---

## Install

### As a Swift package

```swift
dependencies: [
  .package(url: "https://github.com/sebastienrousseau/SwiftCoreWave.git", .upToNextMinor(from: "0.0.9")),
]
```

Then add `.product(name: "SwiftCoreWave", package: "SwiftCoreWave")` to your target. In
Xcode, use **File > Add Package Dependencies** with the same URL.

---

## Requirements

| Target | Needs | What builds |
| :--- | :--- | :--- |
| macOS 14, iOS 17, tvOS 17, watchOS 10 or later | Swift 6.2 or later (Xcode 26) | Everything |
| Linux | Swift 6.2 or later | Everything but `WaveAudioSession` and `WaveformView` |

### Minimum toolchain policy

| Toolchain | Minimum | Tested in CI | Raised by |
| :--- | :--- | :--- | :--- |
| Swift | 6.2 (`swift-tools-version`) | 6.2 and 6.4 on Linux, the current Xcode on macOS | A release that says so under **Changed** |
| Platforms | iOS 17, macOS 14, tvOS 17, watchOS 10; everything but file decoding also builds on Linux | macOS and Linux run the tests | A release that says so under **Changed** |
| Python (checks only) | 3.10 | The runner's own version | Never affects users of the package |

---

## Quick Start

```swift
import Foundation
import SwiftCoreWave

// One second of a 440 Hz tone that fades out, as a WAV file in memory.
let tone = (0..<8_000).map { index in
  Float(sin(Double(index) * 2 * .pi * 440 / 8_000) * (1 - Double(index) / 8_000))
}
let wav = try WAVCodec.encodePCM16(samples: WAVCodec.floatToPCM16(tone), sampleRate: 8_000)

let (header, samples) = try WAVCodec.decodePCM16(from: wav)
print("\(header.sampleRate) Hz, \(header.durationSeconds) s, \(wav.count) bytes")

let peaks = WaveformDecimator.decimate(WAVCodec.pcm16ToFloat(samples), targetBuckets: 16)
for peak in peaks { print(String(repeating: "#", count: Int(peak * 40))) }
```

---

## The SwiftCoreWave ecosystem

The Swift packages under PumkinRaidApp build on each other and share one
[implementation plan](https://github.com/sebastienrousseau/PumkinRaidApp/blob/main/docs/IMPLEMENTATION-PLAN.md).

| Component | Purpose | Use case |
| :--- | :--- | :--- |
| [SwiftCore](https://github.com/sebastienrousseau/SwiftCore) | Clocks, random generators, digests, versioned storage | Anything that must give the same result twice |
| [SwiftCoreGames](https://github.com/sebastienrousseau/SwiftCoreGames) | Deterministic game rules without a renderer | Arcade games, replays, simulation servers |
| [SwiftCoreWave](https://github.com/sebastienrousseau/SwiftCoreWave) | WAV and PCM audio, waveforms, level meters | Players, editors, meters |
| [PumkinRaidApp](https://github.com/sebastienrousseau/PumkinRaidApp) | The game built on all three | iOS, macOS, tvOS, Linux, browser |

---

## Capabilities at a glance

| Area | Capability | Platforms |
| :--- | :--- | :--- |
| Decoding | `WaveAudioSession` reads the formats AVFoundation supports, in chunks | Apple |
| WAV | `WAVCodec` reads and writes 16-bit PCM | All |
| Validation | `AudioHeaderValidator` recognises eight formats by their first bytes | All |
| Waveforms | `WaveformDecimator` gives peak, RMS or signed-peak buckets | All |
| Metering | `WaveformStreamAccumulator` keeps a rolling window in bounded memory | All |
| Drawing | `WaveformView`, a SwiftUI view with a VoiceOver label | Apple |
| Pitch | `PCM16Resampler` and `PitchScale` | All |

---

## Ecosystem comparison

SwiftCoreWave has not been measured against another audio library, so this
README makes no comparison. AVFoundation decodes more formats and plays them;
this package uses it for decoding and adds the waveform.

---

## Benchmarks

No timings are published yet. The limits the code enforces while it reads a
file:

| Limit | Default | `lightweight` |
| :--- | ---: | ---: |
| Frames per chunk | 1,048,576 | 262,144 |
| Memory for samples | 100 MiB | 50 MiB |

---

## Features

- **Bounded memory:** files are read in chunks, and one over the limit is
  refused before it is read.
- **Cancellable:** starting a new read stops the one in progress.
- **Safe parsing:** `WAVCodec` checks every size against the bytes it has, and
  is fuzzed.
- **Async or delegate:** `loadSamples()` with `await`, or
  `WaveAudioSessionDelegate`.

---

## Configuration

`AudioProcessingConfig` sets the chunk size and the memory limit of a read;
`.default` and `.lightweight` are ready-made. There is no global configuration.

---

## Examples

Read a file on an Apple platform:

```swift
let session = try WaveAudioSession(url: URL(fileURLWithPath: "/path/to/audio.mp3"))
let samples = try await session.loadSamples()
```

It returns the first channel, which is what a waveform needs.
[`Examples/`](Examples) has a console waveform, batch processing and an AppKit
canvas (`swift run SwiftCoreWaveSample`).

---

## When not to use SwiftCoreWave

- **You need every channel.** `WaveAudioSession` keeps the first one; read the
  file with `AVAudioFile` instead.
- **You need compressed formats on Linux.** Only WAV is decoded there.
- **You want playback or recording.** Use AVFoundation.

---

## Development

```bash
make help
make check
```

`make check` runs what CI runs; [DEVELOPMENT.md](DEVELOPMENT.md) says what it
needs.

---

## Security

Audio files often come from strangers. The WAV parser and the header validator
are fuzzed, and an input that crashes them is a vulnerability. Compressed formats
are decoded by the operating system.
Report one as [`SECURITY.md`](SECURITY.md) says.

Commits and tags are signed with the key in [`KEYS.asc`](KEYS.asc);
[VERIFYING.md](docs/VERIFYING.md) shows how to check them. Each release carries
checksums, an SPDX bill of materials and build provenance. Actions are pinned to
commits, ClusterFuzzLite runs every day, and pinned packages are checked for
advisories every day.

---

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Migration guide](docs/MIGRATION.md)
- [Policies](docs/POLICIES.md): toolchain, API, coverage, packaging
- [Architecture decisions](docs/adr/)
- [Verifying releases](docs/VERIFYING.md)
- [Development](DEVELOPMENT.md) and [contributing](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)
- [Implementation plan](docs/IMPLEMENTATION-PLAN.md), shared with PumkinRaidApp

`make docs` builds the API reference with DocC.

---

## Stability guarantees

- **Versions** move in `0.0.1` steps. A release that breaks the public API says
  so in [MIGRATION.md](docs/MIGRATION.md); CI compares each change with the last
  release.
- **Deprecated names** stay for at least one release.

---

## License

Copyright © 2026 <a href="https://sebastienrousseau.com/" rel="author">Sebastien Rousseau</a>. All rights reserved.

Licensed under the [Apache License, Version 2.0](LICENSE-APACHE) or the
[MIT License](LICENSE-MIT), at your option.
