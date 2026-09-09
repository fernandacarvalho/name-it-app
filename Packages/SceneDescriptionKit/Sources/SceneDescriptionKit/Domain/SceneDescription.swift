/// A Vision-produced description of the subject (SPEC §2.4, iOS 26 route
/// only). Kept as a Domain entity so `prompt-eval` can reason about/log
/// descriptions independent of the live Vision call.
public struct SceneDescription: Sendable, Equatable {
    public let label: String
    public let dominantColors: [String]

    public init(label: String, dominantColors: [String] = []) {
        self.label = label
        self.dominantColors = dominantColors
    }

    /// "a stuffed dog, in brown and beige colors" — see SPEC §8.2 route B example.
    public var sentence: String {
        dominantColors.isEmpty
            ? "a \(label)"
            : "a \(label), in \(dominantColors.joined(separator: " and ")) colors"
    }
}
