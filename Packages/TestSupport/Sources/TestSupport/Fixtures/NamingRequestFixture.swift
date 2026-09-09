import UIKit
import GenerationKit
import SceneDescriptionKit

/// Canned `NamingRequest`/`Batch` values so package tests don't each
/// hand-roll their own (CLAUDE.md: fixtures live here, naming `<Thing>Fixture`).
public enum NamingRequestFixture {
    public static func request(kind: SubjectKind = .toy, traits: [Trait] = [.brave, .sleepy]) -> NamingRequest {
        NamingRequest(image: UIImage(), kind: kind, traits: traits)
    }

    public static func batch() -> Batch {
        Batch(suggestions: [
            Suggestion(firstName: "Bramblefoot", lastName: "Snugglewick the Brave", reason: "Because he giggles himself to sleep", emoji: "🐻"),
            Suggestion(firstName: "Wigglesworth", lastName: "Windfoot", reason: "Because she zooms everywhere", emoji: "🐰"),
            Suggestion(firstName: "Pemberly", lastName: "Marmalade Jr.", reason: "Because he loves a good nap", emoji: "🐶")
        ])
    }
}
