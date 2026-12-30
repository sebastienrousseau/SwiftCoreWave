// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation

/// Errors thrown while parsing or encoding RIFF/WAVE PCM payloads.
public enum WAVCodecError: Error, Equatable, Sendable {
    /// There are too few bytes to hold a header.
    case dataTooShort
    /// The bytes are not a RIFF container with WAVE content.
    case invalidContainer
    /// The audio is not integer PCM; the value is the format code found.
    case unsupportedFormat(UInt16)
    /// A parameter is out of range, such as no channels or a sample rate of 0.
    case invalidParameters
    /// The container has no `data` chunk.
    case missingDataChunk
    /// The `data` chunk claims more bytes than there are.
    case truncatedDataChunk
    /// The samples are not 16 bits wide; the value is the width found.
    case unsupportedBitDepth(UInt16)
}

/// Parsed canonical metadata for an uncompressed RIFF/WAVE PCM stream.
public struct WAVHeader: Equatable, Sendable {
    /// Format code from the `fmt` chunk; 1 is integer PCM.
    public let audioFormat: UInt16
    /// Number of channels.
    public let channels: UInt16
    /// Frames per second.
    public let sampleRate: UInt32
    /// Width of one sample in bits.
    public let bitsPerSample: UInt16
    /// Offset of the first sample from the start of the file, in bytes.
    public let dataOffset: Int
    /// Length of the samples in bytes.
    public let dataByteCount: Int

    /// Number of frames; one frame holds one sample per channel.
    public var frameCount: Int {
        let bytesPerFrame = Int(channels) * max(1, Int(bitsPerSample) / 8)
        guard bytesPerFrame > 0 else { return 0 }
        return dataByteCount / bytesPerFrame
    }

    /// Length of the audio in seconds.
    public var durationSeconds: Double {
        guard sampleRate > 0 else { return 0 }
        return Double(frameCount) / Double(sampleRate)
    }
}

/// Pure-Swift, zero-dependency RIFF/WAVE PCM16 codec and sample conversion utilities.
public enum WAVCodec {
    private static let headerSize = 44
    private static let pcmFormat: UInt16 = 1

    /// Parses and validates a RIFF/WAVE PCM header without assuming fixed chunk ordering.
    public static func parseHeader(from data: Data) throws -> WAVHeader {
        guard data.count >= 12 else { throw WAVCodecError.dataTooShort }
        let bytes = [UInt8](data)
        guard matchesASCII(bytes, offset: 0, "RIFF"), matchesASCII(bytes, offset: 8, "WAVE") else {
            throw WAVCodecError.invalidContainer
        }

        var cursor = 12
        var fmt: FmtChunk?
        var dataRange: (offset: Int, count: Int)?

        while cursor + 8 <= bytes.count {
            let chunkSize = Int(readUInt32LE(bytes, offset: cursor + 4))
            let payloadStart = cursor + 8
            guard chunkSize >= 0, payloadStart <= bytes.count - chunkSize else {
                throw WAVCodecError.truncatedDataChunk
            }
            if matchesASCII(bytes, offset: cursor, "fmt ") {
                fmt = try parseFmtChunk(bytes: bytes, offset: payloadStart, size: chunkSize)
            } else if matchesASCII(bytes, offset: cursor, "data") {
                dataRange = (payloadStart, chunkSize)
                if fmt != nil { break }
            }
            let paddedSize = chunkSize + (chunkSize & 1)
            if payloadStart + paddedSize > bytes.count { break }
            cursor = payloadStart + paddedSize
        }

        guard let parsedFmt = fmt else { throw WAVCodecError.invalidContainer }
        guard let range = dataRange else { throw WAVCodecError.missingDataChunk }
        return WAVHeader(
            audioFormat: parsedFmt.format,
            channels: parsedFmt.channels,
            sampleRate: parsedFmt.sampleRate,
            bitsPerSample: parsedFmt.bitsPerSample,
            dataOffset: range.offset,
            dataByteCount: range.count
        )
    }

    private struct FmtChunk {
        let format: UInt16
        let channels: UInt16
        let sampleRate: UInt32
        let bitsPerSample: UInt16
    }

    private static func parseFmtChunk(bytes: [UInt8], offset: Int, size: Int) throws -> FmtChunk {
        guard size >= 16 else { throw WAVCodecError.dataTooShort }
        let format = readUInt16LE(bytes, offset: offset)
        guard format == pcmFormat else { throw WAVCodecError.unsupportedFormat(format) }
        let channels = readUInt16LE(bytes, offset: offset + 2)
        let sampleRate = readUInt32LE(bytes, offset: offset + 4)
        let bitsPerSample = readUInt16LE(bytes, offset: offset + 14)
        guard channels > 0, sampleRate > 0, bitsPerSample > 0, bitsPerSample % 8 == 0 else {
            throw WAVCodecError.invalidParameters
        }
        return FmtChunk(
            format: format,
            channels: channels,
            sampleRate: sampleRate,
            bitsPerSample: bitsPerSample
        )
    }

    /// Encodes signed 16-bit PCM samples into a canonical 44-byte RIFF/WAVE payload.
    public static func encodePCM16(
        samples: [Int16],
        sampleRate: UInt32,
        channels: UInt16 = 1
    ) throws -> Data {
        guard sampleRate > 0, channels > 0, samples.count.isMultiple(of: Int(channels)) else {
            throw WAVCodecError.invalidParameters
        }
        let dataBytes = samples.count * 2
        guard dataBytes <= Int(UInt32.max) - (headerSize - 8) else {
            throw WAVCodecError.invalidParameters
        }

        let bitsPerSample: UInt16 = 16
        let blockAlign = channels &* (bitsPerSample / 8)
        let byteRate = sampleRate &* UInt32(blockAlign)
        let riffSize = UInt32(36 + dataBytes)

        var bytes = [UInt8]()
        bytes.reserveCapacity(headerSize + dataBytes)
        bytes.append(contentsOf: Array("RIFF".utf8))
        appendUInt32LE(riffSize, to: &bytes)
        bytes.append(contentsOf: Array("WAVE".utf8))
        bytes.append(contentsOf: Array("fmt ".utf8))
        appendUInt32LE(16, to: &bytes)
        appendUInt16LE(pcmFormat, to: &bytes)
        appendUInt16LE(channels, to: &bytes)
        appendUInt32LE(sampleRate, to: &bytes)
        appendUInt32LE(byteRate, to: &bytes)
        appendUInt16LE(blockAlign, to: &bytes)
        appendUInt16LE(bitsPerSample, to: &bytes)
        bytes.append(contentsOf: Array("data".utf8))
        appendUInt32LE(UInt32(dataBytes), to: &bytes)

        for sample in samples {
            appendUInt16LE(UInt16(bitPattern: sample), to: &bytes)
        }
        return Data(bytes)
    }

    /// Decodes a RIFF/WAVE PCM16 buffer into its parsed header and signed samples.
    public static func decodePCM16(from data: Data) throws -> (header: WAVHeader, samples: [Int16]) {
        let header = try parseHeader(from: data)
        guard header.bitsPerSample == 16 else {
            throw WAVCodecError.unsupportedBitDepth(header.bitsPerSample)
        }
        let bytes = [UInt8](data)
        let end = header.dataOffset + header.dataByteCount
        guard end <= bytes.count else { throw WAVCodecError.truncatedDataChunk }
        let sampleCount = header.dataByteCount / 2
        var samples = [Int16]()
        samples.reserveCapacity(sampleCount)
        var offset = header.dataOffset
        for _ in 0 ..< sampleCount {
            samples.append(Int16(bitPattern: readUInt16LE(bytes, offset: offset)))
            offset += 2
        }
        return (header, samples)
    }

    /// Converts normalized floating-point samples (`-1.0...1.0`) to clamped PCM16.
    public static func floatToPCM16(_ samples: [Float]) -> [Int16] {
        samples.map { value in
            guard value.isFinite else { return 0 }
            let clamped = min(1.0, max(-1.0, value))
            return Int16((clamped * Float(Int16.max)).rounded())
        }
    }

    /// Converts signed PCM16 samples to normalized floating-point (`-1.0...1.0`).
    public static func pcm16ToFloat(_ samples: [Int16]) -> [Float] {
        let scale = Float(Int16.max)
        return samples.map { min(1.0, max(-1.0, Float($0) / scale)) }
    }

    private static func matchesASCII(_ bytes: [UInt8], offset: Int, _ tag: StaticString) -> Bool {
        let count = tag.utf8CodeUnitCount
        guard offset >= 0, offset + count <= bytes.count else { return false }
        return tag.withUTF8Buffer { buffer in
            for index in 0 ..< count where bytes[offset + index] != buffer[index] {
                return false
            }
            return true
        }
    }

    private static func readUInt16LE(_ bytes: [UInt8], offset: Int) -> UInt16 {
        UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
    }

    private static func readUInt32LE(_ bytes: [UInt8], offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    private static func appendUInt16LE(_ value: UInt16, to bytes: inout [UInt8]) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }

    private static func appendUInt32LE(_ value: UInt32, to bytes: inout [UInt8]) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        bytes.append(UInt8(truncatingIfNeeded: value >> 16))
        bytes.append(UInt8(truncatingIfNeeded: value >> 24))
    }
}
