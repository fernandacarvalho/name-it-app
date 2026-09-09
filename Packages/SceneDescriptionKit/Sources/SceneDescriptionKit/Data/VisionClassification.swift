import UIKit
import Vision
import os

/// Shared Vision classification helper for `VisionDescriber` and
/// `SubjectClassifier` — both need the same "top label" pass (SPEC §2.4:
/// "uma única passada do Vision... serve a três propósitos").
enum VisionClassification {
    struct Label: Sendable {
        let identifier: String
        let confidence: Float
    }

    static func topLabel(for image: UIImage) async -> Label? {
        guard let cgImage = image.cgImage else { return nil }
        return (try? await classify(cgImage)) ?? nil
    }

    /// Thread-safe latch ensuring a continuation is resumed exactly once,
    /// even if two call sites race to resume it (as `VNClassifyImageRequest`
    /// can on the Simulator — see `classify(_:)` below). Not `private` so
    /// it's independently unit-testable without needing to mock Vision's
    /// concrete, non-mockable framework types.
    struct ResumeGuard: Sendable {
        private let hasResumed = OSAllocatedUnfairLock(initialState: false)

        /// Returns `true` the first time it's called; every subsequent call
        /// — including a concurrent one from a different thread — returns
        /// `false`.
        func tryConsume() -> Bool {
            hasResumed.withLock { alreadyResumed in
                guard !alreadyResumed else { return false }
                alreadyResumed = true
                return true
            }
        }
    }

    /// Extracts the best `Label` inside the completion handler, before
    /// resuming — `VNClassificationObservation` isn't `Sendable`, so it
    /// can't cross the continuation boundary under Swift 6 strict
    /// concurrency, but our own `Label` struct is.
    ///
    /// `VNClassifyImageRequest`'s completion handler and `perform(_:)`'s
    /// `throws` are not mutually exclusive on every code path (notably on
    /// the Simulator): `perform` can invoke the completion handler
    /// synchronously with an error and then itself throw for the same
    /// failure, which would resume the continuation twice — a fatal
    /// "SWIFT TASK CONTINUATION MISUSE" trap. `ResumeGuard` makes sure only
    /// one of the two call sites ever actually resumes.
    private static func classify(_ cgImage: CGImage) async throws -> Label? {
        try await withCheckedThrowingContinuation { continuation in
            let resumeGuard = ResumeGuard()

            func resumeOnce(_ result: Result<Label?, Error>) {
                guard resumeGuard.tryConsume() else { return }
                continuation.resume(with: result)
            }

            let request = VNClassifyImageRequest { request, error in
                if let error {
                    resumeOnce(.failure(error))
                    return
                }
                let observations = (request.results as? [VNClassificationObservation]) ?? []
                let best = observations.first { $0.hasMinimumRecall(0.01, forPrecision: 0.9) }
                resumeOnce(.success(best.map { Label(identifier: $0.identifier, confidence: $0.confidence) }))
            }
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                resumeOnce(.failure(error))
            }
        }
    }
}
