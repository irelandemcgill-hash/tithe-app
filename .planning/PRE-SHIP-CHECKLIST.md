# Pre-ship checklist

Run `./scripts/ship-check.sh` first. It must print PASS. This file covers only the
invariants a machine cannot judge. Every line is a yes/no fact — not a bug hunt.

Spec: `SPEC-2026-08-07-launch-readiness.md` §3.

**What `ship-check.sh` does and does not cover.** It runs the iOS suite, the backend
suite, and a Release build. Family 1 (money correctness) is largely its territory: the
seam tests pin the specific invariants audit P0-1, P0-2 and P0-3 violated, and the unit
suite carries the rest. Family 4 (platform integrity) it covers only in part — the session
and shield invariants, yes; two things it cannot reach at all:

- **Deploy drift.** The script runs `npm test` against the *working tree*. It never asks
  what production is actually running. That is audit **P0-5, the one P0 still open**
  (`.planning/AUDIT-2026-08-06.md:18`), and it has an item below.
- **Rendering.** A test process cannot see the screen. Audit P0-7 shipped key surfaces at
  1.0:1 contrast with a green suite. Also below.

Everything in this file is the half a machine cannot judge.

## Family 4 — Platform integrity (the part no test reaches)

### Deployed backend matches the committed backend

`backend/functions/DEPLOYED.md` is the only record of what production runs. The rule is one
appended stamp per `firebase deploy`, committed in the same sitting; the stamp carries the
UTC time, the commit, the `--only` scope, who ran it, and what changed. Nothing reads it
automatically — reading it is this item.

- [ ] Open `DEPLOYED.md` and find the newest stamp. Identify the **commit it deployed**.
      The 2026-08-06 entries are prose sections rather than table rows and the second one
      names no SHA — if the newest stamp has no commit, find the commit that added the
      stamp (`git log -1 -- backend/functions/DEPLOYED.md`) and use that. **A stamp without
      a commit is the drift.** Fix it by naming one.
- [ ] Confirm nothing has changed since:
      `git diff <stamped-commit>..HEAD -- backend/functions backend/firestore.rules`
      must be empty. Any output means production is behind the build you are shipping —
      deploy and stamp before continuing.
- [ ] Confirm the stamp's scope included **rules**, not just functions
      (`--only functions,firestore:rules`). A functions-only deploy leaves
      `backend/firestore.rules` un-released, and the rules are what keep member docs
      private.
- [ ] Confirm the live function set matches source: `firebase functions:list` count equals
      the export count in `backend/functions/index.js` (**18** at the last stamp). Extra
      functions live in production are deleted code still reachable — that is exactly how
      the five Dwolla callables survived their removal from source.
- [ ] **Hosting is deliberately un-deployed** as of the 2026-08-06 stamp: the repo's
      `backend/public/privacy/index.html` carries SSN/Dwolla language the live page does
      not, so deploying hosting would *regress* a counsel-reviewed page. Confirm that is
      still the intent, and that `backend/public/index.html`'s corrections not being live
      is acceptable for this ship.

### Firestore rules tests run before a rules deploy (2026-09-20, FD-127(5)/G27/G28)

`scripts/ship-check.sh` does not run `backend/firestore-rules-tests` (G27) — it needs a
Java-backed Firestore emulator, and this machine has none (G28: no Java runtime, no
`firebase` CLI, no `node_modules` in that folder). The `users/{uid}` create-branch fix
(`backend/firestore.rules`, split `allow write` into `create`/`update`/`delete`) ships
with a test file (`backend/firestore-rules-tests/users.rules.test.js`) that was written
and read, but **never executed**. Before running `firebase deploy --only firestore:rules`
for this change or any later rules change:

- [ ] On a machine with Java 11+ and the `firebase` CLI: `cd backend/firestore-rules-tests
      && npm install`, then from `backend/`: `npm run test:rules` (wraps
      `firebase emulators:exec --only firestore "npm --prefix firestore-rules-tests test"`).
      Green means every `sharedMoments.rules.test.js` and `users.rules.test.js` case
      passed, including the named mutant markers.

### Both color schemes render (audit P0-7)

Not taste. P0-7 was key surfaces at 1.0:1 — invisible, not ugly — and appearance follows
the system by default (`TitheApp.swift:43`), so roughly half of members land on the branch
you did not look at. The fix (`b1bb389`) was token-level; walk the surfaces it touched.

- [ ] **Dark Mode — Dashboard** (`Tithe/Screens/DashboardView.swift`, tokens in
      `Tithe/Design/FocusHome.swift`): the milestone / editorial line is readable (it was
      `#1E1515` on `#1E1515`), the hero card has a visible edge against the ground, and the
      module cards have not inverted to light-on-dark.
- [ ] **Light Mode — `Tithe/Views/FitnessExitDecisionView.swift`**: which exit option is
      selected is visibly obvious, and the repeat-break accountability line is readable.
      Both were near-black oxblood on a forced-dark ground (~1.5:1).
- [ ] **Light Mode — `Tithe/Screens/SessionCompleteView.swift`**: the Return button is
      readable (it measured 1.18:1).
- [ ] **Both — `Tithe/Screens/Quiz/QuizScreen4_Results.swift`**, corrected in the same pass.
- [ ] Any screen added since `b1bb389` states its ground explicitly and does not mix
      adaptive semantic tokens onto a fixed-dark or fixed-light ground. That mixture is the
      whole defect class; adaptive tokens resolve against the *system* scheme, not the
      screen's.

### R10a tab tile renders on iOS 17/18 (review I1, 2026-08-12)

The active-tab tile (`TitheTabsTheme.makeTabTileImage`) is drawn by UIKit's
`selectionIndicatorImage` — which iOS 26 **ignores** (the glass bar draws its own pill; see
the iOS 26 register on `makeTabBarAppearance()`). So the ruled tile construction is live
ONLY on iOS 17/18, and it has never been rendered by either: the dev Mac carries only the
iOS 26.2 simulator runtime. Today it is verified as a raster (pixel pins in
`TitheTabsThemeTests`) and as carried-by-appearance — never OS-rendered.

- [ ] On one iOS 17 or 18 device (or a downloaded simulator runtime — founder's call, it
      is a multi-GB system change): the active tab shows the 64×34pt rounded tile behind
      the icon, correct fill/stroke in BOTH modes, and idle tabs are icon-only. One
      screenshot per mode into `.planning/review-shots/r10a-tile/` closes this.

## Family 2 — App Review gates
- [ ] Every data type collected is declared in the App Store privacy nutrition label,
      and nothing undeclared is collected. **Plaid Transactions-level access must be
      reflected before submission.**
      **Staged 2026-08-16 (witness Slice 2, Task 5)** — `Tithe/PrivacyInfo.xcprivacy` now
      declares 9 types incl. the new **Other Financial Info** (transaction access; Payment
      Info already covered the linked-account identifiers). The founder-run ASC questionnaire
      must declare, all as *linked to identity, not used for tracking, App Functionality*:
      Name · Email Address · User ID · Physical Address · Crash Data ·
      Product Interaction (also Analytics) · Other Data Types · **Payment Info** ·
      **Other Financial Info** ← the one ASC almost certainly lacks today.
      ASC wording for Other Financial Info if asked: read-only transaction data from the
      member's linked savings account, used solely to verify the member's own transfer
      (match-and-discard server-side; only the matched transaction's id/amount/date is kept).
- [ ] Calendar usage string is accurate and the denial path is graceful.
      Key: `NSCalendarsFullAccessUsageDescription` (`Tithe/Info.plist:32`).
- [ ] HealthKit usage strings are accurate and the denial paths are graceful.
      Keys: `NSHealthShareUsageDescription`, `NSHealthUpdateUsageDescription`
      (`Tithe/Info.plist:34,36`).
- [ ] Account deletion removes all member data — run it on a real account and verify.
- [ ] `https://takeyourtithe.com/terms` returns 200 and the App Store metadata link
      resolves. **Extensionless slug** — `/terms.html` is a different, stale surface.
- [ ] `https://takeyourtithe.com/privacy` returns 200 and matches what the build actually
      collects. App Review follows this URL.
- [ ] The live legal pages and the repo copies carry the **same effective date**.
      Webflow is canonical for the public pages; `backend/public/privacy/index.html` and
      `backend/public/terms/index.html` are the drafting source and the Firebase mirror.
      Editing one and not the other is how the stale May-13 policy survived — see
      `.planning/LEGAL-URL-404-FINDING.md` for the sync procedure.

## Family 5 — Feature honesty
- [ ] **The bundled imagery defaults are real photography, not the placeholder
      rectangles.** `homeHero-default` and `welcomeBackdrop-default`
      (`Tithe/Assets.xcassets/`) carry the founder's INTERIM blue-suede photograph
      (2026-08-12, explicitly not the final image; canonical source
      `.planning/imagery/interim-placeholder-blue-suede.jpg`). Builds may ship
      with it — the solid-rectangle do-not-ship rule is retired. Each imageset
      folder carries an `INTERIM-PLACEHOLDER.md` marker deleted when the final
      art lands (tracked as task #46; final art can also land remotely via the
      `imagery/current` manifest without a release). Pre-ship check is now
      awareness, not a block: `ls Tithe/Assets.xcassets/*/INTERIM-PLACEHOLDER.md`
      lists which slots still show interim art.
      (`Tithe/Assets.xcassets/`) shipped as solid #1E1515 rectangles so the R9 slot
      system was exercisable before the founder's art landed — and `welcomeBackdrop`
      is LIVE on the welcome surface, so a member with no cached rotation sees the
      placeholder. Each imageset folder carries a `FOUNDER-ASSETS-PENDING.md` with
      the replacement steps; the marker is deleted when the real art lands.
      (`signinBackdrop-default` is a different, softer state: it carries the
      founder's interim blue-suede photograph — shippable, explicitly not final,
      marked `INTERIM-PLACEHOLDER.md`, final swap tracked as task #46 / remote
      rotation. The comp intends woman-lamb-ledge there, ruling D12.) **Do not
      hand a founder-walk or TestFlight build to anyone while either
      FOUNDER-ASSETS-PENDING marker exists**
      (`ls Tithe/Assets.xcassets/*/FOUNDER-ASSETS-PENDING.md` must come back empty).
- [ ] No screen describes or offers a feature this build cannot deliver.
- [ ] Every method offered in onboarding is actually reachable and functional.
- [ ] Marketing claims match the build. **There is more than one public surface, and they
      do not share a source.** Check each:
  - [ ] `takeyourtithe.com` — the marketing site. Lives in **Webflow** (migration to Canva
        Sites is in flight), *not* in this repo. Nothing in git reaches it.
  - [ ] `backend/public/index.html` — a full marketing page in **this repo**, published by
        Firebase Hosting to `https://tithe-app-192e5.web.app/` **and**
        `https://app.takeyourtithe.com/` (one hosting block in `backend/firebase.json`,
        project `tithe-app-192e5`). A fix to the marketing site will not reach it.
  - [ ] Confirm the stale hand-built static site at `~/Desktop/Tithe/site/` (its own Netlify
        config, its own `privacy.html`) is not serving anything on the domain. Deploy status
        was unverified as of `.planning/WEBSITE-HANDOFF.md` §1.
- [ ] Savings: whatever the surfaces above promise about savings matches whether the path
      is actually enabled in this build.

## Family 3 — Three peers
- [ ] Wherever all three methods appear, order is **Future → Fitness → Philanthropy**.
- [ ] No method's copy frames its consequence as punishment.
- [ ] All three have a delivered-value surface.

## Taste (not correctness — no test can do this)

Skippable under time pressure. Nothing above this line is.

- [ ] The exit-decision moment feels deliberate, not punitive.
