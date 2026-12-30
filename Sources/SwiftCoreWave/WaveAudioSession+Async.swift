// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

#if canImport(AVFoundation)
import Foundation

public extension WaveAudioSession {
    /// Asynchronously loads waveform samples using Swift Concurrency.
    ///
    /// - Parameter config: Chunking and memory limits for decoding.
    /// - Returns: The decoded single-channel `Float` sample array.
    func loadSamples(config: AudioProcessingConfig = .default) async throws -> [Float] {
        try await withCheckedThrowingContinuation { continuation in
            let bridge = AsyncDelegateBridge(continuation: continuation)
            self.delegate = bridge
            // Retain the bridge until the callback completes.
            bridge.retainSelf()
            self.createSampleData(config: config)
        }
    }
}

private final class AsyncDelegateBridge: WaveAudioSessionDelegate {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<[Float], Error>?
    private var strongSelf: AsyncDelegateBridge?

    init(continuation: CheckedContinuation<[Float], Error>) {
        self.continuation = continuation
    }

    func retainSelf() {
        lock.lock()
        strongSelf = self
        lock.unlock()
    }

    func sampleProcessed(provider: WaveAudioSession) {
        finish(with: .success(provider.sampleData ?? []))
    }

    func statusUpdated(provider _: WaveAudioSession, withError error: Error) {
        finish(with: .failure(error))
    }

    private func finish(with result: Result<[Float], Error>) {
        lock.lock()
        let pending = continuation
        continuation = nil
        strongSelf = nil
        lock.unlock()
        pending?.resume(with: result)
    }
}
#endif
