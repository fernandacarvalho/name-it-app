import UIKit
import FoundationModels
import AvailabilityKit

/// **The single fork point between iOS 26 and iOS 27** (SPEC §2.3–§2.4,
/// §14.1). Every other package treats both routes identically through this
/// one abstraction — nothing outside `SceneDescriptionKit` may branch on OS
/// version.
///
/// `subjectPrompt` returns only the subject-describing fragment of the
/// prompt (route A embeds the raw image; route B embeds a Vision-produced
/// sentence). The shared suffix — trait instructions and the final
/// "invent 3 names" instruction — is assembled identically for both routes
/// by `gen-engine`, so the eval compares apples to apples (§8.2). `locale`
/// (v0.6, §12, §14.0) selects the language of the model-facing phrasing
/// only — it never leaks route identity, and it never changes what Vision's
/// own classification label says (that stays English regardless, §8.2).
public protocol SceneDescriber: Sendable {
    func subjectPrompt(image: UIImage, kind: SubjectKind, locale: GenerationLocale) async throws -> Prompt
}
