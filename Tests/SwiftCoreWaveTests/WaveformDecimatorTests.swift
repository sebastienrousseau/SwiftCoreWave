// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

@testable import SwiftCoreWave
import XCTest

final class WaveformDecimatorTests: XCTestCase {
    func testEmptyAndInvalidInputsReturnEmpty() {
        XCTAssertTrue(WaveformDecimator.decimate([], targetBuckets: 4).isEmpty)
        XCTAssertTrue(WaveformDecimator.decimate([0.5], targetBuckets: 0).isEmpty)
        XCTAssertTrue(WaveformDecimator.decimate([0.5], targetBuckets: -2).isEmpty)
        XCTAssertTrue(WaveformDecimator.envelope([], targetBuckets: 4).isEmpty)
        XCTAssertTrue(WaveformDecimator.envelope([0.5], targetBuckets: 0).isEmpty)
    }

    func testPeakRmsAndSignedPeakModes() {
        let samples: [Float] = [-0.5, 0.25, 0.0, 0.8, -0.9, 0.1]

        let peaks = WaveformDecimator.decimate(samples, targetBuckets: 2, mode: .peak)
        XCTAssertEqual(peaks.count, 2)
        XCTAssertEqual(peaks[0], 0.5, accuracy: 1e-6)
        XCTAssertEqual(peaks[1], 0.9, accuracy: 1e-6)

        let rms = WaveformDecimator.decimate(samples, targetBuckets: 2, mode: .rms)
        XCTAssertEqual(rms.count, 2)
        XCTAssertEqual(rms[0], Float(((0.25 + 0.0625) / 3.0).squareRoot()), accuracy: 1e-5)
        XCTAssertEqual(rms[1], Float(((0.64 + 0.81 + 0.01) / 3.0).squareRoot()), accuracy: 1e-5)

        let signed = WaveformDecimator.decimate(samples, targetBuckets: 2, mode: .signedPeak)
        XCTAssertEqual(signed[0], -0.5, accuracy: 1e-6)
        XCTAssertEqual(signed[1], -0.9, accuracy: 1e-6)
    }

    func testNormalizationAndNonFiniteSanitization() {
        let noisy: [Float] = [.nan, 0.25, .infinity, -0.5]
        let normalized = WaveformDecimator.decimate(noisy, targetBuckets: 2, mode: .peak, normalize: true)
        XCTAssertEqual(normalized[0], 0.5, accuracy: 1e-6)
        XCTAssertEqual(normalized[1], 1.0, accuracy: 1e-6)

        let silentNormalized = WaveformDecimator.decimate([0, 0, .nan], targetBuckets: 2, mode: .peak, normalize: true)
        XCTAssertEqual(silentNormalized, [0, 0])
    }

    func testEnvelopeBucketsAndUpsampling() {
        let samples: [Float] = [-0.4, 0.6, 0.2, -0.8]
        let env = WaveformDecimator.envelope(samples, targetBuckets: 2)
        XCTAssertEqual(env.count, 2)
        XCTAssertEqual(env[0].min, -0.4, accuracy: 1e-6)
        XCTAssertEqual(env[0].max, 0.6, accuracy: 1e-6)
        XCTAssertEqual(env[1].min, -0.8, accuracy: 1e-6)
        XCTAssertEqual(env[1].max, 0.2, accuracy: 1e-6)
        XCTAssertEqual(env[0], env[0])

        let upsampled = WaveformDecimator.decimate([0.3, -0.7], targetBuckets: 4, mode: .signedPeak)
        XCTAssertEqual(upsampled.count, 4)
        XCTAssertEqual(upsampled[0], 0.3, accuracy: 1e-6)
        XCTAssertEqual(upsampled[2], -0.7, accuracy: 1e-6)
    }
}
