import UIKit
import FoundationModels
import AvailabilityKit

/// iOS 26 route (SPEC §2.4, §8.2 route B): a single Vision pass stands in
/// for the photo. Deliberately generic — "taxonomy label + dominant colors",
/// per §2.3's documented iOS 26 quality ceiling, not equivalence with §27.
struct VisionDescriber: SceneDescriber {
    func subjectPrompt(image: UIImage, kind: SubjectKind, locale: GenerationLocale) async throws -> Prompt {
        // Vision's own classification label stays English regardless of
        // `locale` — Vision doesn't localize taxonomy labels (SPEC §8.2).
        let label = await VisionClassification.topLabel(for: image)?.identifier
            .replacingOccurrences(of: "_", with: " ") ?? kind.promptNoun(for: locale)
        let description = SceneDescription(label: label)
        return Prompt {
            "A child has a \(kind.promptNoun(for: locale)): \(description.sentence)."
        }
    }
}
