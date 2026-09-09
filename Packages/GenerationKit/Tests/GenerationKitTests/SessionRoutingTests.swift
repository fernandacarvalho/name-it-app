import Testing
import Foundation
@testable import GenerationKit

@Suite("SessionRouting")
struct SessionRoutingTests {
    @Test("round 2 reuses the same session so the model can avoid repeating itself")
    func secondRoundReusesSession() throws {
        let (sut, _) = makeSUT()
        let handle = NamingSessionHandle(round: 1)

        let routing = sut.next(after: handle, hasLiveSession: true)

        let reused = try #require(routing.reusedHandle)
        #expect(reused.id == handle.id)
        #expect(reused.round == 2)
    }

    @Test("round 3 is still the last one that reuses the session")
    func thirdRoundStillReuses() throws {
        let (sut, _) = makeSUT()
        let handle = NamingSessionHandle(round: 2)

        let routing = sut.next(after: handle, hasLiveSession: true)

        #expect(try #require(routing.reusedHandle).round == 3)
    }

    @Test("round 4 starts a fresh session, because the transcript would outgrow the window (§8.6)")
    func fourthRoundStartsFresh() throws {
        let (sut, _) = makeSUT()
        let handle = NamingSessionHandle(round: 3)

        let routing = sut.next(after: handle, hasLiveSession: true)

        let fresh = try #require(routing.freshHandle)
        #expect(fresh.round == 4)
        #expect(fresh.id != handle.id)
    }

    @Test("a missing session is treated as round 4+, never as a reuse of nothing")
    func missingSessionForcesFresh() throws {
        let (sut, _) = makeSUT()
        let handle = NamingSessionHandle(round: 1)

        let routing = sut.next(after: handle, hasLiveSession: false)

        #expect(try #require(routing.freshHandle).round == 2)
    }
}

// MARK: - Test Infrastructure

private extension SessionRouting {
    var reusedHandle: NamingSessionHandle? {
        if case let .reuse(handle) = self { return handle }
        return nil
    }

    var freshHandle: NamingSessionHandle? {
        if case let .fresh(handle) = self { return handle }
        return nil
    }
}

private extension SessionRoutingTests {
    typealias SUT = SessionRouting.Type

    /// Empty: the SUT is a pure decision with no injected collaborators.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (SessionRouting.self, .init())
    }
}
