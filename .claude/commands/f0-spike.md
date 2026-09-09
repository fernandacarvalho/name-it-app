---
description: Orchestrate Name It!'s Phase 0 spike — the real gate before any further build work
---

Run Phase 0 of Name It! per `docs/spec/SPEC-NameIt-v0.5-EN.md` §16. This is the spec's real gate: "If the delta between routes is too large, the right call is to downgrade iOS 26 to a documented degraded tier — not push five phases on top of an unvalidated premise." Treat it that way — don't let this become a rubber stamp.

## Before starting

Check `docs/plan/phases.md`'s "Numbers still owed by F0" section — if some of this has already run, don't redo it from scratch; pick up where it left off and say so.

## What F0 needs to produce

1. **A playground with both `SceneDescriber` routes working** — `MultimodalDescriber` (iOS 27, image in prompt) and `VisionDescriber` (iOS 26, Vision-described scene) — enough to generate real `Suggestion`/`Batch` output end-to-end, even if it's not wired into the full app UI yet.
2. **Calibration done on the smallest on-device model tier**, not the best available device — this is stated three times in the spec because it's the easiest mistake to make.
3. Measured numbers for the spec's open placeholders:
   - §7.3 — image downscale size (compare 512/768/1024px on accuracy vs. latency).
   - §8.3 — `temperature`/`sampling` final values.
   - §8.5 — measured latency against the target (<2s first field, <6s full batch) / max (4s / 10s) contract.
   - D-08 — Vision confidence threshold for type preselection; if accuracy < 80%, the recommendation is to kill preselection and always default to `.toy`.
   - D-09 — whether dominant-color extraction (route B) is worth building, based on "label only" vs. "label + colors" comparison.
4. **A quality-delta verdict** between the two routes: acceptable as documented degradation, or does iOS 26 need to be downgraded to a degraded tier?

## Orchestration

Fan out to subagents rather than doing this inline:

1. Delegate to **`scene-describer`** to stand up both `SceneDescriber` implementations in `Packages/SceneDescriptionKit` (even minimally — this needs to exist before anything can be measured).
2. Delegate to **`gen-engine`** to stand up a minimal `MockEngine`-backed and then real-`FoundationModelsEngine`-backed generation path in `Packages/GenerationKit`, enough to produce `Suggestion`/`Batch` output from either route's description.
3. Delegate to **`prompt-eval`** to build/run the eval harness against both routes with a real (or realistic placeholder) photo corpus, and produce the measured numbers above.
4. Once numbers are in hand, update `docs/plan/phases.md`'s F0 row and "Numbers still owed" section yourself, and add the measured values as a new dated entry in `docs/spec/SPEC-NameIt-v0.5-EN.md` (don't silently overwrite the "hypothesis" framing — replace it with "measured: X" and the date).

## Report back

Summarize: did both routes work, what's the quality delta, are the latency/coverage numbers within contract, and — the actual decision this phase exists to make — **is it safe to proceed to F1, or does iOS 26 need to be downgraded first?**
