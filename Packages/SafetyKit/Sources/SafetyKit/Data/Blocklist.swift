import AvailabilityKit
import Foundation

/// Normalized-substring matching over the locale's blocklist resource
/// (`Resources/blocklist-en-US.txt` or `Resources/blocklist-pt-BR.txt`,
/// SPEC §9.3, Appendix B). Substring, not whole-word, on purpose: invented
/// names are exactly the case where a forbidden term shows up glued inside
/// another word.
///
/// The pt-BR file is curated independently, not a translation of the
/// English one (Appendix B) — a suggestion generated in one locale is only
/// ever checked against that locale's file.
struct Blocklist: Sendable {
    private let normalizedTerms: [String]

    init(locale: GenerationLocale = .enUS, bundle: Bundle = .module) {
        guard let url = bundle.url(forResource: Self.resourceName(for: locale), withExtension: "txt"),
              let contents = try? String(contentsOf: url, encoding: .utf8) else {
            self.normalizedTerms = []
            return
        }
        self.normalizedTerms = contents
            .split(separator: "\n")
            .map(String.init)
            .filter { !$0.hasPrefix("#") && !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .map(Self.normalize)
    }

    private static func resourceName(for locale: GenerationLocale) -> String {
        switch locale {
        case .enUS: return "blocklist-en-US"
        case .ptBR: return "blocklist-pt-BR"
        }
    }

    func containsForbiddenTerm(_ text: String) -> Bool {
        let normalized = Self.normalize(text)
        return normalizedTerms.contains { !$0.isEmpty && normalized.contains($0) }
    }

    /// Appendix B normalization: lowercase, strip diacritics, strip
    /// non-alphanumerics, collapse repeated characters, fold leetspeak.
    static func normalize(_ text: String) -> String {
        var result = text.lowercased()
        result = result.folding(options: .diacriticInsensitive, locale: .current)
        result = String(result.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
        result = foldLeetspeak(result)
        result = collapseRepeats(result)
        return result
    }

    private static func foldLeetspeak(_ text: String) -> String {
        let substitutions: [Character: Character] = ["0": "o", "1": "i", "3": "e", "4": "a", "5": "s"]
        return String(text.map { substitutions[$0] ?? $0 })
    }

    private static func collapseRepeats(_ text: String) -> String {
        var result = ""
        for character in text {
            if result.last != character {
                result.append(character)
            }
        }
        return result
    }
}
