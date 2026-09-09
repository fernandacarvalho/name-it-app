import UIKit
import SceneDescriptionKit

/// INV-01: the image is a non-optional, required part of construction —
/// generating without a photo is impossible by type, not by validation.
public struct NamingRequest: Sendable {
    public let image: UIImage
    public let kind: SubjectKind
    public let traits: [Trait]

    /// INV-02: 1...3 traits, enforced by `ui-screens` before this type is
    /// even constructed — this initializer trusts its caller rather than
    /// re-validating, since the UI can't produce an invalid count by
    /// construction (trait grid disabled below 1, capped at 3).
    public init(image: UIImage, kind: SubjectKind, traits: [Trait]) {
        self.image = image
        self.kind = kind
        self.traits = traits
    }
}
