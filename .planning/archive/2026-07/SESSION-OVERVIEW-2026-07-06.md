# Session Overview — 2026-07-06

*Founder-readable record of everything done, the current state, and exactly what's left — split by who can clear each gate. Written to close out the day's work with a single source of truth.*

---

## TL;DR

Your app is **live on TestFlight as build 10** (2.0) with the Live Activity, the Home-Screen widget, and the audit's P0 fixes. A large autonomous run and I, in parallel, moved launch-runway work forward: I **independently reviewed the three money-path commits and cleared them as safe** (corroborated by an independent adversarial pass before it was stopped), the **engineering method is now standing practice**, and the trackers are reconciled. **Nothing money-related has been deployed** — that stays behind you + counsel, by design. A parallel session currently has **uncommitted money-rail edits in the tree**, which I deliberately did not touch.

> ### ⚠️ Critical finding (end of session) — the launch branch's committed tip does NOT compile
> **✅ RESOLVED 07-07 (verified):** this captured a transient mid-run window. The SchemaV4 target
> wiring landed in commit `8281263` (19:14) — HEAD's committed pbxproj now has all 4 refs, and a
> fresh build of the branch tip SUCCEEDS. The migration-testing advice below still stands.
>
> *Running* the build (not reading a report) surfaced this: **`AuthService.swift` references `SchemaV4` — a new SwiftData V3→V4 migration whose file is committed but is only wired into the Xcode target in the parallel session's *uncommitted* work** (0 target refs in the committed `pbxproj`, 4 in the working tree). So a plain `git checkout` of the branch tip → compile error → no build, no archive. The full test suite and the release archive both fail here.
> - **This is a data migration — the single most data-dangerous change type.** I did **not** force-compile it. It has to be finished, committed, wired, and *tested against real pre-upgrade data* as a coherent whole by whoever owns that WIP (the parallel session / you) — never patched by me just to turn a build green. A migration that merely *compiles* can still destroy every tester's data.
> - The **Watch signing blocker is fixed** (see §5) — the archive no longer errors on the Watch team; it now fails *only* on `SchemaV4`. Build 11 is one clean migration-commit away, not two separate problems away.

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

### 🟡 Eng steps — status corrected at end of session
1. **Watch signing fix — ✅ DONE + verified.** The real blocker was *not* the empty configs at lines 2158/2178 (a different target) — the `TitheWatch` app target had `CODE_SIGN_STYLE = Automatic` with **no `DEVELOPMENT_TEAM` line at all**. I added `DEVELOPMENT_TEAM = L3H8JK34PA` to both `watchkitapp` configs on isolated branch **`build11-fixes`** (worktree `/tmp/tithe-wt-b11`, commit `7f21763`). Proof it landed: the re-archive **no longer errors on the Watch** — it now fails only on `SchemaV4`.
2. **F2 defensive guard (LOW) — ✅ already implemented** by the parallel session (index.js ~919): a null `transferUrl` returns `{success:true, transferId:null}` and reconciles via polling. That's correct — a Dwolla `201` means the money already moved, so it must be treated as success, not failure. No action needed.
3. **Re-archive build 11 — 🔴 BLOCKED on the branch compiling.** Not the Watch (fixed) — the `SchemaV4` migration above. Once the parallel session commits + target-wires + tests the V3→V4 migration, build 11 = that compiling branch **+ the Watch fix already staged on `build11-fixes`**, then archive → you upload.

### ✅ Hard lines I held (transparency)
- Never executed or simulated money movement.
- Did not deploy the money rail (counsel-gated on merits, not permission).
- Did not push git or upload to TestFlight (yours).
- Did not touch the parallel session's uncommitted money-path files.

---

## 6. Your prioritized "do next"

1. **🔴 Fix the broken branch first.** The parallel session must **finish, commit, target-wire, and TEST the `SchemaV4` V3→V4 migration** — the branch tip doesn't compile right now, so *no one* can build or archive it. Because it's a SwiftData migration, test it against a device that already holds real pre-upgrade data before trusting it: a wrong migration silently loses user data. Until this lands, build 11 cannot ship. (Also confirm the parallel run is stopped and review its uncommitted money-path files.)
2. **Then build 11 is trivial:** the compiling branch **+ the Watch fix I already staged** (`build11-fixes`, `7f21763`) → archive → you upload. Fixes the "savings" mislabel for testers.
3. **Send the counsel cover email ~Jul 13**; keep monitoring the Dwolla escalation + Moov intake.
4. **Deploy the backend money changes only after counsel signs off**, then verify both kill-switch states against production. That's the last gate before real money can move — and it's rightly yours.

---

*Everything above is verified against the shipping code, the git history, and Apple's own emails — not against anyone's summary. This document is the source of truth for where the day left off.*
