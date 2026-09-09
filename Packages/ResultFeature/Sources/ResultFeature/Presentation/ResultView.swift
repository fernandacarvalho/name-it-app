import SwiftUI
import GenerationKit
import DesignSystem

/// Screen 2 — Result (SPEC §6.2). `Suggestion.id` (GenerationKit) gives
/// cards stable identity across streaming snapshots (§8.4).
struct ResultView: View {
    @ObservedObject var viewModel: ResultViewModel
    @State private var selectedSuggestion: Suggestion?

    var body: some View {
        VStack(spacing: 16) {
            ForEach(viewModel.suggestions) { suggestion in
                card(for: suggestion)
                    .onTapGesture { selectedSuggestion = suggestion }
            }

            HStack {
                Button {
                    Task { await viewModel.moreNames() }
                } label: {
                    HStack(spacing: 8) {
                        if viewModel.isRegenerating {
                            ProgressView()
                        }
                        Text("More names", bundle: .module)
                    }
                }
                .disabled(viewModel.isRegenerating)
                .accessibilityLabel(
                    viewModel.isRegenerating
                        ? Text("Getting more names, please wait", bundle: .module)
                        : Text("More names", bundle: .module)
                )

                Button(role: .destructive) {
                    viewModel.startOver()
                } label: {
                    Text("Start over", bundle: .module)
                }
            }
        }
        .padding()
        .sheet(item: $selectedSuggestion) { suggestion in
            IDCardView(outcome: viewModel.current, suggestion: suggestion)
        }
    }

    private func card(for suggestion: Suggestion) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(suggestion.firstName)
                .font(DesignTokens.Typography.rounded(34, weight: .bold))
            Text(suggestion.lastName)
                .font(DesignTokens.Typography.rounded(20))
            Text("\"\(suggestion.reason)\"", bundle: .module)
                .font(DesignTokens.Typography.rounded(15))
                .italic()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(DesignTokens.Palette.cream)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.large))
    }
}
