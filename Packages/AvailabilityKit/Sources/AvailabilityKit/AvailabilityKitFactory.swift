/// Non-UI "Kit" package public entry point (CLAUDE.md: lighter alternative to a
/// navigation Composer). Only this factory and the Domain protocol/entities
/// above are public; `LiveModelAvailabilityProvider` stays internal.
public enum AvailabilityKitFactory {
    public static func live() -> some ModelAvailabilityProviding {
        LiveModelAvailabilityProvider()
    }

    public static func liveGenerationLocale() -> some GenerationLocaleProviding {
        LiveGenerationLocaleProvider()
    }
}
