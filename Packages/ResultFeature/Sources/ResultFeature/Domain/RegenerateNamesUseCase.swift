import GenerationKit

/// Owned by `ResultFeature`; instantiated inside `ResultComposer`, not
/// passed in (CLAUDE.md Composer pattern).
struct RegenerateNamesUseCase: RegenerateNamesUseCasing {
    let engine: any NameEngine

    func callAsFunction(_ outcome: NamingOutcome, avoiding previousNames: [String]) async throws -> NamingOutcome {
        let generation = try await engine.regenerate(
            using: outcome.generation.sessionHandle,
            request: outcome.request,
            avoiding: previousNames
        )
        return NamingOutcome(request: outcome.request, generation: generation)
    }
}
