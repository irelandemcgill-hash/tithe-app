# Founder rulings — reflective-surface lane (2026-08-09)

Recorded the same session they were made. Each was presented with the design-audit
evidence and a recommendation; the founder accepted all four recommendations.
These govern the §4.2-surface / §4.4 / §4.5 work and supersede any conflicting
comment in code.

## R1 — Already-met exit screen: acknowledge + unlock

A member whose every configured goal is already met sees neither option card.
One state: acknowledgment that the goal is already met ("You've already hit
10,000 today — nothing owed." register), one continue action. The app notices
the act (§4.6) without offering choices that resolve to nothing. Supersedes the
two-card layout for the discharged case only; undischarged members keep the
two-card decision.

## R2 — Carried fitness gaps are not "Owed"

Fitness rows in the ledger get their own outcome vocabulary — "Carried" (or
equivalent chosen in the copy pass) — in a non-destructive color. A live
commitment inside its window is not an overdue bill; the earn-back window
resolves it, not the ledger. The destructive red + money vocabulary combination
on fitness rows is retired. No discharge affordance is added to the ledger in
this pass (deliberately deferred, may layer on later).

## R3 — Future → Fitness → Philanthropy governs EVERY surface

The order ruling applies to all surfaces: reflective, choice, onboarding,
prose, pickers. The "(locked)" annotations on Screen5B and the Screen6 card
list are stale and lose. Known violating sites at ruling time:
Screen6_Redirect.swift:35-49 (+ stale header comment :8),
Screen5B_HowItWorks.swift:19-23, Screen3_SignIn.swift:107,
Schedules/ScheduleEditorView.swift:131-134. Also align TitheMethod's declared
case order (OnboardingState.swift:38-41) so a future `allCases` inherits the
ruling.

## R4 — The hero card becomes the §4.5 unified reclaimed surface

Rebuilt on LedgerNarrative (pure, windowed, already refuses to overclaim):
honest monthly focus hours; a unified lifetime reclaimed line across all three
currencies + focus hours beneath; a delta chip only when two real windows both
exist; no standard/progress bar unless the member has explicitly set a
standard. The fabricated 60-hour standard is deleted. The lifetime-labeled-
monthly figure and the lifetime-as-delta chip are retired.

---

# Addendum — design-implementation rulings (2026-08-12)

## R5 — The Home CTA is "Take Your Tithe"
Supersedes UI spec §8.3's "Set the terms". The comp wins. Applies to the
idle-Home primary action; Session Setup remains the destination.

## R6 — Eyebrows / micro-labels are Futura Cyrillic
The design system's typography tokens declare one family (Neue Haas, with
Medium tracked-out eyebrows); the founder ruled the SHIPPED convention stands:
Futura Cyrillic for genuinely useful tracked-cap micro-labels (UI spec §20).
The DS tokens' one-family note is overridden for micro-labels only. Everything
else remains Neue Haas 400/500/700.

## Open from the same intake, NOT yet ruled
- Monthly-standard module: the comp renders "42 / 60 hours · 70% · 18h
  remaining"; spec §8.13 forbids rendering until a member-defined standard
  exists in code (it does not). Build the feature, or omit the module?
- Espresso ground/ink divergence: comp THEME #2B1F14 vs brand anchor #1E1515.
  Bridge carries the comp's true values; canon undecided.

## R7 — Member-set monthly standards: build the feature (2026-08-12)
The comp's standard module ("42 / 60 hours", progress, "18h remaining") ships
as a real feature, not a fabrication: a member-defined monthly reclaimed-hours
standard, set in Settings (Tithe Configuration), stored as member data
(deletion inventory: task #42), rendered on Home ONLY when set — absence over
false completeness, per spec §2.3/§8.13. Module stays visually subordinate to
the reclaimed metric. Reads the same canonical monthly figure as the hero.

## R8 — #1E1515 is the canonical espresso anchor (2026-08-12)
The comp's THEME introduced #2B1F14 (and rgba(43,31,20,·) derivatives) for the
espresso ground and paper-mode ink; the founder ruled the brand anchor stands:
#1E1515 / rgba(30,21,21,·) everywhere the comp used the warmer value, alphas
preserved. This also restores consistency with the design system's own
tokens/colors.css, which already derives borders and hairlines from
rgba(30,21,21,·) — the comp's THEME was the outlier.

## R10 — Tab icons: Clarity is `waveform`, Settings is `slider.horizontal.3` (2026-08-12)
Ruled from a rendered comparison of the comp's custom glyphs against stock SF
Symbols. Clarity moves from the interim `chart.bar` to `waveform`; Settings
keeps the sliders (founder was indifferent between sliders and `switch.2`;
sliders chosen as closer to the comp's two-rail glyph). The comp's exact custom
glyphs remain reproducible later via custom SF Symbol assets if wanted.

## R10a — RULED (2026-08-12): selected-tab tile treatment + bar construction
The active tab gets a tile. Dark mode: **D2** — fill is the espresso card wash
(7% bone, the cardBg construction), 1.5px baby-blue (#A8C8E6) outline, blue
icon + label, so the tile reads as a raised surface matching the cards above
it. Light mode: pale-blue (#A8C8E6) fill, 1.5px brown (#1E1515) outline, brown
icon + label. Idle tabs keep the tabIdle role in both modes.
**The bar question is SETTLED by this treatment**: the bar ships ground-colored
in both modes (the comp's own construction — its light bar tint IS the ground
color); the "separated dark bar" alternative is dead.
## R10b — RULED (2026-08-12): tab labels appear on the ACTIVE tab only
Option C from the labels-vs-icon-only review (tabbar-review-v4). Idle tabs are
icon-only quiet glyphs; the selected tab names itself inside the R10a tile.
This supersedes the pending label-size question (options 1–4 die with the idle
labels); the active label keeps the shipped spec (12px Medium, 0.06em/0.72pt).
Idle icons may take modestly more room (mock used ~26pt vs 23) where UIKit's
symbol configuration allows. Accepted cost, flagged at ruling time: idle
vocabulary teaching is reduced (an unlabeled waveform reads "audio" until
selected); the selected state carrying its name is the mitigation.

## R10c — RULED (2026-08-12): iOS 26 system pill satisfies R10a
The founder reviewed live screenshots and accepted the shipped behavior: on
iOS 26 the Liquid Glass bar's own selection pill carries the ruled active
colors (blue on espresso, brown on paper) with option-C labels; the drawn
card-wash tile renders on iOS 17/18 where the appearance API is honored. No
custom tab bar. The "iOS 26 register" on makeTabBarAppearance() documents
what the OS ignores, measured empirically.

## R11 — RULED (2026-08-12): no hamburger / drawer navigation
Founder raised the Oura hybrid (tab bar + top-corner hamburger); ruled against
after consultation. Five tabs are the entire navigation vocabulary; Settings IS
the overflow surface; screens that need reach without tab-worthiness get
contextual entry points from the surface that owns them (spec's contextual-
modules principle), never a global drawer. Revisit honestly only if the product
grows real surface area (multiple report types, integrations, shop).

## R9 — All app imagery is dynamic slots, rotated remotely (2026-08-12)
No hardcoded image references on any surface. Named slots (home-hero,
welcome-backdrop, ...) rendered by one component; a Firestore manifest maps
slot -> current image, rotatable from the console without a release; bundled
defaults (the comp's six editorial images) as permanent fallbacks; disk cache
between. Truth order: fresh remote -> last cached -> bundled. Legibility scrim
and fixed geometry live in the SLOT COMPONENT so no rotated image can break
text contrast or shift layout. Feeds from the founder's imagery pipeline.
