import Foundation

@_cdecl("LLVMFuzzerTestOneInput")
public func fuzzOneInput(_ data: UnsafePointer<UInt8>, _ size: Int) -> Int32 {
  // Pure-Swift PCM/float normalization boundary fuzzer (AVFoundation is Apple-only).
  let bytes = Array(UnsafeBufferPointer(start: data, count: size))
  let count = bytes.count / 4
  guard count > 0 else { return 0 }
  var samples: [Float] = []
  samples.reserveCapacity(count)
  for i in 0..<count {
    let word = UInt32(bytes[i * 4])
      | (UInt32(bytes[i * 4 + 1]) << 8)
      | (UInt32(bytes[i * 4 + 2]) << 16)
      | (UInt32(bytes[i * 4 + 3]) << 24)
    let value = Float(bitPattern: word)
    if value.isFinite { samples.append(value) }
  }
  let maxVal = samples.max() ?? 0
  let minVal = samples.min() ?? 0
  let range = maxVal - minVal
  _ = range > 0 ? 1.0 / range : 0.0
  return 0
}
