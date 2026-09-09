---
description: Decide what to work on next in Name It! and dispatch the owning subagent(s)
---

Figure out the single most useful next step for Name It! and act on it.

1. Run the same reality-check `/phase-status` does: read `docs/plan/phases.md`, compare against actual `Packages/*` state and recent `git log`, and determine which phase (F0–F5) the project is actually in — not just what the tracker claims.
2. **If F0 hasn't produced measured numbers yet** (check "Numbers still owed by F0" in `docs/plan/phases.md`), the next step is always `/f0-spike` — say so and stop; don't let later-phase work jump ahead of the gate.
3. Otherwise, identify the next incomplete deliverable for the current phase per SPEC §16, and figure out which subagent(s) own it using the table in `CLAUDE.md`.
4. **Parallelize where the architecture allows it.** Because each subsystem is its own Swift Package with enforced boundaries, independent packages can genuinely be worked on at once — e.g. once F0 is validated, F1's skeleton work splits cleanly into `ui-screens` (both feature packages + DesignSystem) + `architecture-core` (app shell + AvailabilityKit + ImagingKit + AppCoordination stubs) + `gen-engine` (MockEngine) running concurrently, since none of them touch the real model yet and their package boundaries prevent them from stepping on each other's files. Don't parallelize work that has a real dependency (e.g. `ui-screens` building the Result screen against a `NameEngine` output shape `gen-engine` hasn't defined yet).
5. Dispatch the identified subagent(s) with a concrete, scoped task — not "work on F1," but the specific deliverable and file paths involved, per that agent's ownership in `CLAUDE.md`.
6. After dispatching, update `docs/plan/phases.md` to reflect what's now in progress, so the next `/next` or `/phase-status` call sees accurate state.
