import Foundation

/// Opaque session-continuation handle (CLAUDE.md "Session state"). Threaded
/// from Workshop to Result via the Coordinator as preloaded data — there is
/// no shared, Environment-injected session object. The Data layer keeps the
/// real `LanguageModelSession` keyed by this handle's `id`.
public struct NamingSessionHandle: Sendable, Equatable {
    public let id: UUID
    public let round: Int

    public init(id: UUID = UUID(), round: Int = 1) {
        self.id = id
        self.round = round
    }
}

public struct GenerationOutcome: Sendable {
    public let batch: Batch
    public let sessionHandle: NamingSessionHandle

    public init(batch: Batch, sessionHandle: NamingSessionHandle) {
        self.batch = batch
        self.sessionHandle = sessionHandle
    }
}

/// The abstraction everything else in the app calls to get names. INV-01 is
/// enforced by `NamingRequest.image` being non-optional, not by validation
/// here.
///
/// TODO(gen-engine): this returns only the final `Batch`. Threading the
/// progressive `ResponseStream` snapshots through to Presentation for
/// real streaming UI (§8.4) is F2 work, not this scaffold's.
public protocol NameEngine: Sendable {
    func generate(for request: NamingRequest) async throws -> GenerationOutcome

    /// §8.6 regeneration policy: rounds 1–3 reuse the session (handled
    /// internally by round-tracking on `NamingSessionHandle`), round 4+
    /// starts a fresh session with `previousNames` as a textual avoid-list.
    func regenerate(using handle: NamingSessionHandle, request: NamingRequest, avoiding previousNames: [String]) async throws -> GenerationOutcome
}
