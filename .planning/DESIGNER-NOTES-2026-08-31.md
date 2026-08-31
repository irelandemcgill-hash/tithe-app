# Designer Notes — 2026-08-31

Notes for the design bundle owner, routed here per the Onboarding Redesign
spec (`.planning/specs/2026-08-31-onboarding-redesign-design.md`) so the
NEXT `design-drop` bundle starts from the shipped app's own rulings instead
of re-proposing what the founder already settled. One entry per task that
surfaces a bundle/shipped divergence the bundle should adopt, not the other
way around.

## OB-4 — paywall (Task 11, `Screen13_Paywall.swift`)

Spec ruling OB-4: "Paywall keeps the shipped documented rulings (CTA 'begin
the practice', no discount framing, full compliance fine print); plan order
Annual-first already matches. A one-line note goes to the designer so the
next bundle reflects them."

The prototype bundle (`Tithe Prototype.dc.html`, case `paywall`) and the
shipped screen diverge on three points. All three are DELIBERATE, dated,
founder-reviewed corrections already live in the shipped code — the bundle
is the one that's behind, not the app. Please fold these into the next
bundle drop rather than re-flagging them as gaps:

1. **CTA reads "begin the practice", not "Start the trial" / price-math
   framing.** Verbatim in `Screen13_Paywall.swift:262`.
2. **No discount framing on the annual plan.** The shipped screen dropped a
   "4 months free" detail line — comparison-shopping energy the brand
   explicitly refuses — and replaced it with "for the decided"
   (`Screen13_Paywall.swift:184-198`, dated 2026-07-06 in the file's own
   header comment). The price differential still shows structurally
   ($79.99/year vs $9.99/month, both cards fully visible) — nothing is
   hidden, the copy just never invites a math comparison.
3. **Full compliance fine print stays.** The subscription-compliance
   disclosure (timing, amount, auto-renew terms) under the CTA is untouched
   (`Screen13_Paywall.swift:270` region) — do not trim it to match a
   lighter-weight bundle treatment.

**Plan order:** Annual-first, pre-selected, already matches the bundle
(`Screen13_Paywall.swift:178`, dated 2026-07-06 — a prior fix that aligned
this screen with `PaywallView`'s presentation). No change needed here; noted
only so the next bundle's own ordering assumption is confirmed correct
rather than re-derived independently.

No code changed under this entry — Task 11's brief was explicit that OB-4's
paywall line is a designer note only, not a restyle. `Screen13_Paywall.swift`
is untouched by this task.
