// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Supported and recognized audio container/codec formats for SwiftCoreWave.
///
/// Formats backed by Apple's `AVFoundation` report `isSupportedByAVFoundation == true`.
/// `.ogg` (Ogg Vorbis) is recognized for validation and diagnostics but is not natively
/// decoded by `AVFoundation`.
public enum AudioFormat: String, CaseIterable, Codable, Sendable {
    case wav
    case mp3
    case aac
    case flac
    case caf
    case aiff
    case m4a
    case ogg

    /// Initializes a format from a file extension (case-insensitive, optional leading dot).
    public init?(fileExtension: String) {
        let normalized = fileExtension
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
        switch normalized {
        case "wav", "wave":
            self = .wav
        case "mp3":
            self = .mp3
        case "aac":
            self = .aac
        case "flac":
            self = .flac
        case "caf":
            self = .caf
        case "aif", "aiff":
            self = .aiff
        case "m4a":
            self = .m4a
        case "ogg", "oga":
            self = .ogg
        default:
            return nil
        }
    }

    /// Standard MIME type for the format.
    public var mimeType: String {
        switch self {
        case .wav:
            "audio/wav"
        case .mp3:
            "audio/mpeg"
        case .aac:
            "audio/aac"
        case .flac:
            "audio/flac"
        case .caf:
            "audio/x-caf"
        case .aiff:
            "audio/aiff"
        case .m4a:
            "audio/mp4"
        case .ogg:
            "audio/ogg"
        }
    }

    /// Whether Apple's `AVFoundation` natively decodes this format without third-party codecs.
    public var isSupportedByAVFoundation: Bool {
        self != .ogg
    }
}
