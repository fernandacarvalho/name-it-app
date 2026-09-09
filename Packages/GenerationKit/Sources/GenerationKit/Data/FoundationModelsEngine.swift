import Foundation
import FoundationModels
import AvailabilityKit
import SceneDescriptionKit
import SafetyKit

/// Live `NameEngine`. An `actor` (not a singleton — one instance is created
/// per app run inside `GenerationKitFactory.live()` and injected down,
/// never reached for globally) so concurrent access to the session table is
/// safe under Swift 6 strict concurrency.
actor FoundationModelsEngine: NameEngine {
    /// §9.1 layer 6: how many times a rejected batch is silently regenerated
    /// before the request is failed. The user never sees the retries.
    static let maxFilterAttempts = 3

    private var sessions: [UUID: LanguageModelSession] = [:]
    private let sceneDescriber: any SceneDescriber
    private let nameFilter: any NameFiltering
    private let locale: GenerationLocale

    init(sceneDescriber: any SceneDescriber, nameFilter: any NameFiltering, locale: GenerationLocale) {
        self.sceneDescriber = sceneDescriber
        self.nameFilter = nameFilter
        self.locale = locale
    }

    private func makeSession() -> LanguageModelSession {
        LanguageModelSession(instructions: SessionInstructions.text(for: locale))
    }

    func generate(for request: NamingRequest) async throws -> GenerationOutcome {
        let session = makeSession()
        let handle = NamingSessionHandle(round: 1)
        sessions[handle.id] = session
        session.prewarm()
        let batch = try await generateAcceptedBatch(session: session, request: request, avoiding: [])
        return GenerationOutcome(batch: batch, sessionHandle: handle)
    }

    func regenerate(using handle: NamingSessionHandle, request: NamingRequest, avoiding previousNames: [String]) async throws -> GenerationOutcome {
        // §8.6 policy lives in `SessionRouting`; this only applies it.
        let session: LanguageModelSession
        let nextHandle: NamingSessionHandle

        switch SessionRouting.next(after: handle, hasLiveSession: sessions[handle.id] != nil) {
        case let .reuse(reusedHandle):
            session = sessions[handle.id] ?? makeSession()
            nextHandle = reusedHandle
            sessions[reusedHandle.id] = session
        case let .fresh(freshHandle):
            session = makeSession()
            nextHandle = freshHandle
            sessions[freshHandle.id] = session
            sessions[handle.id] = nil
        }

        do {
            let batch = try await generateAcceptedBatch(session: session, request: request, avoiding: previousNames)
            return GenerationOutcome(batch: batch, sessionHandle: nextHandle)
        } catch let error as LanguageModelSession.GenerationError {
            if case .exceededContextWindowSize = error {
                // The user must never learn a context window exists (§8.6):
                // recreate silently and retry once with a fresh session.
                let freshSession = makeSession()
                let freshHandle = NamingSessionHandle(round: 1)
                sessions[freshHandle.id] = freshSession
                let batch = try await generateAcceptedBatch(session: freshSession, request: request, avoiding: previousNames)
                return GenerationOutcome(batch: batch, sessionHandle: freshHandle)
            }
            throw error
        }
    }

    /// Generates a batch and applies the silent-retry policy (§9.1 layer 6):
    /// any suggestion `nameFilter` rejects is regenerated, never shown.
    ///
    /// TODO(gen-engine): this uses `respond(to:generating:)`, which waits for
    /// the full `Batch` rather than exposing `streamResponse`'s progressive
    /// snapshots to Presentation for real streaming UI — see NameEngine.swift's
    /// TODO and SPEC §8.4. Per-suggestion retry (vs. whole-batch retry,
    /// implemented here) is F3 refinement.
    private func generateAcceptedBatch(session: LanguageModelSession, request: NamingRequest, avoiding previousNames: [String]) async throws -> Batch {
        let subject = try await sceneDescriber.subjectPrompt(image: request.image, kind: request.kind, locale: locale)
        let prompt = Prompt {
            subject
            Self.traitsFragment(traits: request.traits.promptList(for: locale), locale: locale)
            if !previousNames.isEmpty {
                Self.avoidPreviousFragment(previousNames: previousNames.joined(separator: ", "), locale: locale)
            } else {
                Self.inventThreeFragment(locale: locale)
            }
        }

        let options = GenerationOptions(sampling: .random(top: 50), temperature: 1.0)

        for _ in 0..<Self.maxFilterAttempts {
            let batch = try await session.respond(to: prompt, generating: Batch.self, options: options).content
            if BatchAcceptance.allAccepted(batch, by: nameFilter) {
                return batch
            }
        }
        throw GenerationKitError.filterExhaustedRetries
    }

    // MARK: - Locale-aware prompt fragments (v0.6, §12, §14.0)
    //
    // Everything the model reads must ship in both languages, not just
    // `SessionInstructions` and `promptList` — these three sentences are the
    // rest of what's assembled here in `generateAcceptedBatch`. Kept as
    // `static` functions (rather than inline in the `Prompt` builder) so
    // they're directly unit-testable without going through `Prompt`, which
    // exposes no introspection API at this SDK snapshot (see
    // `SceneDescriptionKitTests/VisionDescriberTests.swift`'s note on the
    // same limitation).

    static func traitsFragment(traits: String, locale: GenerationLocale) -> String {
        switch locale {
        case .enUS: "The child imagines it is: \(traits)."
        case .ptBR: "A criança imagina que ele é: \(traits)."
        }
    }

    static func avoidPreviousFragment(previousNames: String, locale: GenerationLocale) -> String {
        switch locale {
        case .enUS: "Invent 3 names different from these previous ones: \(previousNames)."
        case .ptBR: "Invente 3 nomes diferentes destes anteriores: \(previousNames)."
        }
    }

    static func inventThreeFragment(locale: GenerationLocale) -> String {
        switch locale {
        case .enUS: "Invent 3 full names, all different from each other."
        case .ptBR: "Invente 3 nomes completos, todos diferentes entre si."
        }
    }
}

enum GenerationKitError: Error {
    case filterExhaustedRetries
}
