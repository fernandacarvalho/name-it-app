import Testing
import Foundation
@testable import WorkshopFeature
import GenerationKit
import TestSupport

@Suite("StartNamingUseCase")
struct StartNamingUseCaseTests {
    private let leaks = MemoryLeakTracker()

    @Test("asks the engine to generate exactly once, for the request it was given")
    func generatesOnceForTheRequest() async throws {
        let (sut, spies) = makeSUT()
        let request = NamingRequestFixture.request(kind: .pet, traits: [.brave])

        _ = try await sut(request)

        #expect(spies.engine.generateCallCount == 1)
        #expect(spies.engine.receivedRequests.first?.kind == .pet)
    }

    @Test("pairs the generated batch back with the request that produced it")
    func pairsBatchWithRequest() async throws {
        let (sut, _) = makeSUT()
        let request = NamingRequestFixture.request(kind: .pet, traits: [.brave])

        let outcome = try await sut(request)

        #expect(outcome.request.kind == .pet)
        #expect(outcome.generation.batch.suggestions.count == 3)
    }

    @Test("never regenerates: a first naming is always a fresh session")
    func neverRegenerates() async throws {
        let (sut, spies) = makeSUT()

        _ = try await sut(NamingRequestFixture.request())

        #expect(spies.engine.regenerateCallCount == 0)
    }

    @Test("propagates an engine failure instead of inventing an empty batch")
    func propagatesEngineFailure() async {
        let (sut, spies) = makeSUT()
        spies.engine.stubbedError = NSError(domain: "test", code: 1)

        await #expect(throws: (any Error).self) {
            _ = try await sut(NamingRequestFixture.request())
        }
    }
}

// MARK: - Test Infrastructure

private extension StartNamingUseCaseTests {
    typealias SUT = StartNamingUseCase

    struct Spies {
        let engine = NameEngineSpy()

        var all: [AnyObject] { [engine] }
    }

    func makeSUT() -> (SUT, Spies) {
        let spies = Spies()
        let sut = StartNamingUseCase(engine: spies.engine)

        leaks.trackForMemoryLeaks(spies.all)

        return (sut, spies)
    }
}
