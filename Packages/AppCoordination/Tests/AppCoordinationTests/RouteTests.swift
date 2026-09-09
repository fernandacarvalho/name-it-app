import Testing
import GenerationKit
import TestSupport
@testable import AppCoordination

@Suite("Route")
struct RouteTests {
    @Test("result route carries its outcome, not a bare marker")
    func resultRouteCarriesOutcome() {
        let handle = NamingSessionHandle()
        let (sut, _) = makeSUT(handle: handle)

        switch sut {
        case .result(let carried):
            #expect(carried.generation.sessionHandle.id == handle.id)
        }
    }

    @Test("two result routes built from outcomes sharing a session handle are equal/hash the same, so NavigationStack can diff them")
    func resultRoutesWithSameSessionHandleAreEqual() {
        let handle = NamingSessionHandle()
        let (lhs, _) = makeSUT(handle: handle)
        let (rhs, _) = makeSUT(handle: handle)

        #expect(lhs == rhs)
        var lhsHasher = Hasher()
        var rhsHasher = Hasher()
        lhs.hash(into: &lhsHasher)
        rhs.hash(into: &rhsHasher)
        #expect(lhsHasher.finalize() == rhsHasher.finalize())
    }

    @Test("result routes from distinct generation rounds are not equal")
    func resultRoutesWithDifferentSessionHandlesAreNotEqual() {
        let (lhs, _) = makeSUT()
        let (rhs, _) = makeSUT()

        #expect(lhs != rhs)
    }

    @Test("a Route.result can never exist without a NamingOutcome to show — no bare/empty case")
    func resultRouteHasNoBareCase() {
        // Compile-time guarantee: `.result` requires a `NamingOutcome`
        // argument. This test exists to document that guarantee and fail
        // loudly if a future refactor reintroduces a payload-less `.result`.
        let (sut, _) = makeSUT()
        #expect(sut == sut)
    }
}

// MARK: - Test Infrastructure

private extension RouteTests {
    typealias SUT = Route

    /// Empty: a route is a value carrying preloaded data, with no
    /// collaborators of its own.
    struct Spies {}

    func makeSUT(handle: NamingSessionHandle = NamingSessionHandle()) -> (SUT, Spies) {
        let outcome = NamingOutcome(
            request: NamingRequestFixture.request(),
            generation: GenerationOutcome(batch: NamingRequestFixture.batch(), sessionHandle: handle)
        )
        return (.result(outcome), .init())
    }
}
