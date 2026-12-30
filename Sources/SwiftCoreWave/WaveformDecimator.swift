// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Aggregation strategy used when downsampling PCM samples into display buckets.
public enum WaveformBucketMode: String, CaseIterable, Codable, Sendable {
    /// Maximum absolute amplitude inside each bucket (`[0, 1]`).
    case peak
    /// Root-mean-square energy inside each bucket (`[0, 1]`).
    case rms
    /// Signed sample with the largest absolute magnitude inside each bucket (`[-1, 1]`).
    case signedPeak
}

/// Asymmetric min/max/RMS envelope bucket for high-resolution waveform rendering.
public struct WaveformEnvelopeBucket: Equatable, Codable, Sendable {
    /// Lowest sample in the bucket.
    public let min: Float
    /// Highest sample in the bucket.
    public let max: Float
    /// Root mean square of the bucket's samples.
    public let rms: Float

    /// Creates a bucket.
    public init(min: Float, max: Float, rms: Float) {
        self.min = min
        self.max = max
        self.rms = rms
    }
}

/// Pure-Swift, platform-independent PCM waveform decimator.
///
/// Downsamples arbitrary-length floating-point PCM buffers into exact pixel-width
/// buckets without allocating intermediate copies (inspired by legacy `ICEBox`
/// `dataForResolution`).
public enum WaveformDecimator {
    /// Decimates `samples` into `targetBuckets` values using `mode`.
    ///
    /// Non-finite samples (`NaN`, `+/-infinity`) are treated as `0`.
    /// When `normalize` is `true`, non-silent output is scaled so its largest magnitude is `1.0`.
    public static func decimate(
        _ samples: [Float],
        targetBuckets: Int,
        mode: WaveformBucketMode = .peak,
        normalize: Bool = false
    ) -> [Float] {
        guard targetBuckets > 0, !samples.isEmpty else {
            return []
        }

        let count = samples.count
        var result = [Float](repeating: 0, count: targetBuckets)

        for bucket in 0 ..< targetBuckets {
            let range = bucketRange(bucket: bucket, sampleCount: count, targetBuckets: targetBuckets)
            switch mode {
            case .peak:
                result[bucket] = peakValue(in: samples, range: range)
            case .rms:
                result[bucket] = rmsValue(in: samples, range: range)
            case .signedPeak:
                result[bucket] = signedPeakValue(in: samples, range: range)
            }
        }

        if normalize {
            normalizeInPlace(&result)
        }

        return result
    }

    /// Computes asymmetric `(min, max, rms)` envelope buckets for waveform drawing.
    public static func envelope(
        _ samples: [Float],
        targetBuckets: Int
    ) -> [WaveformEnvelopeBucket] {
        guard targetBuckets > 0, !samples.isEmpty else {
            return []
        }

        let count = samples.count
        var result: [WaveformEnvelopeBucket] = []
        result.reserveCapacity(targetBuckets)

        for bucket in 0 ..< targetBuckets {
            let range = bucketRange(bucket: bucket, sampleCount: count, targetBuckets: targetBuckets)
            let initial = sanitized(samples[range.lowerBound])
            var minVal = initial
            var maxVal = initial
            var sumSquares = Double(initial) * Double(initial)

            for index in (range.lowerBound + 1) ..< range.upperBound {
                let value = sanitized(samples[index])
                if value < minVal { minVal = value }
                if value > maxVal { maxVal = value }
                sumSquares += Double(value) * Double(value)
            }

            let rms = Float((sumSquares / Double(range.count)).squareRoot())
            result.append(WaveformEnvelopeBucket(min: minVal, max: maxVal, rms: rms))
        }

        return result
    }

    private static func bucketRange(bucket: Int, sampleCount: Int, targetBuckets: Int) -> Range<Int> {
        let start = (bucket * sampleCount) / targetBuckets
        let rawEnd = ((bucket + 1) * sampleCount) / targetBuckets
        let end = Swift.max(start + 1, Swift.min(rawEnd, sampleCount))
        return start ..< end
    }

    private static func sanitized(_ sample: Float) -> Float {
        sample.isFinite ? sample : 0
    }

    private static func peakValue(in samples: [Float], range: Range<Int>) -> Float {
        var best: Float = 0
        for index in range {
            let absVal = Swift.abs(sanitized(samples[index]))
            if absVal > best { best = absVal }
        }
        return best
    }

    private static func rmsValue(in samples: [Float], range: Range<Int>) -> Float {
        var sumSquares: Double = 0
        for index in range {
            let value = Double(sanitized(samples[index]))
            sumSquares += value * value
        }
        return Float((sumSquares / Double(range.count)).squareRoot())
    }

    private static func signedPeakValue(in samples: [Float], range: Range<Int>) -> Float {
        var best: Float = 0
        var bestAbs: Float = 0
        for index in range {
            let value = sanitized(samples[index])
            let absVal = Swift.abs(value)
            if absVal > bestAbs {
                bestAbs = absVal
                best = value
            }
        }
        return best
    }

    private static func normalizeInPlace(_ values: inout [Float]) {
        var maxAbs: Float = 0
        for value in values {
            let absVal = Swift.abs(value)
            if absVal > maxAbs { maxAbs = absVal }
        }
        guard maxAbs > 0 else { return }
        let inverse = 1.0 / maxAbs
        for index in 0 ..< values.count {
            values[index] *= inverse
        }
    }
}
