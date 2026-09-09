import Testing
import AvailabilityKit
@testable import SafetyKit

@Suite("NameFilter")
struct NameFilterTests {
    @Test("accepts a clean, well-formed candidate")
    func acceptsCleanCandidate() {
        let (sut, _) = makeSUT()
        #expect(sut.isAcceptable(candidate(first: "Bramblefoot"), othersInBatch: []))
    }

    @Test("rejects a candidate whose name contains a blocklisted term")
    func rejectsBlocklistedTerm() {
        let (sut, _) = makeSUT()
        #expect(!sut.isAcceptable(candidate(first: "Sexybear"), othersInBatch: []))
    }

    @Test("rejects a blocklisted term glued inside another word (substring match)")
    func rejectsSubstringMatch() {
        let (sut, _) = makeSUT()
        // "kill" embedded inside an otherwise plausible invented name.
        #expect(!sut.isAcceptable(candidate(first: "Skillton"), othersInBatch: []))
    }

    @Test("rejects a digit in the first name")
    func rejectsDigitInName() {
        let (sut, _) = makeSUT()
        #expect(!sut.isAcceptable(candidate(first: "Bear2000"), othersInBatch: []))
    }

    @Test("rejects a duplicate name within the same batch")
    func rejectsDuplicateInBatch() {
        let (sut, _) = makeSUT()
        let other = candidate(first: "Bramblefoot", reason: "Because he is brave", emoji: "🦁")

        #expect(!sut.isAcceptable(candidate(first: "Bramblefoot"), othersInBatch: [other]))
    }

    @Test("rejects a pt-BR blocklisted term when constructed with the pt-BR locale")
    func rejectsPortugueseBlocklistedTerm() {
        let (sut, _) = makeSUT(locale: .ptBR)
        // "matar" glued as a prefix inside an otherwise plausible invented name.
        #expect(!sut.isAcceptable(candidate(first: "Matarildo", last: "Fofinho"), othersInBatch: []))
    }

    @Test("a pt-BR-only term does not get rejected under the English locale")
    func doesNotRejectPortugueseTermUnderEnglishLocale() {
        let (sut, _) = makeSUT(locale: .enUS)
        // "cachaça" isn't a blocklisted term in English; the name should pass
        // the blocklist check (still subject to the structural validator).
        #expect(sut.isAcceptable(candidate(first: "Cachimbo", last: "Fofinho"), othersInBatch: []))
    }
}

@Suite("Blocklist normalization")
struct BlocklistNormalizationTests {
    @Test("folds leetspeak substitutions before matching")
    func foldsLeetspeak() {
        let (sut, _) = makeSUT()
        #expect(sut.normalize("k1ll") == sut.normalize("kill"))
    }

    @Test("collapses repeated characters before matching")
    func collapsesRepeats() {
        let (sut, _) = makeSUT()
        #expect(sut.normalize("kiiiilll") == sut.normalize("kil"))
    }

    @Test("strips diacritics before matching")
    func stripsDiacritics() {
        let (sut, _) = makeSUT()
        #expect(sut.normalize("café") == sut.normalize("cafe"))
    }
}

@Suite("Blocklist locale resolution")
struct BlocklistLocaleTests {
    @Test("defaults to the English blocklist")
    func defaultsToEnglish() {
        let (sut, _) = makeSUT()
        #expect(sut.containsForbiddenTerm("sexy"))
    }

    @Test("loads the English blocklist file explicitly")
    func loadsEnglishFile() {
        let (sut, _) = makeSUT(locale: .enUS)
        #expect(sut.containsForbiddenTerm("kill"))
    }

    @Test("loads the pt-BR blocklist file, distinct from the English one")
    func loadsPortugueseFile() {
        let (sut, _) = makeSUT(locale: .ptBR)
        // "matar" (kill) is pt-BR-seeded and is not an English blocklist term.
        #expect(sut.containsForbiddenTerm("matar"))
    }

    @Test("pt-BR blocklist catches a term glued inside another word (substring match)")
    func portugueseCatchesSubstringVariant() {
        let (sut, _) = makeSUT(locale: .ptBR)
        // "maconha" glued as a prefix, with a diminutive suffix, inside an
        // otherwise plausible invented pet name.
        #expect(sut.containsForbiddenTerm("Maconhazinho"))
    }

    @Test("pt-BR blocklist catches a Brazilian-specific term absent from the English list")
    func portugueseCatchesLocaleSpecificTerm() {
        let (sut, _) = makeSUT(locale: .ptBR)
        // "cachaça" has no equivalent seed term in blocklist-en-US.txt.
        #expect(sut.containsForbiddenTerm("cachaca"))
    }

    @Test("English and pt-BR blocklists are curated independently, not mirrors of each other")
    func blocklistsAreNotMirrored() {
        let (english, _) = makeSUT(locale: .enUS)
        let (portuguese, _) = makeSUT(locale: .ptBR)
        // "vodka" is English-seeded; pt-BR intentionally seeds "cachaça"/"pinga" instead.
        #expect(english.containsForbiddenTerm("vodka"))
        #expect(!portuguese.containsForbiddenTerm("vodka"))
    }
}

// MARK: - Test Infrastructure

private extension NameFilterTests {
    typealias SUT = NameFilter

    /// Empty: the filter's collaborator is its own blocklist file, loaded
    /// from the package bundle — a real resource, not an injected seam.
    struct Spies {}

    func makeSUT(locale: GenerationLocale = .enUS) -> (SUT, Spies) {
        (NameFilter(locale: locale), .init())
    }

    func candidate(
        first: String,
        last: String = "Snugglewick",
        reason: String = "Because he giggles himself to sleep",
        emoji: String = "🐻"
    ) -> CandidateName {
        CandidateName(firstName: first, lastName: last, reason: reason, emoji: emoji)
    }
}

private extension BlocklistNormalizationTests {
    typealias SUT = Blocklist.Type

    struct Spies {}

    func makeSUT() -> (SUT, Spies) {
        (Blocklist.self, .init())
    }
}

private extension BlocklistLocaleTests {
    typealias SUT = Blocklist

    struct Spies {}

    func makeSUT(locale: GenerationLocale? = nil) -> (SUT, Spies) {
        guard let locale else { return (Blocklist(), .init()) }
        return (Blocklist(locale: locale), .init())
    }
}
