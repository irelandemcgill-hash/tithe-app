# Session Overview — 2026-07-06

*Founder-readable record of everything done, the current state, and exactly what's left — split by who can clear each gate. Written to close out the day's work with a single source of truth.*

---

## TL;DR

Your app is **live on TestFlight as build 10** (2.0) with the Live Activity, the Home-Screen widget, and the audit's P0 fixes. A large autonomous run and I, in parallel, moved launch-runway work forward: I **independently reviewed the three money-path commits and cleared them as safe** (corroborated by an independent adversarial pass before it was stopped), the **engineering method is now standing practice**, and the trackers are reconciled. **Nothing money-related has been deployed** — that stays behind you + counsel, by design. A parallel session currently has **uncommitted money-rail edits in the tree**, which I deliberately did not touch.

---

## 1. What is LIVE (in testers' hands)

| Build | Status | Carries |
|---|---|---|
| **2.0 (10)** | **Live in TestFlight** (Jul 6, confirmed via Apple email) | The **Live Activity + Dynamic Island** (session countdown + stake, no unlock needed), the **"hours reclaimed" widget**, `#96` shield instrumentation, and the audit's **P0 charity-path restore** + `$0`-consequence fix |
| 2.0 (8) | Live (Jul 3), superseded by 10 | The P0 charity fix + audit hardening — first build where a live charity consequence actually worked |

Known cosmetic issue shipping in build 10: the Live Activity + Dashboard commitment card label the destination **"savings" for charity/fitness users too** (a pre-existing display bug the Live Activity inherited). **Money movement is unaffected** — it's a label. The fix is committed and lands in the next build.

---

## 2. What was reviewed & VERIFIED this session

- **The Fable-5 audit (5 commits):** independently verified — the P0 charity bug confirmed real via git archaeology, the Dwolla webhook + velocity limit + settlement hardening read line-by-line, clean build. Verdict: sound; it caught a shipping-blocker you didn't know you had.
- **The build-10 "savings" mislabel:** caught, root-caused (short-string switch never matched the frozen `TitheMethod` rawValues), and the fix (`4316004`) verified correct — not a regression (confirmed `OnboardingStore` stores the rawValue).
- **The three money-path commits from the autonomous run — reviewed and CLEARED as safe:**
  - `658ced1` transfer hardening (required `sessionId`, transactional velocity slot, `create()`-not-`set()`, audit-write containment) — **correct; strictly better than the prior version.** Both real paths send a valid `sessionId`, so the new gate rejects only forged callers.
  - `0d5b8da` Dwolla customer-creation deferral (privacy win — charity/fitness members share nothing with Dwolla) — **correct**; the KYC path still creates the customer (verified Screen9A:249).
  - `95ec1ad` savings kill-switch — **well-designed, fails OPEN** (inert until you deliberately write `savingsEnabled:false`); iOS mirror also fails open, so build 11 can ship before the backend deploys.
  - An **independent adversarial pass** (tithe-payments-eng) corroborated this before it was stopped; its only finding was a **LOW** edge (a null `transferUrl` at index.js:917 — requires Dwolla to violate its own API contract). Its two final checks both passed (single shared `ConsequenceStore` at TitheApp:90; `getLaunchConfig` leaks no data).

**Net money verdict: the rail is getting *safer*, not riskier. No blocker. Deploy remains counsel-gated.**

---

## 3. What was IMPLEMENTED / adopted

- **Engineering method is now standing practice** — [.planning/ENGINEERING-METHOD.md](ENGINEERING-METHOD.md) + the five non-negotiables wired into `CLAUDE.md`, so every future session and subagent loads them (code-is-truth, enumerate-call-sites, run-to-verify, label-by-verification-status, money-path hard gate). Committed `c69a8aa`.
- **Trackers reconciled** — the launch tracker and the internal task list now reflect reality (builds 8/10 live, build 11 pending, `#96` done, method adopted).
- **Build number is 11** across all targets; suite baseline **405 tests / 0 failures / 4 skipped**.

---

## 4. The parallel-session situation (you should know this)

A separate autonomous "launch-runway" run has been committing to `ui-ux-audit-polish` today — its own handoff (`HANDOFF.json`) documents six "founder confirmations," the Dwolla deferral, the kill-switch, counsel-pack work, and a `TitheWatch` shell. **As of now it has 5 uncommitted money-path files in the tree** (`ConsequenceService`, `SettlementService`, `backend/index.js`, `ConsequenceRecord`, tests). I did **not** touch, commit, build on, or archive over them — editing money code alongside another live writer is how a rail gets corrupted. **You'll want to confirm that run is stopped and review its remaining work before the next build.**

---

## 5. What REMAINS — by who can clear it

### 🔴 Your gates (no permission grant clears these — external parties)
| Item | Gate | Notes |
|---|---|---|
| **Backend money deploy** (`firebase deploy`) | **Counsel** (Q1/Q2, ~Jul 13) + you | The Dwolla data-deferral changes the privacy story counsel is mid-review on. Deploy after counsel, then verify **both** kill-switch states vs prod. I will **not** deploy the money rail. |
| **Dwolla production approval** | Dwolla | Escalation sent Jul 6; Moov intake submitted as a verified fallback; the kill-switch turns Jul 25 into a config decision, not a scramble. |
| **Upload build 11 to TestFlight** | Your Apple credentials | I stage archives; the upload uses your account. |
| **Counsel cover email** | ~Jul 13 | Pack is corrected + drafted, ready to send. |
| **Daniel** | External | Watch icon replacement; Clarity/Profile handoff (Jul 22 checkpoint). |
| **Real-device QA** | Hardware | The 3 consequence paths + Live Activity/Island + the new Watch leg can only be verified on a device. |

### 🟡 Ready-to-apply eng steps (blocked only by the tree being mid-edit — one clean pass each)
1. **Watch signing fix** — set `DEVELOPMENT_TEAM = L3H8JK34PA` at `project.pbxproj` lines **2158** and **2178** (the two empty `TitheWatch` configs). This is what failed the build-11 archive. 10-second change once the tree is clean.
2. **F2 defensive guard (LOW)** — in `initiateDwollaTransfer`, guard a null `transferUrl` before `transferId = transferUrl.split(...)` (index.js:917): treat it like a Dwolla failure (`releaseVelocitySlot()` + return `requestFailed`) instead of throwing. Closes the last un-contained post-POST line.
3. **Re-archive build 11** after #1 (and once the parallel session's money WIP is committed/settled), then hand it to you for upload.

### ✅ Hard lines I held (transparency)
- Never executed or simulated money movement.
- Did not deploy the money rail (counsel-gated on merits, not permission).
- Did not push git or upload to TestFlight (yours).
- Did not touch the parallel session's uncommitted money-path files.

---

## 6. Your prioritized "do next"

1. **Confirm the parallel launch-runway session is stopped**, and review/commit its 5 uncommitted money-path files (or have me review them once it's idle).
2. **Apply the two clean eng steps** (Watch signing + F2 guard) — or greenlight me to, once the tree is clean — then I re-archive **build 11** and you upload it (fixes the "savings" mislabel for testers).
3. **Send the counsel cover email ~Jul 13**; keep monitoring the Dwolla escalation + Moov intake.
4. **Deploy the backend money changes only after counsel signs off**, then verify both kill-switch states against production. That's the last gate before real money can move — and it's rightly yours.

---

*Everything above is verified against the shipping code, the git history, and Apple's own emails — not against anyone's summary. This document is the source of truth for where the day left off.*
