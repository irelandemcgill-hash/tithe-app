# UX Revision Pass 2 — feedback for the designer

*2026-07-14. Review of the 11-board revision (Shield, Unlock/Redirect Confirmation,
Transition, Schedule Create, Schedule Active, Dashboard, Profile, Paywall modals,
Community, Onboarding, Clarity) against the Pass-1 feedback and the product's locked
decisions. Written to be delivered as-is.*

---

## The verdict

This revision landed. All six things we asked for in Pass 1 are addressed, the
onboarding is a real spine, and Clarity is the strongest board in the file — its
structure matches the data model we've already built almost one-to-one. Phase 2
(skeleton states + structural lock) can proceed once the items below are folded in.

Below: what's confirmed, then the corrections — three places the revision drifted
into decisions that are already locked, two platform constraints to draw within,
and a short list of open items we owe you answers on.

---

## Confirmed — build on this

1. **Onboarding structure** (manifesto → apps → method → rate → benchmarks →
   connect → paywall). Keep the "connect accounts before your first session"
   placement — it matches how the product actually activates. Your note asking for
   richer context on the method screen: agreed, and we'll supply locked copy for
   the three method descriptions (the alternate frame with the longer descriptions
   is the right direction).
2. **The redirect-confirmation template.** The fine-print disclosure (amount,
   checking → savings, processed by Dwolla, 1–3 business days) is exactly right,
   and doing it as one template all variants inherit is exactly what we asked.
   Two adjustments inside the same template:
   - The **$2.00 must be dynamic** — it's the member's own per-session rate.
   - The **philanthropy variant needs its own disclosure wording** (processed via
     Every.org to the member's chosen cause; receipt lands by email) — same slot,
     different string. Fitness needs no money disclosure.
3. **Countdown ring** as the active-session centerpiece with a single job. Keep.
4. **Community explore treatment** over an empty state, no dark patterns. Keep.
   Copy for the subtitle and seed content comes from us.
5. **Clarity 3-beat audit + home.** Approved as the structural direction. Goals
   with per-session attribution and patterns that "surface after a week of
   sessions" match shipped behavior. One word flag: **"vault"** (paused state)
   is new vocabulary — the product's locked term for this surface is the
   **audit**; keep "Your attention audit" and avoid introducing a second noun.
6. **Profile method-change confirm modal** with expectation-setting copy, full
   wizard explicitly next-phase. This is exactly the ruling of record. Keep the
   alternate with the inline hint under the Change row.
7. **Five-tab IA** (Dashboard / Schedule / Clarity / Community / Profile) —
   matches the locked navigation.
8. **Delete-account modal copy** (permanent, names what's deleted, can't be
   undone) — matches the shipped deletion flow.

---

## Corrections — these areas are locked and the revision must come back to them

### 1. Paywall (both frames: onboarding paywall + "20 — Paywall" upsell sheet)

The paywall's copy and structure were settled product-wide earlier this month and
aren't open for redesign. The current frames reintroduce four things that were
explicitly ruled out:

| In the revision | Locked ruling |
|---|---|
| "Start My Free Trial" CTA | CTA is **"begin the practice"** |
| "No commitment." | No reassurance language — the fine print carries the terms |
| Monthly as default | **Annual pre-selected**, monthly one tap away at full price |
| "4 months free" chip / "Get 4 months free" | **No discount framing anywhere.** Annual's detail line is **"for the decided"** |

The locked composition: headline "14 days to find out what you already decided." ·
both prices always visible ($79.99/year, $9.99/month) · annual pre-selected with
"for the decided" · CTA "begin the practice" · fine print "after 14 days,
$X/period moves. cancel before then in settings." The upsell sheet's trial-hours
line ("In your trial, you reclaimed 14 hours…") is good and survives — attached to
the locked framing, not to discount math.

### 2. Schedule Create — per-schedule redirect method

The "Choose a redirect method" step implies each schedule can carry its own
method. At launch the product has **one global method per member** (set in
onboarding, changed later via the gated wizard). Per-schedule methods are a
post-launch epic we'd love to keep on the shelf — but phase 2 must lock with this
step as a **read-only summary of the member's method + rate** (or fold it into the
review step). Everything else in the create wizard (intent → days/times →
apps → protect) is approved as drawn.

### 3. Profile — appearance section

Dark mode and accent-color theming are ruled post-launch (V1 is light, single
accent). Keep the section in the file as future scope if useful, but phase-2
skeletons and phase-3 visuals should assume **light-only, no theming** so nothing
downstream depends on it.

---

## Platform constraints — draw inside these lines

### 4. The shield is Apple-rendered and cannot look like the light mockups

The block screen (shield) is drawn by iOS from a fixed template we configure:
background **color/blur only**, one icon, a title, a subtitle, and two buttons.
**No background imagery, no custom layout, no custom type placement.** The "image
here at the back" treatments can't exist on the shield itself. Your dark alternate
is essentially buildable as-is — treat that as the shield's design surface.

The important nuance: everything **after** the member taps "Unlock Options" runs
in our app with total design freedom — the Unlock/Redirect Confirmation and
transition screens are unconstrained. So: spend the shield's five slots well, and
spend the imagery/atmosphere budget on the confirmation moment.

### 5. Slide-to-confirm needs a non-gesture fallback

We like slide-to-confirm for the redirect moment — deliberate friction fits
"make it on purpose." Two requirements for phase 2: (a) an **accessibility
alternative** (VoiceOver and switch-control users can't perform a slide — the
control needs an activate-to-confirm fallback speced alongside the gesture), and
(b) a defined **completed/settling state** (what the member sees between slide
completion and the transition screen).

---

## Open items — ours to answer, flagged so nothing locks around them

6. **Fitness goal carryover** (Dashboard: "Today's goal: 2,600 steps — 600 carried
   forward"). Philosophically on-brand, but it's new consequence logic that
   doesn't exist in the engine today. Founder ruling needed before this appears in
   locked skeletons; if approved it's post-launch engineering. Design both states
   (with/without carryover) or keep the module generic until ruled.
7. **Rate slider floor.** The slider shows $0 — a $0 rate is a consequence with no
   teeth. Expect a floor ($1–2 minimum) and a locked default; we'll confirm the
   numbers.
8. **Benchmark set.** Onboarding shows Steps / Active minutes / Calories / Stand
   hours. V1 ships **steps + active minutes**; calories and stand hours are
   candidates, not commitments — keep them visually separable.
9. **Dashboard analytics module** ("Session completion vs. redirect rate"). The
   data exists; the module is post-launch scope. Fine to keep in skeletons as a
   collapsible slot.
10. **Savings-dark variant.** Anywhere money UI appears (the "+$210 moved to
    savings" chip, Future-method rows), phase 2 needs the state where the money
    rail isn't active yet — your own "Connect your accounts to activate Future
    sessions" nudge is the right pattern; it just needs to be systematic.

---

## For phase 2 specifically

The state matrix we sent previously stands (per-screen: loading / empty / error /
success / disabled). One addition proven on real hardware since: the paywall's
**products-failed state** (App Store unreachable → visible error + retry, CTA
disabled) is now shipped app behavior and should exist in the skeletons too.

*Net: excellent pass. Fold in the paywall lock, flatten the per-schedule method
step, treat the shield as Apple's five slots, and phase 2 has a clean runway.*
