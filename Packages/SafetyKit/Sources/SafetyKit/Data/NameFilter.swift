import AvailabilityKit

/// Live `NameFiltering` — combines the structural validator (§9.2) and the
/// blocklist (§9.3). "A false positive is acceptable; a false negative is
/// not" (CLAUDE.md) — this type is deliberately conservative: any failing
/// check rejects the whole candidate.
struct NameFilter: NameFiltering {
    private let validator: StructuralValidator
    private let blocklist: Blocklist

    /// `locale` selects which locale's blocklist file (§9.3, Appendix B)
    /// backs this filter; defaults to `.enUS` so existing call sites and
    /// tests are unaffected.
    init(locale: GenerationLocale = .enUS, validator: StructuralValidator = StructuralValidator()) {
        self.validator = validator
        self.blocklist = Blocklist(locale: locale)
    }

    func isAcceptable(_ candidate: CandidateName, othersInBatch: [CandidateName]) -> Bool {
        guard validator.isValid(candidate, othersInBatch: othersInBatch) else { return false }
        if blocklist.containsForbiddenTerm(candidate.firstName) { return false }
        if blocklist.containsForbiddenTerm(candidate.lastName) { return false }
        if blocklist.containsForbiddenTerm(candidate.reason) { return false }
        return true
    }
}
