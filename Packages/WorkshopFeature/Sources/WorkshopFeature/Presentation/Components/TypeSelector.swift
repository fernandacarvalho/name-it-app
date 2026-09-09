import SwiftUI
import SceneDescriptionKit

/// Toy/pet segmented control. Binds straight to the caller's `kind` — the only
/// piece of Workshop state it touches.
struct TypeSelector: View {
    @Binding var kind: SubjectKind

    var body: some View {
        Picker(selection: $kind) {
            ForEach(SubjectKind.allCases, id: \.self) { option in
                Text(option.displayName).tag(option)
            }
        } label: {
            Text("Type", bundle: .module)
        }
        .pickerStyle(.segmented)
    }
}
