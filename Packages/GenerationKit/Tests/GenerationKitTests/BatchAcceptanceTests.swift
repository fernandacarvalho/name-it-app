import Testing
@testable import GenerationKit
import SafetyKit

@Suite("BatchAcceptance")
struct BatchAcceptanceTests {
    @Test("a batch every name passes is accepted")
    func cleanBatchIsAccepted() {
        let (sut, spies) = makeSUT()

        #expect(sut.allAccepted(batch(), by: spies.nameFilter))
    }

    @Test("one rejected name discards the whole batch, so no gap is ever shown")
    func oneRejectionDiscardsBatch() {
        let (sut, spies) = makeSUT()
        spies.nameFilter.rejectedFirstNames = ["Wigglesworth"]

        #expect(!sut.allAccepted(batch(), by: spies.nameFilter))
    }

    @Test("every suggestion is submitted for filtering")
    func everySuggestionIsFiltered() {
        let (sut, spies) = makeSUT()

        _ = sut.allAccepted(batch(), by: spies.nameFilter)

        #expect(spies.nameFilter.receivedCandidates.map(\.firstName) == ["Bramblefoot", "Wigglesworth", "Pemberly"])
    }

    @Test("each name is judged against its siblings, which is what catches in-batch duplicates")
    func eachNameIsJudgedAgainstSiblings() throws {
        let (sut, spies) = makeSUT()

        _ = sut.allAccepted(batch(), by: spies.nameFilter)

        let othersForFirst = try #require(spies.nameFilter.receivedOthers.first)
        #expect(othersForFirst.map(\.firstName) == ["Wigglesworth", "Pemberly"])
    }

    @Test("an empty batch is vacuously accepted rather than crashing on the sibling slice")
    func emptyBatchIsAccepted() {
        let (sut, spies) = makeSUT()

        #expect(sut.allAccepted(Batch(suggestions: []), by: spies.nameFilter))
        #expect(spies.nameFilter.receivedCandidates.isEmpty)
    }
}

// MARK: - Test Infrastructure

private extension BatchAcceptanceTests {
    typealias SUT = BatchAcceptance.Type

    struct Spies {
        let nameFilter = NameFilteringSpy()

        var all: [AnyObject] { [nameFilter] }
    }

    func makeSUT() -> (SUT, Spies) {
        (BatchAcceptance.self, .init())
    }

    func batch() -> Batch {
        BatchFixture.batch()
    }
}
