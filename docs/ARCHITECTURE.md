<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Architecture

SwiftCoreWave is one Swift module. It depends on SwiftCore for a ring buffer and a
smoothing filter. Two files need Apple frameworks and are left out elsewhere.

## Source files

| File | Holds |
| :--- | :--- |
| `WaveAudioSession.swift`, `WaveAudioSession+Async.swift` | Reading a file with AVFoundation, by delegate or `await` (Apple only) |
| `WAVCodec.swift` | Reading and writing 16-bit PCM WAV |
| `AudioHeaderValidator.swift`, `AudioFormat.swift` | Recognising a format from its first bytes |
| `WaveformDecimator.swift` | Reducing samples to buckets or envelopes |
| `WaveformStreamAccumulator.swift` | A rolling window with a smoothed peak |
| `PCM16Resampler.swift`, `PitchScale.swift` | Changing rate and pitch |
| `WaveformView.swift` | Drawing with SwiftUI (Apple only) |
| `WaveVersion.swift` | The version |

## How it fits together

```mermaid
flowchart LR
  accTitle: From a file to a waveform
  accDescr: An audio file goes through WaveAudioSession on Apple platforms or WAVCodec anywhere, which give samples. The decimator reduces the samples to buckets, which WaveformView or the host draws.
  file["Audio file"] --> session["WaveAudioSession (Apple)"]
  file --> codec["WAVCodec (WAV, anywhere)"]
  session -- "Float samples" --> decimator["WaveformDecimator"]
  codec -- "Int16 samples" --> decimator
  decimator -- "buckets" --> view["WaveformView or host"]
```

**Figure 1.** The two ways in, and the way out.

Terms: *PCM* is uncompressed audio, one number per sample; a *bucket* is the
summary of the samples behind one bar. `WaveAudioSession` reads on a background
queue in chunks and calls its delegate on the main queue; a lock guards the samples
and the task that is running.

## Known limits

- `WaveAudioSession` keeps the first channel only.
- `readChunkedSamples` is longer than 60 lines. The family plan has the item that
  splits it.

## Decisions

Architectural decisions are recorded in [`docs/adr/`](adr/).
