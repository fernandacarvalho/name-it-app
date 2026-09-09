import Foundation
import GenerationKit

/// The seam `WorkshopViewModel` holds instead of the concrete use case.
///
/// `Sendable` to match the other seams the ViewModel holds (`NameEngine`,
/// `SubjectClassifying`): `nameIt()` runs on the MainActor and awaits this
/// off it, which is a cross-isolation send.
protocol StartNamingUseCasing: Sendable {
    func callAsFunction(_ request: NamingRequest) async throws -> NamingOutcome
}
