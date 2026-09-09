import UIKit

/// Toy/pet preselection (SPEC §6.1). **Always defaults to `.toy` on
/// ambiguity** — see CLAUDE.md's toy/pet default asymmetry rule. Confidence
/// threshold (D-08) is open pending F0 calibration against the ~30-photo
/// corpus; if measured accuracy < 80%, `prompt-eval` recommends killing
/// preselection entirely.
///
/// `classify` is a thin adapter over Vision and is excluded from coverage;
/// the §6.1 rule itself lives in `kind(for:confidenceThreshold:)`, which is
/// pure and fully tested.
struct SubjectClassifier: SubjectClassifying {
    /// TODO(prompt-eval): calibrate in F0 — SPEC D-08.
    static let defaultConfidenceThreshold: Float = 0.6

    private let confidenceThreshold: Float

    init(confidenceThreshold: Float = SubjectClassifier.defaultConfidenceThreshold) {
        self.confidenceThreshold = confidenceThreshold
    }

    /// Lowercased on purpose: `kind(for:)` lowercases the Vision identifier
    /// before matching, so a capitalized entry here would be dead weight
    /// that can never match.
    private static let animalTaxonomyLabels: Set<String> = ["dog", "cat", "bird", "rabbit", "hamster", "fish"]
    private static let toyOrPlushLabels: Set<String> = ["stuffedanimal", "plush", "toy", "stuffed animal", "teddy bear"]

    func classify(_ image: UIImage) async -> SubjectKind {
        Self.kind(
            for: await VisionClassification.topLabel(for: image),
            confidenceThreshold: confidenceThreshold
        )
    }

    /// The §6.1 decision, split out from the Vision call so it can be tested
    /// without a real classification pass. Every path that isn't a confident
    /// animal returns `.toy`: no label, a label below threshold, an unknown
    /// label, or something that reads as both animal and plush (a teddy bear
    /// is a toy, not a pet).
    static func kind(
        for label: VisionClassification.Label?,
        confidenceThreshold: Float = SubjectClassifier.defaultConfidenceThreshold
    ) -> SubjectKind {
        guard let label, label.confidence >= confidenceThreshold else {
            return .toy
        }

        let normalized = label.identifier.lowercased()
        let looksLikeAnimal = animalTaxonomyLabels.contains { normalized.contains($0) }
        let looksLikeToy = toyOrPlushLabels.contains { normalized.contains($0) }

        if looksLikeAnimal, !looksLikeToy {
            return .pet
        }
        return .toy
    }
}
