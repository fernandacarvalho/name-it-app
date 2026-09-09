import UIKit

/// Non-UI "Kit" package public entry point. Picks the route at runtime —
/// this factory, not `ui-screens` or `gen-engine`, is where the iOS-version
/// check happens once, per §14.1's single-fork-point rule.
public enum SceneDescriptionKitFactory {
    public static func liveDescriber() -> any SceneDescriber {
        if #available(iOS 27.0, *) {
            return MultimodalDescriber()
        }
        return VisionDescriber()
    }

    public static func liveClassifier() -> some SubjectClassifying {
        SubjectClassifier()
    }
}
