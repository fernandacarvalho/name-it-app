import SwiftUI
import DesignSystem

/// A single selectable personality trait. Pure value inputs — re-renders only
/// when its own `title`/`isSelected` change, not on every Workshop update.
struct TraitChip: View {
    let title: LocalizedStringResource
    let isSelected: Bool
    let action: @MainActor () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(8)
                .background(
                    (isSelected ? DesignTokens.Palette.mintGreen : DesignTokens.Palette.cream)
                        .opacity(isSelected ? 0.6 : 0.3)
                )
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.small))
        }
    }
}
