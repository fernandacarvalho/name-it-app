import Testing
import UIKit
import AvailabilityKit
@testable import SceneDescriptionKit

/// A smoke test, not a coverage claim: `VisionDescriber` is one of the Apple
/// adapters CLAUDE.md excludes from the coverage target. `Prompt`
/// (FoundationModels) exposes no public API to inspect its built text at
/// this SDK snapshot, so what's observable is that `subjectPrompt` completes
/// without throwing for every `(kind, locale)` combination — route- and
/// locale-parity of the *call*, not a string comparison. The locale-aware
/// wording itself is covered directly on `SubjectKind.promptNoun` in
/// `SubjectKindTests`.
@Suite("VisionDescriber")
struct VisionDescriberTests {
    @Test(
        "subjectPrompt succeeds for every kind/locale combination",
        arguments: SubjectKind.allCases, [GenerationLocale.enUS, .ptBR]
    )
    func subjectPromptSucceeds(kind: SubjectKind, locale: GenerationLocale) async throws {
        let (sut, _) = makeSUT()
        _ = try await sut.subjectPrompt(image: .solid(size: CGSize(width: 8, height: 8)), kind: kind, locale: locale)
    }
}

// MARK: - Test Infrastructure

private extension VisionDescriberTests {
    typealias SUT = VisionDescriber

    /// Empty: the describer's collaborator is Vision itself, which is the
    /// reason this file is a smoke test rather than a unit test.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (VisionDescriber(), .init())
    }
}

private extension UIImage {
    static func solid(size: CGSize, color: UIColor = .systemBlue) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
