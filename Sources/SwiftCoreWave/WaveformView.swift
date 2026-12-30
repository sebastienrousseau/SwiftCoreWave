// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(SwiftUI)
import SwiftUI

/// Cross-platform, VoiceOver-ready SwiftUI waveform renderer backed by `WaveformDecimator`.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public struct WaveformView: View {
    /// The samples to draw.
    public let samples: [Float]
    /// How the samples are drawn.
    public let mode: WaveformBucketMode
    /// Colour of the bars.
    public let barColor: Color
    /// Space between two bars, in points.
    public let barSpacing: CGFloat
    /// Height of a bar for silence, in points.
    public let minBarHeight: CGFloat
    /// Text read out by assistive technologies.
    public let label: String

    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    /// Creates a view.
    public init(
        samples: [Float],
        mode: WaveformBucketMode = .peak,
        barColor: Color = .accentColor,
        barSpacing: CGFloat = 2,
        minBarHeight: CGFloat = 2,
        label: String = "Audio waveform"
    ) {
        self.samples = samples
        self.mode = mode
        self.barColor = barColor
        self.barSpacing = max(0, barSpacing)
        self.minBarHeight = max(1, minBarHeight)
        self.label = label
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = max(1, Int(proxy.size.width / max(2, barSpacing + 2)))
            let buckets = WaveformDecimator.decimate(
                samples,
                targetBuckets: width,
                mode: mode,
                normalize: true
            )
            let effectiveColor = contrast == .increased ? barColor : barColor.opacity(0.9)

            HStack(alignment: .center, spacing: barSpacing) {
                ForEach(Array(buckets.enumerated()), id: \.offset) { item in
                    let magnitude = CGFloat(min(max(abs(item.element), 0), 1))
                    Capsule()
                        .fill(effectiveColor)
                        .frame(height: max(minBarHeight, magnitude * proxy.size.height))
                        .animation(reduceMotion ? nil : .linear(duration: 0.08), value: item.element)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        guard !samples.isEmpty else { return "Empty" }
        let peak = WaveformDecimator.decimate(samples, targetBuckets: 1, mode: .peak).first ?? 0
        let percent = Int((min(max(peak, 0), 1) * 100).rounded())
        return "\(samples.count) samples, peak amplitude \(percent) percent"
    }
}
#endif
