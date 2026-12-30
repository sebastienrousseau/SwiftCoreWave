// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Diagnostics returned when validating an audio file header against known container signatures.
public enum AudioHeaderValidationError: Error, Equatable, Sendable {
    /// There is no data to check.
    case emptyData
    /// There are too few bytes to hold a header.
    case truncatedHeader(minimumBytes: Int, actualBytes: Int)
    /// The bytes start with no signature this library knows.
    case unrecognizedSignature
    /// The bytes are a different format from the one expected.
    case formatMismatch(expected: AudioFormat, detected: AudioFormat)
}

/// Pure-Swift, allocation-minimal container header validator for supported and recognized audio formats.
///
/// Validates magic-byte signatures for WAV, MP3, AAC (ADTS), FLAC, CAF, AIFF, M4A (`ftyp`),
/// and OGG without requiring `AVFoundation` (safe on Linux, macOS, iOS, tvOS, and watchOS).
public enum AudioHeaderValidator {
    /// Detects an `AudioFormat` from raw header bytes, or `nil` when unrecognized.
    public static func detectFormat(from data: Data) -> AudioFormat? {
        let bytes = Array(data.prefix(16))
        guard !bytes.isEmpty else { return nil }

        if isWAV(bytes) { return .wav }
        if isAIFF(bytes) { return .aiff }
        if isFLAC(bytes) { return .flac }
        if isCAF(bytes) { return .caf }
        if isOGG(bytes) { return .ogg }
        if isM4A(bytes) { return .m4a }
        if isMP3(bytes) { return .mp3 }
        if isAACADTS(bytes) { return .aac }
        return nil
    }

    /// Validates `data` and optionally asserts that its detected format matches `expectedFormat`.
    public static func validate(
        data: Data,
        expectedFormat: AudioFormat? = nil
    ) throws -> AudioFormat {
        guard !data.isEmpty else {
            throw AudioHeaderValidationError.emptyData
        }
        guard data.count >= 4 else {
            throw AudioHeaderValidationError.truncatedHeader(minimumBytes: 4, actualBytes: data.count)
        }
        guard let detected = detectFormat(from: data) else {
            throw AudioHeaderValidationError.unrecognizedSignature
        }
        if let expectedFormat, detected != expectedFormat {
            throw AudioHeaderValidationError.formatMismatch(expected: expectedFormat, detected: detected)
        }
        return detected
    }

    private static func matches(_ bytes: [UInt8], offset: Int, ascii: [UInt8]) -> Bool {
        guard bytes.count >= offset + ascii.count else { return false }
        for index in 0 ..< ascii.count where bytes[offset + index] != ascii[index] {
            return false
        }
        return true
    }

    private static func isWAV(_ bytes: [UInt8]) -> Bool {
        matches(bytes, offset: 0, ascii: [0x52, 0x49, 0x46, 0x46]) // "RIFF"
            && matches(bytes, offset: 8, ascii: [0x57, 0x41, 0x56, 0x45]) // "WAVE"
    }

    private static func isAIFF(_ bytes: [UInt8]) -> Bool {
        guard matches(bytes, offset: 0, ascii: [0x46, 0x4F, 0x52, 0x4D]) else { return false } // "FORM"
        return matches(bytes, offset: 8, ascii: [0x41, 0x49, 0x46, 0x46]) // "AIFF"
            || matches(bytes, offset: 8, ascii: [0x41, 0x49, 0x46, 0x43]) // "AIFC"
    }

    private static func isFLAC(_ bytes: [UInt8]) -> Bool {
        matches(bytes, offset: 0, ascii: [0x66, 0x4C, 0x61, 0x43]) // "fLaC"
    }

    private static func isCAF(_ bytes: [UInt8]) -> Bool {
        matches(bytes, offset: 0, ascii: [0x63, 0x61, 0x66, 0x66]) // "caff"
    }

    private static func isOGG(_ bytes: [UInt8]) -> Bool {
        matches(bytes, offset: 0, ascii: [0x4F, 0x67, 0x67, 0x53]) // "OggS"
    }

    private static func isM4A(_ bytes: [UInt8]) -> Bool {
        matches(bytes, offset: 4, ascii: [0x66, 0x74, 0x79, 0x70]) // "ftyp"
    }

    private static func isMP3(_ bytes: [UInt8]) -> Bool {
        if matches(bytes, offset: 0, ascii: [0x49, 0x44, 0x33]) { // "ID3"
            return true
        }
        guard bytes.count >= 2 else { return false }
        return bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0 && (bytes[1] & 0x06) != 0x00
    }

    private static func isAACADTS(_ bytes: [UInt8]) -> Bool {
        guard bytes.count >= 2 else { return false }
        return bytes[0] == 0xFF && (bytes[1] & 0xF6) == 0xF0
    }
}
