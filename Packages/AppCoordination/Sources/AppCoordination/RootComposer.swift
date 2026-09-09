import SwiftUI

/// Public entry point `NameItApp` calls — the app-root equivalent of a
/// feature Composer (CLAUDE.md Composer pattern).
public enum RootComposer {
    @MainActor
    public static func make() -> some View {
        AppCoordinator()
    }
}
