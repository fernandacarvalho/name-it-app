import Foundation

/// SPEC §9.2 — post-generation structural checks. Independent of the blocklist
/// and independent of the model; pure Domain logic.
public struct StructuralValidator: Sendable {
    public init() {}

    public func isValid(_ candidate: CandidateName, othersInBatch: [CandidateName] = []) -> Bool {
        !containsForbiddenCharacters(candidate.firstName)
            && !containsForbiddenCharacters(candidate.lastName)
            && (3...12).contains(candidate.firstName.count)
            && candidate.lastName.count <= 24
            && candidate.reason.split(separator: " ").count <= 15
            && candidate.emoji.count == 1
            && !candidate.firstName.isEmpty
            && !candidate.lastName.isEmpty
            && !candidate.reason.isEmpty
            && !othersInBatch.contains(where: { $0.firstName == candidate.firstName && $0.lastName == candidate.lastName })
    }

    private func containsForbiddenCharacters(_ text: String) -> Bool {
        let forbidden: [String] = ["@", "http", "/", "\\"]
        if forbidden.contains(where: text.contains) { return true }
        if text.contains(where: \.isNumber) { return true }
        return text.unicodeScalars.contains { $0.properties.isEmoji && $0.properties.isEmojiPresentation }
    }
}
