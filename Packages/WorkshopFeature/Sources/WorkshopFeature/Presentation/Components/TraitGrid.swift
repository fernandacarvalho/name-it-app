import SwiftUI
import GenerationKit

/// The adaptive grid of `TraitChip`s. Receives the selected set plus an
/// enablement flag (INV-01: disabled until a photo lands) and emits toggles
/// back through `onToggle`; the 1...3 clamp lives in the ViewModel (INV-02).
struct TraitGrid: View {
    let selectedTraits: Set<Trait>
    let isEnabled: Bool
    let onToggle: @MainActor (Trait) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))]) {
            ForEach(Trait.allCases, id: \.self) { trait in
                TraitChip(
                    title: trait.displayName,
                    isSelected: selectedTraits.contains(trait),
                    action: { onToggle(trait) }
                )
            }
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
    }
}
