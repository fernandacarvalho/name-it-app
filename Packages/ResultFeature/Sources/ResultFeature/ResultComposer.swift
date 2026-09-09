import SwiftUI
import GenerationKit

/// The module's single public entry point (CLAUDE.md Composer pattern).
/// `outcome` is preloaded data handed down from Workshop via the
/// Coordinator; `onRestart` is a navigation callback. The engine used for
/// regeneration is instantiated here, not passed in.
public enum ResultComposer {
    @MainActor
    public static func make(outcome: NamingOutcome, onRestart: @escaping () -> Void) -> some View {
        let viewModel = ResultViewModel(
            initial: outcome,
            regenerateNames: RegenerateNamesUseCase(engine: GenerationKitFactory.live()),
            onRestart: onRestart
        )
        return ResultView(viewModel: viewModel)
    }
}
