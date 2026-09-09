import SafetyKit

/// Records every candidate submitted for filtering (CLAUDE.md: `<Type>Spy`
/// naming).
///
/// Lives in this test target rather than `TestSupport` for a link-time
/// reason, not a taste one: `TestSupport` depends on `GenerationKit`, so a
/// `GenerationKitTests` that also depended on `TestSupport` would link
/// `GenerationKit` twice and fail with duplicate symbols. Every package
/// `TestSupport` itself depends on has to keep its doubles local.
///
/// `rejectedFirstNames` is the useful knob for §9.1 layer 6 tests: it builds
/// a batch where exactly one suggestion is unacceptable, which is what the
/// all-or-nothing acceptance rule has to catch. `receivedOthers` records the
/// `othersInBatch` argument so a test can assert each candidate really was
/// judged against its siblings.
final class NameFilteringSpy: NameFiltering, @unchecked Sendable {
    private(set) var receivedCandidates: [CandidateName] = []
    private(set) var receivedOthers: [[CandidateName]] = []
    var rejectedFirstNames: Set<String> = []
    var stubbedAcceptance = true

    func isAcceptable(_ candidate: CandidateName, othersInBatch: [CandidateName]) -> Bool {
        receivedCandidates.append(candidate)
        receivedOthers.append(othersInBatch)
        if rejectedFirstNames.contains(candidate.firstName) {
            return false
        }
        return stubbedAcceptance
    }
}
