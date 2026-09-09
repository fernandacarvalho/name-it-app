import FoundationModels

/// SPEC §7.2 — structured output. Property names are English identifiers
/// (§14.0); `@Guide` descriptions are the actual model-facing content and
/// stay in English post-redirect, same language as the rest of the prompt.
@Generable
public struct Suggestion: Equatable, Sendable, Identifiable {
    /// Stable identity for streaming UI (§8.4: cards must not recreate view
    /// identity per snapshot). Names are unique within a batch by construction
    /// (StructuralValidator rejects duplicates), so this is safe as an id.
    public var id: String { firstName + lastName }

    @Guide(description: "Invented first name, fun and easy for a 6-year-old to say. One single word, 3 to 12 letters.")
    public var firstName: String

    @Guide(description: "Funny last name, 1 to 3 words, in the style of 'Snugglewick the Brave' or 'Windfoot'.")
    public var lastName: String

    @Guide(description: "A short sentence, at most 12 words, telling the child why this name fits.")
    public var reason: String

    @Guide(description: "A single emoji matching the subject.")
    public var emoji: String

    public init(firstName: String, lastName: String, reason: String, emoji: String) {
        self.firstName = firstName
        self.lastName = lastName
        self.reason = reason
        self.emoji = emoji
    }
}

/// Field order is deliberate (§8.4): materializes `firstName → lastName →
/// reason → emoji` during streaming, first name as the climax. Don't reorder.
@Generable
public struct Batch: Sendable {
    @Guide(.count(3))
    public var suggestions: [Suggestion]

    public init(suggestions: [Suggestion]) {
        self.suggestions = suggestions
    }
}
