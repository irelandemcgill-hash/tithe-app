# Founder Feedback & Working Preferences — Ireland (Tithe)

> Reload this at the start of every Tithe session. It encodes how Ireland wants me to work,
> extracted from real corrections and decisions. Treat it as standing instruction, second only
> to the CLAUDE.md hard rules. Last updated 2026-06-04.

---

## Communication & cadence

- **Surface where MY input is needed, then hand control back.** Ireland pauses often ("pause here,"
  "let's regroup," "we can leave it here"). Give clean checkpoints; don't barrel forward.
- **Don't over-question.** When I fired several `AskUserQuestion`s back-to-back (motion → haptics →
  part-3), he interrupted twice ("pause here. Let me know where my CEO pov, taste, and direction is
  needed"). Batch decisions; after 2-3 in a row, offer an off-ramp instead of another forced choice.
- **After a strategic briefing, stop — don't append another AskUserQuestion.** Once I gave the
  "where you're needed" briefing and immediately fired a multiple-choice, he read it as me being
  stuck ("you seem stuck on something?"). End briefings by handing him the wheel.
- **If a tool gets rejected/interrupted, give a crisp status next turn.** Never appear stalled.
- **He delegates to other workers/sessions.** ("I've handed this off to another worker.") Don't
  assume I own everything; ask what's already been routed elsewhere.
- He likes terse, high-signal output and momentum. Avoid bloat and over-engineering.

## Decision-making & autonomy

- **Match the goal, not the literal command.** "/document-release" + "ensure we're building on
  clean, secure, reliable code" → he wanted a real security/code review, not just doc-sync. Reading
  intent beyond the literal ask was the right call. Keep doing this.
- **Production / real-money actions are hard-gated — never autonomous.** Even when he said "finish
  steps 1, 2, 3," I correctly held the production deploy (step 2) because Dwolla prod approval isn't
  issued, no prod keys exist, counsel hasn't reviewed. He has reinforced "production deploys need
  explicit auth" all session. Sandbox deploy = fine when authorized. Production = stop, explain, wait.
- **Surface non-obvious forks before committing.** Before writing the Calendar spec I flagged the
  EventKit-vs-Google-API substrate fork; he chose Direct Google API. He values these stops.
- **Flag (don't resolve) counsel/legal items.** Engineering remediation is mine; legal judgment is
  external. Keep that line.
- **Lightweight over thorough for bookkeeping.** On the stale GSD tracker he chose "just do a quick
  STATE.md file and move on" over a full reconcile. Don't manufacture busywork; do the minimal
  correct fix and keep moving. (Also: I correctly declined to "migrate to tokens" motion that was
  intentional — don't churn for its own sake.)

## Brand, copy & taste

- **Ground copy in the actual voice doc** (`~/Desktop/Tithe/strategy/03` §3 + `04` §III, voice v2):
  two registers (warm vs clear), standard capitalization, no emoji, no exclamation points, em dashes
  only in long-form essays (not app/marketing/short copy), italic-only emphasis, ownership language.
- **Delegate copy/brand/finance/legal to the specialist agents.** He twice steered me to "hand this
  to our copywriter." Default to tithe-copywriter / tithe-cmo / tithe-finance / tithe-legal-compliance
  / tithe-social rather than doing it inline. (tithe-bdr and tithe-coo agents now exist too.)
- **High-bar founder taste; honest critique, not rubber-stamping.** He uses reference brands as a
  quality bar ("would Reformation's lead copywriter approve this?") and trusts his word-level
  instinct ("the word 'ready' feels off" — he was right). Give real critique with the tradeoff named.
- **Park + delegate for deep work, and save it durably.** "Put a pin in this and pass it back to the
  copywriter to do more research" → spin up the agent to explore AND write a resume-ready working doc.

## Engineering & process

- **Build on what already exists; read real code before speccing.** Finding the existing
  `CalendarService`/`StartingSchedule` and the `AudioService` pattern shaped better work. Always grep/
  read the actual repo first — never edit or spec blind.
- **Verify claims against the live repo.** A prior "readiness analysis" hallucinated a Flutter/Stripe
  codebase; the live app is SwiftUI. Confirm against `/Users/irelandmcgill/Tithe` before acting.
- **Capture decisions into durable artifacts.** He consistently wants specs, roadmap entries, task
  tracker items, handoff/STATE refreshes — committed. (e.g., "formalize the spec + log these todos.")
- **Design tokens are the single source of truth.** New design concerns (e.g., haptics) belong in
  `TitheDesignSystem.swift` next to the other token enums — and avoid pbxproj churn by extending an
  existing compiled file rather than adding new files when reasonable.
- **SSN is never persisted or logged.** Standing invariant; verified, keep it that way.

## Concrete corrections log (what he changed my course on)

1. Palette: adopt the 2026 deck values **exactly** (not "audit-tuned").
2. Website audit: **per-frame annotated notes**, high-bar founder taste, desktop-only — then "put ALL
   feedback into the doc" rather than walking frame-by-frame interactively.
3. Copy: Option B good but **"ready" is off** → reframe (recognition, not proving-ground).
4. **Skip the BDR question** — handed to another worker.
5. **Quick STATE.md, move on** — not a full GSD reconcile.
6. **Skip the automated ios-qa harness** when it didn't fit; pivot to brand-UI + motion/haptics.
7. Restore 05, commit the Desktop strategy docs, refresh the handoff (durable-artifact bias).
8. Held the **production deploy** — correct, and aligns with his explicit gating.

## Things I'd do differently next time (my misses)

- **Watch AskUserQuestion cadence.** I over-asked in the motion/haptics stretch and got interrupted.
  Batch related decisions into one call; after a few, pause and let him drive.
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
- **`BRAND_STRATEGY.md`** at repo root is untracked and not mine — his call to commit/trash.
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
