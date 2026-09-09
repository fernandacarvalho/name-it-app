import Testing
import Foundation
@testable import ResultFeature
import GenerationKit
import TestSupport

@MainActor
@Suite("ResultViewModel")
struct ResultViewModelTests {
    private let leaks = MemoryLeakTracker()

    @Test("starts with the 3 suggestions from the preloaded outcome")
    func startsWithPreloadedSuggestions() {
        let (sut, _) = makeSUT()
        #expect(sut.suggestions.count == 3)
    }

    @Test("moreNames calls regenerate exactly once and replaces the batch")
    func moreNamesRegenerates() async {
        let (sut, spies) = makeSUT()
        spies.regenerate.stubbedOutcome = NamingOutcome(
            request: NamingRequestFixture.request(),
            generation: GenerationOutcome(
                batch: Batch(suggestions: [
                    Suggestion(firstName: "Zephyr", lastName: "Quickpaw", reason: "Because he never sits still", emoji: "🐆")
                ]),
                sessionHandle: NamingSessionHandle(round: 2)
            )
        )

        await sut.moreNames()

        #expect(spies.regenerate.callCount == 1)
        #expect(sut.suggestions.map(\.firstName) == ["Zephyr"])
    }

    @Test("regeneration carries the names already shown, so the model can avoid them (§8.6)")
    func moreNamesPassesAvoidList() async throws {
        let (sut, spies) = makeSUT()
        let shown = sut.suggestions.map(\.firstName)

        await sut.moreNames()

        let avoidList = try #require(spies.regenerate.receivedAvoidLists.first)
        #expect(avoidList == shown)
    }

    @Test("regeneration continues the same session rather than starting over")
    func moreNamesContinuesSession() async throws {
        let (sut, spies) = makeSUT()
        let originalHandle = sut.current.generation.sessionHandle

        await sut.moreNames()

        let sentOutcome = try #require(spies.regenerate.receivedOutcomes.first)
        #expect(sentOutcome.generation.sessionHandle == originalHandle)
        #expect(sut.current.generation.sessionHandle.round == originalHandle.round + 1)
    }

    @Test("a second tap while regenerating is inert, so one tap can't queue two rounds")
    func moreNamesIsNotReentrant() async {
        let (sut, spies) = makeSUT()
        let observed = InFlightObservation()

        spies.regenerate.whileInFlight = { [weak sut] in
            guard let sut else { return }
            observed.isRegenerating = sut.isRegenerating
            await sut.moreNames()
        }

        await sut.moreNames()

        #expect(observed.isRegenerating)
        #expect(spies.regenerate.callCount == 1)
        #expect(!sut.isRegenerating)
    }

    @Test("a failed regeneration surfaces errorMessage and keeps the names already on screen")
    func failedRegenerationKeepsCurrentNames() async {
        let (sut, spies) = makeSUT()
        spies.regenerate.stubbedError = NSError(domain: "test", code: 1)
        let before = sut.suggestions.map(\.firstName)

        await sut.moreNames()

        #expect(sut.errorMessage != nil)
        #expect(sut.suggestions.map(\.firstName) == before)
        #expect(!sut.isRegenerating)
    }

    @Test("startOver invokes the restart callback")
    func startOverInvokesCallback() {
        let restarted = FlagBox()
        let (sut, _) = makeSUT { restarted.value = true }

        sut.startOver()

        #expect(restarted.value)
    }
}

// MARK: - Test Infrastructure

@MainActor
private final class InFlightObservation {
    var isRegenerating = false
}

@MainActor
private final class FlagBox {
    var value = false
}

private extension ResultViewModelTests {
    typealias SUT = ResultViewModel

    struct Spies {
        let regenerate = RegenerateNamesUseCaseSpy()

        var all: [AnyObject] { [regenerate] }
    }

    func makeSUT(onRestart: @escaping () -> Void = {}) -> (SUT, Spies) {
        let spies = Spies()
        let initial = NamingOutcome(
            request: NamingRequestFixture.request(),
            generation: GenerationOutcome(batch: NamingRequestFixture.batch(), sessionHandle: NamingSessionHandle())
        )
        let sut = ResultViewModel(
            initial: initial,
            regenerateNames: spies.regenerate,
            onRestart: onRestart
        )

        leaks.trackForMemoryLeaks([sut] + spies.all)

        return (sut, spies)
    }
}
