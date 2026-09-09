import Foundation
import GenerationKit
import TestSupport
@testable import ResultFeature

/// Records the "More names" calls the ViewModel makes (CLAUDE.md:
/// `<Type>Spy` naming).
///
/// Lives in the test target rather than `TestSupport` because
/// `RegenerateNamesUseCasing` is internal to `ResultFeature` — the module
/// exposes only its Composer, so `TestSupport` can't see the protocol, and
/// depending on the feature package from `TestSupport` would invert the
/// dependency graph.
///
/// `receivedAvoidLists` is the assertion surface for §8.6: every round has
/// to carry the names already shown, or the model repeats itself.
final class RegenerateNamesUseCaseSpy: RegenerateNamesUseCasing, @unchecked Sendable {
    private(set) var callCount = 0
    private(set) var receivedOutcomes: [NamingOutcome] = []
    private(set) var receivedAvoidLists: [[String]] = []
    var stubbedError: Error?

    /// Left `nil` by default so the returned outcome echoes the request that
    /// came in; a fixture request here would make `NamingOutcome.request`
    /// diverge from what the ViewModel actually holds.
    var stubbedOutcome: NamingOutcome?

    /// Runs while the call is still in flight, the only moment the ViewModel
    /// is observably `isRegenerating`. Also how the re-entrancy guard gets
    /// exercised: a test can call `moreNames()` again from in here.
    var whileInFlight: (@MainActor @Sendable () async -> Void)?

    func callAsFunction(_ outcome: NamingOutcome, avoiding previousNames: [String]) async throws -> NamingOutcome {
        callCount += 1
        receivedOutcomes.append(outcome)
        receivedAvoidLists.append(previousNames)
        await whileInFlight?()
        if let stubbedError { throw stubbedError }
        if let stubbedOutcome { return stubbedOutcome }
        return NamingOutcome(
            request: outcome.request,
            generation: GenerationOutcome(
                batch: NamingRequestFixture.batch(),
                sessionHandle: NamingSessionHandle(id: outcome.generation.sessionHandle.id, round: outcome.generation.sessionHandle.round + 1)
            )
        )
    }
}
