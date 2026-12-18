// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

@testable import SwiftCoreWave
import XCTest

final class PCM16ResamplerTests: XCTestCase {
    func testResampleHalfAndDoubleRate() {
        let mono: [Int16] = [0, 1_000, 2_000, 3_000, 4_000, 5_000]
        let pitchedUp = PCM16Resampler.resampleInterleaved(samples: mono, channels: 1, rateMultiplier: 2.0)
        XCTAssertEqual(pitchedUp.count, 3)
        XCTAssertEqual(pitchedUp[0], 0)
        XCTAssertEqual(pitchedUp[1], 2_000)

        let stereo: [Int16] = [100, -100, 200, -200, 300, -300, 400, -400]
        let unchanged = PCM16Resampler.resampleInterleaved(samples: stereo, channels: 2, rateMultiplier: 1.0)
        XCTAssertEqual(unchanged, stereo)
    }

    func testTrimLeadingSilence() {
        let padded: [Int16] = [0, 10, -20, 50, 1_200, -1_200, 800, -800]
        let trimmed = PCM16Resampler.trimLeadingSilence(samples: padded, channels: 2, threshold: 100)
        XCTAssertEqual(trimmed, [1_200, -1_200, 800, -800])
    }

    func testConstantPowerPan() {
        let center = StereoPanGain.constantPowerGains(normalizedX: 0.5)
        XCTAssertEqual(center.left, center.right, accuracy: 1e-4)
        let left = StereoPanGain.constantPowerGains(normalizedX: 0.0)
        XCTAssertEqual(left.left, 1.0, accuracy: 1e-4)
        XCTAssertEqual(left.right, 0.0, accuracy: 1e-4)
    }
}
