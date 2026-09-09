import SwiftUI
import DesignSystem

/// Primary CTA. Its spinner + label track `isGenerating`; the parent owns the
/// async naming work and passes it in as `action`. `title` is already resolved
/// copy (ViewModel.nameItButtonTitle) so this stays a pure presentation node.
struct NameItButton: View {
    let title: LocalizedStringResource
    let isGenerating: Bool
    let isEnabled: Bool
    let action: @MainActor () async -> Void

    var body: some View {
        Button {
            Task { await action() }
        } label: {
            HStack(spacing: 8) {
                if isGenerating {
                    ProgressView()
                        .tint(DesignTokens.Palette.cream)
                }
                Text(title)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .disabled(!isEnabled)
        .buttonStyle(.borderedProminent)
        .accessibilityLabel(
            isGenerating
                ? Text("Naming, please wait", bundle: .module)
                : Text(title)
        )
    }
}
