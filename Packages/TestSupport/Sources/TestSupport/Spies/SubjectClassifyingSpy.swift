import UIKit
import SceneDescriptionKit

/// Records the images handed to the classifier and returns a canned
/// `SubjectKind` (CLAUDE.md: `<Type>Spy` naming).
///
/// `receivedImages` is what lets a test assert the ordering inside
/// `didCapture`: the *prepared* image reaches the classifier, not the raw
/// camera one, so callers can compare against `ImagePreparer`'s output.
/// `stubbedKind` defaults to `.toy` to match SPEC §6.1's ambiguity default.
public final class SubjectClassifyingSpy: SubjectClassifying, @unchecked Sendable {
    public private(set) var classifyCallCount = 0
    public private(set) var receivedImages: [UIImage] = []
    public var stubbedKind: SubjectKind

    public init(stubbedKind: SubjectKind = .toy) {
        self.stubbedKind = stubbedKind
    }

    public func classify(_ image: UIImage) async -> SubjectKind {
        classifyCallCount += 1
        receivedImages.append(image)
        return stubbedKind
    }
}
