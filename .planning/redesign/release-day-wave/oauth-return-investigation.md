# OAuth bank return on the redesign link route — traced

**W-4, whole-plan review 2026-09-19. Investigation only; no code changed by this document.**
Traced against `HEAD` of `fix/release-day-wave` (base `b739ad6`). Every step cites `file:line`.
Claims are labelled *verified-in-code*, *verified-by-query*, or *not-yet-checked*.

---

## Verdict, in three lines

1. **BROKEN, and not where the reviewer thought.** The OAuth return host
   **`app.takeyourtithe.com` does not exist in DNS** (NXDOMAIN at 8.8.8.8 and 1.1.1.1,
   2026-09-19), so the universal link the whole return path depends on cannot be
   claimed by the app and cannot be served.
2. **The reviewer's specific concern is NOT borne out.** `abandonPresentation()`
   (`LinkAccountsLiveBridge.swift:125-131`) fires from `.onDisappear` on the flow
   (`RedesignLinkFlow.swift:159`), which a sheet presentation and a backgrounding do not
   trigger. It cannot clear the continuation during a round trip the app survives.
3. **The in-app wiring is otherwise correct and complete**, with one real gap: if iOS
   terminates Tithe during the OAuth hop, the return resolves nothing — but the flow does
   **not** sit on `checking` forever; it comes back on `checking` with a live pill and the
   member starts Link again.

**The smallest fix is not code.** It is a DNS record and a hosted
`apple-app-site-association` on `app.takeyourtithe.com`, which routes to the `tithe-website`
agent (`CLAUDE.md`, "Apex-only constraint"). No app file needs to change for the primary
defect, and no digest-pinned file is touched by any option below.

---

## 1. The route a real member takes in a Release build

**The redesign link route IS the live route in Release on this branch** — *verified-in-code*.
`RedesignOnboardingContainerView.swift:132-161`: the `#if DEBUG` branch renders
`RedesignLinkFlow` over `SeededLinkAccountsBridge` only when `-titheSeedLink` is passed;
both the DEBUG `else` and the `#else` (Release) arm reach `liveLinkAccountsFlow`
(`:279-298`), which builds `RedesignLinkFlow(bridge:liveBridge:)` over the real
`LinkAccountsLiveBridge`. The shipped `Screen9B_LinkAccounts` is **not** what a Release
member meets here any more.

| # | Step | Where |
|---|---|---|
| 1 | Member taps Continue on `linkChecking` | `RedesignLinkFlow.swift:93-100` → `RedesignLinkFlowModel.linkSource()` |
| 2 | Bridge sets purpose, fetches a link token | `LinkAccountsLiveBridge.swift:83-93` → `BankConnectionService.fetchLinkToken()` (`:105-114`) → `liveFetchLinkToken()` (`:252-269`), the `createLinkToken` callable |
| 3 | Backend builds the request; `redirect_uri` is attached only if the deployed env has it | `backend/functions/index.js:128-148` → `linkTokenRequest.js:48-49` (`if (env.PLAID_REDIRECT_URI)`) |
| 4 | Bridge suspends on a continuation and publishes the token | `LinkAccountsLiveBridge.swift:164-177` (`presentPlaidLink`) |
| 5 | The flow's sheet presents `PlaidLinkView` | `RedesignLinkFlow.swift:134-160` (`LinkAccountsPlaidSheetModifier`) |
| 6 | `Plaid.create` succeeds; the handler is stored for the return trip | `PlaidLinkView.swift:48-56`, `bankService.activeHandler = handler` at `:52` |
| 7 | Member picks Chase / Bank of America / Capital One; Plaid hands off to the bank | LinkKit, out of repo |
| 8 | Bank redirects to `https://app.takeyourtithe.com/oauth?oauth_state_id=…` | `PlaidConfiguration.swift:23` names this URI; **see §3 — that constant has zero callers in the app**; the live value is the backend's `PLAID_REDIRECT_URI` |
| 9 | iOS delivers the universal link to the app | `TitheApp.swift:1156-1159` `.onContinueUserActivity(NSUserActivityTypeBrowsingWeb)`, on the `WindowGroup`'s top-level `Group` (`:1019-1036`), so it is mounted whenever the app runs, onboarding included |
| 10 | The path is recognised and forwarded | `TitheApp.swift:425-431` `handleUniversalLink`, `components[1] == "oauth"` → `bankService.continueFromOAuth(url:)` |
| 11 | The live handler resumes | `BankConnectionService.swift:162-168`, `handler.resumeAfterTermination(from: url)` |
| 12 | Plaid calls `onSuccess`; the sheet forwards it | `RedesignLinkFlow.swift:149-156` → `LinkAccountsLiveBridge.resolvePresentation(_:)` (`:192-196`) resumes the step-4 continuation |
| 13 | The public token is exchanged and the step advances | `LinkAccountsHandoff.linkSource` (`LinkAccountsHandoff.swift:47-53`) → `RedesignLinkFlowModel.linkSource()` sets `.consent` |

Steps 1–7 and 9–13 are *verified-in-code*. Step 8 is the break.

---

## 2. Step 8 is broken: the host does not exist

*Verified-by-query, 2026-09-19, from this machine:*

```
dig @8.8.8.8 app.takeyourtithe.com   ->  status: NXDOMAIN, ANSWER: 0
dig @1.1.1.1 app.takeyourtithe.com   ->  no record
dig @8.8.8.8 takeyourtithe.com NS    ->  dns1..dns4.p08.nsone.net  (NS1, authoritative)
dig +short takeyourtithe.com         ->  198.202.211.1  (the apex DOES resolve)
```

The apex resolves; the `app` subdomain does not exist at the authoritative nameservers.

Two consequences, both independent of anything in the app:

- **The universal link is never claimed.** `Tithe.entitlements` declares
  `applinks:app.takeyourtithe.com` (*verified-in-code*). iOS resolves an `applinks:` domain
  through Apple's CDN, which fetches
  `https://app.takeyourtithe.com/.well-known/apple-app-site-association` from the domain
  itself. With NXDOMAIN there is nothing to fetch, the association is never established,
  and the redirect opens in Safari instead of returning to Tithe. Step 9 never happens, so
  steps 10–13 never happen.
- **The redirect may not even be accepted upstream.** Plaid requires the `redirect_uri` on
  the link token to be registered in the Plaid Dashboard, and requires it to be a reachable
  HTTPS universal link. *Not-yet-checked:* whether the Dashboard has it registered, and
  whether the deployed function's `PLAID_REDIRECT_URI` is set at all — the repo only carries
  `backend/functions/.env.example:10`, which is not the deployed value. If it is unset,
  `linkTokenRequest.js:48-49` omits `redirect_uri` entirely and OAuth institutions fail
  inside Link rather than on the return. *(Citation refreshed at the wave re-review: `redesign-2026-09` moved after `8d864fc` — the
  guard and its assignment now sit at `:48-49` for the link token and `:82-83` for the relink
  token. This branch's base `b739ad6` has the same two lines at `:39-42`; the code is
  unchanged, only its position.)*

**This is not a redesign-route defect.** The shipped `Screen9B_LinkAccounts` uses the same
host, the same entitlement, the same `continueFromOAuth`, and the same in-memory
`activeHandler` (`Screen9B_LinkAccounts.swift:95-114`), so it is broken identically. Nothing
about the Release flip caused it or would fix it.

---

## 3. What the code does right, and the one gap that is real

**The reviewer's concern does not reproduce.** `abandonPresentation()`
(`LinkAccountsLiveBridge.swift:124-131`) resumes the pending continuation as `.exited`,
calls `handleExit()`, clears `pendingLinkToken` and bumps `generation`. Its only caller is
`.onDisappear` on the flow (`RedesignLinkFlow.swift:159`). `onDisappear` fires when the view
leaves the hierarchy. Presenting a sheet over the flow does not remove the flow; sending the
app to the background does not fire `onDisappear`; and nothing in the OAuth hop changes
`state.currentScreen`. So during a round trip the app survives, the continuation is intact
and `activeHandler` is intact. *Verified-in-code* (by enumerating the single call site);
*not-yet-checked on hardware*, because reaching it needs a real OAuth bank.

**`resumeAfterTermination(from:)` is the correct and only call.** LinkKit 5.6.1's `Handler`
protocol declares exactly four members and `resumeAfterTermination(from redirectUri: URL)`
is the only redirect entry point — there is no `continue(from:)`
(`…/LinkKit.xcframework/ios-arm64/…/arm64-apple-ios.swiftinterface:644-649`, read directly;
version pinned at `Package.resolved`, 5.6.1). *Verified-in-code.*

**The real gap: a terminated app loses the session.** `activeHandler` is a plain in-memory
property (`BankConnectionService.swift:75`) and `currentLinkToken` is derived from the
in-memory `linkState` (`:78-81`); neither is persisted. If iOS terminates Tithe while the
member is at the bank:

- `continueFromOAuth` finds no handler, logs *"Plaid OAuth redirect received but no active
  handler — ignoring"* and returns (`BankConnectionService.swift:163-166`).
- The suspended continuation died with the process, so nothing is left hanging.
- On relaunch, `OnboardingState` restores `.linkAccounts` and
  `RedesignLinkFlowModel.initialStep(sourceLinked:destinationLinked:)`
  (`RedesignLinkFlowModel.swift:180-184`, the shipped restore-from-facts rule) recomputes the step
  from what is actually linked — nothing is, so the member lands on `checking` with the pill
  enabled.

So **the flow does not sit on `checking` forever**; it restarts the step. The cost is a
wasted OAuth trip and no explanation. Plaid's documented remedy is to persist the link token,
recreate the handler on relaunch, and call `resumeAfterTermination` — Tithe does none of
that, on either route.

---

## 4. Smallest fixes, in the order they matter

**(a) The host — required, and not app work.** Create `app.takeyourtithe.com` and serve
`/.well-known/apple-app-site-association` (content-type `application/json`, no redirect, no
extension) listing the app's `TEAMID.com.takeyourtithe.tithe` with paths `/oauth`,
`/invite/*`. Routes to the **`tithe-website`** agent per `CLAUDE.md`. Files touched in this
repo: **none.** Until this is done, no OAuth bank can complete a link on any route.

**(b) Confirm the upstream config — founder, not agent.** Plaid Dashboard has
`https://app.takeyourtithe.com/oauth` registered as an allowed redirect URI, and the deployed
function's `PLAID_REDIRECT_URI` is set to it. Neither is readable from the repo.

**(c) Survive termination — app work, and a founder proposal.** Persist the link token
beside the purpose when the sheet is presented, and on a cold launch that receives the OAuth
universal link, recreate the handler with that token and call `resumeAfterTermination`. This
touches **`BankConnectionService.swift`, which is digest-pinned**
(`MoneyPathDigestPinTests.pinned`, added 2026-09-18 on the founder's word), so it is a
proposal, outlined here and **not implemented**:

- `BankConnectionService`: persist `currentLinkToken` + `linkingPurpose` to `UserDefaults`
  when `linkState` becomes `.ready`, clear on success/exit; in `continueFromOAuth`, when
  `activeHandler` is nil and a stored token exists, rebuild the handler and resume.
- `PlaidLinkView` / the bridge would need a way to be re-presented on that relaunch.
- Not worth doing before (a) and (b), which gate it entirely.

**(d) Optional, cheap, and already half-built.** The bridge now publishes `failureLine`
(this branch's W-2 commit). A dead OAuth return currently says nothing at all. Mapping the
"no active handler" case to `CopyBank.LinkFailure.exchangeFailed` would put a line on the
step instead of silence. Not done here: it needs a signal from `BankConnectionService`
(digest-pinned) to the bridge, so it is founder-gated too.

---

## 5. What the founder would SEE on the 2026-09-24 walk

**As things stand (host missing), on a Release build with a real Chase/BoA/Capital One
account:**

- `linkChecking` → Continue → the Plaid sheet opens and the institution list loads, because
  `createLinkToken` succeeds (step 2 does not depend on the redirect host).
- Picking an OAuth bank: **one of two endings, depending on the deployed
  `PLAID_REDIRECT_URI`.** If it is set, Plaid opens the bank and the redirect lands in
  **Safari on a page that does not exist** — Tithe never comes forward, and going back to
  Tithe by hand shows the Plaid sheet still open and waiting. If it is unset, Plaid refuses
  the OAuth institution inside its own sheet before any hand-off.
- Either way the member never reaches `linkConsent`, and — before this branch's W-2 commit —
  Tithe said nothing at all about it. With W-2, backing out of the sheet now leaves the step
  with the shipped line rather than in silence.
- A **non-OAuth** institution (a sandbox/test bank, or one that takes credentials directly)
  completes normally and the walk proceeds. So a walk driven on the Plaid sandbox can look
  entirely healthy and prove nothing about this.

**Once the host is live and the Dashboard is right, app not otherwise changed:** the round
trip works whenever iOS does not terminate Tithe, which is the usual case for a short OAuth
hop. A termination mid-hop puts the member back on `linkChecking` to start over.

---

*Written 2026-09-19 by the release-day fix wave (W-4). No file under `Tithe/` or `backend/`
was changed by this investigation.*
