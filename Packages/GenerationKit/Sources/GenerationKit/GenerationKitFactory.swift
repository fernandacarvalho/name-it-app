import AvailabilityKit
import SceneDescriptionKit
import SafetyKit

/// Non-UI "Kit" package public entry point. `live()` wires the real engine
/// with its own dependencies internal to this call — callers never
/// construct `FoundationModelsEngine`'s dependencies themselves.
public enum GenerationKitFactory {
    public static func live() -> any NameEngine {
        let locale = AvailabilityKitFactory.liveGenerationLocale().generationLocale
        return FoundationModelsEngine(
            sceneDescriber: SceneDescriptionKitFactory.liveDescriber(),
            nameFilter: SafetyKitFactory.liveNameFilter(),
            locale: locale
        )
    }

    public static func mock() -> any NameEngine {
        MockEngine()
    }
}
