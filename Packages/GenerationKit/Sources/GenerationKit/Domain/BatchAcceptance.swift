import SafetyKit

/// Layer 6 of the §9 safety stack: whether a whole batch may be shown.
///
/// Split out from the engine's retry loop so the rule is testable against a
/// `NameFiltering` spy, with no language model involved. Acceptance is
/// all-or-nothing on purpose — a batch with one rejected name is discarded
/// and regenerated, so the child never sees a gap where a name used to be.
enum BatchAcceptance {
    static func allAccepted(_ batch: Batch, by nameFilter: any NameFiltering) -> Bool {
        let candidates = batch.suggestions.map {
            CandidateName(firstName: $0.firstName, lastName: $0.lastName, reason: $0.reason, emoji: $0.emoji)
        }

        // Each candidate is judged against the *others* in its own batch, so
        // near-duplicates inside a single response get caught too.
        return candidates.enumerated().allSatisfy { index, candidate in
            let others = Array(candidates[..<index]) + Array(candidates[(index + 1)...])
            return nameFilter.isAcceptable(candidate, othersInBatch: others)
        }
    }
}
