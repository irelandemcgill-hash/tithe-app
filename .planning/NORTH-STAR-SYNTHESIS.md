# North Star Synthesis — build plan + handoff
*2026-07-06 · four-track session (platform build + three research tracks) · for Ireland's approval before deeper implementation*

Reads with: `TITHE-NORTH-STAR-VISION.md` (the ambition) · `research/COMPETITIVE-LANDSCAPE.md` · `research/CONSUMER-BEHAVIOR.md` · `research/NET-NEW-OPPORTUNITIES.md` (the evidence) · `COMPREHENSIVE-ROADMAP-CHECKLIST.md` (the near-term truth).

---

## 1. What was built this session (staged, tested, uncommitted)

All on `ui-ux-audit-polish`, **left uncommitted in the working tree per instruction**. Suite green after each batch (340 baseline + 5 new tests). Zero money-path changes, zero pushes, zero deploys, zero frozen-enum edits, zero dependencies.

### Live Activities + Dynamic Island (vision §5's "flagship platform build")
The countdown and the stake, visible without unlocking into the feed.
- **New target `TitheWidgets`** (widget extension appex) — created via the `xcodeproj` gem mirroring the three existing extension targets; embedded in the app; App Group entitlement; brand fonts bundled (Figtree-SemiBold/Medium, Inter-Regular).
- `Tithe/Models/TitheSessionAttributes.swift` — shared attributes (app + widget).
- `Tithe/Services/SessionLiveActivityController.swift` — app-side lifecycle + the Ledger snapshot writer.
- **One wiring seam:** `SessionService.phase.didSet` → `syncPlatformSurfaces` — `.active` raises the activity, any other phase ends it. No mid-session updates, no alerts, no push channel: it appears when a session begins and leaves when the session resolves. Restraint as behavior.
- Stake copy = the Dashboard's already-shipped consequence line verbatim ("$5 to savings if you break early") — clear register, zero invented strings. Espresso ground + cream type = the active-session identity.
- App `Info.plist`: `NSSupportsLiveActivities`.

### Home/Lock-screen Ledger widget (same target)
"Hours reclaimed sitting quietly on your home screen." One honest number; no streaks, no celebration; systemSmall + both Lock-Screen accessory families. The widget reads only App-Group primitives (`tithe.ledger.*`) written by the app on session record + launch — no model files cross the target boundary.

### Shield-attempt instrumentation (#96 — unblocks Clarity card 2)
- `ShieldConfigurationProvider.recordAttempt` — one increment per shield render per app token (the shield appearing *is* the attempt), name map best-effort, capped at 50 entries, Jetsam-light. Documented honesty caveat: counts are an upper bound; the ranking is sound; the copy never shows a number.
- `ShieldAttemptLedger` (in `PatternsEngine.swift`) — pure, testable join: excludes unnamed tokens, merges re-minted tokens by display name, deterministic ordering.
- `PatternsEngine.triggerAppsCopy(ledger:)` — speaks only at ≥3 attempts; CopyBank draft builder in the brief's observational register, flagged for CMO like its two siblings. Staged like all of Clarity — nothing live until Daniel's screens land.
- 5 new tests in `PatternsEngineTests`.

**Founder look needed before this ships in a build:** the Live Activity and widget are *visible* product surfaces (Lock Screen, Home Screen, Dynamic Island). The design is grounded in existing tokens and the session cover's identity, but you and Daniel should see them rendered before build 9 goes to TestFlight.

---

## 2. Apple Watch — the decision brief (stop-condition: two valid paths)

The vision calls the wrist "where undistracted attention actually lives." Two ways to get there:

**Path A — I create the watchOS target with the `xcodeproj` gem now.**
For: fully autonomous; same technique that just worked for TitheWidgets.
Against: a watch app is not an appex — it's a second *application* with paired build settings, its own asset catalog, `WKApplication` plist shape, watch-specific embed phase ("Embed Watch Content"), and complication plumbing. The gem's support here is markedly weaker than for extensions; a half-right watch target is exactly the kind of pbxproj churn that burns days mid-designer-engagement, five weeks from launch.

**Path B — you create the shell, I build everything inside it. (Recommended.)**
Xcode → File → New → Target → *Watch App for iOS App* → name it `TitheWatch`, bundle id `com.takeyourtithe.tithe.watchkitapp`. Two minutes, correct by construction. I then deliver the whole watch experience as a staged eng batch: WatchConnectivity bridge to `SessionService`, start/hold-a-session UI, the stake on the wrist, wellbeing-consequence progress off the watch's own HealthKit, complications. Nothing about it blocks or touches the launch build until wired.

Recommendation: **Path B, sequenced after launch** — the vision's Next tier (0–9 months) owns it; the five pre-launch weeks shouldn't absorb a new platform. The moment you create the shell I can fill it.

---

## 3. The research, mapped onto the vision's path

### What the three docs agree on (the spine)
1. **The positioning cell is empty and the moat is structural.** No shipping product combines hard stakes with a luxury register; nobody routes forfeits to the member's own savings; every stakes competitor either profits from failure (Beeminder, Forfeit) or has no brand (stickK). "Tithe never takes a cut" is the only stakes P&L with no perverse-incentive asterisk — copy can't clone that; a cap table can't either.
2. **The science ratifies the sequence, not just the mechanic.** Deposit contracts produce large effects (14.0 vs 3.9 lb, Volpp) but only 13.7% of people accept them cold (Halpern). Tithe's feel→think→belong→act arc arms the stake *after* identity forms — the funnel-killer in the literature becomes a self-selection filter. This is the empirical argument for the brand-first strategy, in one line.
3. **The two lines to protect like the logo:** the fork's "you set this consequence — we're just keeping your word" (the exact countermeasure to Gneezy-Rustichini's "a fine is a price" licensing effect), and settlement grammar that attributes to the event, never the self (Tangney; the abstinence-violation effect). The highest-churn moment in the product is the fired consequence; the mitigation is grammar, already mostly shipped.
4. **The brand world is the retention lever the app refuses to fake.** Opal's own churners cite gems/streaks as what cheapened it. Tithe's refusals target the category's documented exit reasons — and the world (rituals, objects, rooms) does the work engagement mechanics do for everyone else.

### Prioritized build plan (constraint-checked)

**NOW — pre-launch (eng-autonomous unless marked):**
| # | Item | Source | Constraint check |
|---|---|---|---|
| 1 | Live Activities + widgets + #96 — **done, staged** (above); founder/Daniel visual review, then include in build 9 | Vision §5 | ✓ non-money, ✓ non-colliding, staged |
| 2 | **Settlement-grammar audit** of the fired-consequence + ledger copy against the shame-spiral findings (event-attribution, account-squared closes). Copy-only; route tithe-cmo | CONSUMER-BEHAVIOR §backfire | Copy only; CMO-gated |
| 3 | **The Off Season + Arrival rituals** — zero build; brand calendar decisions | NET-NEW #1 | Founder-only; no eng |
| 4 | Watch **Path B shell** (2-min Xcode action) whenever you want the wrist track opened | §2 above | Founder action; eng follows |

**NEXT — 0–9 months (the vision's tier, sharpened by the research):**
| # | Item | Why it moved up/down | Gate |
|---|---|---|---|
| 5 | **Destination naming** — the member names the savings destination in her own words ("to the house"); the fork + Live Activity + settlement then speak it back | Strongest evidence-backed sting-preserver within brand law (Soman & Cheema earmarking): directly addresses the self-transfer question | Founder + Daniel (Profile) + copy; money-*adjacent display only* |
| 6 | **Clarity wiring** once Daniel's screens land (engines + #96 ledger all ready) | Already staged; card 2 now has real data | Daniel-gated |
| 7 | **Apple Watch build-out** in the Path-B shell | Vision §5; wrist = presence | Shell creation |
| 8 | **The Annual Account** — the member's year, typeset on-device, claimable as a printed edition | NET-NEW's strongest renewal artifact; pairs with the intention-memory journal; the private inverse of Wrapped | Eng (on-device render) + print partner (founder) |
| 9 | **Private Client onboarding** (appointment onboarding / Annual Fitting at renewal) | Superhuman precedent: ~2x activation and referrals; luxury-native | Founder ops decision |
| 10 | Community V2 cutover + intention-memory journal | Already code-complete / staged | Daniel + founder timing |

**LATER — 9–24 months:** consequence platform, the living coach (on-device), Mac/iPad/system Focus, the physical object, The Quiet Rooms / Commission / Music for Kept Hours (world-side; institutions after rituals — "everything cheap is a ritual, everything expensive is an institution; do the rituals first").

**Explicitly NOT advanced** (constraint filter did its job): anything resembling stakes-escalation prompts, streak-adjacent accumulation celebrations, social visibility of failures, cloud-side behavioral intelligence, break insurance, presence-as-status APIs — all documented with reasons in the research docs' OUT sections.

### Watch-list risks the research surfaced (no action, keep eyes on)
- **Opal ships "stakes" in a release** — the fast-follow scenario; the moat is the world, so the world must keep compounding.
- **Guideline 3.2.1(viii)** exposure on money-consequence framing — already on the counsel packet; keep it there.
- **Price-signal tension** — $9.99 may be too *low* to signal what the brand claims and too high vs free friction apps; the docs argue the brand does the talking. A founder/finance question for the annual-price review, not an eng item.
- **Family Controls API fragility** — single-platform, single-API dependence; the Watch/widget/LA spread reduces surface-area risk slightly by making the product less shield-dependent for perceived value.

---

## 4. Open decisions for Ireland (batched, in priority order)

1. **Build 9 contents:** include the staged Live Activity + Ledger widget + #96 after you've seen them rendered? (I can produce simulator captures on request; Lock-Screen/Island surfaces need a device for full fidelity.)
2. **Watch Path B** — create the `TitheWatch` shell now, or hold the wrist track until post-launch? (Recommendation: post-launch, §2.)
3. **Commit posture** — everything is uncommitted in the working tree by instruction. Say the word to commit (locally) in three logical batches: platform target, instrumentation, research/synthesis docs.
4. **Destination naming (item 5)** — greenlight as a post-launch design+copy exploration with Daniel and the copywriter? It's the one research finding that materially strengthens the core mechanic within brand law.
5. **Settlement-grammar pass (item 2)** — hand tithe-cmo the CONSUMER-BEHAVIOR "backfire" section against the current fired-consequence copy?
6. **The Off Season** — a brand-calendar decision with zero build cost; worth a yes/no on principle before the world's rituals get scheduled.

---

## 5. Session handoff (durable)

**Changed files (all staged/uncommitted):** `Tithe.xcodeproj/project.pbxproj` (TitheWidgets target) · `TitheWidgets/{TitheWidgetsBundle.swift, Info.plist, TitheWidgets.entitlements}` (new) · `Tithe/Models/TitheSessionAttributes.swift` (new) · `Tithe/Services/SessionLiveActivityController.swift` (new) · `Tithe/Services/SessionService.swift` (phase didSet + syncPlatformSurfaces) · `Tithe/Services/PatternsEngine.swift` (ShieldAttemptLedger + card 2) · `ShieldConfigExtension/ShieldConfigurationProvider.swift` (recordAttempt) · `Tithe/AppGroup.swift` (ledger + shield-attempt keys) · `Tithe/Utilities/CopyBank.swift` (card-2 draft builder) · `Tithe/Info.plist` (NSSupportsLiveActivities) · `Tithe/TitheApp.swift` (launch snapshot refresh) · `TitheTests/PatternsEngineTests.swift` (+5 tests).

**Research docs (written by subagents, cited, durable):** `.planning/research/COMPETITIVE-LANDSCAPE.md` · `.planning/research/CONSUMER-BEHAVIOR.md` · `.planning/research/NET-NEW-OPPORTUNITIES.md`.

**Verification:** build green with the new target embedded; full suite green at each batch (report counts in session log; final run includes the 5 new #96 tests). No pushes, no deploys, no commits, no schema changes, no new dependencies, no frozen-key edits, 5-tab root untouched, Daniel's Clarity/Profile untouched.

**Known seams for the next session:** Live Activity visual QA on device (Island fidelity); the widget's `TitheDesignSystem` membership pulls `Theme.swift` too (Color hex init) — both compile clean in the extension; `SessionLiveActivityController.currentConsequenceLine()` intentionally mirrors DashboardView's mapping (consolidate when Dashboard's label logic centralizes); ledger snapshot writes on `.completed`/`.earlyExit` + app launch.
