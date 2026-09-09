import Testing
@testable import SceneDescriptionKit

/// `VNClassifyImageRequest`/`VNImageRequestHandler` are concrete Vision
/// framework types that can't reasonably be mocked, so these tests target
/// `VisionClassification.ResumeGuard` directly — the primitive that fixes
/// the "SWIFT TASK CONTINUATION MISUSE" crash caused by the Simulator's
/// `VNImageRequestHandler.perform(_:)` invoking a request's completion
/// handler with an error *and* throwing for that same failure.
@Suite("VisionClassification.ResumeGuard")
struct ResumeGuardTests {
    @Test("first call succeeds, second sequential call is rejected")
    func secondSequentialCallIsRejected() {
        let (sut, _) = makeSUT()

        #expect(sut.tryConsume())
        #expect(!sut.tryConsume())
        #expect(!sut.tryConsume())
    }

    @Test("exactly one caller wins under concurrent access")
    func exactlyOneWinnerUnderConcurrency() async {
        let (sut, _) = makeSUT()

        let results = await withTaskGroup(of: Bool.self) { group in
            for _ in 0..<100 {
                group.addTask { sut.tryConsume() }
            }
            var collected: [Bool] = []
            for await result in group {
                collected.append(result)
            }
            return collected
        }

        #expect(results.count == 100)
        #expect(results.filter { $0 }.count == 1)
    }
}

// MARK: - Test Infrastructure

private extension ResumeGuardTests {
    typealias SUT = VisionClassification.ResumeGuard

    /// Empty: the guard owns a lock and nothing else. The Vision call it
    /// protects is deliberately not covered — see CLAUDE.md's exclusions.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (VisionClassification.ResumeGuard(), .init())
    }
}
