import Testing
@testable import AvailabilityKit

@Suite("GenerationLocaleResolver")
struct GenerationLocaleResolverTests {
    @Test("resolves ptBR only when device prefers Portuguese AND the model supports it")
    func resolvesPtBRWhenBothSignalsAgree() {
        let (sut, _) = makeSUT()
        #expect(sut.resolve(preferredLanguage: "pt-BR", modelSupportsPortuguese: true) == .ptBR)
    }

    @Test("falls back to enUS when the device prefers Portuguese but the model doesn't support it")
    func fallsBackWhenModelDoesNotSupportPortuguese() {
        let (sut, _) = makeSUT()
        #expect(sut.resolve(preferredLanguage: "pt-BR", modelSupportsPortuguese: false) == .enUS)
    }

    @Test("falls back to enUS when the model supports Portuguese but the device doesn't prefer it")
    func fallsBackWhenDeviceDoesNotPreferPortuguese() {
        let (sut, _) = makeSUT()
        #expect(sut.resolve(preferredLanguage: "en-US", modelSupportsPortuguese: true) == .enUS)
    }

    @Test("falls back to enUS when neither signal is Portuguese")
    func fallsBackWhenNeitherSignalIsPortuguese() {
        let (sut, _) = makeSUT()
        #expect(sut.resolve(preferredLanguage: "es-ES", modelSupportsPortuguese: false) == .enUS)
    }

    @Test("falls back to enUS when the preferred language is unknown")
    func fallsBackWhenPreferredLanguageIsNil() {
        let (sut, _) = makeSUT()
        #expect(sut.resolve(preferredLanguage: nil, modelSupportsPortuguese: true) == .enUS)
    }

    @Test("matches any pt- prefixed preferred language, not just pt-BR (e.g. pt-PT)")
    func matchesAnyPortuguesePrefix() {
        let (sut, _) = makeSUT()
        #expect(sut.resolve(preferredLanguage: "pt-PT", modelSupportsPortuguese: true) == .ptBR)
    }
}

// MARK: - Test Infrastructure

private extension GenerationLocaleResolverTests {
    typealias SUT = GenerationLocaleResolver.Type

    /// Empty: resolution is a pure function of two signals. Reading those
    /// signals off `SystemLanguageModel` lives in
    /// `LiveGenerationLocaleProvider`, which is deliberately not covered —
    /// see CLAUDE.md's coverage exclusions.
    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (GenerationLocaleResolver.self, .init())
    }
}
