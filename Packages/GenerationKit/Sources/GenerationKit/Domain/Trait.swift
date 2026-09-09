import Foundation
import AvailabilityKit

/// Appendix A's 18 personality traits. The child picks 1–3 (INV-02).
/// Curated to suggest personality, not appearance — an appearance trait
/// would lead the model to comment on bodies (Appendix A curation note).
public enum Trait: String, CaseIterable, Sendable {
    // Energy
    case electric, sleepy, chill, speedy
    // Heart
    case cuddly, shy, brave, protective
    // Humor
    case playful, clumsy, grumpy, hungry
    // Imagination
    case dreamer, magical, inventor, explorer
    // Extra
    case superStrong, charming

    /// Model-facing word, per generation locale (v0.6, §14.0). Never
    /// `rawValue` directly in a prompt.
    public func promptWord(for locale: GenerationLocale) -> String {
        switch locale {
        case .enUS: promptWordEnUS
        case .ptBR: promptWordPtBR
        }
    }

    private var promptWordEnUS: String {
        switch self {
        case .electric: "electric"
        case .sleepy: "sleepy"
        case .chill: "chill"
        case .speedy: "speedy"
        case .cuddly: "cuddly"
        case .shy: "shy"
        case .brave: "brave"
        case .protective: "protective"
        case .playful: "playful"
        case .clumsy: "clumsy"
        case .grumpy: "grumpy"
        case .hungry: "always hungry"
        case .dreamer: "a dreamer"
        case .magical: "magical"
        case .inventor: "an inventor"
        case .explorer: "an explorer"
        case .superStrong: "super strong"
        case .charming: "charming"
        }
    }

    private var promptWordPtBR: String {
        switch self {
        case .electric: "elétrico"
        case .sleepy: "sonolento"
        case .chill: "tranquilo"
        case .speedy: "veloz"
        case .cuddly: "fofo"
        case .shy: "tímido"
        case .brave: "corajoso"
        case .protective: "protetor"
        case .playful: "brincalhão"
        case .clumsy: "desastrado"
        case .grumpy: "resmungão"
        case .hungry: "sempre com fome"
        case .dreamer: "um sonhador"
        case .magical: "mágico"
        case .inventor: "um inventor"
        case .explorer: "um explorador"
        case .superStrong: "superforte"
        case .charming: "charmoso"
        }
    }

    /// User-facing label, resolved from this package's own String Catalog
    /// (`Resources/Localizable.xcstrings`). Explicit `bundle:` is required —
    /// `LocalizedStringResource`'s string-literal conformance defaults to
    /// `.main`, which would silently resolve against the app shell's bundle
    /// (which has no localized content) instead of `GenerationKit`'s own.
    public var displayName: LocalizedStringResource {
        let bundle = LocalizedStringResource.BundleDescription.atURL(Bundle.module.bundleURL)
        switch self {
        case .electric: return LocalizedStringResource("Electric", bundle: bundle)
        case .sleepy: return LocalizedStringResource("Sleepy", bundle: bundle)
        case .chill: return LocalizedStringResource("Chill", bundle: bundle)
        case .speedy: return LocalizedStringResource("Speedy", bundle: bundle)
        case .cuddly: return LocalizedStringResource("Cuddly", bundle: bundle)
        case .shy: return LocalizedStringResource("Shy", bundle: bundle)
        case .brave: return LocalizedStringResource("Brave", bundle: bundle)
        case .protective: return LocalizedStringResource("Protective", bundle: bundle)
        case .playful: return LocalizedStringResource("Playful", bundle: bundle)
        case .clumsy: return LocalizedStringResource("Clumsy", bundle: bundle)
        case .grumpy: return LocalizedStringResource("Grumpy", bundle: bundle)
        case .hungry: return LocalizedStringResource("Hungry", bundle: bundle)
        case .dreamer: return LocalizedStringResource("Dreamer", bundle: bundle)
        case .magical: return LocalizedStringResource("Magical", bundle: bundle)
        case .inventor: return LocalizedStringResource("Inventor", bundle: bundle)
        case .explorer: return LocalizedStringResource("Explorer", bundle: bundle)
        case .superStrong: return LocalizedStringResource("Super Strong", bundle: bundle)
        case .charming: return LocalizedStringResource("Charming", bundle: bundle)
        }
    }
}

extension Sequence where Element == Trait {
    /// "brave, sleepy" — the comma-joined fragment spliced into the shared
    /// prompt suffix (SPEC §8.2: "A child imagines it is: \(traits.promptList).").
    public func promptList(for locale: GenerationLocale) -> String {
        map { $0.promptWord(for: locale) }.joined(separator: ", ")
    }
}
