/// Domain-owned mirror of GenerationKit's `Suggestion` shape, so SafetyKit can
/// validate output without depending on GenerationKit (SPEC §14.1: "safety
/// independent of the engine, testable without invoking the model").
public struct CandidateName: Equatable, Sendable {
    public let firstName: String
    public let lastName: String
    public let reason: String
    public let emoji: String

    public init(firstName: String, lastName: String, reason: String, emoji: String) {
        self.firstName = firstName
        self.lastName = lastName
        self.reason = reason
        self.emoji = emoji
    }
}
