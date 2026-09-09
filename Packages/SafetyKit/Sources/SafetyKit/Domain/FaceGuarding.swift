import UIKit

/// SPEC §9.4 — a human face occupying a significant area triggers a nudge
/// ("photo of just the pet?"), never a hard block. `ui-screens` owns the
/// nudge UI/copy; this package owns the detection + threshold decision.
public protocol FaceGuarding: Sendable {
    func hasProminentHumanFace(in image: UIImage) async -> Bool
}
