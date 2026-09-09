/// Injectable seam over the language model's availability. Never reference
/// `SystemLanguageModel.default` outside the Data-layer conformer of this
/// protocol — see CLAUDE.md's no-singleton rule.
public protocol ModelAvailabilityProviding: Sendable {
    var currentState: ModelState { get }
}
