# Name It! — phase tracker

Live status document. Mirrors SPEC §16 (delivery plan) and §18 (decisions). Update this file as work lands — it's what `/phase-status` and `/next` read to decide what's done and what's next.

## Phases (SPEC §16)

| Phase | Deliverable | Exit gate | Status |
|---|---|---|---|
| **F0 · Spike** (3–4 d) | Playground with both routes | Both work in English **and pt-BR**; quality delta measured and acceptable in both locales; latency measured; image size decided; classifier threshold calibrated; calibration done on the smaller tier | ⬜ Not started |
| **F1 · Skeleton** (2–3 d) | 2 screens, navigation, design system, `MockEngine`, all packages scaffolded | Navigable flow without touching the model | ⬜ Not started (infra scaffolding for this happened outside the phase plan — see "Infra scaffolding" below) |
| **F2 · Engine** (3 d) | Both describers, streaming, prewarm, regeneration | §8.5 latency contract met on both routes, **in both `GenerationLocale`s** | ⬜ Not started |
| **F3 · Safety** (2–3 d) | Filter, validator, blocklist, face guard, error states | Adversarial suite passes 100% **against both `blocklist-en-US.txt` and `blocklist-pt-BR.txt`** | ⬜ Not started |
| **F4 · Polish** (3 d) | ID Card, haptics, animations, mascot, icon | A real child uses it without instructions | ⬜ Not started |
| **F5 · Release** (2 d) | A11y, privacy manifest, README, TestFlight | Full VoiceOver audit | ⬜ Not started |

**F0 is the real gate.** If the delta between routes is too large, downgrade iOS 26 to a documented degraded tier — don't push five phases on an unvalidated premise.

## Infra scaffolding (predates F0, not itself a phase)

- [x] Spec translated to English + archived pt-BR original (2026-08-12)
- [ ] v0.6 bilingual redirect: `GenerationLocale` seam (AvailabilityKit), pt-BR String Catalogs (ui-screens), pt-BR instructions/traits (gen-engine, scene-describer), `blocklist-pt-BR.txt` (content-safety) — spec updated 2026-08-24, code in progress
- [x] `CLAUDE.md` written
- [x] 7 subagents created (`.claude/agents/`)
- [x] 4 slash commands created (`.claude/commands/`)
- [ ] Xcode skeleton (`NameItApp/` + `Packages/*`) scaffolded
- [ ] Verification build passes

## Open decisions (SPEC §18)

| # | Question | Status |
|---|---|---|
| D-02 | Kids Category on the App Store? | Open — decide in F5 |
| D-05 | Mascot speaks the name via `AVSpeechSynthesizer`? | Open — F4 |
| D-06 | Hand-rolled eval or iOS 27's Evaluations framework? | Open — depends on final SDK, F3 |
| D-08 | Vision confidence threshold for type preselection | Open — calibrate in F0 against ~30 photos. If accuracy < 80%, kill preselection, always default `.toy` |
| D-09 | How to extract dominant colors (route B) | Open — F0 tests "label only" vs "label + colors"; build only if eval improves |

Resolved decisions (D-01, D-03, D-04, D-07, D-10) are in SPEC §18 with their resolution — not repeated here.

## Numbers still owed by F0 (spec placeholders to fill in)

- §7.3 — image downscale size (512 / 768 / 1024 px tradeoff)
- §8.3 — final `temperature`/`sampling` values, calibrated on the smallest on-device tier
- §8.5 — measured latency against the target/max contract
