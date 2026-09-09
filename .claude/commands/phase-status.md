---
description: Report Name It!'s progress against the SPEC §16 phase plan
---

Read `docs/plan/phases.md` and cross-check it against actual repository state (don't just trust the checkboxes — verify).

1. For each phase (F0–F5), compare its exit gate (in `docs/plan/phases.md` and SPEC §16) against what actually exists in the repo: does `Packages/*` structure exist (F1)? Do both `SceneDescriber` implementations work (F2)? Does `Packages/SafetyKit` have a passing adversarial suite (F3)? Etc. Use `git log --oneline -20` and a scan of `Packages/*` to ground this in reality, not just the tracker's checkboxes.
2. Report each phase's status as one of: **not started**, **in progress**, **exit gate not yet met**, or **done**. If the tracker says something is done but you can't find evidence of it in the repo, flag the discrepancy explicitly rather than trusting the file.
3. Explicitly call out whether **F0 has actually run** — per SPEC §16, F0 is the real gate, and nothing past F1's `MockEngine`-only skeleton should be built on unvalidated route-parity assumptions. If later-phase work exists without F0 evidence (e.g. no entries under "Numbers still owed by F0" in `docs/plan/phases.md` have been filled in), flag this as a process risk, not just a status note.
4. List open decisions from the §18 table (D-02, D-05, D-06, D-08, D-09) and which phase each is blocking, if any.
5. Name the **single next pending deliverable** — the most useful thing to work on next given what's actually done — and which subagent(s) own it.

If you update `docs/plan/phases.md` based on what you find (e.g. checking off a completed item, correcting a stale status), say so explicitly in your report. Don't silently rewrite history — note what changed and why.
