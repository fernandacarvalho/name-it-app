/// The seam `gen-engine` calls into for post-generation safety (SPEC §9.1,
/// layers 4–5: structural validator + blocklist). Rejection is a pure
/// yes/no signal — the silent-retry orchestration itself lives in
/// GenerationKit (§9.1 layer 6 is "orchestration", not this package).
public protocol NameFiltering: Sendable {
    func isAcceptable(_ candidate: CandidateName, othersInBatch: [CandidateName]) -> Bool
}
