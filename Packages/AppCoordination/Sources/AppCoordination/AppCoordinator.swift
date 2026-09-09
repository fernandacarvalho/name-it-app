import SwiftUI
import WorkshopFeature
import ResultFeature
import GenerationKit

/// The only place in the codebase allowed to import both feature packages'
/// public Composer surface (CLAUDE.md package boundaries). Owns navigation;
/// threads `NamingOutcome` from Workshop's completion into Result's
/// preloaded data. No feature package calls another feature's Composer.
///
/// `NamingOutcome` travels *inside* the route rather than in a sibling
/// `@State` var on purpose: "navigated to Result" and "have an outcome to
/// show" must be the same fact, not two pieces of state that a re-render can
/// observe out of sync (that drift is what produced the blank Result
/// screen this type was reshaped to make structurally impossible).
///
/// `NamingOutcome` itself isn't `Hashable` (it carries a `UIImage`, which
/// isn't), so `Route` supplies its own `Hashable` conformance keyed on the
/// outcome's `NamingSessionHandle.id` — that id is already the stable,
/// unique identity for one generation round (CLAUDE.md "Session state").
enum Route: Hashable {
    case result(NamingOutcome)

    static func == (lhs: Route, rhs: Route) -> Bool {
        switch (lhs, rhs) {
        case let (.result(lhsOutcome), .result(rhsOutcome)):
            lhsOutcome.generation.sessionHandle.id == rhsOutcome.generation.sessionHandle.id
        }
    }

    func hash(into hasher: inout Hasher) {
        switch self {
        case .result(let outcome):
            hasher.combine(outcome.generation.sessionHandle.id)
        }
    }
}

@MainActor
struct AppCoordinator: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            WorkshopComposer.make { outcome in
                path.append(.result(outcome))
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .result(let outcome):
                    ResultComposer.make(outcome: outcome) {
                        path.removeAll()
                    }
                }
            }
        }
    }
}
