# Name It! — project memory

On-device Foundation Models portfolio app: photograph a kid's toy or pet, pick 1–3 personality traits, get 3 invented full names streamed in, save one as an "ID Card". iOS 26.0 minimum, iOS 27+ multimodal enrichment. 2 screens (Workshop, Result). Bilingual product (UI, prompt, blocklist): English default, Portuguese when the device locale is pt-BR — see `docs/spec/SPEC-NameIt-v0.5-EN.md` for the full spec and the history of the pt-BR → English → bilingual redirects (v0.5-EN, v0.6).

**Source of truth:** `docs/spec/SPEC-NameIt-v0.5-EN.md`. **Live status:** `docs/plan/phases.md`. Read both before starting non-trivial work; this file is the condensed, always-loaded version of the rules that matter across every session.

## Product identity

- App name: **Name It!** · Bundle id: `com.nameit.app` (placeholder — real domain/Team TBD at signing)
- Portfolio thesis: prove Foundation Models mastery on-device — the offline constraint is the value proposition, not a compromise.
- Target min iOS 26.0; detects iOS 27 multimodal capability at runtime (never via `#available`, always via `SystemLanguageModel.default.availability` wrapped behind a protocol).

## Non-negotiable invariants (SPEC §5.1)

- **INV-01** — Photo is mandatory. `NameEngine` takes it as a non-optional parameter, not a runtime-validated one. No photo → generation is impossible by type.
- **INV-02** — Traits: minimum 1, maximum 3. Never 0 (weak names), never >3 (token budget).
- **INV-03** — Nothing touches disk except the ID Card, and only via explicit user action (`ShareLink`).
- **INV-04** — Zero typing anywhere. No `TextField`/`TextEditor`/search field on any screen, any route, ever. All prompt content is a literal or an `enum`-derived string.

## Business rules that shape behavior, not just code

- **Route-parity honesty (§2.3).** iOS 26 (Vision-described scene) and iOS 27 (image-in-prompt) must produce an identical UX. The app **never** discloses which route is active — no "advanced mode" badge. The only difference is name specificity.
- **Toy/pet default asymmetry (§6.1).** The type classifier always defaults to `.toy` on ambiguity — wrongly defaulting to `.pet` makes the model talk about a nonexistent animal (looks broken); wrongly defaulting to `.toy` is only mildly off.
- **Regeneration/session-reuse policy (§8.6).** Rounds 1–3 reuse the same session (avoid-repeats). Round 4+ starts a fresh session with prior names as a textual avoid-list. `exceededContextWindowSize` is recovered by silently recreating the session — the user must never learn a context window exists.

## Content safety posture (SPEC §9)

6 layers: Apple guardrails → instructions → `@Guide` shape constraints → structural validator → blocklist → silent retry. Standing rule: **a false positive (rejecting an innocent name) is an acceptable, invisible cost; a false negative (showing something improper to a child) is not.** When in doubt, reject.

## Architecture & engineering standard (supersedes SPEC §14.1's original single-target proposal)

This is a standing convention, applied on top of the spec; the spec's product/business rules above are unaffected.

- **Modularization.** Each feature is its own local Swift Package under `Packages/`. A module exposes exactly one public entry point: its **Composer** — `enum` with `static func make(...)`, no state/instance. Composer params are external deps only (nav callbacks, preloaded data) — internal deps (UseCases/Repositories/Services) are instantiated *inside* the Composer, never passed in. A module never imports another module's non-public members.
- **No singletons, anywhere.** Apple's `SystemLanguageModel.default`/`LanguageModelSession` are wrapped behind an injectable protocol in a Data layer — Domain/Presentation never touch them directly.
- **Clean Architecture layers per module:** `Data` / `Domain` / `Presentation`.
  - Presentation = **MVVM + Coordinator**. View: SwiftUI always. ViewModel: `final class ...ViewModel: ObservableObject` + `@Published` — the *only* sanctioned Combine use; no Combine pipelines for business logic, async/await + `AsyncSequence` for orchestration/streaming. Coordinator (`AppCoordination` package): owns navigation, calls one feature's Composer then the next.
  - Domain: UseCases + entities, pure Swift.
  - Data: Repository/Service implementations behind Domain protocols.
- **Session state.** No shared `@Observable`/`Environment`-injected session object. `WorkshopViewModel` owns photo/kind/traits/phase locally; on completion it hands the Coordinator an outcome (batch + opaque session-continuation handle) that gets passed as preloaded data into `ResultComposer.make(...)`.
- **Non-UI "Kit" packages** (`GenerationKit`, `SceneDescriptionKit`, `SafetyKit`, `ImagingKit`, `AvailabilityKit`) expose a lighter `Factory` enum (`static func live() -> <DomainProtocol>`) instead of a navigation Composer. Only Domain protocols/entities + factory are `public`.
- **Two archetypes, two public surfaces.** This is the answer to "why is this protocol public when only one module injects it?" — visibility tracks *what the package is for*, not the type. A **Kit**'s product **is** its protocol, so Domain protocols/entities plus the Factory are `public` even with a single consumer today. A **Feature**'s product is a screen, so only the Composer is `public` and its use-case protocols (`StartNamingUseCasing`, `RegenerateNamesUseCasing`) stay `internal`. Never widen a Feature protocol to `public` to make a test easier; the one-public-entry-point rule wins.
- **Every dependency enters as a protocol.** A ViewModel, use case, or service takes `any SomeProtocol`, never a concrete type — a concrete parameter can't be substituted by a spy, so it isn't testable. This applies to types from other packages too: reaching for another module's Data-layer type directly (e.g. a static `ImagePreparer.prepare`) is the same violation.
- **Testing:** **Swift Testing** (`@Test`/`#expect`/`#require`), not XCTest, for all unit tests. Exception: `NameItUITests` stays XCUITest (UI automation only). Naming `<Type>Spy`, `Mock<Type>`/`<Type>Stub`, `<Thing>Fixture`. Snapshot tests are hand-rolled (`ImageRenderer` + reference PNGs), no third-party snapshot library.
  - **Spies, never real implementations.** A test injects a double at every seam. Injecting a real use case wrapping a spy engine tests two units at once and hides which one broke.
  - **`makeSUT` is the only way a suite builds its SUT.** A `private extension <Suite>` holds `typealias SUT`, a `struct Spies` whose stored properties *are* the doubles that get injected, and `makeSUT(...) -> (SUT, Spies)`. Build `Spies` first and inject its members — returning a freshly constructed `.init()` hands back doubles the SUT never saw. Value-type SUTs keep the shape with an empty `Spies`.
  - **Leak tracking is mandatory.** Each suite holds `private let leaks = MemoryLeakTracker()` (in `TestSupport`) and `makeSUT` passes the SUT and every spy to `trackForMemoryLeaks`. Suites are `struct`s, so the tracker's `deinit` runs the check per test. Doubles must therefore be `class`, not `struct`.
  - **Where a double lives is a link-time fact, not a preference.** Default home is `Packages/TestSupport` (`public`). Two exceptions, both forced: (1) a protocol `internal` to a Feature — `TestSupport` can't see it, and depending on a Feature from `TestSupport` inverts the graph; (2) **any package `TestSupport` itself depends on** (`GenerationKit`, `SceneDescriptionKit`, `SafetyKit`, `AvailabilityKit`, `ImagingKit`) — a test target there that also imported `TestSupport` would link its own module twice and fail with duplicate symbols. In both cases the double stays `internal` in that package's own `Tests/<Target>/Spies|Fixtures/` folder, duplicated if need be.
- **Coverage targets:** 100% for Domain, Data and Presentation. Excluded, and only these: View bodies (covered by snapshot + manual a11y audit); **composition roots** (`*Composer.make`, `*KitFactory.live()/mock()`) which only wire real objects together and would drag the live engine into a unit test; and the last-mile adapters that call an Apple framework directly — `LiveModelAvailabilityProvider`, `LiveGenerationLocaleProvider`, `VisionDescriber`, `MultimodalDescriber`, `VisionClassification`, `FaceGuard`, `FoundationModelsEngine`. Those adapters must stay branch-free: any decision inside one gets extracted to a pure type that takes the Apple result as a parameter (`SessionRouting`, `BatchAcceptance`, `SubjectClassifier.kind(for:)` are the pattern). An adapter that grows an `if` is a bug. Every package's Data/Domain/(Presentation) layer must have a test target.
- Swift 6, strict concurrency, zero warnings. **Zero third-party dependencies** — part of the portfolio thesis, not a style preference.
- Never leak an enum `rawValue` into a prompt or a UI string — use an explicit accessor (`promptNoun`, `displayName`, etc.).
- **Never use a raw static string literal anywhere in the UI layer.** Every user-facing piece of text — `Text`, button/alert titles, `.accessibilityLabel`, navigation titles, any ViewModel-exposed display string — must resolve through a String Catalog key (`Localizable.xcstrings`, English source + Portuguese translation) or a `LocalizedStringResource`, never a bare `String`. A `String`-typed property holding user-facing copy is a bug, not just missed localization — it silently can't follow the device locale. This is what makes the locale fallback (below) actually work: a missing pt-BR catalog entry falls back to English safely; a raw literal never resolves at all.
- **Locale policy (v0.6):** code/comments/identifiers are English always. UI text and Foundation Models-generated content (instructions/prompt, blocklist) follow the device locale — Portuguese when pt-BR, English on anything else, no in-app switcher, no third locale. UI locale resolves automatically via String Catalogs; generation locale is a separate signal (`GenerationLocale`, `AvailabilityKit`) gated on `SystemLanguageModel.supportedLanguages` — it can fall back to English even when the UI is in Portuguese, and that's correct, not a bug (§12, §14.0 of the spec).

## Package structure (SPEC §14.1)

```
NameItApp/                # thin Xcode app shell only
Packages/
├── DesignSystem/
├── AvailabilityKit/      # ModelState + availability protocol
├── ImagingKit/           # ImagePreparer
├── SceneDescriptionKit/             # SceneDescriber (the ONLY iOS26/27 fork point), SubjectKind, classifiers
├── SafetyKit/             # NameFilter, StructuralValidator, FaceGuard, blocklist-en-US.txt
├── GenerationKit/         # NameEngine, FoundationModelsEngine, MockEngine, Suggestion/Batch, Instructions
├── AppCoordination/       # Coordinator, stitches Workshop -> Result
├── WorkshopFeature/       # Screen 1
├── ResultFeature/         # Screen 2, ID Card
└── TestSupport/           # test-only fixtures/spies/mocks
```

## Latency & UX contracts (§8.4–§8.5)

Streaming renders progressive `@Generable` snapshots, never partial-text deltas. Fields materialize in declared order; card `id` stays stable across snapshots (no view-identity flicker); never render a half-finished name — skeleton until a field closes. Budget: first field < 2s (max 4s), full batch < 6s (max 10s). `prewarm()` fires the moment a photo lands.

## Privacy posture (§10)

App Store label = "Data Not Collected", no exceptions. No network calls, no third-party SDKs, no analytics/crash reporting. Nothing written to disk except the ID Card via explicit `ShareLink`; the original photo is never copied into that share.

## Status — check before assuming what's built

See `docs/plan/phases.md` for the live phase tracker (F0–F5) and open decisions (D-02, D-05, D-06, D-08, D-09). **F0 (the two-route spike) is the real gate** — nothing past F1's `MockEngine`-only skeleton should be built on unvalidated route-parity assumptions.

## Agents available for this repo

7 subagents in `.claude/agents/`, one per subsystem (`gen-engine`, `scene-describer`, `content-safety`, `ui-screens`, `architecture-core`, `prompt-eval`, `test-a11y`) and 4 commands in `.claude/commands/` (`/spec-check`, `/phase-status`, `/f0-spike`, `/next`). Prefer delegating subsystem work to the owning agent over editing its packages directly.
