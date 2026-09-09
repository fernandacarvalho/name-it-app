/// Domain-owned mirror of `SystemLanguageModel.Availability` (SPEC §11).
/// Kept independent of FoundationModels so Domain/Presentation code never
/// needs to import it directly — only the Data-layer wrapper does.
public enum ModelState: Equatable, Sendable {
    case available
    case unavailable(Reason)

    public enum Reason: Equatable, Sendable {
        case deviceNotEligible
        case appleIntelligenceNotEnabled
        case modelNotReady
        case unknown
    }
}
