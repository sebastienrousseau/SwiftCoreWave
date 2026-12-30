// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation
import SwiftCore

/// Snapshot of live audio meter levels computed by `WaveformStreamAccumulator`.
public struct AudioMeterSnapshot: Equatable, Sendable {
    /// Smoothed peak level in `[0, 1]` filtered via `SwiftCore.OneEuroFilter`.
    public let smoothedPeak: Double
    /// Root-mean-square level across the active rolling window in `[0, 1]`.
    public let windowRMS: Double
    /// Peak sample magnitude observed in the active rolling window.
    public let windowPeak: Float
    /// Total valid samples processed since initialization or `reset()`.
    public let totalSamples: UInt64

    /// Creates a snapshot.
    public init(
        smoothedPeak: Double,
        windowRMS: Double,
        windowPeak: Float,
        totalSamples: UInt64
    ) {
        self.smoothedPeak = smoothedPeak
        self.windowRMS = windowRMS
        self.windowPeak = windowPeak
        self.totalSamples = totalSamples
    }
}

/// Bounded-memory chunked PCM accumulator backed by `SwiftCore.RingBuffer` and `OneEuroFilter`.
///
/// Designed for real-time audio meters and large-file streaming without loading an entire
/// track into memory (advances SwiftCoreWave #2 and #3).
public struct WaveformStreamAccumulator: Sendable {
    /// Number of samples in the window.
    public let windowCapacity: Int
    /// Samples per second.
    public let sampleRate: Double
    /// Samples received so far.
    public private(set) var totalSamples: UInt64 = 0

    private var ring: RingBuffer<Float>
    private var peakFilter: OneEuroFilter

    /// Creates an accumulator; `minCutoff` and `beta` tune the peak's smoothing.
    public init(
        windowCapacity: Int = 1_024,
        sampleRate: Double = 44_100,
        minCutoff: Double = 1.5,
        beta: Double = 0.02
    ) {
        let safeCapacity = max(1, windowCapacity)
        self.windowCapacity = safeCapacity
        self.sampleRate = (sampleRate.isFinite && sampleRate > 0) ? sampleRate : 44_100
        ring = RingBuffer<Float>(capacity: safeCapacity)
        peakFilter = OneEuroFilter(minCutoff: minCutoff, beta: beta)
    }

    /// Appends a chunk of PCM samples, discarding oldest samples beyond `windowCapacity`.
    @discardableResult
    public mutating func append(_ chunk: [Float]) -> AudioMeterSnapshot {
        guard !chunk.isEmpty else {
            return snapshot(smoothedPeak: peakFilter.process(0, deltaTime: 1.0 / sampleRate))
        }

        var chunkPeak: Float = 0
        for raw in chunk {
            let sample = raw.isFinite ? raw : 0
            ring.push(sample)
            totalSamples &+= 1
            let magnitude = Swift.abs(sample)
            if magnitude > chunkPeak {
                chunkPeak = magnitude
            }
        }

        let deltaTime = Double(chunk.count) / sampleRate
        let smoothed = peakFilter.process(Double(chunkPeak), deltaTime: deltaTime)
        return snapshot(smoothedPeak: smoothed)
    }

    /// Downsamples the currently buffered rolling window into `targetBuckets` display values.
    public func decimatedWindow(
        targetBuckets: Int,
        mode: WaveformBucketMode = .peak,
        normalize: Bool = false
    ) -> [Float] {
        WaveformDecimator.decimate(
            ring.snapshot(),
            targetBuckets: targetBuckets,
            mode: mode,
            normalize: normalize
        )
    }

    /// Clears buffered samples, meter filter state, and total sample count.
    public mutating func reset() {
        ring.removeAll()
        peakFilter.reset()
        totalSamples = 0
    }

    private func snapshot(smoothedPeak: Double) -> AudioMeterSnapshot {
        let window = ring.snapshot()
        guard !window.isEmpty else {
            return AudioMeterSnapshot(
                smoothedPeak: smoothedPeak,
                windowRMS: 0,
                windowPeak: 0,
                totalSamples: totalSamples
            )
        }

        var maxAbs: Float = 0
        var sumSquares: Double = 0
        for value in window {
            let absVal = Swift.abs(value)
            if absVal > maxAbs { maxAbs = absVal }
            let doubleVal = Double(value)
            sumSquares += doubleVal * doubleVal
        }
        let rms = (sumSquares / Double(window.count)).squareRoot()
        return AudioMeterSnapshot(
            smoothedPeak: smoothedPeak,
            windowRMS: rms,
            windowPeak: maxAbs,
            totalSamples: totalSamples
        )
    }
}
