# Founder Feedback & Working Preferences — Ireland (Tithe)

> Reload this at the start of every Tithe session. It encodes how Ireland wants me to work,
> extracted from real corrections and decisions. Treat it as standing instruction, second only
> to the CLAUDE.md hard rules. Last updated 2026-10-10 (the newest section, at the top below, outranks older sections where they differ).

---

## 2026-09-21 to 2026-10-10: the launch lane session (READ THIS SECTION FIRST)

Extracted on Ireland's request ("Read our whole conversation, extract every correction I made, every
preference I stated, anything you'd do differently next time") from the full transcript: 154 typed
messages, the messages sent mid-turn, and the answers to my questions. Quotes are verbatim. Where a
later ruling reversed an earlier word, both are listed and the later one wins.

### The one lesson that matters most

**"Landed" is not "on her phone."** On 2026-10-09 build 33 showed old screens 10 to 39, an old
paywall, and stranded a paying member behind it. The causes were all mine to catch:
- I captured comparison pictures through the DEBUG router (`-titheScreen`), which does not prove what
  the live container wires.
- A DEBUG-only bypass (`PaywallLiveBridge.prepare` returns `.entitled` in Debug) hid the Release
  paywall path from every simulator walk.
- The two-paywall bug she reported on **2026-09-23** ("There also appear to be two paywalls, which is
  not correct") was recorded in STATUS with the exact cause and still shipped **sixteen days later**.

Before saying any tree is done: walk the LIVE path end to end (live-seeded captures, never the
router), reason explicitly about every `#if DEBUG` branch on that path, and check her open
device-reported bugs against the build.

### Corrections she made (dated)

| Date | Her words | What it corrected | Standing fix |
|---|---|---|---|
| 09-21 | "i edited in the TIthe folder, not 'tithe-lane'" | I assumed her edit was in the lane | Ask which folder, or check both (`~/Tithe` and `~/Tithe-lane`) |
| 09-21 | "please capitalize "my" in "Take My Tithe"" | copy casing | Copy is hers, verbatim |
| 09-22 | "is the command stuck" / "the command is stuck" | a command I handed her ran long with no warning | Every command I hand over says how long it takes and what success looks like |
| 09-23 | "this page does not match our brand guidelines" | an off-brand support page | Previews before anything is shown as done; website work goes to `tithe-website` |
| 09-23 | "I can't open the community soon markdown file." / 09-28 "im unable to open the plan for review" … "can you please update so i can export as a pdf or html?" | I delivered `.md` files | Deliver PDF, HTML or an artifact page, never a bare `.md` |
| 09-23 | "There also appear to be two paywalls, which is not correct." / "Add a note that there's something wrong with the onboarding. Why are there two different sets?" | real bugs | Recorded, then not fixed before build 33 (see above). Every device-reported bug stays on a list that each build handover checks |
| 09-25 | "why would I select "available in all countries" if it's only going to be available in the U.S. to start?" | my App Store Connect advice was wrong | Advice must match the app's real launch scope (United States only) |
| 09-28 | "lets actually clarify the manifesto element visually first" / "i need a visual to determine the answer to #2" | I asked for a decision in words | Show the picture, then ask |
| 09-28 | "email can be implemented post-launch", then her Rulings file §7: "Keep it" | an earlier word, reversed by her file | The latest ruling wins; quote both when it comes up |
| 09-30 | "For the full screen gate … it should stay up until restored" | gate behaviour | Ruled |
| 10-07 | "The key ID appears to be more than 10 characters." | my console instructions did not match what she saw | Describe the console as it is now; when unsure, ask for a screenshot before giving the next step |
| 10-08 | "can you clarify why philanthropy is not at launch?" | I referred to a decision without its reason | When a past decision comes up, restate it with its reason and the date she made it |
| 10-09 | "somethings wrong. i downloaded build 32 and right off the bat the opening sequence is still outdated" | I said build 32 had "everything landed" when steps 4 to 7 were not in it | Every build handover lists what is NOT in the build |
| 10-09 | "im a bit confused because i thought we planned and agreed to remove the original first 4 screens" | the removal landed on 09-28, then her ruling 3 reverted it, and I never restated that in plain words | When a ruling reverses an earlier one, say so plainly at the time, and again whenever the subject returns |
| 10-09 | "im not seeing 33" | Xcode had not reloaded the project after the version bump | After a bump: tell her to close and reopen the project; confirm the Organizer shows the new number |
| 10-09 | "Something's wrong. These screens are outdated. We decided to remove this series of screens" | the record held no removal ruling; the real problem was that the screens were old | Showing her the record and asking was right. Also check what her phone actually shows |
| 10-09 | "Wtf is going on this is wrong and old too" / "Wrong. Old screen." / "Bug. I was shown 2 paywalls" / "Now I'm stuck on the paywall and can't get through" | old screens 10 to 39; a paying member stranded at Gate 3 | Lead with the unblock (force-quit and reopen, or Restore), then the cause, then the plan |
| 10-09 | "You need to strategize an excellent plan to resolve all of these issues and any potential gaps that exist in the software." | I was fixing three screens when the gap was systemic | Answer a burst of device bugs with a whole-app gap audit, not a patch list |

### Preferences she stated (how to work with her)

- **Pictures before decisions, and before anything lands.** "show me a preview of the support page
  first"; "Please show me a preview of the current splash screen that you are referencing to make
  sure you have the right one"; "show me all visuals that need my approval before confirming";
  "please show me a mockup visual flow of options 1 and 2 before deciding"; "Show me a picture first".
  Label every picture: simulator or device, configuration, text size (100%), real or fixture data.
  Take it from the live flow.
- **Exact steps for anything she does by hand.** "where in firebase do i do this"; "can you outline
  the exact steps for the firebase email element"; "what exactly do i need to do for the token
  revocation?"; "can i have more context on step 1?". Number the steps, name each screen and field as
  it appears, one command per block, each starting with `cd <absolute path> &&`. She sends a
  screenshot when a step does not match ("on step 1:"): answer from the screenshot.
- **Plain explanations of money-path items** before she rules: "explain ghte c-5 money path";
  "what do you need from me"; "What would be the most helpful information or feedback for me right
  now for all of our launch items?". Give the plain consequence for a member, then the recommendation.
- **Her grants are short and exact.** "land X", "approve the X plan", "convert ENG-3", "R1, land
  S-1", "approve the copy plan land the copy and bump to 31". Act on exactly what the words cover,
  nothing wider.
- **She delegates judgment calls that are not money path:** "proceed with all recommended
  decisions"; "For open items 5 and 6 … I trust your judgment"; "for open items 2-5, please decide
  the best approach"; "whichever you recommend". This never converts money path, deploys, schema
  changes or copy.
- **Progress during long work.** "Hows it going?" (twice) and "?" (twice) came after silences. Give a
  one-line status during long stretches and end every turn with what happens next.
- **She runs deploys, installs and console steps herself** and tests on her phone through TestFlight.
  She is the only tester ("im the only one on testflight so its fine"). She prefers to take store
  screenshots on her device ("I'll just do it directly on my device").
- **Machine storage is tight.** "please pause all building in x code. i need to clear cache to create
  more storage"; "clear old caches that we no longer need". Remove landed worktrees and DerivedData on
  her word. Her 09-30 grant "feel free to delete anything on the mac that does not pertain to Tithe"
  still means: confirm before deleting anything that is not plainly regenerable.
- **Keep what she praised.** "the screens where the user sets their tithe look really nice". Change
  them only on her word.
- **The bar.** "most high-performing efficient effective and … strongest user experience design
  possible it should be eligible to be number one and it's category"; "top 1% app store ios app".
- **Product rulings from her words, still in force:** Community keeps its tab, contents hidden,
  "Community coming soon" with an invite CTA; Philanthropy ships as coming soon; email sign-in ships
  (Rulings 09-28 §7); United States only at launch; two paywalls by design (36 for new members, G3 for
  lapsed members on the new tokens; Rulings §8); 37 to 39 stay as drawn (Rulings §4, reversing her
  09-23 note); the full-screen gate stays up until Screen Time access is restored; the opening is her
  board's 01 to 05, then 09 (06 to 08 cut, addendum 67).

### Standing rules she set (verbatim where quoted; all still in force)

- "Money path is a HARD GATE. Never change these on your own: SettlementService, ConsequenceService,
  ConsequenceStore, ObligationPolicy, ObligationSurface, DonationService, LinkedAccountStore,
  FitnessExitDecisionView, ConsequenceRecord, BankConnectionService, WitnessRule, SessionService,
  SessionPhase, ShieldEnforcementService, LaunchConfigService, Schema*.swift, TitheMigrationPlan,
  QuizViewModel, HabitRecommendationEngine, SubscriptionService. Findings become proposals; she
  converts them with words you can quote." Treat FitnessConsequenceService, the witness code in
  `backend/functions/index.js` and TitheApp's gates as gated too.
- "You never deploy, never move or simulate money, never call Plaid, never drive a purchase, never
  drive Sign in with Apple, never enter or handle a password, key or token, never open Plaid's keys
  page."
- "Copy is FINAL through the copy register." A new member-facing string enters only as a numbered
  P-item she approves. "Never rewrite copy to fit a layout."
- "Plan first, with the Gap Audit preface, even for small changes. A ruling is not a plan."
- "Show her pictures before any screen change lands." Text size capped at 100%.
- Git: no push, reset, stash, clean, rebase or `checkout --`; she pushes; one writer per branch;
  parallel work in a worktree; commits end with the Co-Authored-By trailer. "Never write
  "founder-approved" without her quotable words."
- "Never write a new status document. Edit `STATUS.md` and `.continue-here.md`, visibly and dated.
  Correct your own mistakes the same way."
- "Never take a project file written by the `xcodeproj` gem."
- `REDESIGN_ENABLED` flag sites number 32 (count with
  `git grep -hE '^[[:space:]]*#if REDESIGN_ENABLED' <sha> -- Tithe | wc -l`). No `#if` in
  `PaywallScreen.swift`; the restore control is pinned.
- Subagent briefs: no background pollers or wait loops, no desktop automation, no banned git, never
  read `.env`. Treat every agent report as asserted-by-others until checked in code.

### What I would do differently (my misses, this session)

1. **Verify the live path, not the router.** Pictures and "done" claims come from the live container
   (seed it to the step), never `-titheScreen`.
2. **Trace `#if DEBUG` on every money or gate path.** The Debug paywall bypass hid a Release-only
   trap. For StoreKit and gate logic, reason through the Release branch explicitly.
3. **Keep her device-reported bugs on a list each build handover checks**, fixed or not, verified on
   the live path. The 09-23 two-paywall report shipped in build 33.
4. **Say what a build does NOT contain** (build 32).
5. **Stage files by name.** `git add backend` committed a `node_modules` symlink, and the merge
   deleted the lane's packages. She had to run `npm ci`.
6. **Run tests by class name.** A filter on a file name ran 0 tests, and a mutant falsely "survived".
7. **A mutant is a swap, not an addition.** And measure text the way the screen does: a TextKit
   measurement passed its test while the SwiftUI picture failed.
8. **Never lower the floor.** When the ship check fails on the floor, add the missing pins. On 09-28
   the tokens branch skipped nine pins in three classes until the lane gate caught them: run the full
   suite before claiming.
9. **Trace the money outcome before labelling a risk.** S-1's G5 was labelled "delay only" when it was
   a wrongful withdrawal (corrected visibly; she chose R1).
10. **Never reverse a recommendation silently** (the different-Apple-ID advice). Name the reversal and
    the reason.
11. **Give commands with their directory.** Her precheck failed with "Cannot find module" because it
    ran from `~/Tithe`.
12. **Don't go quiet.** Long agent runs need a status line. Her "?" and "Hows it going?" mean I left
    her without one.
13. **Reviewer claims stay claims.** One reviewer asserted a "lamb once" canon that her handoff does
    not contain. I had already checked and dropped it, and checked again.

### Operational facts (do not re-derive)

- **The lane is the truth:** `~/Tithe-lane`, branch `redesign-2026-09`. The session's working
  directory `~/Tithe` is a different branch (`ui-ux-audit-polish`) with stale `.planning/`; its copy
  of this file is from July. Read this file from the lane.
- **Simulators:** iPhone 17 `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54`; SE
  `1C27CF0D-9EDC-41FC-9BEF-9F1E630AF277`. Release sets `REDESIGN_ENABLED` only; Debug sets
  `DEBUG REDESIGN_ENABLED` (`project.pbxproj:3298,3354`).
- **Ship check:** `scripts/ship-check.sh` under the `~/.tithe-gate.lock` mkdir lock, with a
  lane-private DerivedData. The floor `MIN_IOS_TESTS` only rises; history is in
  `scripts/ship-check-history.md`.
- **Production:** Firebase `tithe-app-192e5`. She has gcloud application-default credentials (quota
  project set) for read-only prechecks she runs. Every deploy she runs is stamped in
  `backend/functions/DEPLOYED.md`.
- **Board photos** are in `design_handoff_tithe_launch/boards/assets/photos/`, mapped by
  `user-map.json`. The board files are small; she owes the originals before App Review.
- **Where the work stands (2026-10-10):** the launch fidelity program plan
  (`.planning/plans/2026-10-09-launch-fidelity-program.md`, PDF beside it) is waiting on her approval
  and D-1 to D-8. Wave 1, the entitlement fix, is money path and staged as proposals.

---

> **Correction, 2026-10-10:** the sections below were written in June with "he/his/him" for Ireland. Ireland refers to herself as "her" (her own 2026-09-21 kickoff: "moved the project back to her original Mac"). Pronouns corrected in place; nothing else in these sections changed.

## Communication & cadence

- **Surface where MY input is needed, then hand control back.** Ireland pauses often ("pause here,"
  "let's regroup," "we can leave it here"). Give clean checkpoints; don't barrel forward.
- **Don't over-question.** When I fired several `AskUserQuestion`s back-to-back (motion → haptics →
  part-3), she interrupted twice ("pause here. Let me know where my CEO pov, taste, and direction is
  needed"). Batch decisions; after 2-3 in a row, offer an off-ramp instead of another forced choice.
- **After a strategic briefing, stop — don't append another AskUserQuestion.** Once I gave the
  "where you're needed" briefing and immediately fired a multiple-choice, she read it as me being
  stuck ("you seem stuck on something?"). End briefings by handing her the wheel.
- **If a tool gets rejected/interrupted, give a crisp status next turn.** Never appear stalled.
- **She delegates to other workers/sessions.** ("I've handed this off to another worker.") Don't
  assume I own everything; ask what's already been routed elsewhere.
- She likes terse, high-signal output and momentum. Avoid bloat and over-engineering.

## Decision-making & autonomy

- **Match the goal, not the literal command.** "/document-release" + "ensure we're building on
  clean, secure, reliable code" → she wanted a real security/code review, not just doc-sync. Reading
  intent beyond the literal ask was the right call. Keep doing this.
- **Production / real-money actions are hard-gated — never autonomous.** Even when she said "finish
  steps 1, 2, 3," I correctly held the production deploy (step 2) because Dwolla prod approval isn't
  issued, no prod keys exist, counsel hasn't reviewed. She has reinforced "production deploys need
  explicit auth" all session. Sandbox deploy = fine when authorized. Production = stop, explain, wait.
- **Surface non-obvious forks before committing.** Before writing the Calendar spec I flagged the
  EventKit-vs-Google-API substrate fork; she chose Direct Google API. She values these stops.
- **Flag (don't resolve) counsel/legal items.** Engineering remediation is mine; legal judgment is
  external. Keep that line.
- **Lightweight over thorough for bookkeeping.** On the stale GSD tracker she chose "just do a quick
  STATE.md file and move on" over a full reconcile. Don't manufacture busywork; do the minimal
  correct fix and keep moving. (Also: I correctly declined to "migrate to tokens" motion that was
  intentional — don't churn for its own sake.)

## Brand, copy & taste

- **Ground copy in the actual voice doc** (`~/Desktop/Tithe/strategy/03` §3 + `04` §III, voice v2):
  two registers (warm vs clear), standard capitalization, no emoji, no exclamation points, em dashes
  only in long-form essays (not app/marketing/short copy), italic-only emphasis, ownership language.
- **Delegate copy/brand/finance/legal to the specialist agents.** She twice steered me to "hand this
  to our copywriter." Default to tithe-copywriter / tithe-cmo / tithe-finance / tithe-legal-compliance
  / tithe-social rather than doing it inline. (tithe-bdr and tithe-coo agents now exist too.)
- **High-bar founder taste; honest critique, not rubber-stamping.** She uses reference brands as a
  quality bar ("would Reformation's lead copywriter approve this?") and trusts her word-level
  instinct ("the word 'ready' feels off" — she was right). Give real critique with the tradeoff named.
- **Park + delegate for deep work, and save it durably.** "Put a pin in this and pass it back to the
  copywriter to do more research" → spin up the agent to explore AND write a resume-ready working doc.

## Engineering & process

- **Build on what already exists; read real code before speccing.** Finding the existing
  `CalendarService`/`StartingSchedule` and the `AudioService` pattern shaped better work. Always grep/
  read the actual repo first — never edit or spec blind.
- **Verify claims against the live repo.** A prior "readiness analysis" hallucinated a Flutter/Stripe
  codebase; the live app is SwiftUI. Confirm against `/Users/irelandmcgill/Tithe` before acting.
- **Capture decisions into durable artifacts.** She consistently wants specs, roadmap entries, task
  tracker items, handoff/STATE refreshes — committed. (e.g., "formalize the spec + log these todos.")
- **Design tokens are the single source of truth.** New design concerns (e.g., haptics) belong in
  `TitheDesignSystem.swift` next to the other token enums — and avoid pbxproj churn by extending an
  existing compiled file rather than adding new files when reasonable.
- **SSN is never persisted or logged.** Standing invariant; verified, keep it that way.

## Concrete corrections log (what she changed my course on)

1. Palette: adopt the 2026 deck values **exactly** (not "audit-tuned").
2. Website audit: **per-frame annotated notes**, high-bar founder taste, desktop-only — then "put ALL
   feedback into the doc" rather than walking frame-by-frame interactively.
3. Copy: Option B good but **"ready" is off** → reframe (recognition, not proving-ground).
4. **Skip the BDR question** — handed to another worker.
5. **Quick STATE.md, move on** — not a full GSD reconcile.
6. **Skip the automated ios-qa harness** when it didn't fit; pivot to brand-UI + motion/haptics.
7. Restore 05, commit the Desktop strategy docs, refresh the handoff (durable-artifact bias).
8. Held the **production deploy** — correct, and aligns with her explicit gating.

## Things I'd do differently next time (my misses)

- **Watch AskUserQuestion cadence.** I over-asked in the motion/haptics stretch and got interrupted.
  Batch related decisions into one call; after a few, pause and let her drive.
- **Don't end a briefing with a forced choice** — it reads as "stuck." Summarize, then stop.
- **Accurate commit messages.** I wrote a CLAUDE.md commit saying "+ haptics routing rule" when only
  one line had landed (the second edit was cut by an interrupt). Describe what actually changed, not
  what I intended.
- **Verify bulk edits applied before moving on.** My first `sed` haptics migration silently no-op'd
  (zsh ate `--include=*.swift`, and it matched my own new impl file). I re-verified and recovered, but
  check the diff/grep immediately after any scripted multi-file change.
- **Quote globs in zsh.** `--include="*.swift"` — recurring environment quirk; `timeout` is also not
  on this macOS (no GNU coreutils).

## Operational facts worth remembering (so I don't re-derive)

- **Three locations — and the session cwd is NOT Tithe (footgun):**
  - `/Users/irelandmcgill/Tithe` (branch `ui-ux-audit-polish`) — the live SwiftUI app. All eng + `.planning/`.
  - `~/Desktop/Tithe` (branch `main`) — strategy docs (01–06 + FOUNDER-FEEDBACK mirror).
  - `/Users/irelandmcgill/Claude Code` (branch `main`) — an UNRELATED project (a photobooth/web
    theme: memento-booth, sections/, snippets/, LUT files). This is the session's default cwd.
  - **Consequence:** the auto-loaded CLAUDE.md at session start is the *Claude Code* project's, NOT
    Tithe's — so Tithe's CLAUDE.md (and this file's pointer) does NOT auto-load unless the session is
    launched from inside `/Users/irelandmcgill/Tithe`. **Always use absolute paths or `git -C` for
    Tithe** — never a bare `git`/`ls`/`grep` (it targets the photobooth repo, which also has
    uncommitted churn a bare `git add -A` would wrongly sweep). Verified clean as of 2026-06-04 (no
    Tithe artifacts leaked into the Claude Code dir), but the cwd mismatch is a standing hazard.
    Cleanest fix: open/launch Tithe sessions from `/Users/irelandmcgill/Tithe`.
- **Private GitHub remotes now exist (2026-06-04):** `tithe-app` (live app) + `tithe-strategy`
  (Desktop docs), both private under `irelandemcgill-hash`, pushed + verified (local SHAs = remote).
  Off-machine backup risk closed; `/ship`/PR workflows now unblocked. **The agent is blocked from
  bulk-pushing by an anti-exfiltration guardrail — `git push` is the founder's to run** (or add a
  Bash permission rule). `gh` is installed userspace at `~/.local/bin/gh` (no Homebrew). When the
  founder authenticates a new shell, `gh auth setup-git` is required for git pushes to authenticate.
- **Firebase project `tithe-app-192e5`** (us-central1), Gen2 bakes `.env` at deploy; `.env` is sandbox.
  Firebase CLI authed as irelandemcgill@gmail.com. Sandbox deploy is fine when authorized; prod isn't.
- **GSD phase tracker is intentionally behind reality** — steer by `.planning/` root docs
  (LAUNCH-ROADMAP, HANDOFF, SHIP-READINESS-REVIEW) + the task tracker, not the phase folders.
- **Key trackers:** `.planning/LAUNCH-ROADMAP.md` (3 external gates), `SHIP-READINESS-REVIEW.md`,
  `COUNSEL-HANDOFF.md`, `LEGAL-READINESS.md`, specs in `.planning/specs/`.
- **`BRAND_STRATEGY.md`** at repo root is untracked and not mine — her call to commit/trash.
- **The app uses `ObservableObject`/SwiftData, not `@Observable`**, and is an `.xcodeproj` (no
  `Package.swift`) — so the automated `/ios-qa` debug-bridge harness doesn't fit as-is.

- 2026-09-15 (plan 8 captures): "the spacing between the top 3 lines of text on these screens is quite cramped - ensure you incorporate a bit of breathing room for optimal user experience." Applied as FD-81 (fix plan A Task 4b). Also the founder's own use case for Tithe, registered FD-82: shield work apps in the morning until 5,000 verified steps.

## 2026-09-16 — the three-question copy test (standing law)

Founder, verbatim: "Every piece of copy should pass one of three tests: Does this tell me where I
am? Does this tell me what my current state is? Does this explain something I could not reasonably
infer from the interface? If not, cut it."

Given while judging the Worthy Habits view for FD-81. Recorded as law in `CLAUDE.md`'s Brand Voice
rules; it gates every NEW string at the proposal stage, and existing `final` register strings that
fail it are raised as founder decisions (the first pass over the habits view is **FD-85**).

**Why it bites:** the register's law check tests for banned words, not for whether a line earns its
place. A string can pass the voice law and still be furniture. This test is the missing filter, and
its first finding is a line the prototype itself carried.

### Amendment, 2026-09-16 — what the test does not reach

Founder, verbatim: "onboarding, first touchpoints, and core brand language/slogans should not be
critiqued under this rule."

Given after the pass over all 905 strings surfaced the tension: applied strictly the test deletes
the manifesto. The ruling settles it. **13 of the 47 findings fall away** (the four onboarding
findings, the three on the manifesto spine and paywall, the four-strong attestation family that
carries the never-verified promise, and the two brand questions at the terms screen and the exit
gate); **34 remain**.

**The boundary I drew, for correction.** "Core brand language" I read as the repeated promises and
questions that are the product's posture rather than a screen's information: the attestation family
("Marked on your word. Never verified." and its three variants), "What's your attention worth?",
"What will you spend it on?". I did NOT exempt interpretive prose about the member (Clarity's
insight lines), screen sub-lines that define a concept, or mechanic statements that contradict a
sibling line. FD-85(a), the habits sub-line the founder cut themselves before this ruling, stands
as cut; it is a definition, not a slogan, but it is theirs to pull back.

**The exemption is from critique, not from truth.** Recorded in `CLAUDE.md` with the law. D-5, the
false Health disclosure, sits inside onboarding and still stands: it is not clumsy writing, it is a
sentence the code contradicts, and the founder already ruled against it under D8.
