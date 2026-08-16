# Delete Account — make the promise true

**Status:** design, founder-approved 2026-08-13
**Founder ruling:** **nothing survives account deletion.** *"That is the most legally compliant method and protects user info which is always priority."*
**Closes:** task #42

---

## The promise, and what actually happens

`SettingsView.swift:445`, shown at the moment a member confirms:

> "This will permanently delete your account, bank connections, session history, and all associated data. This cannot be undone."

**Session history is named verbatim, and session history survives.** So do saved presets, the member's typed savings-destination label, their fitness configuration, their declared intents from onboarding, shield attempt counts, ledger totals, and roughly forty other keys.

This is a specific false statement, shown at the exact moment a person is exercising a deletion right. It is also an App Review gate: the pre-ship checklist requires *"Account deletion removes all member data — run it on a real account and verify."*

## Why it is false — the actual defect

The live path is `SettingsView.swift:435-436`:

```swift
try await authService.deleteAccount()
onboardingState.reset()
```

`OnboardingState.reset()` clears roughly **15 of 68** App Group keys, by hand-written enumeration. Its own comment states the problem:

> *"Anything member-typed that is not listed here survives deletion."*

Everything the lanes added today **is** covered — the saved audit, the intention, the occurrence record — because each lane remembered to add a line. That is precisely the failure mode: correctness that depends on every future author remembering.

**Two structural reasons an enumeration can never be right here:**

1. **It drifts.** A hand-maintained list of 68 entries has already drifted, repeatedly, across this project's history.
2. **It cannot express dynamic keys.** `AppGroup.Keys.schedulePrefix = "tithe.schedule."` — schedule keys are *constructed at runtime* from schedule IDs. No static list can ever name them, so a member's schedules survive deletion by construction.

`OnboardingStore.clear()` also exists and clears ten keys, but it has **zero production callers** — every call site is a test. A pin on it proves nothing about deletion.

## The design: invert the default

**Purge by prefix, read from the live suite, not from any list.**

One function removes every key in the App Group suite carrying the `tithe.` prefix, enumerated from the suite's own current contents at call time.

Consequences, all of them the point:

- A key nobody remembered is deleted anyway.
- A key added next year is deleted by default; **keeping** it would require a deliberate, visible exception.
- Dynamic `tithe.schedule.<id>` keys are covered without being nameable.
- The keep-list is **empty**, by founder ruling. Nothing survives.

**Non-`tithe.` keys are left alone.** `UserDefaults.dictionaryRepresentation()` includes inherited global-domain values (system locale, keyboard preferences, and so on); deleting those would reach outside the app's own data. The prefix bound is what keeps the purge to Tithe's own footprint.

## The completeness pin

The test that keeps this true is **not** "assert these 68 keys are gone" — that list drifts exactly as the code did.

> Seed the suite with several real keys **plus one invented key that appears nowhere in the codebase** — `tithe.some.future.feature`. Purge. Assert **zero** `tithe.`-prefixed keys remain.

If the implementation ever regresses to enumeration, the invented key survives and the test fails by name. That single test *is* the design, enforced rather than described.

A second pin asserts a **non-`tithe.` key is untouched**, so the sweep cannot widen into the global domain.

## The hazard: `reset()` writes as it resets

`OnboardingState`'s properties carry `didSet` observers that **write back to the store**. `reset()` assigns `titheAmount`, `stepsBenchmark`, `caloriesBenchmark`, `activeMinutesBenchmark`, `destinationType`, `linkedAccount`, `selectedCharity`, `isOnboardingComplete` — and several of those assignments *write a key as a side effect*.

**So the purge must run last**, after every assignment has settled. A purge placed first would be partially undone by the resets that follow it, and the result would look correct in review.

This ordering is **pinned, not commented**: the completeness test runs `reset()` end-to-end and asserts zero `tithe.` keys survive. If any `didSet` re-writes after the purge, that test fails.

## Scope boundary

**In scope:** App Group `UserDefaults`.

**Already handled by `AuthService.deleteAccount()`, which runs first** — verified by reading it, not assumed:

| What | How |
|---|---|
| Plaid items, Firestore data, Auth account | server `deleteAccount` callable |
| SwiftData profiles | fetch + `context.delete` + save |
| Keychain | `KeychainService.clear()` |
| Imagery cache | `ImageryService.clearCacheDirectory()` |

**Not applicable:** `AppGroup.containerURL` exists but is documented as *"for future file storage use"* and has **no callers** — nothing writes files into the shared container today. Verified. If that changes, file purging joins this design.

**The dialog copy does not change.** "Session history, and all associated data" becomes true. Fix the code to match the promise, not the promise to match the code.

## What this deliberately does not do

- **No keep-list.** Founder ruling. Subscription and trial state go with everything else; Apple holds the authoritative subscription record and the app re-derives from StoreKit. The trial-farming exposure this creates is pre-existing — the same values are already lost by deleting the app.
- **No remediation for members who already deleted.** Whether anyone needs to be told their data was retained is a counsel question, not an engineering one. Recorded, not decided here.
- **No change to `OnboardingStore.clear()`.** It stays as the test-suite helper it already is. Deletion runs through the live path only, and the pin targets that path.

## Testing strategy

| Pin | Mutant that must kill it |
|---|---|
| The invented key is purged | replace the prefix sweep with an enumeration of `AppGroup.Keys` |
| A non-`tithe.` key survives | drop the prefix filter |
| `reset()` end-to-end leaves zero `tithe.` keys | move the purge above the assignments |
| A dynamic `tithe.schedule.<uuid>` key is purged | as above — enumeration cannot name it |

Every pin mutation-verified, the mutant named before it is applied, reverted by inverse edit.

**Binding hazards, from this repo's own record:** a new test file absent from the target's Sources build phase compiles nothing while reporting success; `git status --porcelain` on an untracked file reports `??` regardless of contents, so a revert check there proves nothing.

## Self-review

**Placeholders:** none.

**Internal consistency:** the empty keep-list follows from the founder ruling; the prefix bound follows from not reaching into the global domain; the purge-last ordering follows from the `didSet` write-back and is pinned by the same test that proves completeness.

**Scope:** one function, one call-site change, one test file. A single implementation plan.

**Ambiguity:** "nothing survives" resolved explicitly to *every `tithe.`-prefixed key in the App Group suite*, not "every key the process can see" — the latter would delete system preferences inherited through the global domain.

**Known limit, stated:** this makes the promise true for App Group defaults and relies on `AuthService.deleteAccount()` for everything else. That function's server call is not verified by this work; if the backend `deleteAccount` callable fails silently, local data is gone while server data remains. Worth its own check — recorded, not solved here.
