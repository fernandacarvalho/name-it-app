import Foundation
import AvailabilityKit

/// SPEC §14.0's `promptNoun`/`displayName` split — as of v0.6, this is the
/// language boundary again (not just optional style): `promptNoun` is
/// per-`GenerationLocale`, `displayName` is per-UI-locale via String Catalog.
public enum SubjectKind: String, CaseIterable, Sendable {
    case toy, pet

    /// Model-facing noun, per generation locale. Never `rawValue` directly
    /// in a prompt — see CLAUDE.md.
    public func promptNoun(for locale: GenerationLocale) -> String {
        switch (self, locale) {
        case (.toy, .enUS): "toy"
        case (.pet, .enUS): "pet"
        case (.toy, .ptBR): "brinquedo"
        case (.pet, .ptBR): "animal de estimação"
        }
    }

    /// User-facing label, resolved from this package's own String Catalog
    /// (`Resources/Localizable.xcstrings`). Explicit `bundle:` is required —
    /// `LocalizedStringResource`'s string-literal conformance defaults to
    /// `.main`, which would silently resolve against the app shell's bundle
    /// (which has no localized content) instead of `SceneDescriptionKit`'s own.
    public var displayName: LocalizedStringResource {
        let bundle = LocalizedStringResource.BundleDescription.atURL(Bundle.module.bundleURL)
        switch self {
        case .toy: return LocalizedStringResource("Toy", bundle: bundle)
        case .pet: return LocalizedStringResource("Pet", bundle: bundle)
        }
    }
}
