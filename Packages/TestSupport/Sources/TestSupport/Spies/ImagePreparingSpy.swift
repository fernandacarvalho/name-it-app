import UIKit
import ImagingKit

/// Records the images sent for preparation and hands back a fixed one
/// (CLAUDE.md: `<Type>Spy` naming).
///
/// `preparedImage` is a distinct object from anything a test passes in, on
/// purpose: comparing it by identity against `SubjectClassifyingSpy`'s
/// `receivedImages` is how a test proves the classifier saw the *prepared*
/// photo and not the raw camera one.
public final class ImagePreparingSpy: ImagePreparing, @unchecked Sendable {
    public private(set) var prepareCallCount = 0
    public private(set) var receivedImages: [UIImage] = []
    public let preparedImage: UIImage

    public init(preparedImage: UIImage = UIImage()) {
        self.preparedImage = preparedImage
    }

    public func prepare(_ image: UIImage) -> UIImage {
        prepareCallCount += 1
        receivedImages.append(image)
        return preparedImage
    }
}
