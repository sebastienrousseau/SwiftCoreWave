<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Migration guide

## 0.0.8 to 0.0.9

- Replace `audioWaveLibVersion` with `WaveVersion.current`. The old name still
  works and gives a warning.
- `SwiftCoreWaveSample` is no longer a product. To try it, clone this repository
  and run `swift run SwiftCoreWaveSample`.
- `Package.resolved` may move SwiftCore from 0.2.0 to 0.0.5: that is newer code,
  under a lower number.

## AudioWaveLib (0.0.3 or earlier) to SwiftCoreWave

| Before | After |
| :--- | :--- |
| `https://github.com/sebastienrousseau/AudioWaveLib.git` | `https://github.com/sebastienrousseau/SwiftCoreWave.git` |
| `import AudioWaveLib` | `import SwiftCoreWave` |
| `AudioWaveLibProvider` | `WaveAudioSession` |
| `AudioWaveLibProviderDelegate` | `WaveAudioSessionDelegate` |
| `AudioWaveLibProviderError` | `WaveAudioSessionError` |
| Swift 5.5, macOS 10.15, iOS 13, tvOS 13, watchOS 6 | Swift 6.2, macOS 14, iOS 17, tvOS 17, watchOS 10 |

## Requirement form

Write the dependency with an upper bound:

```swift
.package(url: "https://github.com/sebastienrousseau/SwiftCoreWave.git", .upToNextMinor(from: "0.0.9"))
```

Versions move in `0.0.1` steps, so this keeps you on the 0.0.x series.
