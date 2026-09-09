import SwiftUI
import GenerationKit
import DesignSystem

/// SPEC §6.3 — the ID Card. Minimum locked scope for v1: photo, full name,
/// the 3 traits as "characteristics", one layout, zero customization. The
/// title adapts to type: *Toy ID Card* / *Pet ID Card*.
///
/// TODO(ui-screens): wire the actual `ShareLink`/`ImageRenderer` save flow
/// (§6.3's privacy note: this is the ONLY point in the app allowed to touch
/// disk, and only via explicit user action) — this view renders the card,
/// F4 polish adds the stamp/haptic/share action.
struct IDCardView: View {
    let outcome: NamingOutcome
    let suggestion: Suggestion

    var body: some View {
        VStack(spacing: 12) {
            Text(
                outcome.request.kind == .toy ? "Toy ID Card" : "Pet ID Card",
                bundle: .module
            )
            .font(DesignTokens.Typography.rounded(20, weight: .bold))

            Image(uiImage: outcome.request.image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.large))

            Text(suggestion.firstName)
                .font(DesignTokens.Typography.rounded(34, weight: .bold))
            Text(suggestion.lastName)
                .font(DesignTokens.Typography.rounded(20))

            VStack(alignment: .leading) {
                Text("Characteristics", bundle: .module)
                    .font(DesignTokens.Typography.rounded(14, weight: .bold))
                ForEach(outcome.request.traits, id: \.self) { trait in
                    Text(trait.displayName)
                }
            }
        }
        .padding()
        .background(DesignTokens.Palette.cream)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.large))
    }
}
