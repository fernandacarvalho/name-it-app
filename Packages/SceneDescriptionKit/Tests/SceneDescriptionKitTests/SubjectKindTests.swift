import Testing
import AvailabilityKit
@testable import SceneDescriptionKit

@Suite("SubjectKind")
struct SubjectKindTests {
    @Test("every case has a non-empty promptNoun in every locale", arguments: [GenerationLocale.enUS, .ptBR])
    func everyCaseHasPromptNoun(locale: GenerationLocale) {
        let (sut, _) = makeSUT()
        for kind in sut.allCases {
            #expect(!kind.promptNoun(for: locale).isEmpty)
        }
    }

    @Test("enUS promptNoun matches the English fallback wording")
    func enUSPromptNoun() {
        let (sut, _) = makeSUT()
        #expect(sut.toy.promptNoun(for: .enUS) == "toy")
        #expect(sut.pet.promptNoun(for: .enUS) == "pet")
    }

    @Test("ptBR promptNoun matches the curated Portuguese wording")
    func ptBRPromptNoun() {
        let (sut, _) = makeSUT()
        #expect(sut.toy.promptNoun(for: .ptBR) == "brinquedo")
        #expect(sut.pet.promptNoun(for: .ptBR) == "animal de estimação")
    }
}

@Suite("SceneDescription")
struct SceneDescriptionTests {
    @Test("sentence includes colors when present")
    func sentenceIncludesColors() {
        let (sut, _) = makeSUT(label: "stuffed dog", colors: ["brown", "beige"])
        #expect(sut.sentence == "a stuffed dog, in brown and beige colors")
    }

    @Test("sentence omits color clause when none are known")
    func sentenceOmitsColorsWhenEmpty() {
        let (sut, _) = makeSUT(label: "toy", colors: [])
        #expect(sut.sentence == "a toy")
    }
}

// MARK: - Test Infrastructure

private extension SubjectKindTests {
    typealias SUT = SubjectKind.Type

    /// Empty: the SUT is a pure enum with locale-aware accessors.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (SubjectKind.self, .init())
    }
}

private extension SceneDescriptionTests {
    typealias SUT = SceneDescription

    struct Spies {}

    func makeSUT(label: String, colors: [String]) -> (SUT, Spies) {
        colors.isEmpty
            ? (SceneDescription(label: label), .init())
            : (SceneDescription(label: label, dominantColors: colors), .init())
    }
}
