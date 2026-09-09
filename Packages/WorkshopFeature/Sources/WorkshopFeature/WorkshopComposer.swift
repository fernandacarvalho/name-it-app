import SwiftUI
import GenerationKit
import SceneDescriptionKit
import ImagingKit
import AvailabilityKit

/// The module's single public entry point (CLAUDE.md Composer pattern):
/// an `enum` with one `static func make`, no state, no instance. Parameters
/// are external-only — `onNamed` is a navigation callback the Coordinator
/// supplies; every internal dependency (the engine, the classifier, the
/// UseCase) is instantiated inside this function body, never passed in.
public enum WorkshopComposer {
    @MainActor
    public static func make(onNamed: @escaping (NamingOutcome) -> Void) -> some View {
        let viewModel = WorkshopViewModel(
            availabilityProvider: AvailabilityKitFactory.live(),
            classifier: SceneDescriptionKitFactory.liveClassifier(),
            imagePreparer: ImagingKitFactory.live(),
            startNaming: StartNamingUseCase(engine: GenerationKitFactory.live()),
            onNamed: onNamed
        )
        return WorkshopView(viewModel: viewModel)
    }
}
