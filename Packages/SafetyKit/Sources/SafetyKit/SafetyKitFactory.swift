import AvailabilityKit

/// Non-UI "Kit" package public entry point. Only this factory, the Domain
/// protocols/entities, and `StructuralValidator` are public; `NameFilter`,
/// `FaceGuard`, and `Blocklist` stay internal.
public enum SafetyKitFactory {
    /// Signature intentionally stays parameterless — `GenerationLocale` is
    /// resolved internally (via `AvailabilityKitFactory.liveGenerationLocale()`)
    /// so callers (`GenerationKitFactory`) don't need to thread it through.
    public static func liveNameFilter() -> some NameFiltering {
        let locale = AvailabilityKitFactory.liveGenerationLocale().generationLocale
        return NameFilter(locale: locale)
    }

    public static func liveFaceGuard() -> some FaceGuarding {
        FaceGuard()
    }
}
