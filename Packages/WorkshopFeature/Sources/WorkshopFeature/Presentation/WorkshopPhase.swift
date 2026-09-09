import AvailabilityKit

/// SPEC §7.1's `Phase`, now feature-local Presentation state rather than a
/// shared `Environment`-injected session (CLAUDE.md "Session state").
enum WorkshopPhase: Equatable {
    case awaitingState
    case awaitingPhoto
    case readyToName
    case generating
    case unavailable(ModelState.Reason)
}
