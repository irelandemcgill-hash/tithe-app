# Tithe — build status and the gap to public launch

**Written 2026-08-13, end of session.** Every claim here was verified against the repository at the time of writing; where something is inferred rather than checked, it says so.

---

## 1. Where the build is right now

**Integration branch:** `ui-ux-audit-polish` — **228 commits ahead of `main`**, of which **35 are unpushed**. `main` and `origin/main` are both at `a33683b`. Nothing from this branch has landed on `main`.

**Test floor:** 966 iOS tests, gate-verified. Backend 18. Release build green.

**Two lanes in flight, not yet merged:**

| Lane | Commits ahead | State |
|---|---|---|
| `set-terms` | 9 | Tasks 1–3 done (draft, slider curve, destination logic). Layout tasks were blocked on comps; **comps arrived this session** and are on disk |
| `clarity-intention` | 7 | **Tasks 1–4 done, 33 tests green.** Paused cleanly at Task 4: intention value + store (history kept, invalid refused, unreadable never overwritten), occurrence record + threshold-free outcome rule, and the merge invariant that makes settled history permanent. Tasks 5–8 remain: enumeration/DST/watermark, deletion on the live path, the capture card, the gate |

**Safe pause point reached.** The Clarity lane's Task 4 was allowed to finish rather than being interrupted; the tree is clean, everything is committed, no simulator or build tree was left behind. Stopping an agent mid-mutation leaves deliberately broken code in the tree — that happened twice today when review agents died, once leaving a disabled guard in `IntentionStore` that had to be reversed by hand.

---

## 2. What is built and verified

**Merged and gate-verified today** (each through implementer → review → closeout → gate):

- Splash, Sign-In, Manifesto, Permissions — the first-run flow, rebuilt to the founder's comps
- Home rebuild (Slice B), Schedule states (Slice C), tab foundation and active-tile treatment
- Onboarding re-sequenced to the founder's order (D14)
- Session reminders: 10-minute heads-up for scheduled **and** calendar sessions (D16); calendar sessions start at the event time (D19)
- Amount cap raised $100 → $200 (F2a), with the load-vs-input split that stops a stored stake being silently rewritten
- Typed-amount idempotence — a field re-commit is not consent
- **Audit persistence (G2)** — "Your audit is saved" is now true: answers persist, restore on re-entry, ratings normalise against the current selection, corrupt data reads as absent rather than as a blank audit, and Delete Account purges it on the live path

**Built this session, not yet merged:**

- `TermsDraft` — the one value the Set-the-terms screen edits, with refusals for inverted windows, sub-minute windows, empty selections, missing destinations
- `TermsAmountCurve` — the F2 slider mapping, bounded by policy, cap-agnostic
- `TermsPathCard.destination` — never invents a destination (§2.3)
- `Intention` + `IntentionStore` — the member's own sentence plus a structured commitment, full history kept, invalid intentions refused at the store
- `ScheduledOccurrence` + the threshold-free outcome rule

---

## 3. The gap to public launch

### 3.1 The product's central mechanic does not exist

**No money moves. There is no transfer rail.**

Verified: the backend has **no transfer callable**. `index.js` exposes Plaid linking (`createLinkToken`, `exchangePublicToken`, `verifyAccountOwnership`), consent, account deletion, calendar, community and stats — and nothing that executes a payment. Dwolla was removed on 2026-08-06 by founder ruling (`7c93a00`), and the self-transfer path (D1) is designed but unbuilt.

**What that means today:** a member can commit a stake, run a session, end early, and the app records what they owe. Nothing collects it. Tithe currently ships as a shield plus a ledger of promises.

This is the largest single gap and it is a **product decision before it is an engineering one** — see §4.

### 3.2 Legal and App Review blockers

| Gap | Detail |
|---|---|
| **Delete Account leaves member data** | Session history — **named verbatim** in the deletion dialog — survives, along with saved presets, the savings-destination label, fitness config, and declared intents. The App Review checklist requires "Account deletion removes all member data — run it on a real account and verify." This is a specific false statement shown to a member at the moment they confirm deletion. (task #42) |
| **Privacy and terms pages are not live** | Hosting is deliberately un-deployed as of the 2026-08-06 stamp. The checklist requires `takeyourtithe.com/terms` and `/privacy` to return 200, match what the build does, and carry the same effective date as the repo copies. (task #19) |
| **Privacy nutrition label** | Every data type collected must be declared. The audit now persists platform choices, per-statement ratings and commitments; Clarity will add a member-authored intention. Not yet reconciled against the label. |
| **Counsel items open** | Whether the $100 → $200 cap change needs re-disclosure; two counsel escalations and the counsel pack still describe the old range. Deliberately not edited — those record what was represented to a lawyer. (task #56) |

### 3.3 Surfaces still incomplete

- **Set the terms** — the most functionally dense screen in the app. Draft, curve and destination logic are built; the layout, the terms step, day chips, saved-terms rename and the retirement of the old setup screen are not. Comps now on disk, so nothing is blocked.
- **Clarity** — Slice 1 (intention + the kept record) is roughly half built. Slices 2–5 (the translation into terms, Review, the audit expansion, the tab restructure) are specced only at the conceptual level.
- **The shield surface** — ruled this session to ship two states, not three (E4). Lane not dispatched.
- **Imagery** — every full-bleed surface still runs on placeholders. (task #46)

### 3.4 Verification gaps

- **No Firestore rules test lane.** Security rules are unverified by any automated test. (task #45)
- **The gate cannot catch a test file outside the build target.** A test file absent from the Sources phase compiles nothing, runs nothing, and reports success — this bit the project today. A cheap text check would close the class permanently. (task #59)
- **Keychain tests fail on freshly created simulators** (~8–12 of them). New evidence this session narrowed the trigger to first-boot devices. (task #47)
- **Community stats accept an unbounded client-written amount.** The one backend surface that reads an amount validates positivity only, and feeds the public "given to date" total. (task #54)

### 3.5 Release mechanics

- 35 commits unpushed; `main` is 228 behind the integration branch. A decision is needed on when integration lands on `main`.
- The deployed backend must be verified against the committed backend (`DEPLOYED.md` stamp, function count, rules scope).
- Both colour schemes need a device pass on the screens the audit flagged, plus the tab tile on iOS 17/18.

---

## 4. Needs your attention

Ordered by what blocks the most.

### 4.1 The transfer rail — the decision that sizes everything else

Nothing collects a stake. Until that is resolved, Tithe cannot deliver the promise its whole design rests on. The options as they stand:

- **Self-transfer (D1)** — the member moves their own money between their own accounts, with Tithe showing the amount and confirming it. Designed, briefed, never built. Lowest regulatory exposure; highest friction; depends on members actually doing it.
- **A processor** — replaces Dwolla. Rebuilds the compliance surface you deliberately removed.
- **Launch without money movement** — ship the shield, the record, and Clarity; make the stake aspirational and honest about it. Requires cutting every claim that money moves.

**What I need from you:** which of these launch v1 assumes. Everything downstream — copy, counsel, the App Store description, the privacy label — follows from it.

### 4.2 Delete Account (task #42) — legal, and cheap to fix

Your deletion dialog names "session history" specifically, and session history survives deletion. The fix is small; the exposure is not. **My recommendation: fix before anything else ships**, and decide separately whether anyone who already deleted needs remediation.

### 4.3 Counsel: does the cap change need re-disclosure? (task #56)

Both counsel escalations and the counsel pack tell your lawyer members move $10–$100. It is now $200. I left all five documents untouched because they record what was represented — amending them quietly is not mine to do.

### 4.4 Imagery assets (task #46)

Placeholders block a genuine founder walk-through and any TestFlight build you would show someone. Three path-card photographs are also needed for the Terms screen, with crops and scrim.

### 4.5 Hosting deploy (task #19)

Privacy and terms pages must be live and must match the build. This is an App Review gate, and the repo's copy would currently regress the live one — which is why it was left un-deployed.

### 4.6 Two smaller rulings waiting

- **Legacy sub-floor stakes** (#55) — members holding a $5 stake from before the floor rose keep it until they edit that field. Leave, prompt, or migrate?
- **Home date row** (#50) — visual delivered, awaiting your call.

---

## 5. Suggested order from here

1. **Rule on the transfer rail** (§4.1). Everything else is downstream.
2. **Close Delete Account** (#42) — small, legal, blocking.
3. **Finish the two lanes in flight** — Terms (comps now available) and Clarity Slice 1.
4. **Imagery + hosting** — both are yours to unblock, both gate a real build.
5. **Verification debt** — Firestore rules lane, the Sources-phase gate check.
6. **Land integration on `main`** and re-verify the deployed backend.

---

## Appendix — how the work is being run

Every change goes: written plan → implementer → review → closeout → mutation-verified pins → gate. The gate runs the full iOS suite against a test floor that rises with every lane, the backend suite, and a Release build.

Three habits are doing most of the work, and all three earned their place today:

1. **Mutation verification.** Every pin is proven by breaking the code and watching the named test die. Reviews that *mutated* rather than read found: a validation order that nothing pinned, a doc comment whose compile-safety claim was false, and a store that silently reported success while writing nothing.
2. **Reverts by inverse edit only.** Never `git checkout --`/`reset --hard`/`clean`. Two review agents died mid-run today; one left a disabled guard applied in the tree. Because reverts are hand-reversed and verified clean, that was caught before the next task built on broken code.
3. **Implementers report where the instructions were wrong.** This session that surfaced a broken shell command of mine that had been silently creating stray multi-gigabyte build trees, a test that only passed in one time zone, sample code that failed the plan's own assertions, and a plan that would have destroyed member history one task before it was written.
