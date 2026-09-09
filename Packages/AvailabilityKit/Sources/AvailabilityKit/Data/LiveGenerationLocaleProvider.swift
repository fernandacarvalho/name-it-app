import Foundation
import FoundationModels
import os

/// One of the two places in the codebase allowed to touch
/// `SystemLanguageModel.default` directly (CLAUDE.md's no-singleton rule),
/// alongside `LiveModelAvailabilityProvider` — needed here because generation
/// locale is gated on `supportedLanguages` (SPEC v0.6 §12: "unsupported
/// language -> generate in English").
///
/// `.ptBR` only when BOTH signals agree: the device prefers Portuguese AND
/// the on-device model actually supports it. Otherwise `.enUS`.
struct LiveGenerationLocaleProvider: GenerationLocaleProviding {
    var generationLocale: GenerationLocale {
        let resolved = GenerationLocaleResolver.resolve(
            preferredLanguage: Locale.preferredLanguages.first,
            modelSupportsPortuguese: modelSupportsPortuguese
        )
        // TEMP DIAGNOSTIC — remove once the pt-BR-generation-falls-back-to-
        // English report is confirmed/fixed. Filter Console.app on
        // subsystem "com.nameit.app" / category "GenerationLocale".
        let supportedCodes = SystemLanguageModel.default.supportedLanguages
            .compactMap(\.languageCode?.identifier)
            .sorted()
            .joined(separator: ",")
        let resolvedLabel: String
        switch resolved {
        case .enUS: resolvedLabel = "enUS"
        case .ptBR: resolvedLabel = "ptBR"
        }
        Self.diagnosticLog.notice(
            "pref=\(Locale.preferredLanguages.first ?? "nil", privacy: .public) codes=\(supportedCodes, privacy: .public) hasPT=\(self.modelSupportsPortuguese ? "Y" : "N", privacy: .public) resolved=\(resolvedLabel, privacy: .public)"
        )
        return resolved
    }

    private static let diagnosticLog = Logger(subsystem: "com.nameit.app", category: "GenerationLocale")

    private var modelSupportsPortuguese: Bool {
        // Verified against the installed FoundationModels SDK snapshot
        // (iPhoneSimulator SDK 26.5, arm64-apple-ios-simulator.swiftinterface):
        // `SystemLanguageModel.supportedLanguages: Set<Locale.Language>`.
        // Matched on `languageCode` rather than the full `Locale.Language`
        // value (script/region included) so region variants like pt-PT don't
        // cause a false negative for pt-BR, and vice versa.
        SystemLanguageModel.default.supportedLanguages.contains { language in
            language.languageCode == .portuguese
        }
    }
}

/// Pure resolution logic, split out from `LiveGenerationLocaleProvider` so it's
/// unit-testable without faking `SystemLanguageModel.default` or
/// `Locale.preferredLanguages` (both read directly by the Data-layer wrapper
/// above, and neither is realistically injectable).
enum GenerationLocaleResolver {
    static func resolve(preferredLanguage: String?, modelSupportsPortuguese: Bool) -> GenerationLocale {
        guard let preferredLanguage, preferredLanguage.hasPrefix("pt"), modelSupportsPortuguese else {
            return .enUS
        }
        return .ptBR
    }
}
