import SwiftUI
import DesignSystem

/// Screen 1 — the Workshop (SPEC §5, §6.1). Layout shell only: it wires the
/// `WorkshopViewModel` to a handful of isolated component structs
/// (`PhotoArea`, `TypeSelector`, `TraitGrid`, `NameItButton`), each taking
/// only the `let`s it needs so its `body` re-renders on that slice of state
/// alone. Full art direction (§13), staggered animations, and haptics are
/// `ui-screens`' F4 polish pass.
struct WorkshopView: View {
    @ObservedObject var viewModel: WorkshopViewModel

    var body: some View {
        VStack(spacing: 24) {
            PhotoArea(
                photo: viewModel.photo,
                onCapture: { await viewModel.didCapture($0) },
                onRetake: viewModel.retakePhoto
            )

            if viewModel.photo != nil {
                TypeSelector(kind: $viewModel.kind)
            }

            TraitGrid(
                selectedTraits: viewModel.traits,
                isEnabled: viewModel.photo != nil,
                onToggle: viewModel.toggleTrait
            )

            NameItButton(
                title: viewModel.nameItButtonTitle,
                isGenerating: viewModel.isGenerating,
                isEnabled: viewModel.canNameIt,
                action: viewModel.nameIt
            )
        }
        .padding()
        .alert(
            Text("Oops!", bundle: .module),
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { isPresented in
                    if !isPresented { viewModel.errorMessage = nil }
                }
            ),
            presenting: viewModel.errorMessage
        ) { _ in
            Button(role: .cancel) { viewModel.errorMessage = nil } label: {
                Text("OK", bundle: .module)
            }
        } message: { message in
            Text(message)
        }
    }
}
