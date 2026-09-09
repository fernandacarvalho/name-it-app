import UIKit
import Combine
import GenerationKit
import SceneDescriptionKit
import ImagingKit
import AvailabilityKit

/// MVVM ViewModel (CLAUDE.md: `ObservableObject` + `@Published`, the only
/// sanctioned Combine use). Owns photo/kind/traits/phase locally — there is
/// no shared session object (§7.1's note, CLAUDE.md "Session state").
@MainActor
final class WorkshopViewModel: WorkshopViewModeling, ObservableObject {
    @Published private(set) var photo: UIImage?
    @Published private(set) var traits: Set<Trait> = []
    @Published private(set) var phase: WorkshopPhase = .awaitingState
    
    @Published var kind: SubjectKind = .toy
    /// User-facing error copy. `LocalizedStringResource`, never a bare
    /// `String` (CLAUDE.md: a `String`-typed display property can't follow
    /// the device locale) — resolved via this module's String Catalog.
    @Published var errorMessage: LocalizedStringResource?

    private let availabilityProvider: any ModelAvailabilityProviding
    private let classifier: any SubjectClassifying
    private let imagePreparer: any ImagePreparing
    private let startNaming: any StartNamingUseCasing
    private let onNamed: (NamingOutcome) -> Void

    init(
        availabilityProvider: any ModelAvailabilityProviding,
        classifier: any SubjectClassifying,
        imagePreparer: any ImagePreparing,
        startNaming: any StartNamingUseCasing,
        onNamed: @escaping (NamingOutcome) -> Void
    ) {
        self.availabilityProvider = availabilityProvider
        self.classifier = classifier
        self.imagePreparer = imagePreparer
        self.startNaming = startNaming
        self.onNamed = onNamed
        
        verifyCurrentState()
    }
    
    func verifyCurrentState() {
        switch availabilityProvider.currentState {
        case .available:
            self.phase = .awaitingPhoto
        case .unavailable(let reason):
            self.phase = .unavailable(reason)
        }
    }

    /// INV-01: photo arrival is the only thing that unlocks traits/generation.
    func didCapture(_ image: UIImage) async {
        let prepared = imagePreparer.prepare(image)
        photo = prepared
        traits = []
        kind = await classifier.classify(prepared)
        phase = .readyToName
    }

    func retakePhoto() {
        photo = nil
        traits = []
        phase = .awaitingPhoto
    }

    /// INV-02: 1...3 traits, enforced here — the one place a `NamingRequest`
    /// gets constructed from raw UI selection.
    func toggleTrait(_ trait: Trait) {
        guard photo != nil else { return }
        if traits.contains(trait) {
            traits.remove(trait)
        } else if traits.count < 3 {
            traits.insert(trait)
        }
        // else: SPEC §6.1 — 4th tap is inert here; `ui-screens` drives the
        // shake + `.warning` haptic feedback from this no-op.
    }

    var canNameIt: Bool {
        photo != nil && !traits.isEmpty && phase == .readyToName
    }

    /// The button's disabled state has two distinct causes — "not enough
    /// picked yet" and "already busy generating" — and they must read
    /// differently to the user (see the bug report this fixed: the button
    /// falsely claimed traits weren't picked while generation was in flight).
    ///
    /// `LocalizedStringResource`, never a bare `String` (CLAUDE.md) —
    /// resolved via this module's String Catalog. Explicit `bundle:` is
    /// required: the string-literal conformance defaults to `.main`, which
    /// would silently resolve against the app shell's bundle instead of
    /// this package's own `Resources/Localizable.xcstrings`.
    var nameItButtonTitle: LocalizedStringResource {
        let bundle = LocalizedStringResource.BundleDescription.atURL(Bundle.module.bundleURL)
        if phase == .generating {
            return LocalizedStringResource("Naming...", bundle: bundle)
        }
        return canNameIt
            ? LocalizedStringResource("NAME IT!", bundle: bundle)
            : LocalizedStringResource("Pick at least 1 thing about it", bundle: bundle)
    }

    var isGenerating: Bool {
        phase == .generating
    }

    func nameIt() async {
        guard let photo, canNameIt else { return }
        phase = .generating
        let request = NamingRequest(image: photo, kind: kind, traits: Array(traits))
        do {
            let outcome = try await startNaming(request)
            onNamed(outcome)
        } catch {
            errorMessage = LocalizedStringResource(
                "That one was tough! Let's try again?",
                bundle: .atURL(Bundle.module.bundleURL)
            )
            phase = .readyToName
        }
    }
}
