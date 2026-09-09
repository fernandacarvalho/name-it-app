import Foundation

/// The §8.6 regeneration policy, split out from `LanguageModelSession`
/// construction so the round arithmetic is testable without a real session.
///
/// Rounds 1–3 reuse the same session, which is what lets the model avoid
/// repeating itself. Round 4+ starts fresh with the prior names passed as a
/// textual avoid-list instead, because the transcript would otherwise keep
/// growing until it blows the context window.
enum SessionRouting: Equatable {
    /// Keep the existing session; the handle carries the same `id` with an
    /// incremented round.
    case reuse(NamingSessionHandle)
    /// Start a new session; the caller evicts the old one.
    case fresh(NamingSessionHandle)

    static let maxRoundsPerSession = 3

    static func next(after handle: NamingSessionHandle, hasLiveSession: Bool) -> SessionRouting {
        let nextRound = handle.round + 1

        // A missing session is treated as round 4+: nothing to reuse, so the
        // only honest answer is a fresh one.
        guard nextRound <= maxRoundsPerSession, hasLiveSession else {
            return .fresh(NamingSessionHandle(round: nextRound))
        }
        return .reuse(NamingSessionHandle(id: handle.id, round: nextRound))
    }
}
