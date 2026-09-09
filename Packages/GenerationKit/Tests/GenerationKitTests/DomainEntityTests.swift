import Testing
import Foundation
import UIKit
@testable import GenerationKit
import AvailabilityKit
import SceneDescriptionKit

@Suite("Suggestion identity")
struct SuggestionIdentityTests {
    @Test("id is derived from the name, so a card keeps its identity across streaming snapshots (§8.4)")
    func idIsStableAcrossSnapshots() {
        let (sut, _) = makeSUT(first: "Bramblefoot", last: "Snugglewick")
        let sameNameLaterSnapshot = Suggestion(
            firstName: "Bramblefoot",
            lastName: "Snugglewick",
            reason: "a fuller reason arriving in a later snapshot",
            emoji: "🐻"
        )

        #expect(sut.id == sameNameLaterSnapshot.id)
    }

    @Test("different names get different ids, so sibling cards don't collide")
    func differentNamesGetDifferentIds() {
        let (first, _) = makeSUT(first: "Bramblefoot", last: "Snugglewick")
        let (second, _) = makeSUT(first: "Wigglesworth", last: "Windfoot")

        #expect(first.id != second.id)
    }

    @Test("id is non-empty for a well-formed suggestion")
    func idIsNonEmpty() {
        let (sut, _) = makeSUT(first: "Bramblefoot", last: "Snugglewick")
        #expect(!sut.id.isEmpty)
    }
}

@Suite("Trait.displayName")
struct TraitDisplayNameTests {
    @Test("every trait has a non-empty display name in both locales", arguments: GenerationKit.Trait.allCases)
    func everyTraitHasDisplayName(trait: GenerationKit.Trait) {
        let (sut, _) = makeSUT(trait: trait)

        #expect(!text(sut.displayName).isEmpty)
        #expect(!text(sut.displayName, locale: .ptBR).isEmpty)
    }

    @Test("display names are distinct across traits, so the chips don't read alike")
    func displayNamesAreDistinct() {
        let names = GenerationKit.Trait.allCases.map { text($0.displayName) }
        #expect(Set(names).count == GenerationKit.Trait.allCases.count)
    }

    @Test("displayName is the UI label and stays separate from the model-facing promptWord")
    func displayNameIsSeparateFromPromptWord() {
        let (sut, _) = makeSUT(trait: .superStrong)

        #expect(text(sut.displayName) == "Super Strong")
        #expect(sut.promptWord(for: .enUS) != text(sut.displayName))
    }
}

@Suite("NamingOutcome")
struct NamingOutcomeTests {
    @Test("pairs a request with the generation it produced, so later rounds keep the same photo")
    func pairsRequestWithGeneration() {
        let (sut, _) = makeSUT()

        #expect(sut.request.kind == .pet)
        #expect(sut.generation.batch.suggestions.count == 3)
        #expect(sut.generation.sessionHandle.round == 1)
    }
}

// MARK: - Test Infrastructure

private extension Locale {
    static let enUS = Locale(identifier: "en_US")
    static let ptBR = Locale(identifier: "pt_BR")
}

/// Resolves against a pinned locale: `String(localized:)` alone follows the
/// machine's language, which made these assertions pass or fail depending on
/// the developer's device.
private func text(_ resource: LocalizedStringResource, locale: Locale = .enUS) -> String {
    var resource = resource
    resource.locale = locale
    return String(localized: resource)
}

private extension SuggestionIdentityTests {
    typealias SUT = Suggestion

    struct Spies {}

    func makeSUT(first: String, last: String) -> (SUT, Spies) {
        (Suggestion(firstName: first, lastName: last, reason: "Because he naps a lot", emoji: "🐻"), .init())
    }
}

private extension TraitDisplayNameTests {
    typealias SUT = GenerationKit.Trait

    struct Spies {}

    func makeSUT(trait: GenerationKit.Trait) -> (SUT, Spies) {
        (trait, .init())
    }
}

private extension NamingOutcomeTests {
    typealias SUT = NamingOutcome

    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        let outcome = NamingOutcome(
            request: NamingRequest(image: UIImage(), kind: .pet, traits: [.brave]),
            generation: GenerationOutcome(batch: BatchFixture.batch(), sessionHandle: NamingSessionHandle())
        )
        return (outcome, .init())
    }
}
