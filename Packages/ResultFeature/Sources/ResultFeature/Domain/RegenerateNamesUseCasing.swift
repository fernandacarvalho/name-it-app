import Foundation
import GenerationKit

/// The seam `ResultViewModel` holds instead of the concrete use case, so the
/// "More names" flow can be tested against a spy rather than against a real
/// use case wrapping a real engine.
///
/// `Sendable` for the same reason as `StartNamingUseCasing` in
/// `WorkshopFeature`: `moreNames()` runs on the MainActor and awaits this
/// off it.
protocol RegenerateNamesUseCasing: Sendable {
    func callAsFunction(_ outcome: NamingOutcome, avoiding previousNames: [String]) async throws -> NamingOutcome
}
