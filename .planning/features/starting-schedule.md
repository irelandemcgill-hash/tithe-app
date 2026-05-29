# Feature: Starting Schedule

**Status:** Planned. Build gated behind clearing the CopyBank pending-review queue (Ireland's decision 4).
**Internal name:** `StartingSchedule` (the artifact) + `StartingScheduleBuilder` (the generator).
**Naming constraint (CMO):** Never "propose / recommend / suggest" in code names *or* UI. The app is a mirror, not a guide. It hands the user a draft built from their own answers.

---

## What this is

After the Algorithm Audit, Tithe hands the user a **starting schedule** — a set of recurring focus blocks built from what they told us. The user owns it from the first moment: fully editable, no app-driven escalation. Also re-runnable ad hoc from Settings.

This is NOT "Tithe measured your usage and computed a plan." That is impossible (see constraint) and off-brand (it is what the audit critiques). It is "Tithe asks a few questions and reflects a starting structure back."

---

## The hard technical constraint (why it is built this way)

Apple's Screen Time privacy model prevents reading actual app usage:

- `FamilyActivitySelection` returns opaque `ApplicationToken` blobs — no app names, bundle IDs, or usage minutes.
- Usage durations are only readable inside a sandboxed `DeviceActivityReport` extension and **can never be passed back** to the host app's logic. Display-only by Apple's design.
- The project has no `DeviceActivityReport` extension today (only `DeviceActivityMonitorExtension`, `ShieldActionExtension`, `ShieldConfigExtension`).

Therefore the schedule generator runs entirely off **declared signal**, never measured signal.

---

## CMO rulings (locked — do not relitigate without CMO)

1. **Self-report framing holds, strongly.** Measurement-based would be "the algorithm calling the algorithm manipulative." Self-report is the only coherent version.
2. **"Realistic yet aspirational" is rejected** — imported productivity-app value system. The Tithe frame is **"a considered starting point"** — the tailor model (gives you something to react to; does not tell you what fits), not the personal trainer.
3. **Escalation: static, full stop.** No app-driven growth. An escalating schedule = the app deciding the user's future commitments = coaching scheduled in advance, and it recreates the "failing to keep up with your own progress" dynamic the audit critiques. The user escalates by consciously editing. The friction of that edit is the mechanism.
4. **Brand risk flagged:** the word "propose/proposed" assigns Tithe an opinion. Hold the mirror metaphor internally. Watch schedule-setup completion rate — if low, the cause is framing that feels prescriptive, and the fix is the words on that one screen, never the logic.

### Locked reveal copy (CMO-authored)

- **Headline:** `a place to start.`
- **Supporting line:** `this schedule is built from what you told us. it's not a goal. adjust it until it's yours.`
- **Stripped alternative supporting line:** `built from your answers. edit freely.`
- **Banned at this surface:** "we suggest," "we think," "based on your habits," "designed to help you," "recommend."

---

## Scope decisions (Ireland)

1. **Both phases committed** (Phase 1 recommender + Phase 2 DeviceActivityReport mirror).
2. **Placement:** right after the audit completes, AND available ad hoc in Settings (re-runnable).
3. **Intake:** 3–5 multiple-choice questions.
4. **Timing:** build after the CopyBank pending-review queue is cleared.

---

## Signal available at generation time

| Source | Field | Use |
|--------|-------|-----|
| Audit | `selectedPlatforms` (7 enum) | Which platforms the block targets |
| Audit | `responses` (per-platform frequency/behavior) | Weight / priority of blocks |
| Onboarding | intent selection | Tone of the schedule |
| Family Controls | `blockedAppsData` (opaque token blob) | The exact app set to block — reused as-is, no names needed |
| Subscription/tithe | method + amount | Consequence attached to each block |

---

## Phase 1 — The builder (core feature)

### 1. Intake (3–5 multiple-choice questions)

Maps answers → generation parameters. **Final wording owned by CMO.** Candidate parameter space:

- **When attention slips most** → block *timing*. (morning / workday / evening / late night)
- **How much focused time feels right to start** → block *count + duration*. (one short block / a couple blocks / a structured day)
- **Which days** → `dayOfWeek` coverage. (every day / weekdays / custom)
- *(optional 4th)* **Which platform pulls hardest** → block *priority* (can also be derived from audit responses, so this may be redundant — CMO + I decide whether to ask or infer).
- *(optional 5th)* **What the time is for** → may already be covered by onboarding intent.

Lean: 3 questions (timing, amount, days), infer the rest. Add a 4th only if it earns its place.

### 2. `StartingScheduleBuilder` (pure function)

`StartingScheduleBuilder.build(from: IntakeAnswers, audit: AuditSignal, appSelection: Data) -> [StartingScheduleBlock]`

- Pure, testable, no side effects.
- "Considered starting point" rule: 1–2 modest blocks, never an all-day lockdown that sets the user up to fail. Block timing follows declared weak spots. Reuses existing app selection. Attaches existing tithe method/amount.
- Output is a draft, not written anywhere until the user accepts.

### 3. Review-and-edit surface

- Reveal copy (locked above).
- Every block editable from day one. Accept-all writes `FocusSchedule` rows via existing `ScheduleService`. Everything stays editable afterward in the existing Schedules UI.
- `FocusSchedule` model already fits: `dayOfWeek`, `startTime`, `endTime`, `appSelectionData`, `redirectMethod`, `redirectAmount`, `isEnabled`.

### 4. Entry points

- **Post-audit:** after `completeAudit`, route into the intake → builder → review flow.
- **Settings:** a re-runnable entry under the existing "ALGORITHM AUDIT" or "FOCUS SCHEDULES" section. Re-running offers a fresh starting schedule without disturbing existing schedules until accepted.

---

## Phase 2 — The mirror (DeviceActivityReport extension)

Lets the user *see* their real top apps + usage rendered in Tithe's design, at the intake moment, so the self-report is answered with the truth in front of them. The numbers stay sandboxed — they never reach the builder.

### Scaffolding required

- **New extension target:** `DeviceActivityReport` extension (SwiftUI-only).
- **Entitlement:** Family Controls — already held by the app, confirm it extends to the new target.
- **Structure:** custom `DeviceActivityReport.Context` + a configuration that renders top apps/categories. Tithe-styled (NVA palette, typography) within the sandbox's rendering limits.
- **Data flow:** display-only. No write-back to App Group, no persistence, no network. This is enforced by Apple, not optional.
- **Placement:** shown inside/adjacent to the intake — "here is the ground truth" — before the user answers. Differentiation vs iOS Settings > Screen Time is purely Tithe's voice + timing + the audit context.

### Honest cost/value note

Phase 2 is a real new extension target with sandbox constraints and limited code sharing. Its value is "user sees their numbers in Tithe's frame at the right moment," which mostly duplicates iOS Settings. Worth doing per Ireland's decision, but Phase 1 is the feature; Phase 2 enriches it. Build Phase 1 first, verify, then Phase 2.

---

## Build order (once unblocked)

1. `IntakeAnswers` model + `StartingScheduleBuilder` pure function + unit tests (no UI, no Apple deps — fully testable).
2. Intake UI (3 questions, CMO-worded) + reveal/review surface (CMO copy wired).
3. Post-audit routing + Settings re-run entry point.
4. Acceptance writes through `ScheduleService`. Verify against existing schedule registration.
5. **Phase 2:** scaffold `DeviceActivityReport` extension, render top-apps mirror, place in intake.

## CMO involvement points

- Intake question wording (all of it).
- Any string on the reveal/review surface beyond what is already locked.
- The Settings entry-point label.
- Phase 2 mirror screen framing copy.

## Open items to resolve before build

- Final intake question count (3 vs 4 vs 5) and exact wording — CMO.
- Whether to ask "which platform pulls hardest" or infer it from audit responses.
- Settings placement: under "ALGORITHM AUDIT" or "FOCUS SCHEDULES" section.
