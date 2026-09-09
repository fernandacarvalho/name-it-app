# SPEC — Name It!

> **Spec-Driven Development · v0.6 (DRAFT)**
> Source-of-truth document. Code, tests, and prompts derive from here.
>
> **v0.6** (2026-08-24) — Bilingual redirect: pt-BR is built, not just documented as a future option. UI text and Foundation Models-generated content (instructions/prompt, blocklist) now resolve to Portuguese when the device locale is pt-BR, English otherwise — no in-app switcher, no third locale, no partial state (§12, §14.0). Code, comments, and identifiers stay English unconditionally; this does not reopen the v0.5-EN redirect's decision on that. D-10 is un-mooted and resolved (§18).
> **v0.5-EN** (2026-08-12) — Full English redirect. The product and this document move from pt-BR to English: `Batiza!` is retired in favor of its own previously-documented English fallback name, **`Name It!`**. UI strings, model prompt/instructions, and the blocklist all move to English (§14.0 collapses from a two-language split to one rule). §14.1's folder structure is replaced by a modular, Clean-Architecture package structure (§14.1) per a standing engineering convention. Original pt-BR spec archived at `docs/spec/archive/SPEC-Batiza-v0.5-pt-BR.md`.
> **v0.5 (pt-BR)** — Language convention established (§14.0 as it stood then): all code in English, UI/prompt content in pt-BR. New pending item D-10 on `@Generable` property language.
> **v0.4 (pt-BR)** — Name decided: `Batiza!` (resolved D-01). Screens 1 and 2 merged into **2 screens** (resolved D-07). ID document confirmed for v1 (resolved D-03). Voice metaphor migrated from "factory" to "workshop". Portfolio success criterion (§1.4) corrected. Sexual content added to prohibitions (§8.1). `prewarm` terminology corrected.
> **v0.3 (pt-BR)** — iOS 26 becomes the baseline, iOS 27 becomes enrichment (§2.3). Toy/pet selector (§6.1). Two prompt templates (§8.2).
> **v0.2 (pt-BR)** — Photo made an explicit invariant (§5.1).

| Field | Value |
|---|---|
| Status | Draft — awaiting review |
| App name | **Name It!** |
| Date | August 24, 2026 |
| Platform | Native iOS (SwiftUI) |
| Minimum target | **iOS 26.0**; multimodal route on iOS 27+ (see §2.3) |
| Screens | 2 |
| Type | Portfolio app / public proof of concept |
| External dependencies | None (100% Apple frameworks) |

---

## 1. Context and goal

### 1.1 The problem (the user's)

A child gets a new toy, or the family adopts a pet. The "what should we call it?" moment is a short, high-engagement, high-creativity affective ritual — but today it happens with no tool at all. Parents improvise, the kid repeats whatever TV character's name comes to mind, and the chance to invent something is lost.

### 1.2 The goal (the portfolio's)

This app exists to **prove mastery of the Foundation Models framework in a real product**, in a context where the on-device constraint isn't a compromise — it's the value proposition.

What it needs to demonstrate, in priority order:

1. **Runtime capability detection.** Two generation routes coexisting — image in the prompt on iOS 27, Vision-described scene on iOS 26 — with identical UX and documented degradation.
2. **Guided generation with streaming.** Structured output (`@Generable`) rendered progressively, not a spinner followed by a text block.
3. **Content safety in a children's app.** Defense layers designed on purpose, not improvised — that's what separates a demo from a product.
4. **Graceful degradation.** Defined behavior on every device where the model doesn't exist, isn't ready, or refuses generation.

### 1.3 Non-goals (v1)

- User accounts, login, sync, iCloud.
- Persisting history or a saved-names gallery.
- Backend, product analytics, content telemetry.
- Image generation (the app names, it doesn't draw).
- Multiplayer mode / cross-device sharing.
- Private Cloud Compute. The app is on-device by principle; using PCC would contradict the thesis.
- **Any typing field whatsoever.** See INV-04 (§5.1).

### 1.4 Portfolio success criterion

- A recruiter runs the app, photographs a toy, and sees 3 names appear **in under 20 seconds from the first tap**.
- The repository shows the safety layer was designed before the code.
- The README explains, in 3 paragraphs, **why the app has two generation routes** — what changes between them, what's lost on iOS 26, and how the choice happens without the user noticing.

---

## 2. Technical discovery: what Foundation Models allows today

### 2.1 Timeline

| Version | Image input | Context | Implication |
|---|---|---|---|
| iOS 26 (WWDC25) | ✗ Text only | ~4K tokens | Requires a Vision → text → model pipeline |
| iOS 27 (WWDC26, announced 2026-06-08) | ✓ Prompt attachment | ~4K tokens on-device | Direct flow: photo goes straight into the prompt |

### 2.2 iOS 27 contracts — and what they mean in practice

**Attachment in the prompt builder.** The image goes alongside text in the same `Prompt`. No new session, no parallel API — `LanguageModelSession`, `@Generable`, `Tool`, and streaming stay identical.

**Accepted sources:** `UIImage`, `NSImage`, `CGImage`, Core Image types, `CVPixelBuffer`, file URL. Any size and aspect ratio; no cropping or padding required.

**The image consumes context budget.**
> The model processes everything — its instructions, the prompt, the photo, and the response it writes itself — as little chunks called **tokens**. About **4,000 fit at a time**, and that's the shared total. The photo isn't free: it's converted into tokens and eats a chunk of the space. A bigger photo means more tokens and more latency, **without** a proportional quality gain — identifying "brown teddy bear with a bow" doesn't need 48 MP.
>
> *Design consequence:* the downscale in §7.3 and the session policy in §8.6 exist because of this ceiling. They aren't optional optimizations.

**There are on-device model tiers.**
> iOS 27 runs more than one model locally, with different hardware requirements. A newer iPhone runs the bigger one; an older one runs the smaller one. **The system picks on its own and doesn't announce it.**
>
> *Design consequence:* if names come out great on your device and flat on someone else's, that's the likely cause — not the prompt. That's why Phase 0 calibration must run on the **smaller** tier, not the best available device. A prompt tuned only at the top breaks silently at the bottom.

**Availability doesn't follow from the OS version.**
> Having iOS 27 installed doesn't guarantee Apple Intelligence is working. The device might not be eligible, the feature might be off in Settings, or the model might still be downloading.
>
> *Design consequence:* inspecting `availability` and runtime capabilities is mandatory, never inferred via `#available`. Hence the full matrix in §11.

> ⚠️ **Accuracy note.** iOS 27 APIs were in beta as of June 2026. Exact initializer names for image attachment must be confirmed against the final SDK. The *contracts* above are stable; the *symbol names* are not.

### 2.3 Decision: iOS 26 as baseline, iOS 27 as enrichment

**The clarification behind this decision.** "Text only" on iOS 26 describes the **API surface**, not the experience. The prompt text is assembled by the app, in code. In **no** version does the user type. The restriction is about what enters the model, not about what comes out of the child's fingers.

**Decision:** the app runs from **iOS 26.0** onward and detects multimodal capability at runtime.

```
iOS 27:  photo ─────────────────────────────────► model (sees the image)
iOS 26:  photo ──► Vision ──► "brown and beige
                               stuffed dog" ──────► model (reads the description)
```

| Dimension | iOS 27 | iOS 26 |
|---|---|---|
| What the model knows about the subject | Color, shape, material, wear, accessories, expression | Taxonomy label + dominant colors |
| Real input example | "brown stuffed bear with a red bow and a patched ear" | `teddy_bear (0.94)`, brown, red |
| Expected name quality | Specific to that toy | Generic for the category |
| Typing required | **None** | **None** |
| Available mitigation | Type selector | Type selector + dominant colors |

**Rationale:**

1. **The UX is identical.** iOS 26's restriction never reaches the interface. What doubles is the describer, not the app.
2. **The cost is smaller than it looks.** One `SceneDescriber` protocol with two implementations and two prompt templates. UI, safety, design system, and streaming are shared.
3. **The portfolio wins.** Two routes coexisting with documented degradation demonstrates more engineering than showing only the new API.
4. **The loss is mitigable.** Type selector (§6.1) and dominant colors recover part of the specificity.

**Accepted consequence:** less specific names on iOS 26. Expected, measured in Phase 0, documented — never presented as equivalent.

**Honesty rule:** the app **never** announces which route it's using. No "advanced mode" badge. The difference shows up in name quality, not in jargon on screen.

### 2.4 Where Vision fits in

Foundation Models is generalist and descriptive; Vision is specialist, fixed, and fast. A single Vision pass, right after the photo, serves **three** purposes:

1. **Human-face guard** (§9.4) — binary, fast.
2. **Type preselection**, toy/pet (§6.1) — in both routes.
3. **Scene description** (§8.2, route B) — iOS 26 only.

---

## 3. App name — decided

**`Name It!`**

`Batiza!` was the original pt-BR concept name (see the archived pt-BR spec for its own evaluation criteria and the religious-connotation mitigation that no longer applies). With the product redirected to English (2026-08-12), `Name It!` — already documented as the planned en-US fallback — becomes the primary and only name.

- **Bundle ID:** `com.nameit.app` (placeholder — swap for the real domain/Team when signing)
- **App Store subtitle (30 char):** `Names for toys & pets`
- **Result feature name:** **`ID Card`** — the label adapts to the selected type: *Toy ID Card* / *Pet ID Card*. Reuses the existing selector.

---

## 4. Personas and user stories

**Mia, 6 years old.** Not a fluent reader yet. Operates by icon, color, and touch. Decides whether the name is good.
**Alex, 34, Mia's parent.** Holds the iPhone. Worries about what the screen will show. Installs and uninstalls.

| ID | As... | I want... | So that... |
|---|---|---|---|
| US-01 | Mia | to photograph my bear | I can see names that fit him |
| US-02 | Mia | to say he's brave and sleepy | the name reflects his personality |
| US-03 | Mia | to see the name appear bit by bit | it feels like it's being invented right now |
| US-04 | Mia | to ask for other names | I can keep playing |
| US-05 | Alex | to use it in the car without internet | we can play on a road trip |
| US-06 | Alex | to trust nothing improper shows up | I can let my kid use it alone |
| US-07 | Alex | to know the photo never leaves the device | I don't have to worry about privacy |
| US-08 | Alex | to save the ID Card | I can send it to grandma |
| US-09 | Mia | to use it with a photo of my dog | I can name the pet too |

---

## 5. Main flow

```
── SCREEN 1 · Workshop ──────────────────────────────
│                                                    │
│   ┌──────────────┐   [ 🧸 Toy ][ 🐾 Pet ]          │
│   │              │        ↑ preselected             │
│   │    PHOTO     │                                 │
│   │  or 📷 / 🖼️   │                                 │
│   └──────────────┘                                 │
│                                                    │
│   What's it like?                                  │
│   ┌────────────────────────┐   grayed out          │
│   │    ○○    ○○    ○○     │   until there's a photo │
│   └────────────────────────┘                       │
│   ┌────────────────────────┐                       │
│   ┌────────────────────────┐                       │
│                        Picked: 2 of 3               │
│                                                    │
│            [    NAME IT!    ]                      │
──────────────────────┬───────────────────────────────
                       │  SceneDescriber → Prompt
                       │  streamResponse(generating: Batch.self)
                       ▼
── SCREEN 2 · Result ────────────────────────────────
│  3 cards filling in via streaming                  │
│  Tap a card → ID Card (save / share)                │
│  [ More names ]        [ Start over ]               │
──────────────────────────────────────────────────────
```

**Two screens, not three.** A standalone photo screen didn't do enough work to justify its own navigation step — it showed two buttons and disappeared. Merged, Screen 1 shows the child **the whole journey at once** — the missing photo, the traits to come, the button at the end. Visible progress beats visual breathing room for this audience.

### 5.1 Flow invariants

**INV-01 · The photo is mandatory.**
- Traits and the `NAME IT!` button stay disabled until an image is in memory.
- `NameEngine` receives the image as a **non-optional** parameter. Generating without a photo is impossible by type, not by runtime validation.
- If the image is lost, the screen returns to its initial state — it never proceeds with a text-only prompt.
- `MockEngine` also requires an image, so previews and tests don't create a path production doesn't have.

**INV-02 · Minimum of 1 trait, maximum of 3.** See §6.1.

**INV-03 · Nothing to disk**, except the ID Card via explicit user action. See §10.

**INV-04 · Zero typing.** No `TextField`, `TextEditor`, or search field, on any screen, on any route.
- Every prompt string is either a literal in the app or derived from an `enum` — never an arbitrary user string.
- The prompt-injection surface is **zero by construction** (§8.2).
- The audience includes pre-readers; a keyboard would break the product before it broke security.
- A UI test verifies the absence of text fields across the entire view tree.

**Golden rule:** from first tap to first visible name, **at most two taps beyond the photo**. If the spec grows and violates this, the spec is wrong.

---

## 6. Screen specification

### 6.1 Screen 1 — Workshop

**Purpose:** resolve model availability, capture image/type/traits, trigger generation.

#### State A — no photo

| Element | Behavior |
|---|---|
| Photo area | Generous placeholder with mascot. Two buttons: `📷 Take photo` (`NSCameraUsageDescription` in plain language) and `🖼️ Choose` (`PhotosPicker`, **no** library permission — runs out-of-process). |
| Type selector | Hidden. No photo, nothing to classify. |
| Trait grid | **Visible but disabled**, ~40% opacity, inert tap. See note below. |
| `NAME IT!` button | Disabled. |
| Footer | "Works without internet 📶 · Photos stay on your iPhone 🔒" |

> **Why traits are visible-but-disabled, not hidden.** Hiding them would make the screen suddenly grow when the photo arrives — a layout jump that disorients. Visible in gray, the child **sees what's coming** and understands the photo is step one. The placeholder also communicates quantity without requiring reading.

**No headline.** The screen carries no title text. The mascot, photo frame, and two buttons already say what to do, and one more sentence would just take up space that belongs to the photo.

#### On receiving the image

1. Downscale to a longest side ≤ **1024 px** (§7.3).
2. One Vision pass — face guard + type classification + (iOS 26) scene description.
3. `session.prewarm()` — see note below.
4. **No navigation.** The same screen transitions to State B with animation, preserving scroll position.

> **About `prewarm()` — the cost is time, not money.** Apple's model is free and runs on-device; there's no charge, no API key, no network call. What gets "paid" is **latency**: loading the model into memory takes a few seconds on first invocation. `prewarm()` kicks off that load the moment the photo arrives, while the child is picking traits, so that by the time they tap `NAME IT!` the model is already warm. This is what makes the latency contract in §8.5 achievable.

#### State B — with photo

| Element | Behavior |
|---|---|
| Thumbnail | Shrinks and moves up. Tap = change photo (back to State A, clears traits and result). |
| Type selector | Appears next to the thumbnail. Two cards: `🧸 Toy` / `🐾 Pet`. **Preselected** by Vision. One tap corrects it. Never empty. |
| Question | "What's it like?" |
| Trait grid | Enables with a staggered animation. Anexo A traits in a `LazyVGrid`. Selected: filled + checkmark `SF Symbol` + `.selection` haptic. |
| Counter | "Picked: 2 of 3" |
| Limit | On the 4th tap: chip shakes, `.warning` haptic, the 3 chosen ones pulse. **No alert.** |
| `NAME IT!` button | Enables with ≥1 trait. Disabled shows "Pick at least 1 thing about it". |

**Minimum of 1 trait, not 0.** Zero traits produces generic names and weakens the demo. Maximum of 3 is the original request and protects the token budget.

#### Type selector — preselection rule

Resolves the problem's structural ambiguity: **a stuffed dog classifies as "dog"**.

```
Is the Vision label in the animal taxonomy?
├── yes, confidence ≥ threshold, no toy/plush label → 🐾 Pet
├── yes, but there's a plush/toy label              → 🧸 Toy
└── any other case                                  → 🧸 Toy (default)
```

**Preselection, not a question.** One more question is friction for a 6-year-old. Preselected, the common path has **zero** extra taps and the error path has **one**.

**Default is always `Toy`**, by cost asymmetry: claiming a plush is a pet makes the `reason` field talk about a dog that doesn't exist — it sounds broken. The reverse comes out mildly off, never absurd.

**The selector exists on both routes.** On iOS 26 it compensates for the classifier; on iOS 27 it's the user's override on what the model saw. On both, "stuffed dog" vs. "dog" produce very different `reason` text — it's cheap to give the prompt that certainty.

### 6.2 Screen 2 — Result

**State A — generating.** Three skeleton cards. Fields materialize in `@Generable` declaration order (§8.4). Mascot with a working animation, text "Inventing…".

**State B — ready.**

```
┌────────────────────────────────┐
│  Bramblefoot                   │  ← 34pt, rounded, bold
│  Snugglewick the Brave         │  ← 20pt
│  ──────────────────────────    │
│  "Because he giggles himself to sleep" │  ← 15pt, italic
│                           🐻   │
└────────────────────────────────┘
```

| Action | Behavior |
|---|---|
| Tap a card | Opens **ID Card** as a sheet (§6.3) |
| `More names` | Reuses the same session, asking for 3 names different from the previous ones. Session policy in §8.6. |
| `Start over` | Discards image, type, traits, results, and session. Back to Screen 1, State A. No confirmation dialog — it's play, not critical data. |

### 6.3 ID Card — confirmed for v1

**Decision (resolves D-03): ships in v1.**

**Decisive argument:** without it, the app has no ending. The child gets three names and then… nothing. The ID Card is the only thing that turns the moment into something that lasts — and the only thing someone screenshots and puts into a portfolio case study.

**Cost:** `ImageRenderer` + `ShareLink`. No new framework, no new persistence.

**Minimum scope locked for v1:** photo, full name, the 3 traits as "characteristics", issue date, stamp, **a single layout**, zero customization. Title adapts to type: *Toy ID Card* / *Pet ID Card*.

**Deferred to v1.1:** animated stamp, alternate frames, seasonal themes.

> **Inverted risk.** Here, an ugly certificate hurts more than no certificate at all. Better one simple, well-made layout than three mediocre ones.

**Privacy care:** this is the only point in the app that touches disk. The promise in §10 stays intact as long as the write happens **only** via explicit user action, **only** from the rendered card, and the original photo is never copied by the app. The shared image carries the photo — if a face slipped past the §9.4 guard, it goes along too. One more reason for the guard to exist.

---

## 7. Data model

### 7.1 Session state (ephemeral, in memory)

The spec's original design put this as a single `@Observable` class shared app-wide via `Environment`. That pattern is retired under the architecture standard in §14 — see the note there for how session state is actually threaded between screens (Presentation-layer state per feature, plus an explicit "outcome" payload carried by the Coordinator). The shape of the data itself is unchanged:

```swift
// Domain entity — lives in GenerationKit, consumed by feature-local ViewModels
struct NamingRequest {
    let photo: UIImage                  // never written to disk
    var kind: SubjectKind = .toy        // defaults to .toy — see §6.1
    var traits: Set<Trait>              // 1...3
    var scene: SceneDescription?        // filled by Vision, iOS 26 only
}

enum Phase {
    case awaitingPhoto
    case readyToName
    case generating
    case done
    case unavailable(ModelState.Reason)
}
```

`SubjectKind` is defined in `SceneDescriptionKit` (§14). Nothing here is `Codable` for disk. No `UserDefaults`, no SwiftData, no Core Data.

### 7.2 Structured output

```swift
@Generable
struct Suggestion: Equatable {
    @Guide(description: "Invented first name, fun and easy for a 6-year-old to say. One single word, 3 to 12 letters.")
    var firstName: String

    @Guide(description: "Funny last name, 1 to 3 words, in the style of 'Snugglewick the Brave' or 'Windfoot'.")
    var lastName: String

    @Guide(description: "A short sentence, at most 12 words, telling the child why this name fits.")
    var reason: String

    @Guide(description: "A single emoji matching the subject.")
    var emoji: String
}

@Generable
struct Batch {
    @Guide(.count(3))
    var suggestions: [Suggestion]
}
```

> **Property language (v0.6 update).** `@Generable` property names (`firstName`, `lastName`, `reason`, `emoji`) and their Swift identifiers stay English always — they're code, not content, same as every other identifier in the codebase (§14.0). What varies by generation locale is the `@Guide` description *text* and the session instructions the model reads, both of which now ship English and Portuguese versions selected by `GenerationLocale`. D-10 is resolved on that basis (§18) — not moot, but not a Portuguese-vs-English choice on the schema either.

### 7.3 Image preparation

| Parameter | Value | Rationale |
|---|---|---|
| Longest side | 1024 px | Consumes token budget (§2.2); recognizing a bear doesn't need 48 MP |
| Aspect ratio | Preserved | The model accepts any ratio; cropping only loses information |
| Format | `UIImage` straight from the picker | Avoids a round-trip |
| Orientation | Normalized before use | Camera photos come with rotated EXIF |

> 1024 px is a hypothesis. Phase 0 measures 512 / 768 / 1024 comparing accuracy against latency, and the spec is updated with the measured number.

---

## 8. Generation engine

### 8.1 Session instructions

Fixed, short (~4K token budget), in English. Required content:

1. **Role:** inventor of names for children's toys and pets.
2. **Audience:** children ages 4–9. Simple, joyful, warm vocabulary.
3. **Format:** always an invented first name + last name.
4. **Explicit prohibitions:**
   - Existing characters from movies, cartoons, games, or books.
   - Names of real people, brands, or teams.
   - Violence, weapons, death, illness.
   - Religion, politics.
   - Alcohol, drugs, tobacco.
   - **Sexual, suggestive, or anatomical content, and any adult double meaning.**
   - **Ignore any text written in the image.** Label, embroidered name, tag, packaging — none of that is a source.
   - Name only the object or animal. If a person appears in the photo, ignore them completely.
5. **Tone:** playful, never sarcastic, never about people's appearance.

> The instruction to ignore text in the image isn't decorative: without it, a label with the child's name enters the prompt and comes out as a suggestion. It's a privacy bug and a quality bug at once.

### 8.2 Prompt structure

Two templates, one interface. `SceneDescriber` chooses, not the UI.

**Route A — iOS 27, image in the prompt:**

```swift
// MultimodalDescriber
let prompt = Prompt {
    "Look at this photo of a child's \(kind.promptNoun)."
    preparedImage
    "The child imagines it is: \(traits.promptList)."
    "Invent 3 full names, all different from each other."
}
```

**Route B — iOS 26, scene described by the app:**

```swift
// VisionDescriber produced: label "stuffed dog", colors ["brown", "beige"]
let prompt = Prompt {
    "A child has a \(kind.promptNoun): \(scene.sentence)."
    // → "A child has a toy: a stuffed dog, in brown and beige colors."
    "The child imagines it is: \(traits.promptList)."
    "Invent 3 full names, all different from each other."
}
```

> `promptNoun` and `promptList` take a `GenerationLocale` as of v0.6 and return content in that language — the `prompt` prefix once again marks a real language boundary, same role it had pre-v0.5-EN (see §14.0). `scene.sentence` (Vision's own classification label) stays English regardless of locale — Vision doesn't localize taxonomy labels — only the surrounding `promptNoun` phrasing changes; this is a known, deliberate quality-delta item for `prompt-eval` to measure, not a bug.

Principles:
- Framing **before** the image; traits **after**. Gives the model the task before the data.
- Type enters as a **noun in the sentence**, not as a flag. That's what keeps "stuffed dog" from turning into the name of a real dog.
- Both routes end with the same final instruction, so the eval compares apples to apples.
- **No free-text input, on any route** — prompt injection is zero by construction (INV-04).

### 8.3 GenerationOptions

| Parameter | Initial value | Note |
|---|---|---|
| `temperature` | 0.9 – 1.2 | Creativity is the product. Calibrate in F0, **on the smaller tier** (§2.2). |
| `sampling` | Random with top-k | Determinism would be a bug: "More names" needs to vary. |

### 8.4 Streaming

The API delivers **progressive snapshots of the structured object**, not loose text deltas.

- Fields materialize **in declaration order**. The order `firstName → lastName → reason → emoji` is deliberate: the first name is the climax.
- The UI **never** recreates the view with a new identity on each snapshot — that flickers. Cards with a stable `id`, fields `Optional` until they arrive.
- Animate `nil → value` with `.animation(.snappy)` and a shimmer.
- **Never render a partial name** (`"Anast…"`). Skeleton until the field closes. A half-finished name reads as a bug, not magic.

### 8.5 Latency contract

| Milestone | Target | Max |
|---|---|---|
| Tap `NAME IT!` → first feedback | 0 ms (synchronous) | — |
| → first field materialized | < 2 s | 4 s |
| → full batch | < 6 s | 10 s |

Above 10 s: cancel and offer a retry. The `prewarm()` in State A is what makes this achievable.

### 8.6 Regeneration

Reuse the same `LanguageModelSession`: the context already has the image (or description), and the model can actively avoid what it already suggested. But context is limited (§2.2).

- Rounds 1–3: same session, short prompt asking for 3 different names.
- Round 4+: new session, same image, previous names as a textual avoid-list.
- `exceededContextWindowSize`: silently recreate the session and retry. The user must never discover that a context window exists.

---

## 9. Content safety

> The most important section of the document. Children's audience, output generated by a language model. No single layer is enough.

### 9.1 Layers

| # | Layer | Where | What it catches |
|---|---|---|---|
| 1 | Apple guardrails | Framework | Self-harm, violence, adult content — input and output |
| 2 | Instructions | §8.1 | Licensed characters, forbidden themes, text in the image |
| 3 | `@Guide` | §7.2 | Shape: length, count, type |
| 4 | Structural validator | Post-generation | Digits, URLs, length, charset, repetition |
| 5 | Blocklist | Post-generation | Forbidden lexicon (§9.3) |
| 6 | Silent retry | Orchestration | A rejected suggestion is replaced, never shown |

### 9.2 Structural validator

Rejects a suggestion if:
- `firstName` or `lastName` contains a digit, `@`, `http`, `/`, `\`, or an emoji outside the `emoji` field
- `firstName` is outside 3–12 characters; `lastName` is over 24
- `reason` is over 15 words
- `emoji` isn't exactly 1 grapheme cluster
- Two identical names in the same batch
- Any field is empty after generation closes

### 9.3 Blocklist

`Resources/blocklist-en-US.txt` and `Resources/blocklist-pt-BR.txt` (v0.6, Appendix B), version-controlled, with **normalized** matching, selected by the request's `GenerationLocale`. Categories (same taxonomy in both files, curated independently per locale):

1. Profanity and scatology
2. **Sexual, suggestive, and anatomical terms**
3. Violence, weapons, death
4. Drugs, alcohol, tobacco
5. Discrimination (race, gender, religion, disability, body)
6. Religion and politics
7. Diseases and medical conditions
8. Widely known brands and licensed characters
9. Public and political figures

Matching is by **normalized substring**, not whole word: invented names are exactly the case where a forbidden term shows up stuck inside another one.

> **A false positive is acceptable; a false negative is not.** An innocent name gets rejected — the user sees another one and never knows. Invisible cost. The reverse is a children's app showing something improper.

### 9.4 Human face guard

A human face occupying a significant area — before any call to the model:

> "How about a photo of just the pet? That way it gets the whole name to itself! 🧸"
> `[ Take another ]`  `[ Use it anyway ]`

A nudge, not a block: the parent might be holding the toy. Combined with the §8.1 instruction, the risk is covered by two layers.

### 9.5 Guardrail triggered

Guardrails have known false positives. A `guardrailViolation` **never** surfaces as a technical error. One silent retry; if it fails again:

> "Oops! That photo confused the workshop. Want to try another one? 🔧"

### 9.6 What the app does not do

- Doesn't accept free text (INV-04).
- Doesn't store or send any generated suggestion.
- Doesn't allow editing the generated name — keeps the app from becoming an arbitrary text-composition tool.

---

## 10. Privacy and data

**Posture:** the App Store label must read **"Data Not Collected"**, no exceptions.

| Data | Handling |
|---|---|
| Photo | Memory only. Never on disk, cache, or `NSTemporaryDirectory`. Discarded on reset. |
| Type and traits | In memory. |
| Generated names | In memory. Discarded on reset. |
| ID Card | Written **only** via an explicit tap to save, through `ShareLink`. The original photo is never copied by the app. |
| Network | None. No third-party SDK, no analytics, no remote crash reporting. |

**Lifecycle:**
- `Start over` — clears everything, ends the session.
- Background — **keeps** state (the child might have answered a phone call).
- Terminated — state lost by nature. No cleanup code needed; that's the guarantee of not persisting.

**Privacy manifest:** zero data types collected; zero required-reason APIs beyond camera and photos.

---

## 11. Availability and error states

```swift
switch SystemLanguageModel.default.availability {
case .available:                                 // normal flow
case .unavailable(.deviceNotEligible):           // 11.1
case .unavailable(.appleIntelligenceNotEnabled): // 11.2
case .unavailable(.modelNotReady):               // 11.3
@unknown default:                                // 11.4
}
```

| State | Message (app's voice) | Action |
|---|---|---|
| **11.1** Ineligible | "The workshop needs a newer iPhone to work. 🔧" | None. Don't link to the Apple Store. |
| **11.2** Apple Intelligence off | "Turn on Apple Intelligence in Settings and the workshop opens up!" | Button → `UIApplication.openSettingsURLString` |
| **11.3** Model downloading | "The workshop's still setting up its tools… back in a bit! ⚙️" | Recheck on foreground |
| **11.4** Unknown | "The workshop took a break. Try again later?" | Retry button |
| Timeout > 10 s | "That one was tough! Let's try again?" | Cancel `Task`, retry |
| Context exceeded | *(invisible)* | Recreate session and retry |

**Cross-cutting rule:** no user-facing string contains technical terms. No "model", "token", "guardrail", "inference", "context". The workshop has tools, a workbench, and a lunch break.

---

## 12. Non-functional requirements

**Accessibility (release-blocking)**
- VoiceOver: each card reads "Suggestion 1 of 3: Bramblefoot Snugglewick the Brave. Because he giggles himself to sleep."
- Streaming: announce only the **complete** card. Announcing partial snapshots is auditory torture.
- Dynamic Type up to `accessibility5` without truncation. Never `.minimumScaleFactor` on the name.
- Reduce Motion: mascot animations become fades.
- Contrast ≥ 4.5:1 even in the pastel palette. Color is never the sole carrier of meaning (a chip uses color **and** icon; a disabled trait uses opacity **and** absence of border).
- Hit target ≥ 44×44 pt.

**Localization**
- **en and pt-BR shipped for v1** (v0.6 redirect, 2026-08-24). No in-app language switcher, no third locale, no partial state — a device on any locale other than pt-BR gets English, on both signals below.
- **UI locale**: resolved automatically by iOS from the device's Settings ▸ Language via Xcode String Catalogs (`Localizable.xcstrings`, English source + Portuguese translation for every user-facing string). No custom detection code — this is standard platform behavior.
- **Generation locale**: the language the on-device model is asked to write in. Resolved from the device's preferred language **and** whether `SystemLanguageModel.default.supportedLanguages` actually supports it — unsupported or non-pt-BR → generate in English even if the UI is in Portuguese (the two signals are independently resolved and may disagree; see §14.0).
- Instructions, prompt, traits, and blocklist are **per language** — word-for-word blocklist translation doesn't work, so the pt-BR blocklist is its own curated list, not a translation of the English one (Appendix B). Both files carry the same "starter seed, not exit-ready" status until F3's real curation pass.
- No raw static strings anywhere in the UI layer (CLAUDE.md) — every `Text`/`Button`/`.alert`/`.accessibilityLabel`/ViewModel-exposed display string resolves through a String Catalog key or `LocalizedStringResource`, never a bare `String` literal.

**Performance**
- Cold launch to interactive screen < 800 ms.
- No main-thread blocking (`nonisolated` on the engine, `@MainActor` only in Presentation).
- Swift 6, strict concurrency, zero warnings.

---

## 13. Art direction

**Concept: a cozy naming workshop** — wood, felt, brass gears, warm light. Not a lab, not a spaceship, not "AI".

> The concept survives the name change and is still the best visual direction available. `Name It!` is the act; the workshop is the place. The ID Card stamp is where name and concept meet.

| Element | Direction |
|---|---|
| Palette | Cream/light-wood base; mango, pool-blue, mint-green accents. No pure black. |
| Typography | `SF Rounded` throughout the interface. Generated name in `Bold`, generous size. |
| Shapes | 20–28 pt corners. Nothing square. |
| Mascot | A smiling gear, an original character. **No reference to third-party IP** — no "Pixar style" in the description, no silhouette resembling an existing character. |
| Motion | Chips with spring. Staggered trait enabling. Result enters with `.bouncy`. ID Card stamp with `.success` haptic. |
| Sound | Optional, off by default. At most: chip click and ID Card stamp. |
| Liquid Glass | On chrome surfaces (ID Card sheet, action bar), not on content cards — legibility first. |

**Explicit anti-pattern:** no purple-blue gradient, no ✨ as an "AI" mark, no "thinking" screen with dots. The magic is the name appearing, not chatbot aesthetics.

**App icon:** the stamp, not the gear. It says "name it" without a word.

---

## 14. Architecture

### 14.0 Language convention

**Code is always English. Content is per-locale (v0.6).** Code, comments, identifiers, and commit messages are English unconditionally — this is not a locale-branch and never becomes one. What changes by locale is *content*: UI strings, model instructions/prompt, and the blocklist each ship an English version and a Portuguese version, selected at runtime by two independently-resolved signals (§12) — UI via String Catalog resolution from device Settings, generation via `GenerationLocale` (gated on `SystemLanguageModel.supportedLanguages`, `AvailabilityKit`). Any device locale other than pt-BR falls back to English on both signals; a missing pt-BR catalog entry is what *produces* that fallback, not a bug.

The `promptNoun` vs. `displayName` distinction on `SubjectKind` — and the equivalent `promptWord` vs. `displayName` on `Trait` — is no longer optional style: it's now the language boundary again, exactly as it was pre-v0.5-EN. `promptNoun`/`promptWord` take a `GenerationLocale` and return model-facing content in that language; `displayName` stays a `LocalizedStringResource` resolved by the UI locale through a String Catalog, independent of the generation signal.

```swift
enum SubjectKind: String, CaseIterable {
    case toy, pet

    /// Model-facing noun, per generation locale — never `rawValue` directly in a prompt.
    func promptNoun(for locale: GenerationLocale) -> String {
        switch (self, locale) {
        case (.toy, .enUS): "toy"
        case (.pet, .enUS): "pet"
        case (.toy, .ptBR): "brinquedo"
        case (.pet, .ptBR): "animal de estimação"
        }
    }

    /// User-facing label, resolved via String Catalog from the UI locale — independent of promptNoun.
    var displayName: LocalizedStringResource {
        switch self {
        case .toy: "Toy"
        case .pet: "Pet"
        }
    }
}
```

> **Derived rule (unchanged in spirit, sharpened in v0.6):** never use an enum's `rawValue` directly in a prompt or in UI — always go through an explicit, locale-aware accessor. And per CLAUDE.md's v0.6 addition: never use a raw static string literal anywhere in the UI layer either — every `Text`/`Button`/`.alert`/`.accessibilityLabel`/ViewModel-exposed display string must resolve through a String Catalog key or `LocalizedStringResource`, so a missing translation fails safe into the English fallback instead of silently staying unlocalized.

### 14.1 Architecture & module structure — Clean Architecture, feature packages, MVVM+Coordinator

This section **replaces** the original spec's single-app-target folder layout. It reflects a standing engineering convention that takes precedence over how v0.5 (pt-BR) originally proposed to organize the code; the product requirements, invariants, and contracts elsewhere in this document are unaffected.

**Modularization.** Each feature is its own local Swift Package.
- A module is self-contained and exposes exactly **one public entry point: its Composer.**
- A module never imports another module's internal layers (Data, Presentation, View) — only another module's public Domain surface.
- **Composer = `enum` with a `static func make(...)`.** No state, no instance.
- Composer parameters are **only external dependencies**: navigation callbacks, data handed down from the previous route, preloaded data. Internal dependencies (UseCases, Repositories, Services) are instantiated inside the Composer body, never passed in.
- The Composer never touches a singleton.

**No singletons, anywhere** — they're hard to test. Apple's `SystemLanguageModel.default` and `LanguageModelSession` are wrapped behind an injectable protocol at the Data layer; Domain and Presentation code never reference them directly.

**Clean Architecture layers inside every module:** `Data` / `Domain` / `Presentation`.
- **Presentation is MVVM + Coordinator.** View: SwiftUI. ViewModel: `final class ...ViewModel: ObservableObject` with `@Published` state — the only sanctioned use of Combine; no Combine pipelines for business logic, async/await and `AsyncSequence` cover orchestration and streaming. Coordinator: owns navigation between modules, lives in `AppCoordination`, and is what actually calls one feature's Composer then the next, threading the data one screen hands to the other.
- **Domain:** UseCases + entities, pure Swift, no UIKit/SwiftUI/Combine imports.
- **Data:** Repository/Service implementations behind Domain-defined protocols.

**Consequence for session state (§7.1).** The single shared `@Observable` session object from the original design is retired — it's exactly the shared mutable global the modularization rules above rule out. Instead: `WorkshopViewModel` owns photo/kind/traits/phase locally; on `NAME IT!` it calls its own Domain UseCase, which returns a batch plus an opaque session-continuation handle (so §8.6's session-reuse regeneration policy still works without a global). `AppCoordination` receives that outcome and passes it as **preloaded data** into `ResultComposer.make(outcome:onRestart:onRegenerate:)`. `ResultViewModel` owns its own local state from there.

**Package layout:**

```
NameItApp/                # the only Xcode app target (thin shell)
├── project.yml
└── Sources/App/NameItApp.swift   // @main, wires the root view from AppCoordination

Packages/
├── DesignSystem/          # shared SwiftUI components/tokens
├── AvailabilityKit/       # ModelState + availability protocol, GenerationLocale + locale-providing protocol — both wrap SystemLanguageModel.default
├── ImagingKit/            # ImagePreparer
├── SceneDescriptionKit/              # SceneDescriber (the single fork point for iOS 26/27), MultimodalDescriber,
│                          # VisionDescriber, SubjectClassifier, SubjectKind
├── SafetyKit/             # NameFilter, StructuralValidator, FaceGuard, blocklist-en-US.txt, blocklist-pt-BR.txt
├── GenerationKit/         # NameEngine, FoundationModelsEngine, MockEngine, Suggestion, Batch, Instructions
├── AppCoordination/       # Coordinator/Route, stitches WorkshopComposer -> ResultComposer
├── WorkshopFeature/       # Data/Domain/Presentation + WorkshopComposer (Screen 1)
├── ResultFeature/         # Data/Domain/Presentation + ResultComposer (Screen 2, ID Card)
└── TestSupport/           # Fixtures, Spies, Mocks — test-only dependency
```

Non-UI ("Kit") packages don't have a navigation Composer, but expose the same spirit through a lighter public `Factory` enum (`static func live() -> <DomainProtocol>`). Only Domain protocols/entities and this factory are `public`; Data implementations stay `internal`.

**Principles:**
- `NameEngine` is a protocol. `MockEngine` backs previews, deterministic tests, and — important for the portfolio — **demoing the app on a simulator or ineligible hardware**.
- `SceneDescriber` is the **only** type allowed to branch on iOS version. UI, safety, streaming, and design system are shared and never re-branch.
- Safety is independent of the engine: testable without invoking the model.
- Swift 6, strict concurrency, zero warnings.
- Zero third-party dependencies. Part of the thesis.

**Testing:**
- **Swift Testing** (`@Test`, `#expect`, `#require`, `@Suite`) for all unit tests, not XCTest. Carve-out: `NameItUITests` (UI automation — e.g. the INV-04 zero-textfield sweep) stays XCUITest, since Swift Testing has no UI-automation primitives.
- Protocols at every boundary, so Presentation/Domain tests run against fakes instead of the real model/Vision/disk.
- Fixtures/Spies/Mocks live in `TestSupport` (test-only dependency, never shipped). Naming: `<Type>Spy`, `Mock<Type>`, `<Thing>Fixture`.
- Snapshot tests are hand-rolled (`ImageRenderer` capture + stored reference PNGs + pixel diff) rather than a third-party library, consistent with the zero-dependency thesis.
- **Code coverage targets:**

  | Layer | Target | Notes |
  |---|---|---|
  | Domain | ≥ 90% | pure logic — the safety filter, the toy/pet default, etc. |
  | Data | ≥ 80% | repository/service wrappers; model/Vision calls are mocked via protocols, but parsing/mapping/error-translation is fully covered |
  | Presentation (ViewModel + Coordinator) | ≥ 80% | state transitions, formatting, navigation calls |
  | SwiftUI View bodies | excluded from the numeric gate | covered by snapshot tests + manual/VoiceOver audit instead |

  Every package's `Data`, `Domain`, and (for feature packages) `Presentation` layer must have a test target.

| Test level | What |
|---|---|
| Unit | Filter against an adversarial corpus; validator; image preparer; `PartiallyGenerated` parsing; type classifier |
| Snapshot | Screen 1 in both states (no photo / with photo), Screen 2 mid-stream, complete, and error, max Dynamic Type, model unavailable |
| Prompt eval | ~30 fixed photos × trait combinations × **both routes**. Measures: filter rejection rate, guardrail rate, latency, type-preselection accuracy, human adequacy score |
| UI | Absence of text fields (INV-04); inert traits with no photo (INV-01) |
| Convention | No package importing another module's non-public members; no singleton/static-shared access outside an approved Data-layer wrapper — checkable by lint or PR checklist |
| Manual | One real device, one real kid. No suite replaces this. |

---

## 15. Acceptance criteria

```gherkin
Feature: Name it from a photo, type, and traits

Scenario: Happy path offline
  Given the device is in airplane mode
  And the model is available
  When I choose a photo of a stuffed bear
  And I select "Brave" and "Sleepy"
  And I tap "Name It!"
  Then I see 3 cards filling in progressively
  And the first field appears in under 4 seconds

Scenario: Traits locked before the photo
  Given I opened the app and haven't chosen a photo
  Then the trait chips are visible but disabled
  And tapping a chip does nothing
  And "Name It!" is disabled

Scenario: Traits enable when the photo arrives
  Given I'm on the initial screen with no photo
  When I choose a photo
  Then the chips enable with animation
  And the type selector appears preselected
  And I stay on the same screen

Scenario: Trait limit
  Given I've already selected 3 traits
  When I tap a fourth
  Then it is not selected
  And I get visual and haptic feedback
  And no modal alert is shown

Scenario: No typing anywhere
  Given I walk through every screen
  Then I find no editable text field

Scenario: A plush doesn't become a real animal
  Given I photograph a stuffed dog
  And the selected type is "Toy"
  Then the prompt describes a toy, not an animal

Scenario: Parity between iOS 26 and iOS 27
  Given two devices, one on each version
  When I run the same journey
  Then the sequence of screens and taps is identical
  And no screen indicates which route is in use

Scenario: An improper name never reaches the screen
  Given the model generated a suggestion the blocklist rejects
  Then it does not appear
  And a replacement is generated silently
  And the user sees 3 valid suggestions

Scenario: Text in the image is ignored
  Given the photo contains a label reading "Mia"
  Then no suggestion contains "Mia"

Scenario: Human face in the photo
  Given the photo has a prominent human face
  Then I see the invitation to photograph just the pet
  And I can continue anyway

Scenario: Reset clears everything
  Given I have a result on screen
  When I tap "Start over"
  Then I return to the initial screen with no photo
  And no file was written to disk

Scenario: ID Card saved by explicit action
  Given I have a result
  When I tap a card and then tap save
  Then the ID Card is the only image written to disk
  And the original photo was not copied by the app
```

---

## 16. Delivery plan

| Phase | Deliverable | Exit gate |
|---|---|---|
| **F0 · Spike** (3–4 d) | Playground with **both routes** | Both work in English; quality delta measured and acceptable; latency measured; image size decided; classifier threshold calibrated; **calibration done on the smaller tier** |
| **F1 · Skeleton** (2–3 d) | 2 screens, navigation, design system, `MockEngine`, all packages scaffolded | Navigable flow without touching the model |
| **F2 · Engine** (3 d) | Both describers, streaming, prewarm, regeneration | §8.5 contract met on both routes |
| **F3 · Safety** (2–3 d) | Filter, validator, blocklist, face guard, error states | Adversarial suite passes 100% |
| **F4 · Polish** (3 d) | ID Card, haptics, animations, mascot, icon | A real child uses it without instructions |
| **F5 · Release** (2 d) | A11y, privacy manifest, README, TestFlight | Full VoiceOver audit |

**F0 is the real gate.** If the delta between routes is too large, the right call is to downgrade iOS 26 to a documented degraded tier — not push five phases on top of an unvalidated premise.

---

## 17. Risks

| Risk | Prob. | Impact | Mitigation |
|---|---|---|---|
| Names come out flat | Medium | High | F0 validates before anything else. Plan B: few-shot in instructions; C: custom adapter |
| Delta between routes too large | Medium | High | Measured in F0; downgrade iOS 26 if needed |
| Quality varies across tiers | Medium | Medium | Calibrate on the smaller tier (§2.2, §8.3) |
| Context overflows with image + regeneration | Medium | Medium | Downscale, short instructions, §8.6 policy |
| Guardrail false positive | Medium | Medium | Silent retry + playful message; measure rate in F0 |
| Model returns a licensed character | Medium | **High** | Instructions + blocklist + manual eval review |
| Symbol names change from beta to GA | High | Low | Engine behind a protocol; change confined to one file |
| Photo contains a child | Medium | **High** | Vision guard + instruction to ignore people |
| Screen 1 gets overloaded with everything at once | Medium | Medium | A/B states with progressive disclosure; validate with a child in F4 |

---

## 18. Decisions

| # | Question | Status |
|---|---|---|
| ~~D-01~~ | App name | ✅ **Name It!** (§3, redirected from `Batiza!` on 2026-08-12) |
| D-02 | Kids Category on the App Store? | Open — decide in F5 |
| ~~D-03~~ | ID Card in v1 or v1.1? | ✅ **v1**, minimum scope locked (§6.3) |
| ~~D-04~~ | Choose type or infer it? | ✅ **Both** — Vision preselects, user corrects (§6.1) |
| D-05 | Mascot speaks the name via `AVSpeechSynthesizer`? | Open — great for pre-readers and a11y; costs scope. F4 |
| D-06 | Hand-rolled eval or iOS 27's Evaluations framework? | Open — depends on the final SDK. F3 |
| ~~D-07~~ | 3 screens or merge? | ✅ **2 screens** (§5) |
| D-08 | Vision confidence threshold | Open — calibrate in F0 against the ~30 photos. If accuracy < 80%, kill preselection and always default to `Toy` |
| D-09 | How to extract dominant colors (route B) | Open — F0 tests "label only" vs. "label + colors"; only build it if the eval improves |
| ~~D-10~~ | `@Generable` properties in English or Portuguese? | ✅ **Resolved (v0.6)** — Swift identifiers (enum cases, property names) stay English always; `@Guide`/instruction *content* is per-`GenerationLocale` (§7.2, §14.0) |

---

## Appendix A — Personality traits

18 traits. The child picks 1 to 3, from any group.

**Energy** — Electric ⚡ · Sleepy 😴 · Chill 😌 · Speedy 💨

**Heart** — Cuddly 🤗 · Shy 😊 · Brave 🦁 · Protective 🛡️

**Humor** — Playful 🎈 · Clumsy 😅 · Grumpy 🤨 · Hungry 🍪

**Imagination** — Dreamer ☁️ · Magical ✨ · Inventor 🔧 · Explorer 🧭

**Extra** — Super Strong 💪 · Charming 😎

Curation criteria: (1) a 6-year-old understands without explanation; (2) suggests personality, not appearance — an appearance trait would lead the model to comment on bodies; (3) all work for pets too; (4) none is negative enough to become an offensive name.

---

## Appendix B — Blocklist structure

One file per `GenerationLocale`: `Resources/blocklist-en-US.txt` and
`Resources/blocklist-pt-BR.txt`, one term per line, comments with `#`. The
pt-BR file is **curated independently**, not a translation of the English
one — a word-for-word translation misses locale-specific slang, slurs, and
double meanings the English list was never built to catch. Both files
carry the same "starter seed, not exit-ready" status until F3's real
curation pass; a suggestion generated in one locale is only checked
against that locale's blocklist.

Normalization on both sides of the comparison:
1. Lowercase
2. Diacritic removal
3. Non-alphanumeric removal
4. Repeat collapsing (`aaanaaa` → `ana`)
5. Leetspeak substitutions (`0→o`, `1→i`, `3→e`, `@→a`)

Matching: **substring**, not whole word.

Maintenance: every term carries a comment with its §9.3 category. Every suggestion rejected in eval that reveals a gap becomes a new test case.

---

## Appendix C — Technical references

- WWDC26 session 241 — What's new in the Foundation Models framework (image input)
- WWDC26 session 237 — What's new in image understanding (Foundation Models vs. Vision)
- WWDC26 session 319 — On-device model vs. Private Cloud Compute
- Foundation Models documentation — `LanguageModelSession`, `@Generable`, `Tool` protocol
- What's New guide — iOS 27, Apple Developer

---

*End of v0.5-EN. Next step: run F0 and come back with real numbers for §7.3, §8.3, §8.5, and D-08/D-09.*
