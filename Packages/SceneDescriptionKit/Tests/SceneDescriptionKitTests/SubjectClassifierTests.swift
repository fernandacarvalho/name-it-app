import Testing
@testable import SceneDescriptionKit

/// SPEC §6.1 and CLAUDE.md's toy/pet asymmetry: wrongly saying "pet" makes
/// the model talk about an animal that isn't there, which reads as broken;
/// wrongly saying "toy" is only mildly off. So every ambiguous path here has
/// to land on `.toy`.
@Suite("SubjectClassifier.kind")
struct SubjectClassifierTests {
    @Test("no label at all falls back to toy")
    func noLabelIsToy() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: nil) == .toy)
    }

    @Test("a confident animal label is a pet")
    func confidentAnimalIsPet() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("dog", 0.9)) == .pet)
    }

    @Test("an animal label below the confidence threshold falls back to toy")
    func unconfidentAnimalIsToy() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("dog", 0.4)) == .toy)
    }

    @Test("confidence exactly at the threshold counts as confident")
    func thresholdIsInclusive() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("dog", 0.6)) == .pet)
    }

    @Test("a caller-supplied threshold overrides the default, for F0 calibration (D-08)")
    func thresholdIsConfigurable() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("dog", 0.4), confidenceThreshold: 0.3) == .pet)
    }

    @Test("a label that reads as both animal and plush is a toy, because a teddy bear is not a pet")
    func plushAnimalIsToy() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("teddy bear", 0.95)) == .toy)
        #expect(sut.kind(for: label("stuffedanimal", 0.95)) == .toy)
    }

    @Test("matching ignores case, so a capitalized Vision identifier still resolves")
    func matchingIgnoresCase() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("Dog", 0.9)) == .pet)
        #expect(sut.kind(for: label("Teddy Bear", 0.95)) == .toy)
    }

    @Test("an unrecognized label falls back to toy rather than guessing pet")
    func unknownLabelIsToy() {
        let (sut, _) = makeSUT()
        #expect(sut.kind(for: label("sofa", 0.99)) == .toy)
    }
}

// MARK: - Test Infrastructure

private extension SubjectClassifierTests {
    typealias SUT = SubjectClassifier.Type

    /// Empty: the SUT is the pure half of the classifier, split out so the
    /// §6.1 rule is testable without running a Vision pass.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (SubjectClassifier.self, .init())
    }

    func label(_ identifier: String, _ confidence: Float) -> VisionClassification.Label {
        VisionClassification.Label(identifier: identifier, confidence: confidence)
    }
}
