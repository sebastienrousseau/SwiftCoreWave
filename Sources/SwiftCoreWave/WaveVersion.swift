// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

/// The version of SwiftCoreWave.
public enum WaveVersion {
    /// The version this source belongs to, such as `0.0.9`.
    public static let current = "0.0.9"
}

/// The version under the library's former name.
@available(*, deprecated, message: "Use WaveVersion.current")
public let audioWaveLibVersion = WaveVersion.current // swiftlint:disable:this prefixed_toplevel_constant
