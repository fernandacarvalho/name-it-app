import GenerationKit

/// Records calls instead of asserting on them itself — callers inspect the
/// counters and the recorded arguments after exercising a ViewModel or
/// UseCase (CLAUDE.md: `<Type>Spy` naming, canonical since `gen-engine` owns
/// the `NameEngine` protocol this doubles).
public final class NameEngineSpy: NameEngine, @unchecked Sendable {
    public var generateCallCount = 0
    public var regenerateCallCount = 0
    public private(set) var receivedRequests: [NamingRequest] = []
    public private(set) var receivedHandles: [NamingSessionHandle] = []
    public private(set) var receivedAvoidLists: [[String]] = []
    public var stubbedOutcome: GenerationOutcome
    public var stubbedError: Error?

    public init(stubbedOutcome: GenerationOutcome = GenerationOutcome(batch: NamingRequestFixture.batch(), sessionHandle: NamingSessionHandle())) {
        self.stubbedOutcome = stubbedOutcome
    }

    public func generate(for request: NamingRequest) async throws -> GenerationOutcome {
        generateCallCount += 1
        receivedRequests.append(request)
        if let stubbedError { throw stubbedError }
        return stubbedOutcome
    }

    public func regenerate(using handle: NamingSessionHandle, request: NamingRequest, avoiding previousNames: [String]) async throws -> GenerationOutcome {
        regenerateCallCount += 1
        receivedRequests.append(request)
        receivedHandles.append(handle)
        receivedAvoidLists.append(previousNames)
        if let stubbedError { throw stubbedError }
        return stubbedOutcome
    }
}
