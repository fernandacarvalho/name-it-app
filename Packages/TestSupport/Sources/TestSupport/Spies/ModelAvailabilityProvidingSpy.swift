import AvailabilityKit

/// Records how often `currentState` was read instead of asserting on it
/// itself (CLAUDE.md: `<Type>Spy` naming).
///
/// Reach for this over `ModelAvailabilityProvidingStub` when the test cares
/// that availability was re-queried: `verifyCurrentState()` runs from `init`
/// and again on foreground return, and only a counter tells one read from
/// two.
///
/// `currentState` is a get-only requirement, so the recording happens in the
/// getter — hence a `final class` rather than the stub's `struct`.
public final class ModelAvailabilityProvidingSpy: ModelAvailabilityProviding, @unchecked Sendable {
    public private(set) var currentStateCallCount = 0
    public var stubbedState: ModelState

    public init(stubbedState: ModelState = .available) {
        self.stubbedState = stubbedState
    }

    public var currentState: ModelState {
        currentStateCallCount += 1
        return stubbedState
    }
}
