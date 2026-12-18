// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation
@testable import SwiftCoreWave
import XCTest

final class AudioHeaderValidatorTests: XCTestCase {
    func testDetectsAllSupportedContainerSignatures() throws {
        let fixtures: [(AudioFormat, Data)] = [
            (.wav, Data([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x41, 0x56, 0x45])),
            (.aiff, Data([0x46, 0x4F, 0x52, 0x4D, 0, 0, 0, 0, 0x41, 0x49, 0x46, 0x46])),
            (.aiff, Data([0x46, 0x4F, 0x52, 0x4D, 0, 0, 0, 0, 0x41, 0x49, 0x46, 0x43])),
            (.flac, Data([0x66, 0x4C, 0x61, 0x43, 0, 0, 0, 0x22])),
            (.caf, Data([0x63, 0x61, 0x66, 0x66, 0, 1, 0, 0])),
            (.ogg, Data([0x4F, 0x67, 0x67, 0x53, 0, 2, 0, 0])),
            (.m4a, Data([0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70, 0x4D, 0x34, 0x41, 0x20])),
            (.mp3, Data([0x49, 0x44, 0x33, 0x03, 0, 0, 0, 0])),
            (.mp3, Data([0xFF, 0xFB, 0x90, 0x00])),
            (.aac, Data([0xFF, 0xF1, 0x50, 0x80]))
        ]

        for (expected, header) in fixtures {
            let detected = try AudioHeaderValidator.validate(data: header, expectedFormat: expected)
            XCTAssertEqual(detected, expected)
        }
    }

    func testRejectsEmptyTruncatedUnknownAndMismatchedHeaders() {
        XCTAssertThrowsError(try AudioHeaderValidator.validate(data: Data())) { error in
            XCTAssertEqual(error as? AudioHeaderValidationError, .emptyData)
        }
        XCTAssertThrowsError(try AudioHeaderValidator.validate(data: Data([0x01, 0x02]))) { error in
            XCTAssertEqual(
                error as? AudioHeaderValidationError,
                .truncatedHeader(minimumBytes: 4, actualBytes: 2)
            )
        }
        XCTAssertThrowsError(try AudioHeaderValidator.validate(data: Data([0, 1, 2, 3, 4, 5]))) { error in
            XCTAssertEqual(error as? AudioHeaderValidationError, .unrecognizedSignature)
        }
        let wavHeader = Data([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x41, 0x56, 0x45])
        XCTAssertThrowsError(try AudioHeaderValidator.validate(data: wavHeader, expectedFormat: .flac)) { error in
            XCTAssertEqual(
                error as? AudioHeaderValidationError,
                .formatMismatch(expected: .flac, detected: .wav)
            )
        }
        XCTAssertNil(AudioHeaderValidator.detectFormat(from: Data()))
    }
}
