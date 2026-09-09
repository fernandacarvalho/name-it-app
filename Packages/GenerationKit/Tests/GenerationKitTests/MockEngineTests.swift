import Testing
import UIKit
@testable import GenerationKit
import AvailabilityKit
import SceneDescriptionKit

@Suite("MockEngine")
struct MockEngineTests {
    @Test("always returns exactly 3 suggestions")
    func returnsThreeSuggestions() async throws {
        let (sut, _) = makeSUT()
        let outcome = try await sut.generate(for: request())
        #expect(outcome.batch.suggestions.count == 3)
    }

    @Test("regenerate avoids names already seen")
    func regenerateAvoidsPreviousNames() async throws {
        let (sut, _) = makeSUT()
        let first = try await sut.generate(for: request())
        let previousNames = first.batch.suggestions.map(\.firstName)

        let second = try await sut.regenerate(using: first.sessionHandle, request: request(), avoiding: previousNames)

        #expect(Set(second.batch.suggestions.map(\.firstName)).intersection(previousNames).isEmpty)
    }

    @Test("session handle round increments on regenerate")
    func sessionHandleRoundIncrements() async throws {
        let (sut, _) = makeSUT()
        let first = try await sut.generate(for: request())

        let second = try await sut.regenerate(using: first.sessionHandle, request: request(), avoiding: [])

        #expect(second.sessionHandle.round == first.sessionHandle.round + 1)
    }

    @Test("pt-BR locale returns Portuguese-flavored names")
    func ptBRLocaleReturnsPortugueseNames() async throws {
        let (english, _) = makeSUT(locale: .enUS)
        let (portuguese, _) = makeSUT(locale: .ptBR)

        let ptNames = Set(try await portuguese.generate(for: request()).batch.suggestions.map(\.firstName))
        let enNames = Set(try await english.generate(for: request()).batch.suggestions.map(\.firstName))

        #expect(ptNames.isDisjoint(with: enNames))
    }
}

@Suite("Trait")
struct TraitTests {
    @Test("promptList joins multiple traits with a comma", arguments: [GenerationLocale.enUS, .ptBR])
    func promptListJoinsTraits(locale: GenerationLocale) {
        let traits: [GenerationKit.Trait] = [.brave, .sleepy]
        let list = traits.promptList(for: locale)
        #expect(list.contains(", "))
        #expect(!list.isEmpty)
    }

    @Test("promptWord is non-empty and distinct across locales for every trait", arguments: GenerationKit.Trait.allCases)
    func promptWordDistinctAcrossLocales(trait: GenerationKit.Trait) {
        let en = trait.promptWord(for: .enUS)
        let pt = trait.promptWord(for: .ptBR)
        #expect(!en.isEmpty)
        #expect(!pt.isEmpty)
        #expect(en != pt)
    }
}

@Suite("SessionInstructions")
struct SessionInstructionsTests {
    @Test("text is non-empty for every locale", arguments: [GenerationLocale.enUS, .ptBR])
    func textIsNonEmpty(locale: GenerationLocale) {
        let (sut, _) = makeSUT()
        #expect(!sut.text(for: locale).isEmpty)
    }

    @Test("English and Portuguese instructions differ")
    func textDiffersByLocale() {
        let (sut, _) = makeSUT()
        #expect(sut.text(for: .enUS) != sut.text(for: .ptBR))
    }
}

/// `Prompt` (FoundationModels) exposes no introspection API at this SDK
/// snapshot (see `SceneDescriptionKitTests/VisionDescriberTests.swift`'s
/// identical note), so the engine's locale-aware sentence fragments are
/// covered directly rather than through a built `Prompt`. They're `static`
/// for exactly this reason.
@Suite("FoundationModelsEngine prompt fragments")
struct FoundationModelsEnginePromptFragmentTests {
    @Test("traits fragment is non-empty, carries the traits, and differs by locale")
    func traitsFragmentDiffersByLocale() {
        let (sut, _) = makeSUT()
        let en = sut.traitsFragment(traits: "brave, sleepy", locale: .enUS)
        let pt = sut.traitsFragment(traits: "corajoso, sonolento", locale: .ptBR)

        #expect(en.contains("brave, sleepy"))
        #expect(pt.contains("corajoso, sonolento"))
        #expect(en != pt)
    }

    @Test("avoid-previous fragment is non-empty, carries the names, and differs by locale")
    func avoidPreviousFragmentDiffersByLocale() {
        let (sut, _) = makeSUT()
        let en = sut.avoidPreviousFragment(previousNames: "Wigglesworth", locale: .enUS)
        let pt = sut.avoidPreviousFragment(previousNames: "Ventinho", locale: .ptBR)

        #expect(en.contains("Wigglesworth"))
        #expect(pt.contains("Ventinho"))
        #expect(en != pt)
    }

    @Test("invent-three fragment is non-empty and differs by locale")
    func inventThreeFragmentDiffersByLocale() {
        let (sut, _) = makeSUT()
        #expect(!sut.inventThreeFragment(locale: .enUS).isEmpty)
        #expect(!sut.inventThreeFragment(locale: .ptBR).isEmpty)
        #expect(sut.inventThreeFragment(locale: .enUS) != sut.inventThreeFragment(locale: .ptBR))
    }
}

// MARK: - Test Infrastructure

private extension MockEngineTests {
    typealias SUT = MockEngine

    /// Empty: the mock engine is deterministic by construction and has no
    /// collaborators to double.
    struct Spies {}

    func makeSUT(locale: GenerationLocale = .enUS) -> (SUT, Spies) {
        (MockEngine(locale: locale), .init())
    }

    func request() -> NamingRequest {
        NamingRequest(image: UIImage(), kind: .toy, traits: [.brave, .sleepy])
    }
}

private extension SessionInstructionsTests {
    typealias SUT = SessionInstructions.Type

    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (SessionInstructions.self, .init())
    }
}

private extension FoundationModelsEnginePromptFragmentTests {
    typealias SUT = FoundationModelsEngine.Type

    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (FoundationModelsEngine.self, .init())
    }
}
