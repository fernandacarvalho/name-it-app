import UIKit

/// The seam `ui-screens` calls into for type preselection (SPEC §6.1).
public protocol SubjectClassifying: Sendable {
    func classify(_ image: UIImage) async -> SubjectKind
}
