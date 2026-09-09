import Foundation
import GenerationKit
import TestSupport
@testable import WorkshopFeature

/// Records the requests the ViewModel builds and returns a canned outcome
/// (CLAUDE.md: `<Type>Spy` naming).
///
/// This one lives in the test target rather than `TestSupport` because
/// `StartNamingUseCasing` is internal to `WorkshopFeature` — the module
/// exposes only its Composer, so `TestSupport` can't see the protocol to
/// conform to it, and depending on the feature package from `TestSupport`
/// would invert the dependency.
///
/// `receivedRequests` is the assertion surface for INV-02: the ViewModel is
/// the one place raw trait selection becomes a `NamingRequest`, so the 1...3
/// cap is verified on what actually reached the use case.
final class StartNamingUseCaseSpy: StartNamingUseCasing, @unchecked Sendable {
    private(set) var callCount = 0
    private(set) var receivedRequests: [NamingRequest] = []
    var stubbedError: Error?

    /// Left `nil` by default so the returned outcome echoes back the request
    /// that was actually passed in — a fixture request here would make
    /// `NamingOutcome.request` diverge from what the ViewModel sent.
    var stubbedOutcome: NamingOutcome?

    /// Runs while the call is still in flight, which is the only moment the
    /// ViewModel is observably in `.generating`. Without it the "Naming..."
    /// button title can't be tested at all.
    var whileInFlight: (@MainActor @Sendable () -> Void)?

    func callAsFunction(_ request: NamingRequest) async throws -> NamingOutcome {
        callCount += 1
        receivedRequests.append(request)
        await whileInFlight?()
        if let stubbedError { throw stubbedError }
        if let stubbedOutcome { return stubbedOutcome }
        return NamingOutcome(
            request: request,
            generation: GenerationOutcome(
                batch: NamingRequestFixture.batch(),
                sessionHandle: NamingSessionHandle()
            )
        )
    }
}
