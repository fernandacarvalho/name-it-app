import UIKit
import FoundationModels
import AvailabilityKit

/// iOS 27 route (SPEC §2.2–§2.4): the photo attaches directly to the prompt.
///
/// TODO(scene-describer): the iOS 27 image-attachment initializer isn't in
/// this SDK snapshot yet — SPEC §2.2's accuracy note ("Os *contratos* acima
/// são estáveis; os *nomes de símbolo* não são") applies literally here.
/// Wire the real attachment call once confirmed against the final SDK; the
/// fork stays isolated to this one file regardless of what the API turns
/// out to be named.
@available(iOS 27.0, *)
struct MultimodalDescriber: SceneDescriber {
    func subjectPrompt(image: UIImage, kind: SubjectKind, locale: GenerationLocale) async throws -> Prompt {
        fatalError("TODO(scene-describer): attach `image` once the iOS 27 SDK ships — see SPEC §2.2.")
    }
}
