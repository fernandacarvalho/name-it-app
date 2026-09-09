/// The language the on-device model should be asked to generate in.
///
/// Independent from UI locale (owned by Xcode String Catalogs elsewhere).
/// Resolved from two signals: the device's preferred language AND whether
/// `SystemLanguageModel.default.supportedLanguages` actually supports it —
/// unsupported or non-Portuguese → `.enUS`, even if the UI is in Portuguese
/// (SPEC v0.6 §12, §14.0).
public enum GenerationLocale: Sendable {
    case enUS
    case ptBR
}

/// Injectable seam over generation-locale resolution. Never reference
/// `SystemLanguageModel.default` outside the Data-layer conformer of this
/// protocol — see CLAUDE.md's no-singleton rule.
public protocol GenerationLocaleProviding: Sendable {
    var generationLocale: GenerationLocale { get }
}
