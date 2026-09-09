import FoundationModels

/// The one place in the codebase allowed to touch `SystemLanguageModel.default`
/// directly (CLAUDE.md's no-singleton rule). Everything above this Data layer
/// consumes `ModelAvailabilityProviding` instead.
struct LiveModelAvailabilityProvider: ModelAvailabilityProviding {
    var currentState: ModelState {
        switch SystemLanguageModel.default.availability {
        case .available:
            .available
        case .unavailable(.deviceNotEligible):
            .unavailable(.deviceNotEligible)
        case .unavailable(.appleIntelligenceNotEnabled):
            .unavailable(.appleIntelligenceNotEnabled)
        case .unavailable(.modelNotReady):
            .unavailable(.modelNotReady)
        @unknown default:
            .unavailable(.unknown)
        }
    }
}
