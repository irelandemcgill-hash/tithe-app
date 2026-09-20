# FD-127(4) — `witnessCheck` can be looped into a billed Plaid refresh

**Status: NOT APPLIED.** The rule below is **PROPOSED**. The founder has not ruled on it.
Nothing here is deployed, nothing here is merged into the lane, and no money moved or was
simulated at any point.

| | |
|---|---|
| Date | 2026-09-20 |
| Decision row | FD-127(4), `.planning/FOUNDER-OPEN-DECISIONS.md:156` |
| Code branch | `proposal/backend-witness-cooldown-and-totals-cap` @ `0a1ba5a` (from lane head `046dfb3`) |
| Patch | `.planning/proposals/2026-09-20-witness-refresh-cooldown.patch` (`backend/` only) |
| `git apply --check` | **Passes**, against a plain extraction of lane head `046dfb3` (not this worktree — see §6) |
| Backend tests | **142 passed, 11 suites** after this proposal alone (baseline on the lane: 130 passed, 10 suites) |
| Swift tests | **None written, none run.** No Swift file is touched — see §5. |
| Digest re-pin needed | **No.** No file in `TitheTests/MoneyPathDigestPinTests.swift` is touched; no Swift file is touched at all. |
| Deploy | the founder's step, and the founder's alone |

---

## 1. The defect, in the code

`backend/functions/index.js:222-420` (`witnessCheck`) calls Plaid's **billed** `transactionsRefresh`
whenever the client passes `refresh: true` (the default) — `index.js:290-304` (pre-patch):

```js
let refreshUnsupported = false;
if (refresh) {
  try {
    await plaidClient.transactionsRefresh({ access_token: item.accessToken });
  } catch (err) { ... }
}
```

Nothing server-side limits how often this runs. The **only** throttle on it is on the
**device**: `Tithe/Services/SettlementService.swift:249-263`
(`hasRecentBilledCheck`/`stampBilledCheck`) stamps ONE billed check per record per app
**foreground**, and the stamp is cleared on every `.active` scenePhase transition
(`runWitnessMaintenance` → `clearBilledCheckStamps`, `SettlementService.swift:306-308`,
called from `Tithe/TitheApp.swift:1222`). That stamp only gates the shipped UI's own CTA
(`Tithe/Screens/Home/HomeView.swift:1172`) — it is not read by `witnessCheck` itself, has no
numeric duration, and is trivially absent for anyone calling the callable directly (any
signed-in account with a linked bank; the callable requires only `request.auth`,
`index.js:225-227`). **A bill, not a breach**: no boundary is crossed, no other member's data
is reached, and nothing settles that would not otherwise — it is exactly FD-127's own framing.

**Correction to FD-127(4)'s framing, made explicit here.** FD-127(4) as recorded says "the
only throttle is on the device" and this proposal was asked to "pick the cooldown from the
existing device throttle value so the two agree." **There is no such value to agree with.**
The device throttle is event-based (one billed check per record per foreground), not a
duration in seconds or minutes — I read `SettlementService.swift` end to end
(`hasRecentBilledCheck`, `stampBilledCheck`, `clearBilledCheckStamps`,
`runWitnessMaintenance`) and grepped the file and `WitnessCheckService.swift` for any
`TimeInterval`/cooldown constant; there is none. The 60-second constant below is therefore
chosen **independently** (§3), not mirrored from an existing number, and that is flagged here
rather than silently invented.

**Verified-in-code.** Every claim in this section cites a line I read.

## 2. Where the cooldown timestamp lives, and why the client cannot touch it

`users/{uid}/plaidItems/{itemId}.lastBilledRefreshAt` (epoch seconds) — a field only
`witnessCheck` itself ever writes, via the Admin SDK.

`backend/firestore.rules:103-105`:

```
// Plaid items — Cloud Functions only. Contains access_token; NEVER expose to client.
match /plaidItems/{itemId} {
  allow read, write: if false;
}
```

**Verified-in-code**: this rule denies **all** client read and write on the whole
`plaidItems` collection, unconditionally — the strongest deny in the rules file, already
used to hold `accessToken`, `transactionsCursor`, and `transactionsConsented`. The new field
rides in the same doc under the same deny; no rules change is needed or made by this patch.

The callable also does not accept the field from the client: `request.data` is destructured
and validated at `index.js:230-248` (`obligationID`, `amount`, `incurredAt`, `obligations`,
`refresh`) and nothing else is read from it. A pin proves this directly (§4, "the client
cannot pre-seed or clear its own cooldown").

## 3. The proposed cooldown and its one constant

New file `backend/functions/refreshCooldown.js` — pure, no network, no persistence, no clock
of its own (mirrors `witnessRule.js`'s shape exactly):

```js
const REFRESH_COOLDOWN_SECONDS = 60;

function shouldSkipRefresh(lastBilledRefreshAt, nowSeconds) {
  if (typeof lastBilledRefreshAt !== "number" || !Number.isFinite(lastBilledRefreshAt)) {
    return false;
  }
  return (nowSeconds - lastBilledRefreshAt) < REFRESH_COOLDOWN_SECONDS;
}
```

**Why 60 seconds, chosen independently (see §1's correction).** Long enough that a
legitimate single foreground session — one claim tap on one obligation — never issues a
second billed call inside it (the device's own per-foreground gate already prevents a second
tap on the *same* record from re-billing; this backstops calls the device gate cannot see at
all, i.e. calls made outside the app). Short enough that a member who waits a minute and taps
"check again" never notices it: the read-only sync/match runs every time regardless (§1,
§4) — the wait is invisible unless the member is specifically re-hitting the raw endpoint on
a stopwatch. **One constant.** A different founder ruling is a one-number change in
`refreshCooldown.js`; it has no Swift twin because no Swift code calls `transactionsRefresh`
or would need to reason about billing (§5).

Wiring, `index.js:290-325` (the whole `if (refresh) { ... }` block):

```js
let refreshUnsupported = false;
if (refresh) {
  const nowSeconds = Math.floor(Date.now() / 1000);
  if (!shouldSkipRefresh(item.lastBilledRefreshAt, nowSeconds)) {
    try {
      await plaidClient.transactionsRefresh({ access_token: item.accessToken });
    } catch (err) {
      if (err?.response?.data?.error_code === "PRODUCTS_NOT_SUPPORTED") {
        refreshUnsupported = true;
        capability = "refreshUnsupported";
      } else {
        console.warn("[witnessCheck] refresh failed (continuing to sync):", err.message);
      }
    }
    // Stamped whether the call succeeded or failed — a failing/rate-limited
    // refresh must not become a reason to retry it every call either.
    await itemDoc.ref.update({ lastBilledRefreshAt: nowSeconds });
  }
}
```

Nothing downstream of this block changes: `syncCandidates` (`index.js:328-329`, pre-patch
line numbers) runs unconditionally whether the refresh happened, was skipped, or failed, and
every obligation in the request is still matched against whatever `/transactions/sync`
already has cached.

## 4. The member-visible effect of being inside the cooldown

**None, beyond slightly staler data.** Stated precisely, from the code, not from intent:

- The call still succeeds. `outcome` (`match`/`noMatch`/`notConsented`/`updated`/`withdrawn`)
  is computed exactly as before from `syncCandidates` + `firstMatch`/`reconcile`
  (`index.js:328-405`, unchanged) — none of that path reads `lastBilledRefreshAt` or is
  gated by the cooldown.
- `capability` is computed exactly as before, **except** that `refreshUnsupported` cannot be
  freshly discovered from a skipped call — see the one real interaction this proposal found,
  below.
- The response shape is unchanged: `refreshUnsupported`, `capability`, `results` all still
  populate.
- A member is **never refused a witness check** for being inside the cooldown. The only
  difference is that `/transactions/sync` is working from whatever Plaid already has cached
  from the last refresh (or from Plaid's own periodic sync, independent of `transactionsRefresh`)
  rather than a freshly forced pull — i.e., "slightly staler data," exactly as specified.

**One real interaction, found and handled, not hidden.** If a member's transfer posts and
Plaid's own background sync has not yet surfaced it, and the member is inside the cooldown
from an unrelated earlier tap, that particular check will not force the freshest possible
look — a `noMatch` where an uncooled call might have found a `match` a few seconds sooner.
This is the same "staler data" cost stated above, not a different one; it resolves itself the
next time the member checks (checks are free to retry) or on the next `runWitnessMaintenance`
foreground sweep.

**A pre-existing pin needed a documented amendment because of this**, not a behavior anyone
is smuggling in: `witnessCheck.test.js`'s "every response carries the capability the client
must not infer" test made two calls back-to-back inside the same synchronous test — which is
now inside the cooldown by construction, so the second call's forced `PRODUCTS_NOT_SUPPORTED`
rejection is never exercised. The pin is amended (dated, in place) to advance the mock clock
past the cooldown between its two calls, per the house convention for a moved pin. Its intent
— that the response always carries a capability the client must not infer — is unchanged.

## 5. Why there is no Swift twin

`transactionsRefresh` is never called from `Tithe/`. It is a server-only Plaid endpoint; the
device throttle in `SettlementService.swift` gates the shipped UI's *decision to ask the
callable to refresh* (the `refresh: !alreadyPending` argument, `SettlementService.swift:204`),
not a call the device itself makes to Plaid. `refreshCooldown.js` has no Swift-side
counterpart to keep in parity, unlike `witnessRule.js`/`WitnessRule.swift`. **No Swift file
is touched by this patch** (`git diff --stat` against the lane head, verified).

## 6. App Check — not implemented here, one paragraph on the cost

FD-127(4) also names App Check as part of the fix; it is **not implemented in this proposal**
by instruction, and is recommended for **after launch**, not before. Enabling Firebase App
Check for this project means: on iOS, adding the App Attest (or DeviceCheck, for older
targets) provider via `FirebaseAppCheck` in `TitheApp.swift`'s Firebase configuration,
registering the app's attestation key material in the Firebase console, and — the part with
real schedule risk — a **staged rollout** (`unenforced` → `enforced` per callable) because an
enforcement flip with a client not yet shipping valid attestation tokens hard-fails every
call for every member on an old build, including `witnessCheck`, `exchangePublicToken`, and
every other callable in `index.js`; that staging needs its own monitoring window and cannot
safely happen in the days before a submission freeze. On the backend, each `onCall` handler
needs `enforceAppCheck: true` (or a Console-level policy) added deliberately, one function at
a time, and TestFlight/simulator builds need debug tokens provisioned so QA does not go dark
the moment enforcement turns on. None of that is money-path logic — it is an availability
change with a real footgun (the reviewer's App Store build itself must carry a valid
attestation token from day one, and the Guideline 2.1 rejection risk this launch is already
carrying, per FD-128(d), makes an untested new hard-fail path on every callable the wrong
thing to introduce this close to submission). **Recommendation: defer App Check to
post-launch**, land the cooldown now as the immediate, low-risk mitigation for the specific
bill risk FD-127(4) names.

## 7. Tests, counts, mutants

### Pure decision — `refreshCooldown.test.js` (mirrors `witnessRule.test.js`'s convention)

7 tests: the constant itself (documents the §1 correction inline), no-prior-stamp,
non-numeric/non-finite input (fails open), inside the cooldown, exactly at the boundary, well
past it, and a clock-skew case (a future-dated stamp does not wedge the cooldown open forever).

### Wiring — new `describe` block in `witnessCheck.test.js`

5 tests: first call bills and stamps; a second `refresh:true` call inside the cooldown skips
the billed call but **still matches** (the property from §4, stated as a pin); once the
cooldown has elapsed the next call bills again; `refresh:false` (the free auto-check) neither
reads nor spends the cooldown; the client cannot pre-seed or clear its own cooldown by
passing `lastBilledRefreshAt` in the request body.

### Red, then green

First red (before `refreshCooldown.js` existed): module-not-found, both new test files.
After the pure module and wiring landed:

```
Test Suites: 11 passed, 11 total
Tests:       142 passed, 142 total
```

130 → 142: **12 new** (7 pure + 5 wiring). One existing pin amended in place (§4), not deleted
— the amendment is dated and states exactly what it steps around.

### Named mutant, killed by hand

| Mutant | Result |
|---|---|
| `if (!shouldSkipRefresh(...))` → `if (true)` (call `transactionsRefresh` unconditionally, ignoring the cooldown) | **1 failed** — "a second refresh:true call inside the cooldown skips the BILLED call" (`transactionsRefresh` called twice instead of once). |

Restored by editor after the run; full suite re-run green at 142 (then 153 once Proposal B's
own module was added on top — see that proposal's own count).

## 8. What is NOT covered

- **App Check** (§6) — deliberately out of scope, recommended post-launch.
- **A concurrent-call race on the stamp itself.** Two `witnessCheck` calls for the same item
  arriving close enough together could both read `lastBilledRefreshAt` as expired before
  either writes the new stamp, and both bill. The stamp write is a plain `update`, not a
  transaction — the smallest fix (§3) does not add one. This bounds *sustained* looping to
  roughly one billed call per 60 seconds; it does not make two calls a few milliseconds apart
  perfectly atomic. Worth naming, not worth a transaction for a cost-control backstop.
- **Plaid's own rate limits on `transactionsRefresh`** are not modeled here; this cooldown is
  Tithe's own, independent of whatever Plaid itself enforces.
- **The `capability: refreshUnsupported` staleness** noted in §4 — a member whose item
  becomes refresh-unsupported *during* an active cooldown window will not see that reflected
  until the cooldown next elapses. Rare (it requires the Item's product support to change
  between two calls a minute apart) and self-correcting on the next check.

## 9. What only a deploy can prove

- That a real Plaid billing dashboard shows the call rate actually drop for an account being
  hit in a loop — this session touched no Plaid sandbox or production credentials and made no
  live Plaid call.
- That the Firestore write to `lastBilledRefreshAt` behaves under real concurrent-request
  timing in production (the fake Firestore in `__tests__/mocks/firebase-admin.js` does not
  model network latency between the read and the write).
- That `PRODUCTS_NOT_SUPPORTED` handling is unaffected in practice for the population that
  actually hits that Plaid error code today (fewer members than the happy path; not exercised
  live in this session).

## 10. Conversion steps (the founder's, not the agent's)

1. **Read** this document and rule on `REFRESH_COOLDOWN_SECONDS` (§3) — 60 is the
   recommendation; there is no existing device value to match against (§1).
2. **Apply** on a branch cut from the lane head:
   ```
   git checkout -b <branch> redesign-2026-09
   git apply .planning/proposals/2026-09-20-witness-refresh-cooldown.patch
   ```
   `git apply --check` has been run against a plain extraction of the lane head and passes
   (§6 of the header table; the method is documented because this patch was produced from a
   worktree already ahead of the lane — see the companion report for the exact commands run).
3. **Backend tests:**
   ```
   cd backend/functions && npm ci && npx jest
   ```
   Expect `142 passed` if this proposal is applied alone; `153 passed` if the companion
   FD-127(7) proposal is applied first or alongside (their patches stack cleanly — verified).
4. **Digest re-pin: none required.** No Swift file is touched.
5. **Commit** with a message that says the founder ruled, quoting the grant. This agent wrote
   no approval language and none appears in the branch.
6. **DEPLOY is the founder's step.** `--only functions:witnessCheck` would carry this alone.

**One-line grant the founder would give to convert this:**

> "Convert FD-127(4) with a 60-second cooldown as written."

(Or, to change the number: "Convert FD-127(4) with a N-second cooldown," and the one constant
in `refreshCooldown.js:REFRESH_COOLDOWN_SECONDS` moves.)

---

*Every claim above is labelled. Section 1 is verified-in-code, including the correction to
FD-127(4)'s own framing (no numeric device value exists to mirror). Sections 2-5 and 7 are
verified-in-code and verified-by-test in this session. Section 6 is a cost-and-risk estimate,
not a code claim, and is labelled as such. Nothing is applied. Nothing is deployed.*
