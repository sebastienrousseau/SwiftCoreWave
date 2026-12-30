// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Musical pitch-shift helpers for adaptive audio cues (for example, rising combo chimes).
public enum PitchScale: String, CaseIterable, Codable, Sendable {
    /// Five notes per octave, without semitones.
    case pentatonic
    /// The seven notes of the major scale.
    case major
    /// All twelve semitones.
    case chromatic

    /// Semitone offsets above the root pitch for one octave and beyond.
    public var semitones: [Double] {
        switch self {
        case .pentatonic:
            [0, 2, 4, 7, 9, 12]
        case .major:
            [0, 2, 4, 5, 7, 9, 11, 12]
        case .chromatic:
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
        }
    }

    /// Returns a bounded playback rate multiplier (`0.5...2.0`) for a 1-based combo step.
    public func playbackRate(forStep step: Int) -> Float {
        let offsets = semitones
        let clampedIndex = min(offsets.count - 1, max(0, step - 1))
        let rate = pow(2.0, offsets[clampedIndex] / 12.0)
        return Float(min(2.0, max(0.5, rate)))
    }
}
