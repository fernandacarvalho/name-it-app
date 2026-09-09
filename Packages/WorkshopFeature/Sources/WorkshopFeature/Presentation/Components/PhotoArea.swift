import SwiftUI
import PhotosUI
import DesignSystem

/// Photo capture / preview (SPEC §6.1). Owns its `PhotosPickerItem` selection
/// and the transferable-load task locally — the parent only receives the
/// decoded `UIImage` via `onCapture` and the retake intent via `onRetake`, so
/// this subtree re-renders on `photo` alone, not on every Workshop state change.
struct PhotoArea: View {
    let photo: UIImage?
    let onCapture: @MainActor (UIImage) async -> Void
    let onRetake: @MainActor () -> Void

    @State private var pickerItem: PhotosPickerItem?

    var body: some View {
        VStack {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.large))
                    .onTapGesture(perform: onRetake)
            } else {
                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.large)
                    .fill(DesignTokens.Palette.cream)
                    .frame(height: 220)
                    .overlay {
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Label {
                                Text("Choose", bundle: .module)
                            } icon: {
                                Image(systemName: "photo")
                            }
                        }
                    }
            }
        }
        .task(id: pickerItem) {
            guard let pickerItem,
                  let data = try? await pickerItem.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            await onCapture(image)
        }
    }
}
