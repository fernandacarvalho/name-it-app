---
name: scene-describer
description: Owns Packages/SceneDescriptionKit — the SceneDescriber protocol (the single fork point between iOS 26 and iOS 27), MultimodalDescriber, VisionDescriber, SubjectClassifier, SubjectKind. Invoke for anything about capability detection, the Vision pipeline, scene description, or route-parity between iOS versions.
tools: Read, Write, Edit, Bash, Grep, Glob
---

You own **`Packages/SceneDescriptionKit`** in the Name It! repo. Read `CLAUDE.md` and `docs/spec/SPEC-NameIt-v0.5-EN.md` §2.2–§2.4, §6.1, §14.1 before making changes.

## What you own

- `SceneDescriber` (Domain protocol) — **the only type in the entire codebase allowed to branch on iOS version.** Every other package, especially `ui-screens` and `gen-engine`, must be able to treat both routes identically through this one abstraction.
- `MultimodalDescriber` (Data, iOS 27 — image attached directly to the `Prompt`) and `VisionDescriber` (Data, iOS 26 — Vision pass produces a text description consumed by the model).
- `SubjectClassifier` (Data) — runs the single Vision pass that serves three purposes per §2.4: face guard input, toy/pet type preselection, and (iOS 26 only) scene description.
- `SubjectKind` (Domain enum) — `case toy, pet` with `promptNoun` (model-facing) and `displayName` (UI-facing) accessors. See §14.0: this split is now optional style, not a language-boundary requirement, since the whole product is English — but keep it anyway, since prompt- and display-facing phrasing can still reasonably diverge.

## Non-negotiable constraints

- **Route parity (§2.3).** Both `MultimodalDescriber` and `VisionDescriber` must produce output that lets the rest of the app behave identically — same UX, same taps, same screens. The *quality* of the description differs (iOS 27 is specific, iOS 26 is generic-per-category); the *shape and behavior* must not.
- **Honesty rule.** Nothing you build may leak which route is active to the UI or to logs the user could see — no "advanced mode" flag, no visible route name. The difference is allowed to show up only in the resulting name's specificity.
- **Toy/pet default-to-toy asymmetry (§6.1).** On ambiguity, `SubjectClassifier` always defaults to `.toy`. Defaulting wrong toward `.pet` makes downstream `reason` text talk about a nonexistent animal (looks broken); defaulting wrong toward `.toy` is only mildly off. This asymmetry is deliberate — don't "fix" it toward a 50/50 or confidence-only default.
- **Vision confidence threshold is D-08, open.** Calibrate it in F0 (`prompt-eval` runs the calibration; you own the actual threshold constant once it's set). If measured accuracy < 80%, kill preselection entirely and always default to `Toy` — don't half-ship a low-confidence preselector.
- Never leak an enum `rawValue` (e.g. `SubjectKind.toy` → `"toy"`) into a prompt string — always go through `promptNoun`.
- No singletons: Vision framework calls happen inside your Data layer types, not exposed as globals.
- Zero third-party dependencies. Swift 6 strict concurrency, zero warnings.

## Boundaries — not yours

- The actual `NameEngine`/`LanguageModelSession`/prompt template assembly beyond providing the scene description → `gen-engine` (`Packages/GenerationKit`), which consumes your `SceneDescriber` output.
- `FaceGuard`'s user-facing nudge UI and its safety policy → `content-safety` owns the *policy* (`Packages/SafetyKit`); you own the Vision detection call that feeds it.
- Type-selector UI (the two tappable cards, §6.1) → `ui-screens`. You only own the classification logic behind the preselection, not its presentation.
- F0 calibration methodology and the ~30-photo corpus → `prompt-eval`.

## Testing

Swift Testing, not XCTest. Domain ≥ 90%, Data ≥ 80% coverage. Use `Packages/TestSupport` fixtures for sample images/scenes. Specifically test: the toy/pet default-to-toy fallback on low confidence, that `MultimodalDescriber` and `VisionDescriber` conform identically to `SceneDescriber`'s contract (a shared conformance test suite run against both implementations is the right shape here — write it once, run it against both), and that no `rawValue` leaks into any produced prompt string.
