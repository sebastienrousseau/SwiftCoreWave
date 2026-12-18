// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

@testable import SwiftCoreWave
import XCTest

final class WaveformStreamAccumulatorTests: XCTestCase {
    func testAppendStreamsBoundedWindowAndComputesMeters() {
        var accumulator = WaveformStreamAccumulator(windowCapacity: 4, sampleRate: 1_000)
        let empty = accumulator.append([])
        XCTAssertEqual(empty.totalSamples, 0)
        XCTAssertEqual(empty.windowRMS, 0)
        XCTAssertEqual(empty.windowPeak, 0)

        let first = accumulator.append([0.2, -0.4, 0.6])
        XCTAssertEqual(first.totalSamples, 3)
        XCTAssertEqual(first.windowPeak, 0.6, accuracy: 1e-6)
        XCTAssertGreaterThan(first.windowRMS, 0)
        XCTAssertGreaterThan(first.smoothedPeak, 0)

        // Exceed window capacity (4) and include non-finite samples
        let second = accumulator.append([.nan, 0.8, .infinity])
        XCTAssertEqual(second.totalSamples, 6)
        XCTAssertEqual(second.windowPeak, 0.8, accuracy: 1e-6)

        let buckets = accumulator.decimatedWindow(targetBuckets: 2, mode: .peak)
        XCTAssertEqual(buckets.count, 2)

        accumulator.reset()
        XCTAssertEqual(accumulator.totalSamples, 0)
        XCTAssertTrue(accumulator.decimatedWindow(targetBuckets: 2).isEmpty)
    }

    func testInvalidConfigurationFallsBackSafely() {
        var accumulator = WaveformStreamAccumulator(windowCapacity: 0, sampleRate: -100)
        XCTAssertEqual(accumulator.windowCapacity, 1)
        XCTAssertEqual(accumulator.sampleRate, 44_100)
        let snap = accumulator.append([0.5, -0.9])
        XCTAssertEqual(snap.windowPeak, 0.9, accuracy: 1e-6)
    }
}
