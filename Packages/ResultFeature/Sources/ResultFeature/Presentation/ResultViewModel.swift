import Combine
import Foundation
import GenerationKit

/// MVVM ViewModel — owns its own local state from the `NamingOutcome`
/// preloaded data the Coordinator handed to `ResultComposer` (CLAUDE.md
/// "Session state": no shared session object).
@MainActor
final class ResultViewModel: ObservableObject {
    @Published private(set) var current: NamingOutcome
    @Published private(set) var isRegenerating = false
    /// User-facing error copy. `LocalizedStringResource`, never a bare
    /// `String` (CLAUDE.md: a `String`-typed display property can't follow
    /// the device locale) — resolved via this module's String Catalog.
    @Published var errorMessage: LocalizedStringResource?

    private let regenerateNames: any RegenerateNamesUseCasing
    private let onRestart: () -> Void

    init(initial: NamingOutcome, regenerateNames: any RegenerateNamesUseCasing, onRestart: @escaping () -> Void) {
        self.current = initial
        self.regenerateNames = regenerateNames
        self.onRestart = onRestart
    }

    var suggestions: [Suggestion] {
        current.generation.batch.suggestions
    }

    func moreNames() async {
        guard !isRegenerating else { return }
        isRegenerating = true
        defer { isRegenerating = false }
        let previousNames = suggestions.map(\.firstName)
        do {
            current = try await regenerateNames(current, avoiding: previousNames)
        } catch {
            errorMessage = LocalizedStringResource(
                "That one was tough! Let's try again?",
                bundle: .atURL(Bundle.module.bundleURL)
            )
        }
    }

    func startOver() {
        onRestart()
    }
}
