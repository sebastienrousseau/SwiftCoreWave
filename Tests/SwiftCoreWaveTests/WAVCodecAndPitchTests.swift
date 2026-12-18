// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

@testable import SwiftCoreWave
import XCTest

final class WAVCodecAndPitchTests: XCTestCase {
    func testPCM16RoundTrip() throws {
        let samples: [Int16] = [0, 1_000, -1_000, Int16.max, Int16.min]
        let encoded = try WAVCodec.encodePCM16(samples: samples, sampleRate: 44_100, channels: 1)
        let decoded = try WAVCodec.decodePCM16(from: encoded)
        XCTAssertEqual(decoded.header.audioFormat, 1)
        XCTAssertEqual(decoded.header.sampleRate, 44_100)
        XCTAssertEqual(decoded.header.channels, 1)
        XCTAssertEqual(decoded.header.bitsPerSample, 16)
        XCTAssertEqual(decoded.header.frameCount, samples.count)
        XCTAssertEqual(decoded.header.durationSeconds, Double(samples.count) / 44_100, accuracy: 1e-6)
        XCTAssertEqual(decoded.samples, samples)
    }

    func testFloatConversionClampsAndHandlesNonFinite() {
        let pcm = WAVCodec.floatToPCM16([0, 2.5, -2.5, .nan, .infinity])
        XCTAssertEqual(pcm, [0, Int16.max, -Int16.max, 0, 0])
        let floats = WAVCodec.pcm16ToFloat(pcm)
        XCTAssertEqual(floats[0], 0, accuracy: 1e-5)
        XCTAssertEqual(floats[1], 1, accuracy: 1e-5)
        XCTAssertEqual(floats[2], -1, accuracy: 1e-5)
    }

    func testRejectsMalformedAndInvalidParameters() {
        XCTAssertThrowsError(try WAVCodec.parseHeader(from: Data([1, 2, 3]))) { error in
            XCTAssertEqual(error as? WAVCodecError, .dataTooShort)
        }
        XCTAssertThrowsError(try WAVCodec.parseHeader(from: Data("NOTAWAVEFILE".utf8))) { error in
            XCTAssertEqual(error as? WAVCodecError, .invalidContainer)
        }
        XCTAssertThrowsError(
            try WAVCodec.encodePCM16(samples: [1], sampleRate: 44_100, channels: 2)
        ) { error in
            XCTAssertEqual(error as? WAVCodecError, .invalidParameters)
        }
    }

    func testPitchScaleMonotonicAndBounded() {
        for scale in PitchScale.allCases {
            let low = scale.playbackRate(forStep: 1)
            let high = scale.playbackRate(forStep: 99)
            XCTAssertEqual(low, 1.0, accuracy: 1e-4)
            XCTAssertEqual(high, 2.0, accuracy: 1e-4)
            XCTAssertLessThan(low, high)
        }
    }
}
