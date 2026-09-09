/// What `WorkshopFeature` hands the Coordinator when naming finishes, and
/// what `ResultFeature`'s Composer receives as **preloaded data** (CLAUDE.md
/// Composer pattern — never a shared `Environment`-injected session object).
/// Lives in `GenerationKit`, not either feature package, so `ResultFeature`
/// never has to import `WorkshopFeature` to consume it.
public struct NamingOutcome: Sendable {
    public let request: NamingRequest
    public let generation: GenerationOutcome

    public init(request: NamingRequest, generation: GenerationOutcome) {
        self.request = request
        self.generation = generation
    }
}
