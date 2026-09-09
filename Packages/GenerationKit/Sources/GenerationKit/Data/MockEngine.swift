import Foundation
import AvailabilityKit

/// Deterministic fake `NameEngine` — backs previews, tests, and demoing the
/// app on a simulator or ineligible hardware (§14.1). Also requires an
/// image, same as `FoundationModelsEngine`, so previews/tests never exercise
/// a path production doesn't have (INV-01).
///
/// Locale-aware since v0.6 (§12, §14.0): a pt-BR device must see Portuguese
/// canned names in every mock-backed preview/demo, same as the live engine —
/// otherwise the English-everywhere-on-pt-BR bug just moves from the model
/// to the fixture data. Defaults to resolving the live device locale so
/// `GenerationKitFactory.mock()` stays a plain `MockEngine()`, but accepts an
/// explicit `locale` for deterministic previews/tests.
///
/// Internal: `GenerationKitFactory.mock()` is the way in, same as the live
/// engine — a Data-layer type never leaves the package (CLAUDE.md: only
/// Domain protocols/entities and the factory are public).
struct MockEngine: NameEngine {
    private let locale: GenerationLocale

    init(locale: GenerationLocale = AvailabilityKitFactory.liveGenerationLocale().generationLocale) {
        self.locale = locale
    }

    func generate(for request: NamingRequest) async throws -> GenerationOutcome {
        GenerationOutcome(batch: Self.batch(for: request, avoiding: [], locale: locale), sessionHandle: NamingSessionHandle())
    }

    func regenerate(using handle: NamingSessionHandle, request: NamingRequest, avoiding previousNames: [String]) async throws -> GenerationOutcome {
        let nextHandle = NamingSessionHandle(id: handle.round < 3 ? handle.id : UUID(), round: handle.round + 1)
        return GenerationOutcome(batch: Self.batch(for: request, avoiding: previousNames, locale: locale), sessionHandle: nextHandle)
    }

    private static func batch(for request: NamingRequest, avoiding previousNames: [String], locale: GenerationLocale) -> Batch {
        let pool = pool(for: locale)
        let available = pool.filter { !previousNames.contains($0.firstName) }
        let chosen = Array((available.isEmpty ? pool : available).prefix(3))
        return Batch(suggestions: chosen)
    }

    private static func pool(for locale: GenerationLocale) -> [Suggestion] {
        switch locale {
        case .enUS: enUSPool
        case .ptBR: ptBRPool
        }
    }

    private static let enUSPool = [
        Suggestion(firstName: "Bramblefoot", lastName: "Snugglewick the Brave", reason: "Because he giggles himself to sleep", emoji: "🐻"),
        Suggestion(firstName: "Wigglesworth", lastName: "Windfoot", reason: "Because she zooms everywhere", emoji: "🐰"),
        Suggestion(firstName: "Pemberly", lastName: "Marmalade Jr.", reason: "Because he loves a good nap", emoji: "🐶"),
        Suggestion(firstName: "Tumbleton", lastName: "Sparklepaws", reason: "Because she never stops exploring", emoji: "✨"),
        Suggestion(firstName: "Buttercrisp", lastName: "the Mighty", reason: "Because he's stronger than he looks", emoji: "💪")
    ]

    private static let ptBRPool = [
        Suggestion(firstName: "Farofinha", lastName: "Sorridela a Corajosa", reason: "Porque ela ri até dormir", emoji: "🐻"),
        Suggestion(firstName: "Ventinho", lastName: "Pé-Ligeiro", reason: "Porque ele corre por toda parte", emoji: "🐰"),
        Suggestion(firstName: "Marmeladinho", lastName: "Cochilão Jr.", reason: "Porque ela adora uma boa soneca", emoji: "🐶"),
        Suggestion(firstName: "Cambalhota", lastName: "Patinhas Brilhantes", reason: "Porque ele nunca para de explorar", emoji: "✨"),
        Suggestion(firstName: "Bolinho", lastName: "o Poderoso", reason: "Porque ela é mais forte do que parece", emoji: "💪")
    ]
}
