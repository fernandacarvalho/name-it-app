import Testing
import Foundation
@testable import ResultFeature
import GenerationKit
import TestSupport

@Suite("RegenerateNamesUseCase")
struct RegenerateNamesUseCaseTests {
    private let leaks = MemoryLeakTracker()

    @Test("continues the existing session rather than starting a new one (§8.6)")
    func continuesExistingSession() async throws {
        let (sut, spies) = makeSUT()
        let outcome = outcome(round: 2)

        _ = try await sut(outcome, avoiding: [])

        #expect(spies.engine.regenerateCallCount == 1)
        #expect(spies.engine.receivedHandles.first == outcome.generation.sessionHandle)
    }

    @Test("forwards the avoid-list, which is what stops the model repeating itself")
    func passesPreviousNames() async throws {
        let (sut, spies) = makeSUT()

        _ = try await sut(outcome(round: 1), avoiding: ["Bramblefoot", "Pemberly"])

        #expect(spies.engine.receivedAvoidLists.first == ["Bramblefoot", "Pemberly"])
    }

    @Test("keeps the original request, so later rounds describe the same photo")
    func keepsOriginalRequest() async throws {
        let (sut, spies) = makeSUT()
        let original = outcome(round: 1)

        let next = try await sut(original, avoiding: [])

        #expect(next.request.kind == original.request.kind)
        #expect(spies.engine.receivedRequests.first?.kind == original.request.kind)
    }

    @Test("propagates an engine failure instead of silently returning the old names")
    func propagatesEngineFailure() async {
        let (sut, spies) = makeSUT()
        spies.engine.stubbedError = NSError(domain: "test", code: 1)

        await #expect(throws: (any Error).self) {
            _ = try await sut(outcome(round: 1), avoiding: [])
        }
    }
}

// MARK: - Test Infrastructure

private extension RegenerateNamesUseCaseTests {
    typealias SUT = RegenerateNamesUseCase

    struct Spies {
        let engine = NameEngineSpy()

        var all: [AnyObject] { [engine] }
    }

    func makeSUT() -> (SUT, Spies) {
        let spies = Spies()
        let sut = RegenerateNamesUseCase(engine: spies.engine)

        leaks.trackForMemoryLeaks(spies.all)

        return (sut, spies)
    }

    func outcome(round: Int) -> NamingOutcome {
        NamingOutcome(
            request: NamingRequestFixture.request(kind: .pet),
            generation: GenerationOutcome(
                batch: NamingRequestFixture.batch(),
                sessionHandle: NamingSessionHandle(round: round)
            )
        )
    }
}
