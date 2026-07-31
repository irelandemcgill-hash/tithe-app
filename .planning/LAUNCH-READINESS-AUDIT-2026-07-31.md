# Launch-readiness code audit

**2026-07-31.** Run as if submitting tomorrow. Branch `ui-ux-audit-polish`, 545 iOS + 62 backend tests green. Scope: money path, shield enforcement, strikes/revocation, paywall gating, ledger truthfulness, migration safety.

Verdict: **no defect here should stop the Aug 1 submission.** One P0 is member-facing and false; the rest are fragilities worth knowing before they bite. The largest single risk is not in the code at all — see §0.

---

## §0 · The repository is the biggest launch risk

`origin/main` last moved **2026-06-01**. The branch is **352 commits ahead, 0 behind** — a clean fast-forward that has never been merged.

Two months of product, including everything that ships, exists on one feature branch. Anyone cloning the repo and taking the default branch gets a June build. There is no conflict risk in merging; there is real risk in not.

**Do this before submitting.** It is ten minutes and removes a single point of failure.

---

## P0 · The break flow tells members money is moving when nothing moves

Unchanged from the 2026-07-30 audit. Still open, still the one thing I would not ship.

| Where | Says |
|---|---|
| `ExitConfirmView.swift:49` | "Settles to your linked account in **1 to 3 business days**." |
| `ExitConfirmView.swift:53` | "Your tithe is **on its way**." |
| `ConsequenceConfirmationView.swift:140` | "the transfer is **in motion**." |
| `TitheDesignSystem.swift:265` | "$10 **moves** to your savings." |
| `Screen9B_LinkAccounts` | "Choose where your **money redirects**." |

Under self-transfer the member moves their own money and Tithe initiates nothing. Nothing settles, nothing is in motion, no transfer exists. Same false-claim class already corrected on the website; the app was never updated.

Savings is kill-switched dark at launch, so **no member hits this on Aug 10** — which is why it is not a submission blocker. It becomes one the day savings activates.

**Gate:** founder + counsel. These are money claims.

---

## P1 · A session can continue with shields silently down

`SessionService.swift:513`

```
if !shieldService.reapplyShields() {
    TitheLog.session.error("... session resuming WITHOUT app blocking")
}
```

The failure is logged and the session **continues anyway**. `ShieldEnforcementService.reapplyShields()` returns false when `blockedAppsData` is missing from the App Group or fails to decode (`:95`, `:103`).

So after a "Stay focused" from the exit gate, a member can be in a session that:
- still runs its timer,
- still holds them to a consequence if they break it,
- but **no longer blocks any app**.

They are exposed to the stake with none of the protection they are paying for. That is the wrong side to fail on.

**Fix options:** surface it (a visible "protection interrupted" state), or refuse to resume and end the session cleanly without a consequence. Either beats a silent log line. Not a submission blocker — it needs a decode failure to trigger — but it is the highest-severity *behavioural* defect found.

---

## P1 · The paid model rests entirely on one screen having no exit

The runtime gate is `TitheApp.swift:346`:

```
trialExpired && !isSubscribed && phase == .idle  →  PaywallView
```

`trialExpired` requires `trialStartDate`, and that key is written **only on a successful trial purchase** (`SubscriptionService.swift:237-245`). Therefore:

> A member who never purchases never sets `trialStartDate` → `trialWindowElapsed` is false → `trialExpired` is false → **Gate 3 never fires** → full app access, indefinitely, free.

This is deliberate — the comment at `:352` says brand-new users "must NOT be paywalled," because onboarding is meant to catch them. And it holds: `Screen13_Paywall` advances only via `advancePastPaywall()`, reachable solely from a completed purchase or a successful restore. There is no skip in Release. **Verified sound today.**

The fragility is that there is **no second line of defence**. Add a "maybe later" to Screen 13 — an entirely reasonable-looking growth experiment — and you ship permanent free access with nothing downstream to catch it.

Worth noting: the DEBUG bypass at `Screen13_Paywall.swift:81` creates exactly this hole in debug builds. Correct for local work, but it means the gate that protects all revenue is **not exercised in the build you run daily**.

**Suggested hardening (post-submission):** make the runtime gate `!isSubscribed && !isInTrial && onboardingComplete` rather than depending on `trialExpired`. That fails closed regardless of what onboarding does.

---

## P2 · The revocation disclosure is harsher than the code

`FocusAuthorizationService.swift:126-140`

The mechanic: revoking Family Controls authorization **while a session is active** increments a strike. Three strikes sets `isMembershipRevoked`. Strikes reset at every session start (`resetStrikes()` — called from `TitheApp:671` and `SessionSetupView:177`), so reaching three requires revoking authorization three times *within a single session*. That is a narrow, deliberate anti-evasion trap, and it is well built.

Recovery is complete: `requestAuthorization()` clears `isMembershipRevoked` (`:156`). The member re-grants and is restored.

**The mismatch:** the code performs a recoverable authorization block. Legal L3 discloses a **"3-strike subscription termination."** Nothing in the code terminates a subscription. The published disclosure is *harsher than reality* — the safer direction, but still inaccurate, and it describes a punishment the product does not administer.

**Gate:** counsel, alongside the other open legal items.

---

## P2 · `.owed` copy is wrong for the charity path

`ConsequenceConfirmationView.swift:149` now reads *"the transfer did not execute. it's in your ledger."*

`ConsequenceService` dispatches `.cause` to Every.org. A donation is not a transfer. A member who abandons the Every.org flow sees language describing a bank mechanic that was never involved.

This came in with the "consequence" word-removal sweep — a good change that overshot on one string. Cheap fix, no gate.

---

## Verified sound — no action needed

**Session priority lock.** `canStartSession()` (`SessionService:165`) funnels every entry point — dashboard, presets, watch, scheduled, calendar — through one phase guard, so only one controller ever owns `ManagedSettingsStore`. Clean.

**Shield teardown.** `clearShields()` is called on every terminal path found (`:355`, `:411`, `:642`, `:750`, `:793`), covering natural completion, auto-complete, early exit, and fitness branches. No leak path identified.

**Strike scoping.** Strikes increment only when `sessionIsActive` is true (`:118-121`), so ordinary permission changes outside a session cost nothing.

**Consequence idempotency.** Duplicate-trigger guard prevents one broken session recording two consequences. The donation flow auto-records `.owed` after a five-minute timeout rather than losing the debt if the member never returns from Safari.

**Migration plan.** All four stages V1→V4 are `MigrationStage.lightweight`. No custom migrations, so no bespoke transform can corrupt a store. Combined with the recovery ladder shipped today (`382cf99`), the store path is in the best shape it has been.

**Kill switch fails closed.** `savingsEnabled` requires an explicit `true`; absent or malformed config means money stops.

---

## Order of work

| # | Item | Gate | Before Aug 1? |
|---|---|---|---|
| 1 | **Merge to main** | none | **yes** |
| 2 | `.owed` charity wording (P2) | none | yes, trivial |
| 3 | Break-flow money copy (P0) | founder + counsel | before savings activates, not before submission |
| 4 | Shield-resume failure behaviour (P1) | founder | next build |
| 5 | Paywall gate hardening (P1) | founder | post-submission |
| 6 | Revocation disclosure vs code (P2) | counsel | with the other legal items |

**Nothing in 3-6 blocks the Aug 1 submission.** Savings being dark is what keeps the P0 off members.
