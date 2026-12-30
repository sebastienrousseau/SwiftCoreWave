// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation
@testable import SwiftCoreWave
import XCTest

final class AudioFormatAndAsyncTests: XCTestCase {
    func testAudioFormatExtensionParsingAndSupport() {
        XCTAssertEqual(AudioFormat(fileExtension: "WAV"), .wav)
        XCTAssertEqual(AudioFormat(fileExtension: ".wave"), .wav)
        XCTAssertEqual(AudioFormat(fileExtension: "mp3"), .mp3)
        XCTAssertEqual(AudioFormat(fileExtension: "aac"), .aac)
        XCTAssertEqual(AudioFormat(fileExtension: "flac"), .flac)
        XCTAssertEqual(AudioFormat(fileExtension: "caf"), .caf)
        XCTAssertEqual(AudioFormat(fileExtension: "aif"), .aiff)
        XCTAssertEqual(AudioFormat(fileExtension: "aiff"), .aiff)
        XCTAssertEqual(AudioFormat(fileExtension: "m4a"), .m4a)
        XCTAssertEqual(AudioFormat(fileExtension: "ogg"), .ogg)
        XCTAssertEqual(AudioFormat(fileExtension: ".oga"), .ogg)
        XCTAssertNil(AudioFormat(fileExtension: "xyz"))

        for format in AudioFormat.allCases {
            XCTAssertFalse(format.mimeType.isEmpty)
        }
        XCTAssertTrue(AudioFormat.flac.isSupportedByAVFoundation)
        XCTAssertTrue(AudioFormat.aac.isSupportedByAVFoundation)
        XCTAssertFalse(AudioFormat.ogg.isSupportedByAVFoundation)
    }

    #if canImport(AVFoundation)
    func testLoadSamplesAsyncReturnsSamplesForValidWAV() async throws {
        let testFile = TestAudioFile(fileName: "async_valid_wav")
        try testFile.createFile()
        defer { testFile.cleanup() }

        let provider = try WaveAudioSession(url: testFile.url)
        let samples = try await provider.loadSamples()
        XCTAssertFalse(samples.isEmpty)
    }
    #endif
}
