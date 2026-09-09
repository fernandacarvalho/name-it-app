@testable import GenerationKit

/// Local twin of `TestSupport`'s `NamingRequestFixture.batch()`.
///
/// Duplicated on purpose: `TestSupport` depends on `GenerationKit`, so this
/// test target can't import it without linking `GenerationKit` twice. See
/// the note on `NameFilteringSpy`.
enum BatchFixture {
    static func batch() -> Batch {
        Batch(suggestions: [
            Suggestion(firstName: "Bramblefoot", lastName: "Snugglewick the Brave", reason: "Because he giggles himself to sleep", emoji: "🐻"),
            Suggestion(firstName: "Wigglesworth", lastName: "Windfoot", reason: "Because she zooms everywhere", emoji: "🐰"),
            Suggestion(firstName: "Pemberly", lastName: "Marmalade Jr.", reason: "Because he loves a good nap", emoji: "🐶")
        ])
    }
}
