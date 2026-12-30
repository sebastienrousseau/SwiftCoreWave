// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Feeds arbitrary bytes to every parser that reads files the library did not write.
@_cdecl("LLVMFuzzerTestOneInput")
public func fuzzOneInput(_ data: UnsafePointer<UInt8>, _ size: Int) -> Int32 {
  let input = Data(bytes: data, count: size)

  _ = AudioHeaderValidator.detectFormat(from: input)
  for format in AudioFormat.allCases {
    _ = try? AudioHeaderValidator.validate(data: input, expectedFormat: format)
  }

  if let header = try? WAVCodec.parseHeader(from: input) {
    // A header the parser accepts has to describe bytes that are there.
    precondition(header.dataOffset + header.dataByteCount <= size)
    _ = header.durationSeconds
  }
  if let decoded = try? WAVCodec.decodePCM16(from: input) {
    let samples = decoded.samples.map { Float($0) / 32768 }
    _ = WaveformDecimator.decimate(samples, targetBuckets: 16, mode: .peak, normalize: true)
    var meter = WaveformStreamAccumulator(windowCapacity: 64)
    _ = meter.append(samples)
  }

  // Any bit pattern is a possible Float sample: NaN, infinities, subnormals.
  let floats = stride(from: 0, to: size - size % 4, by: 4).map { offset in
    Float(bitPattern: (0..<4).reduce(UInt32(0)) { $0 | UInt32(data[offset + $1]) << (8 * $1) })
  }
  _ = WAVCodec.floatToPCM16(floats)
  _ = WaveformDecimator.envelope(floats, targetBuckets: 8)
  return 0
}
