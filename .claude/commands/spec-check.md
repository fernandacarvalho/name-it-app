---
description: Audit the current code against Name It!'s invariants and architecture standard
---

Audit the current state of the repository against `CLAUDE.md` and `docs/spec/SPEC-NameIt-v0.5-EN.md`. Run each check below, report pass/fail per item with file references, and summarize failures grouped by which subagent owns the fix (see the agent table in `CLAUDE.md`). Don't fix anything unless asked — this command reports, it doesn't repair.

## Product invariants (SPEC §5.1)

1. **INV-04 — zero typing.** `grep -rn "TextField\|TextEditor" --include="*.swift"` across `Packages/` and `NameItApp/`. Any hit outside a code comment is a failure.
2. **INV-01 — photo is non-optional.** Check `NameEngine`'s signature (in `Packages/GenerationKit`) takes the image as a non-optional parameter, not `Optional<UIImage>` validated at runtime.
3. **INV-03 — nothing to disk except the ID Card.** `grep -rn "FileManager\|write(to:\|NSTemporaryDirectory\|UserDefaults\|SwiftData\|CoreData" --include="*.swift"` — every hit should trace to the ID Card save flow (`ResultFeature`) via explicit `ShareLink` action. Anything else is a failure.
4. **INV-02 — trait count 1...3 enforced**, not just documented. Check the trait-selection logic (likely in `WorkshopFeature`'s ViewModel) actually caps at 3 and requires ≥1 before enabling generation.

## Architecture standard (CLAUDE.md)

5. **No singletons.** `grep -rn "SystemLanguageModel.default\|LanguageModelSession(" --include="*.swift"` — every hit must be inside `Packages/AvailabilityKit` or `Packages/GenerationKit`'s Data layer. Any hit elsewhere is a violation.
6. **Composer discipline.** For each feature package (`WorkshopFeature`, `ResultFeature`), confirm the Composer is an `enum` with a `static func make(...)`, takes no internal-dependency parameters (only nav callbacks/preloaded data), and is the *only* public type importable from outside the package (check `Package.swift`/access modifiers — Data and Presentation internals should be `internal`, not `public`).
7. **Module boundaries.** For each `Packages/*/Package.swift`, confirm declared dependencies match the ownership table in `CLAUDE.md` — e.g. `WorkshopFeature` should never depend on `ResultFeature` (only `AppCoordination` may depend on both).
8. **No `rawValue` leakage.** `grep -rn "SubjectKind\." --include="*.swift" | grep -i rawvalue` and check any `"\\(kind)"`-style string interpolation of an enum directly into a prompt or UI string instead of going through `promptNoun`/`displayName`.
9. **Combine discipline.** `grep -rln "import Combine" --include="*.swift"` — every hit should be a ViewModel using `@Published`, not a `Publisher`/`.sink`/operator pipeline for business logic.
10. **Zero third-party dependencies.** Check every `Package.swift` for `dependencies:` entries pointing outside this repo's own `Packages/`. Any external package is a failure of the portfolio thesis, not just a style issue.

## Test coverage gate (CLAUDE.md coverage targets)

11. For each package, confirm a `Tests/` target exists for every layer it has (`Data`, `Domain`, and `Presentation` for feature packages). A layer with source files but zero tests is a failure.
12. If `xcodebuild test -enableCodeCoverage YES` has been run recently (check for a `.xcresult` bundle), report coverage per package against: Domain ≥ 90%, Data ≥ 80%, Presentation ≥ 80%. If no recent run exists, note that coverage couldn't be checked and suggest running it.

## Output format

A short table: check name → pass/fail/not-applicable-yet (e.g. package doesn't exist yet) → owning agent for any fix. End with a one-line overall verdict.
