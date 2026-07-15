# UX Revision Pass 2 — internal review + ingest checklist

*2026-07-14. Review of the 11-board revision (Shield, Unlock/Redirect Confirmation,
Transition, Schedule Create, Schedule Active, Dashboard, Profile, Paywall modals,
Community, Onboarding, Clarity) against the Pass-1 feedback.*

> **Status / routing (Jul 14, founder ruling):** the designer's scope is visual
> cohesion + aesthetic UX; structural deltas between his frames and the shipped
> app are resolved on OUR side at ingest, like copy. Of the five "corrections"
> below, only the platform/scope/states items went to him (shield constraint,
> light-only V1, slide-confirm states, system-first frame, one ground-truth line
> that method is global). **Corrections #1 (paywall annual-first) and #2
> (per-schedule method step) are OURS — they become ingest tasks: implement his
> visual language onto our shipped structures.** This doc is the internal record
> and ingest checklist, no longer a to-designer deliverable.

---

## The verdict

This revision landed. All six things we asked for in Pass 1 are addressed, the
onboarding is a real spine, and Clarity is the strongest board in the file — its
structure matches the data model we've already built almost one-to-one. Phase 2
(skeleton states + structural lock) can proceed once the five corrections below
are folded in.

---

## Confirmed — build on this

1. **Onboarding structure** (manifesto → apps → method → rate → benchmarks →
   connect → paywall). Keep the "connect accounts before your first session"
   placement — it matches how the product actually activates. The alternate
   method screen with richer per-option descriptions is the right direction;
   final strings come from us.
2. **The redirect-confirmation template** with a fine-print disclosure slot
   (amount, route, processor, timing) as one template all variants inherit —
   exactly what we asked. Keep that slot present on **every money variant**
   (savings and philanthropy; fitness needs none). Strings ours, amount dynamic.
3. **Countdown ring** as the active-session centerpiece with a single job. Keep.
4. **Community explore treatment** over an empty state, no dark patterns. Keep.
   Subtitle and seed content come from us.
5. **Clarity 3-beat audit + home.** Approved as the structural direction — goals
   with per-session attribution and patterns that surface after a week match
   shipped behavior.
6. **Profile method-change confirm modal** with expectation-setting copy, full
   wizard explicitly next-phase. Exactly the ruling of record. Keep the alternate
   with the inline hint under the Change row.
7. **Five-tab IA** (Dashboard / Schedule / Clarity / Community / Profile) —
   matches the locked navigation.
8. **Delete-account confirm** naming permanence and what's deleted — matches the
   shipped deletion flow.

---

## Corrections — five structural items before phase 2 locks

### 1. Paywall: annual is the primary, pre-selected plan

Both paywall frames (onboarding + the "20" upsell sheet) currently lead with
monthly as the default. The locked structure is **annual pre-selected and
visually primary, monthly one step down at full price, both prices always
visible**. Keep the badge/detail slots on the annual card — we fill them. (All
paywall strings, including the CTA and fine print, are locked on our side and
will be supplied at ingest — no copy polish needed there.)

### 2. Schedule Create: flatten the per-schedule method step

The "Choose a redirect method" step implies each schedule carries its own method.
At launch the product has **one global method per member** (set in onboarding,
changed via the gated wizard from Profile). Rework that step as a **read-only
summary of the member's method + rate** (or fold it into a review step).
Per-schedule methods are a post-launch epic — good shelf material, not V1
structure. Everything else in the create wizard (intent → days/times → apps →
protect) is approved as drawn.

### 3. Shield: design inside Apple's template

The block screen (shield) is rendered by iOS from a fixed template we can only
configure: background **color/blur only**, one icon, a title, a subtitle, and two
buttons. **No background imagery, no custom layout, no custom type placement.**
The "image here at the back" treatments can't exist on the shield itself — your
dark alternate is essentially buildable as-is, so treat that as the shield's
design surface.

The nuance that makes this workable: everything **after** the member taps
"Unlock Options" runs in our app with total design freedom — the
Unlock/Redirect Confirmation and transition screens are unconstrained. Spend the
shield's five slots well; spend the imagery/atmosphere budget on the
confirmation moment.

### 4. Slide-to-confirm: two interaction specs

We like slide-to-confirm for the redirect moment — deliberate friction fits the
product's posture. Phase 2 needs: (a) a **non-gesture confirm alternative**
(VoiceOver and switch-control users cannot perform a slide — spec an
activate-to-confirm fallback alongside the gesture), and (b) a defined
**settling state** between slide completion and the transition screen.

### 5. Profile appearance: park it as future scope

Dark mode and accent theming are post-launch by ruling; V1 ships light, single
accent. Keep the section in the file as future scope if useful, but phase-2
skeletons and phase-3 visuals should assume **light-only, no theming** so nothing
downstream depends on it.

---

## Open items — ours to answer; flagged so nothing locks around them

6. **Fitness goal carryover** (Dashboard: "600 carried forward"). On-brand, but
   new consequence logic that doesn't exist in the engine — pending an internal
   ruling. Keep the module generic (or design both states) until we confirm.
7. **Rate slider floor and range — ANSWERED (founder, Jul 15):** range is **floor $5–10
   (exact value being finalized) to a $100 cap**, default $5 — not the $0–$10 shown in
   the onboarding frames. Design the rate control around that spread (a $5→$100 range
   reads differently than $0→$10 — consider snap points).
8. **Benchmark set.** V1 ships **steps + active minutes**; calories and stand
   hours are candidates — keep them visually separable.
9. **Dashboard analytics module** ("Session completion vs. redirect rate") —
   post-launch scope; fine to keep as a collapsible slot in skeletons.
10. **Money-inactive state.** Anywhere money UI appears (savings chips,
    Future-method rows), phase 2 needs the state where the money rail isn't
    active yet — your "Connect your accounts to activate Future sessions" nudge
    is the right pattern; make it systematic.

---

## For phase 2 specifically

The per-screen state matrix from Pass 1 stands (loading / empty / error /
success / disabled). One addition proven on real hardware since: the paywall's
**products-failed state** (App Store unreachable → visible error + retry,
purchase disabled) is now shipped app behavior and belongs in the skeletons.

*Net: excellent pass. Flip the paywall emphasis, flatten the per-schedule method
step, treat the shield as Apple's five slots, spec the slide fallback, park
theming — and phase 2 has a clean runway.*

---

## The fastest path from here: system-first, not screen-first

A framing that should make phases 2 and 3 faster for you and more durable for
us: **the deliverable we value most is the template system, not the screen
count.** Your own boards already show the app reducing to roughly nine
repeating templates:

1. **Statement screen** — the dark manifesto/brand moments (headline block,
   optional subtext, continue affordance)
2. **Wizard step sheet** — onboarding steps + schedule create (question title,
   input zone, continue/back)
3. **Selection card list** — method choice, app picker, audit answers (cards
   with title + description + selection accessory)
4. **Consequence confirm** — the app's most important surface: dark ground,
   headline + method subtext, slide-to-confirm slot, escape action, fine-print
   disclosure slot
5. **Tab home scaffold** — search header + section stack (Profile, Community)
6. **Dashboard module system** — stat hero (number + label + chips), module
   card (title/body/CTA), chart slot
7. **Entity/overview card** — schedule cards with meta rows + status chip
8. **Modal confirm** — sign out / delete / method change (title, body,
   cancel + committing action pair)
9. **Shield** — Apple's fixed five-slot template, configured rather than drawn

Nearly every screen in the file is an assembly of these. So for **phase 2**,
lock the templates and their state matrices (loading / empty / error / success /
disabled per template, not per screen) plus the flow maps — individual screens
only need skeletons where they introduce a new pattern. For **phase 3**, full
visual treatment on one representative screen per template + the component
library as Figma components with variants + the token sheet (color, type,
spacing, radius, elevation). Screens beyond the representatives can be
assemblies — we don't need each one hand-finished.

On our side, every template maps 1:1 onto an existing code component system
(our design tokens and component set are already built and shippable), so a
component-with-variants handoff ingests directly. This is also why the system
matters more than the screens: once the library exists, new and evolved screens
get composed on both sides without a fresh design cycle each time.
