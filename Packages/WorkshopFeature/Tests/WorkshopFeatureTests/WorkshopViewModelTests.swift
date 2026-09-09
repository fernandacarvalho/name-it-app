import Testing
import UIKit
@testable import WorkshopFeature
import GenerationKit
import SceneDescriptionKit
import AvailabilityKit
import TestSupport

@MainActor
@Suite("WorkshopViewModel")
struct WorkshopViewModelTests {
    private let leaks = MemoryLeakTracker()

    // MARK: - Availability

    @Test("an available model puts the screen straight into awaitingPhoto")
    func availableModelAwaitsPhoto() {
        let (sut, spies) = makeSUT()
        #expect(sut.phase == .awaitingPhoto)
        #expect(spies.availability.currentStateCallCount == 1)
    }

    @Test("an unavailable model surfaces the reason instead of asking for a photo")
    func unavailableModelSurfacesReason() {
        let (sut, _) = makeSUT(state: .unavailable(.appleIntelligenceNotEnabled))
        #expect(sut.phase == .unavailable(.appleIntelligenceNotEnabled))
    }

    @Test("re-checking availability picks up a state that changed since launch")
    func reCheckingPicksUpNewState() {
        let (sut, spies) = makeSUT(state: .unavailable(.modelNotReady))
        spies.availability.stubbedState = .available

        sut.verifyCurrentState()

        #expect(sut.phase == .awaitingPhoto)
        #expect(spies.availability.currentStateCallCount == 2)
    }

    // MARK: - Photo (INV-01)

    @Test("traits stay empty and NAME IT! stays disabled before a photo arrives")
    func traitsLockedBeforePhoto() {
        let (sut, _) = makeSUT()
        sut.toggleTrait(.brave)
        #expect(sut.traits.isEmpty)
        #expect(!sut.canNameIt)
    }

    @Test("photo arrival enables trait selection")
    func photoEnablesTraits() async {
        let (sut, _) = makeSUT()
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)
        #expect(sut.traits.contains(.brave))
        #expect(sut.phase == .readyToName)
    }

    @Test("the classifier sees the prepared photo, never the raw camera one")
    func classifierSeesPreparedPhoto() async {
        let (sut, spies) = makeSUT()
        let raw = UIImage()

        await sut.didCapture(raw)

        #expect(spies.imagePreparer.receivedImages.first === raw)
        #expect(spies.classifier.receivedImages.first === spies.imagePreparer.preparedImage)
        #expect(sut.photo === spies.imagePreparer.preparedImage)
    }

    @Test("the classifier's answer preselects the type (SPEC §6.1)")
    func classifierAnswerPreselectsType() async {
        let (sut, _) = makeSUT(kind: .pet)
        await sut.didCapture(UIImage())
        #expect(sut.kind == .pet)
    }

    @Test("a second photo clears the traits picked for the first one")
    func secondPhotoClearsTraits() async {
        let (sut, _) = makeSUT()
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        await sut.didCapture(UIImage())

        #expect(sut.traits.isEmpty)
    }

    @Test("retaking sends the screen back to awaitingPhoto with nothing selected")
    func retakeResetsEverything() async {
        let (sut, _) = makeSUT()
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        sut.retakePhoto()

        #expect(sut.photo == nil)
        #expect(sut.traits.isEmpty)
        #expect(sut.phase == .awaitingPhoto)
    }

    // MARK: - Traits (INV-02)

    @Test("tapping a selected trait deselects it")
    func togglingTwiceDeselects() async {
        let (sut, _) = makeSUT()
        await sut.didCapture(UIImage())

        sut.toggleTrait(.brave)
        sut.toggleTrait(.brave)

        #expect(sut.traits.isEmpty)
    }

    @Test("trait selection caps at 3 (INV-02)")
    func traitSelectionCapsAtThree() async {
        let (sut, _) = makeSUT()
        await sut.didCapture(UIImage())

        for trait: GenerationKit.Trait in [.brave, .sleepy, .shy, .grumpy] {
            sut.toggleTrait(trait)
        }

        #expect(sut.traits.count == 3)
        #expect(!sut.traits.contains(.grumpy))
    }

    // MARK: - Button title

    @Test("button title says the traits are missing only when that's actually true")
    func buttonTitleDistinguishesNotReadyFromReady() async {
        let (sut, _) = makeSUT()
        #expect(text(sut.nameItButtonTitle) == "Pick at least 1 thing about it")

        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        #expect(text(sut.nameItButtonTitle) == "NAME IT!")
        #expect(!sut.isGenerating)
    }

    @Test("the button title follows the device locale (v0.6 §12)")
    func buttonTitleFollowsLocale() async {
        let (sut, _) = makeSUT()
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        #expect(text(sut.nameItButtonTitle, locale: .ptBR) == "BATIZAR!")
    }

    @Test("while generating, the button says so instead of claiming traits are missing")
    func buttonTitleWhileGenerating() async {
        let (sut, spies) = makeSUT()
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        let observed = InFlightObservation()
        // `[weak sut]` is load-bearing: the spy owns this closure and the SUT
        // owns the spy, so capturing strongly builds a retain cycle that the
        // leak tracker correctly fails the test for.
        spies.startNaming.whileInFlight = { [weak sut] in
            guard let sut else { return }
            observed.title = text(sut.nameItButtonTitle)
            observed.isGenerating = sut.isGenerating
        }

        await sut.nameIt()

        #expect(observed.title == "Naming...")
        #expect(observed.isGenerating)
    }

    // MARK: - Generation

    @Test("nameIt calls the use case exactly once and forwards the outcome")
    func nameItCallsUseCaseOnce() async {
        let received = OutcomeBox()
        let (sut, spies) = makeSUT { received.outcome = $0 }
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        await sut.nameIt()

        #expect(spies.startNaming.callCount == 1)
        #expect(received.outcome != nil)
    }

    @Test("the request carries the picked traits and the preselected type")
    func requestCarriesSelection() async throws {
        let (sut, spies) = makeSUT(kind: .pet)
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)
        sut.toggleTrait(.sleepy)

        await sut.nameIt()

        let request = try #require(spies.startNaming.receivedRequests.first)
        #expect(request.kind == .pet)
        #expect(request.traits.count == 2)
        #expect(request.image === spies.imagePreparer.preparedImage)
    }

    @Test("nameIt is inert with no photo, so generation without one is impossible (INV-01)")
    func nameItInertWithoutPhoto() async {
        let (sut, spies) = makeSUT()
        await sut.nameIt()
        #expect(spies.startNaming.callCount == 0)
    }

    @Test("nameIt is inert with a photo but no traits (INV-02)")
    func nameItInertWithoutTraits() async {
        let (sut, spies) = makeSUT()
        await sut.didCapture(UIImage())

        await sut.nameIt()

        #expect(spies.startNaming.callCount == 0)
    }

    @Test("a failed generation surfaces errorMessage and resets to readyToName, not a silent failure")
    func failedGenerationSurfacesError() async {
        let (sut, spies) = makeSUT()
        spies.startNaming.stubbedError = NSError(domain: "test", code: 1)
        await sut.didCapture(UIImage())
        sut.toggleTrait(.brave)

        await sut.nameIt()

        #expect(sut.errorMessage != nil)
        #expect(sut.canNameIt)
        #expect(!sut.isGenerating)
    }
}

// MARK: - Test Infrastructure

private extension Locale {
    static let enUS = Locale(identifier: "en_US")
    static let ptBR = Locale(identifier: "pt_BR")
}

/// Resolves a `LocalizedStringResource` against a pinned locale.
///
/// `nameItButtonTitle` is `LocalizedStringResource` (CLAUDE.md: never a bare
/// `String`), and `String(localized:)` on its own follows whatever language
/// the machine running the tests is set to — which made these assertions
/// pass or fail depending on the developer's device. Pinning the locale also
/// makes the pt-BR copy assertable, which is a product requirement (§12) and
/// not an incidental detail.
private func text(_ resource: LocalizedStringResource, locale: Locale = .enUS) -> String {
    var resource = resource
    resource.locale = locale
    return String(localized: resource)
}

/// Reference boxes so a `@Sendable` callback can hand a value back to the
/// test body without capturing a `var` across isolation.
@MainActor
private final class InFlightObservation {
    var title: String?
    var isGenerating = false
}

@MainActor
private final class OutcomeBox {
    var outcome: NamingOutcome?
}

private extension WorkshopViewModelTests {
    typealias SUT = WorkshopViewModel

    struct Spies {
        let availability: ModelAvailabilityProvidingSpy
        let classifier: SubjectClassifyingSpy
        let imagePreparer = ImagePreparingSpy()
        let startNaming = StartNamingUseCaseSpy()

        init(state: ModelState, kind: SubjectKind) {
            availability = ModelAvailabilityProvidingSpy(stubbedState: state)
            classifier = SubjectClassifyingSpy(stubbedKind: kind)
        }

        var all: [AnyObject] { [availability, classifier, imagePreparer, startNaming] }
    }

    func makeSUT(
        state: ModelState = .available,
        kind: SubjectKind = .toy,
        onNamed: @escaping (NamingOutcome) -> Void = { _ in }
    ) -> (SUT, Spies) {
        let spies = Spies(state: state, kind: kind)
        let sut = WorkshopViewModel(
            availabilityProvider: spies.availability,
            classifier: spies.classifier,
            imagePreparer: spies.imagePreparer,
            startNaming: spies.startNaming,
            onNamed: onNamed
        )

        leaks.trackForMemoryLeaks([sut] + spies.all)

        return (sut, spies)
    }
}
