// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(AVFoundation)
import Foundation
@testable import SwiftCoreWave
import XCTest

/// Deterministic fuzz/stress tests for `WaveAudioSession` path handling.
final class FuzzAudioWaveProviderTests: XCTestCase {
    func testRandomizedMissingPathsFailGracefully() {
        let suffixes = ["", ".wav", ".mp3", ".m4a", ".bin", ".unknown"]
        for index in 0 ..< 200 {
            let suffix = suffixes[index % suffixes.count]
            let url = URL(fileURLWithPath: "/tmp/nonexistent-audiowavelib-\(index)\(suffix)")
            do {
                _ = try WaveAudioSession(url: url)
                XCTFail("Expected initialization failure for missing path: \(url.path)")
            } catch let error as WaveAudioSessionError {
                if case .fileInitializationFailed = error {
                    // Expected error variant for missing files.
                } else {
                    XCTFail("Unexpected error variant for \(url.path): \(error)")
                }
            } catch {
                XCTFail("Unexpected error type for \(url.path): \(error)")
            }
        }
    }
}
#endif
