import Testing
@testable import DesignSystem

@Suite("DesignTokens")
struct DesignTokensTests {
    @Test("corner radii follow the no-square-corners rule from SPEC §13")
    func cornerRadiiAreRounded() {
        let (sut, _) = makeSUT()
        #expect(sut.CornerRadius.small >= 20)
        #expect(sut.CornerRadius.large <= 28)
    }
}

// MARK: - Test Infrastructure

private extension DesignTokensTests {
    typealias SUT = DesignTokens.Type

    /// Empty: tokens are a namespace of constants with no collaborators.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (DesignTokens.self, .init())
    }
}
