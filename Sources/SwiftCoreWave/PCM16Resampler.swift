// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Pure-Swift PCM16 resampling, silence trimming, and constant-power panning helpers.
public enum PCM16Resampler: Sendable {
    /// Resamples interleaved PCM16 audio by `rateMultiplier` (`> 1.0` pitches up / shortens).
    public static func resampleInterleaved(
        samples: [Int16],
        channels: Int,
        rateMultiplier: Double
    ) -> [Int16] {
        guard channels > 0, rateMultiplier > 0, !samples.isEmpty else { return [] }
        let frameCount = samples.count / channels
        guard frameCount > 1 else { return samples }
        let outputFrames = max(1, Int((Double(frameCount) / rateMultiplier).rounded(.down)))
        var output = [Int16](repeating: 0, count: outputFrames * channels)
        for outFrame in 0 ..< outputFrames {
            let srcPos = Double(outFrame) * rateMultiplier
            let idx0 = min(frameCount - 1, Int(srcPos))
            let idx1 = min(frameCount - 1, idx0 + 1)
            let frac = srcPos - Double(idx0)
            for ch in 0 ..< channels {
                let s0 = Double(samples[idx0 * channels + ch])
                let s1 = Double(samples[idx1 * channels + ch])
                let interpolated = s0 + (s1 - s0) * frac
                let clamped = min(Double(Int16.max), max(Double(Int16.min), interpolated))
                output[outFrame * channels + ch] = Int16(clamped.rounded())
            }
        }
        return output
    }

    /// Trims leading frames where all channels stay at or below `threshold`.
    public static func trimLeadingSilence(
        samples: [Int16],
        channels: Int,
        threshold: Int16 = 256
    ) -> [Int16] {
        guard channels > 0, !samples.isEmpty else { return [] }
        let frameCount = samples.count / channels
        let limit = abs(Int(threshold))
        var firstAudibleFrame = 0
        outer: while firstAudibleFrame < frameCount {
            let base = firstAudibleFrame * channels
            for ch in 0 ..< channels where abs(Int(samples[base + ch])) > limit {
                break outer
            }
            firstAudibleFrame += 1
        }
        guard firstAudibleFrame < frameCount else { return [] }
        return Array(samples[(firstAudibleFrame * channels)...])
    }
}

/// Constant-power stereo panning helpers for spatialized 2D sound effects.
public enum StereoPanGain: Sendable {
    /// Returns constant-power `(left, right)` gains in `[0, 1]` for normalized `x` in `[0, 1]`.
    public static func constantPowerGains(normalizedX: Double) -> (left: Float, right: Float) {
        let clamped = min(1.0, max(0.0, normalizedX))
        let angle = clamped * (.pi * 0.5)
        return (Float(cos(angle)), Float(sin(angle)))
    }
}
