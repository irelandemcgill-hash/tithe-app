# Money-Path Fix Proposals — 2026-07-20

Source: `.planning/WEEKLY-AUDIT-2026-07-20.md` (silent-failures dimension, all CONFIRMED against code by the audit's verification pass). Per ENGINEERING-METHOD.md, money-path logic is never changed autonomously. Each item below awaits an explicit per-item founder approval; check the box (or reply approving items by number) and the fix is applied and verified in a follow-up session. A blanket grant does not convert these.

Status: **6 of 6 approved — founder, 2026-07-20 ("approve all"). Recorded as Decision #23 in DECISIONS-2026-07-07.md. Applied and verified (506/0/4) — commit bbe35d9.**

- [x] **1. ConsequenceStore.swift:50 — decode failure can erase the money-obligation ledger.** `loadAll()` maps decode failure to `[]` via `try?`; `append()`/`update()` write that back, so one transient decode failure lets the next append overwrite the entire ledger and `outstandingTotal()` reads 0. Proposed fix: distinguish "no data" from "decode failed", log loudly, refuse to write over a store that failed to decode.

- [x] **2. KeychainService.swift:55 (also 99) — bank-account save failure is invisible.** `SecItemAdd` OSStatus discarded after the preceding delete already ran; a failed add leaves no linked bank account persisted, with zero logging and a Void return. Proposed fix: capture status, log on `!= errSecSuccess`, return Bool or throw.

- [x] **3. LinkedAccountStore.swift:65 — migration can destroy the only copy of the linked account.** Migration saves via the unverified KeychainService.save then immediately deletes the legacy copy (lines 66/74/83); a silent save failure destroys the only copy. Proposed fix: clear legacy storage only after the new keyed entry reads back successfully. (Depends on item 2's save surface.)

- [x] **4. BankConnectionService.swift:276 — failed Plaid token exchange looks like success.** `exchangePublicToken()` catches backend failure, logs, and returns Void with no state change; the user believes the bank is linked but no access token exists, and every future debit fails much later as `needsRelink`. Proposed fix: set a published error/relink state (mirroring `linkState = .error` at line 245) so Screen9B can surface a retry.

- [x] **5. SubscriptionService.swift:289 — Restore Purchases can dead-end silently.** `restore()` swallows `AppStore.sync()` failure with `try?`; the App-Store-required Restore button becomes a silent dead-end tap. Proposed fix: catch and set the existing published `purchaseError` so the paywall shows a retry.

- [x] **6. DonationService.swift:176 (also 181) — donation record / charity selection dropped without a trace.** `saveLastDonation()`/`saveSelectedCharity()` silently return on encode failure; a completed donation record or the charity selection the settle flow requires is dropped. Proposed fix: log both failures at minimum.

---

All six are error-visibility and write-protection changes; none alter transfer, settlement, or purchase logic, and none execute or simulate money movement. They are proposed together because items 1-4 share one failure family (silent persistence loss on the rail) and 5-6 are one-line visibility fixes.
