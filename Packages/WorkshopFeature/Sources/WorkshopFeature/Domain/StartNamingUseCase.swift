import GenerationKit

/// Owned by `WorkshopFeature`, not instantiated by the Composer's caller —
/// the Composer builds this internally (CLAUDE.md Composer pattern).
struct StartNamingUseCase: StartNamingUseCasing {
    let engine: NameEngine
    
    init(engine: NameEngine) {
        self.engine = engine
    }

    func callAsFunction(_ request: NamingRequest) async throws -> NamingOutcome {
        let generation = try await engine.generate(for: request)
        return NamingOutcome(request: request, generation: generation)
    }
}
