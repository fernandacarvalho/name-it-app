import UIKit
import Vision

/// Live `FaceGuarding` via a single Vision face-rectangles pass, run
/// alongside the SubjectClassifier's own Vision pass (SceneDescriptionKit) —
/// see SPEC §2.4 on why these are separate concerns sharing one photo.
struct FaceGuard: FaceGuarding {
    /// A face is "prominent" once it covers this fraction of the frame.
    /// TODO(content-safety): calibrate against real photos in F0/F3.
    private let significantAreaThreshold: CGFloat = 0.08

    func hasProminentHumanFace(in image: UIImage) async -> Bool {
        guard let cgImage = image.cgImage else { return false }
        let boundingBoxes = (try? await detectFaceBoundingBoxes(in: cgImage)) ?? []
        return boundingBoxes.contains { $0.width * $0.height >= significantAreaThreshold }
    }

    /// Returns bounding boxes rather than `[VNFaceObservation]` directly —
    /// `VNFaceObservation` isn't `Sendable`, so it can't cross the
    /// continuation boundary under Swift 6 strict concurrency. `CGRect` is.
    private func detectFaceBoundingBoxes(in cgImage: CGImage) async throws -> [CGRect] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectFaceRectanglesRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let observations = (request.results as? [VNFaceObservation]) ?? []
                continuation.resume(returning: observations.map(\.boundingBox))
            }
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
