import Testing
@testable import AvailabilityKit

@Suite("ModelState")
struct ModelStateTests {
    @Test("available is distinct from every unavailable reason")
    func availableIsDistinct() {
        let (sut, _) = makeSUT()
        #expect(sut.available != sut.unavailable(.deviceNotEligible))
    }

    @Test("unavailable reasons are distinct from each other, so the UI can word them differently")
    func unavailableReasonsAreDistinct() {
        let (sut, _) = makeSUT()
        #expect(sut.unavailable(.deviceNotEligible) != sut.unavailable(.appleIntelligenceNotEnabled))
        #expect(sut.unavailable(.modelNotReady) != sut.unavailable(.unknown))
    }
}

// MARK: - Test Infrastructure

private extension ModelStateTests {
    typealias SUT = ModelState.Type

    /// Empty: the SUT is a pure enum. `LiveModelAvailabilityProvider`, the
    /// adapter that reads `SystemLanguageModel.default`, is deliberately not
    /// covered — see CLAUDE.md's coverage exclusions.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (ModelState.self, .init())
    }
}
