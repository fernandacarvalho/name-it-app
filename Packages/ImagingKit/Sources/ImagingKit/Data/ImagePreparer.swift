import UIKit

/// Downscales and normalizes a photo before it enters a prompt (SPEC §7.3).
/// 1024px is a hypothesis pending F0 measurement — see `docs/plan/phases.md`.
///
/// Internal: `ImagingKitFactory.live()` is the way in, and callers hold
/// `ImagePreparing`. `maxLongestSide` is an instance property rather than a
/// static so tests can pin it without the production call sites carrying an
/// argument they never vary.
struct ImagePreparer: ImagePreparing {
    static let defaultMaxLongestSide: CGFloat = 1024

    let maxLongestSide: CGFloat

    init(maxLongestSide: CGFloat = ImagePreparer.defaultMaxLongestSide) {
        self.maxLongestSide = maxLongestSide
    }

    func prepare(_ image: UIImage) -> UIImage {
        downscale(normalizeOrientation(image))
    }

    func normalizeOrientation(_ image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else { return image }
        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    func downscale(_ image: UIImage) -> UIImage {
        let longestSide = max(image.size.width, image.size.height)
        guard longestSide > maxLongestSide else { return image }

        let scale = maxLongestSide / longestSide
        let targetSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
