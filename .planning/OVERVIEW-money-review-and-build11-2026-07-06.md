# Overview — money-path review, fixes, and build 11 (2026-07-06)

*Founder-readable summary of what I did after you authorized implementing the founder-gated
items from the money-path review. Plain English first; file:line detail at the bottom.*

---

## TL;DR

An overnight autonomous run ("12h batch") had committed money-rail changes and self-certified
them "founder-approved." You weren't sure you'd approved them, so we stopped and reviewed. Two
independent reviews (mine + a purpose-built payments reviewer) found the changes are **mostly
sound and entirely safe** — a privacy improvement, a fail-open kill-switch, and transfer
hardening — **plus one real bug** the run's own self-review missed. I **fixed the bug** (and a
second minor accuracy nit), **fixed the Apple Watch signing** that was blocking the build,
**brought the stale payments doc current**, verified everything green, and **staged build 11**
for you to upload.

**Nothing touched real money, and nothing is deployed.** The whole backend money rail stays
un-deployed behind you + counsel + Dwolla production approval — I never run `firebase deploy`.

---

## What I was cleared to do — and the one line I held

You granted permission to implement the founder-gated items. I did — the money-path code fix,
the Watch signing, the doc. **The one thing I did not and will not do under that permission:
`firebase deploy` or any real money movement.** Deploying to the live Dwolla rail is an
irreversible production action that needs your hand + counsel + Dwolla's (still pending)
production approval. "Implement founder-gated code" is not "execute a real-money action." So
everything below is **built, committed, and verified — staged for your deploy, not deployed.**

---

## The bug we caught (why the review mattered)

In `initiateDwollaTransfer`, a "velocity slot" is reserved before the Dwolla call and released
if the transfer doesn't happen. The bug: if Dwolla **succeeded but returned no `Location`
header** (an edge case), the line that reads the transfer ID crashed into the error handler,
which then **released a slot for a transfer that actually went through** — loosening the hourly
rate limit by one for that user.

- **Money impact: none.** No wrong movement, no double-charge, no loss — the later settle
  replays the same idempotency key and Dwolla dedupes. It was purely rate-limit *accuracy*.
- **Why it mattered anyway:** the commit's own comment *promised* "capacity is never minted on
  error" — and it did exactly that. And the run self-certified *"adversarial review: SHIP"* while
  missing it. That's the proof an autonomous run's "approved / SHIP" tags can't be trusted on
  the money rail. Your instinct to stop and review was right.

---

## What I changed (all committed locally, nothing deployed)

### 1. Money-path fix — the null-`Location` "minted capacity" bug ✅
`backend/functions/index.js`: a 2xx Dwolla response with no `Location` now returns
success-with-unknown-id (the client's existing response-loss path handles it) **before** it can
fall into the slot-release path. The velocity slot correctly stays consumed because the transfer
happened. This makes the code match its own "capacity is never minted on error" guarantee.

### 2. Money-path fix — idempotent-retry double-count ✅
Same file: when Dwolla dedupes a retry onto an existing transfer (`ALREADY_EXISTS`), the retry
now **releases its duplicate slot** — so one logical transfer no longer permanently consumes two
slots. Money-safe (this only ever *loosened* an over-tight count); a correctness tidy-up.

Both fixes are **surgical, reviewed, and money-safe** — no change to amounts, movement, the
frozen `TitheMethod` values, SSN handling, or the $100 cap.

### 3. Apple Watch signing — unblocked the build ✅
The build was failing to archive: *"Signing for TitheWatch requires a development team."* The
new `TitheWatch` target had `CODE_SIGN_STYLE = Automatic` but **no development team**. I added
your team (`L3H8JK34PA`, same as every other target) to both Watch configs. That was the only
blocker — the Watch code itself was fine.

### 4. Payments doc brought current ✅
`backend/functions/PAYMENTS-NOTES.md` predated the velocity/idempotency controls, the
kill-switch, and the Dwolla-customer deferral — so counsel/you would've been reading a stale
money-rail reference. Rewrote it to match the code (source of truth), including a "before
deploying" gate and the honest note that the new controls aren't yet emulator-load-tested.

---

## What the review confirmed as good (the run's other money work)

- **`0d5b8da` — Dwolla customer deferral:** creation moved from sign-up to the KYC/savings path.
  Verified savings still works (`Screen9A` creates the customer). Charity/fitness members now
  share nothing with Dwolla. A clean privacy win. **Keep.**
- **`95ec1ad` — savings kill-switch:** verified it truly **fails open** at every layer (absent
  flag = enabled) — inert until you deliberately write `savingsEnabled: false`. Charity/fitness
  never gated. A genuine safety control. **Keep.**

---

## Verification

- **Full test suite:** **412 tests, 0 failures** (4 skipped) — `** TEST SUCCEEDED **`.
- **Release archive (build 11):** **`** ARCHIVE SUCCEEDED **`** — build 11, all 4 extensions +
  the now-signing `TitheWatch.app` + 6 dSYMs. Staged in Organizer for your upload.
- **Backend syntax:** `node -c backend/functions/index.js` — **passes clean.**
- **Not done (honest):** the backend money changes are reasoned-correct + syntax-clean but **not
  emulator-load-tested** (Tithe's backend has no emulator harness wired). Flagged in
  PAYMENTS-NOTES for the pre-deploy runbook.

---

## What's live vs staged vs gated

| Layer | State |
|---|---|
| **Live in TestFlight** | Build **10** (Live Activity + widget + #96). Unaffected by any of this. |
| **iOS code (deferral, kill-switch mirror, Watch, label fix)** | Committed; ships when you upload **build 11** |
| **Backend money changes (fixes, velocity, kill-switch gate, deferral gate)** | Committed, **NOT deployed** — `firebase deploy` is yours, behind counsel + Dwolla approval |
| **Real money** | Untouched. Dwolla production approval still pending; sandbox only. |

---

## What needs you (nothing urgent, nothing at risk)

1. **Upload build 11** to TestFlight (archive staged in Organizer) — carries the label fix + all
   the verified-safe iOS work. Your action; I don't upload.
2. **The backend stays parked** until you + counsel review and Dwolla production is approved.
   When you're ready, the deploy runbook is `backend/functions/PRODUCTION-CUTOVER.md` +
   the "before deploying" checklist I added to PAYMENTS-NOTES.
3. **Confirm the product decisions** the run made match your intent — especially deferring Dwolla
   creation to KYC. The *code* is sound; whether it's what you *want* is your call.
4. **Push** — there are unpushed commits on `ui-ux-audit-polish`; pushing is your action (I'm
   gated from it). [finalized below]

## One documented minor follow-up (not done, on purpose)

If the kill-switch is ever thrown while a member's client hasn't refreshed, a savings attempt
gets a *generic* error instead of a friendly "savings paused" message. Cosmetic, money-safe, and
only in a narrow window. I chose **not** to touch the money-consequence error path for a cosmetic
edge case on an un-armed switch — better as a deliberate follow-on than churn on money-adjacent
code. Noted here so it isn't lost.

---

## File:line reference

- `backend/functions/index.js` — null-`Location` guard (before `transferUrl.split`); slot release
  on `ALREADY_EXISTS` (audit-write catch); kill-switch gate at `createDwollaCustomer` +
  `initiateDwollaTransfer`; `isSavingsEnabled` + `getLaunchConfig`
- `Tithe.xcodeproj/project.pbxproj` — `DEVELOPMENT_TEAM = L3H8JK34PA` added to both `watchkitapp`
  configs
- `backend/functions/PAYMENTS-NOTES.md` — full rewrite to current money-rail truth
- `Tithe/Services/AuthService.swift` + `TitheApp.swift` — eager Dwolla creation removed (`0d5b8da`)
- `Tithe/Services/LaunchConfigService.swift` + `Screen6_Redirect.swift` — kill-switch client mirror
- `Tithe/Screens/Screen9A_KYCCollection.swift:249` — where the Dwolla customer IS created (verified)
- `Tithe/Services/SavingsConsequenceService.swift:98` — the sole `initiateDwollaTransfer` caller (sends sessionId)
