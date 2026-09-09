import Testing
import UIKit
@testable import ImagingKit

@Suite("ImagePreparer")
struct ImagePreparerTests {
    @Test("downscales an oversized image to the max longest side")
    func downscalesOversizedImage() {
        let (sut, _) = makeSUT(maxLongestSide: 1024)
        let prepared = sut.prepare(.solid(size: CGSize(width: 2048, height: 1024)))
        #expect(max(prepared.size.width, prepared.size.height) <= 1024)
    }

    @Test("leaves an already-small image alone")
    func leavesSmallImageAlone() {
        let (sut, _) = makeSUT(maxLongestSide: 1024)
        let small = UIImage.solid(size: CGSize(width: 400, height: 300))
        #expect(sut.prepare(small).size == small.size)
    }

    @Test("preserves aspect ratio when downscaling")
    func preservesAspectRatio() {
        let (sut, _) = makeSUT(maxLongestSide: 1000)
        let wide = UIImage.solid(size: CGSize(width: 2000, height: 1000))
        let prepared = sut.prepare(wide)
        let originalRatio = wide.size.width / wide.size.height
        let preparedRatio = prepared.size.width / prepared.size.height
        #expect(abs(originalRatio - preparedRatio) < 0.01)
    }

    @Test("redraws a rotated image so downstream Vision work sees .up")
    func normalizesOrientation() throws {
        let (sut, _) = makeSUT()
        let source = UIImage.solid(size: CGSize(width: 400, height: 300))
        let cgImage = try #require(source.cgImage)
        let rotated = UIImage(cgImage: cgImage, scale: source.scale, orientation: .right)

        #expect(sut.prepare(rotated).imageOrientation == .up)
    }

    @Test("leaves an already-upright image untouched rather than redrawing it")
    func leavesUprightOrientationAlone() {
        let (sut, _) = makeSUT()
        let upright = UIImage.solid(size: CGSize(width: 400, height: 300))

        #expect(sut.normalizeOrientation(upright) === upright)
    }

    @Test("defaults to the 1024px budget from SPEC §7.3")
    func defaultsToSpecBudget() {
        let (sut, _) = makeSUT()
        #expect(sut.maxLongestSide == 1024)
    }
}

// MARK: - Test Infrastructure

private extension ImagePreparerTests {
    typealias SUT = ImagePreparer

    /// Empty: the SUT is a pure value type with no injected collaborators.
    /// The shape is kept for uniformity with the rest of the suites.
    struct Spies {}

    func makeSUT(maxLongestSide: CGFloat = ImagePreparer.defaultMaxLongestSide) -> (SUT, Spies) {
        (ImagePreparer(maxLongestSide: maxLongestSide), .init())
    }
}

extension UIImage {
    static func solid(size: CGSize, color: UIColor = .systemBlue) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
