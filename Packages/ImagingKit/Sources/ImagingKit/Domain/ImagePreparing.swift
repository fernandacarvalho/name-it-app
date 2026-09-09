import UIKit

/// The seam callers depend on for photo normalization. Presentation code
/// takes this, never the concrete preparer — a ViewModel that reaches for
/// the Data-layer type directly can't be tested without running Core
/// Graphics for real.
public protocol ImagePreparing: Sendable {
    func prepare(_ image: UIImage) -> UIImage
}
