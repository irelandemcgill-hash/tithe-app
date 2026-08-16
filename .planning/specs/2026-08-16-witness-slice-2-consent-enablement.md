# The Witness, Slice 2 — consent and enablement: design

**Status:** design, awaiting founder review of the two open calls (§6)
**Parent:** `.planning/specs/2026-08-13-witness-design.md` (Ruling H · attestation option C)
**Clearance:** counsel cleared the full 25-question packet and the Plaid Transactions +
Refresh Transactions scope, 2026-08-16 — `DECISION-2026-08-16-counsel-cleared.md`.
Standing counsel instruction, binding on every choice below: **personal-information
protection at the forefront.**
**Founder grant for this lane:** "yes, kick off the Slice 2 lane" (working session,
2026-08-16, following the clearance report). Deploy remains founder-run.

---

## 1. What this slice is

The witness can only observe an account whose owner said yes. Slice 2 is the yes:

1. The **link token** asks Plaid for Transactions at the 30-day privacy floor.
2. **Existing members** — who linked before Transactions was requested — get a re-link
   path that asks for the same consent on their already-connected account.
3. The **consent moment** in the app says, in the product's own voice, exactly what will
   be read and what will not.
4. The **privacy declarations** (App Store nutrition label + `PrivacyInfo.xcprivacy`)
   stop being undeclared and start matching what the app actually collects.

**This slice reads no transactions.** It only obtains and records permission to.
The pipe that reads is Slice 3; nothing here may call `/transactions/sync` or
`/transactions/refresh`.

---

## 2. What exists today — verified in code, 2026-08-16

| Fact | Evidence |
|---|---|
| `createLinkToken` requests `products: ["auth"]`, `required_if_supported_products: ["identity"]`. No transactions, no `days_requested`. | `backend/functions/index.js:128-135` |
| A re-link path **already exists**: `createRelinkToken` builds an update-mode token (`access_token` set), used when the webhook writes `plaidRelinkReason: "ITEM_LOGIN_REQUIRED"` to the user doc. | `index.js:357-408`, `index.js:1586-1595` |
| The client Link surface is `PlaidLinkView.swift` (SDK wrapper), entered from `Screen9B_LinkAccounts.swift` (onboarding) and `SettingsView.swift` (management), backed by `BankConnectionService.swift` + `LinkedAccountStore.swift`. | file list, `Tithe/Views`, `Tithe/Screens`, `Tithe/Services` |
| `Tithe/PrivacyInfo.xcprivacy` declares Name, Email, UserID — **no financial-information type**, while the app stores linked-account metadata today and will consent to transaction reading. The ASC nutrition label is a named open item. | `plutil -p Tithe/PrivacyInfo.xcprivacy` · `PRE-SHIP-CHECKLIST.md:90` · `SPEC-DELTA-REGISTER-2026-08-11.md:406` |
| A stale comment claims "the live money-movement path is Dwolla me-to-me" — ten days after Dwolla was deleted (`7c93a00`). The comment lies; code wins; fix it in passing. | `index.js:157-160` |
| Backend tests ride jest with every external boundary mocked via `moduleNameMapper`; callables run as `fns.<name>.run({data, auth, rawRequest})`. | `__tests__/disconnectGoogleCalendar.test.js:1-12` |

---

## 3. The two positions this slice takes

### 3.1 Transactions is requested as *required-if-supported*, not required

`transactions` goes in **`required_if_supported_products`**, not `products`.

If it sat in `products`, Link would refuse to connect any institution that cannot
support Transactions — a member whose bank cannot be witnessed would be unable to link
at all. That inverts Ruling C, which already answers this exact case: **where the
witness structurally cannot operate, the member links anyway and lands on the
attestation path, permanently marked.** Required-if-supported produces precisely that
topology: witness where possible, attestation where not, nobody locked out.

`days_requested: 30` rides in the `transactions` options object — the privacy floor
(Production elevates anything lower to 30; the copy must therefore say 30, never less —
parent spec, "What Plaid actually provides").

### 3.2 Consent is recorded as a fact about the Item, mirrored once to the client

Whether Transactions was actually granted is **Plaid's fact, not ours** — institutions
vary, members can decline, grants can lapse. The client therefore never infers consent
from "the member tapped through the flow." The backend records what the Item actually
granted (from the token exchange / item state), and the client mirrors that single
boolean per linked account:

- `LinkedAccount` gains `witnessConsentGranted: Bool` (default `false` for every
  existing stored account — which is true: none of them granted it).
- The value is set **only** from backend-reported item state, never optimistically at
  UI level.

Slices 3–5 gate on this flag: no consent → no sync, no witness match, attestation path.

---

## 4. The consent moment — copy requirements (draft for founder signoff)

Authorities: `TITHE-UI-SPEC-2026-08-11.md` §2.2 (voice law), §2.3 (honest numbers only).
Counsel's standing instruction applies here hardest.

The copy at the Link/re-link moment must say, in Tithe's voice, all four of:

1. **Read-only.** Tithe can see, never touch. It cannot move, hold, or send money.
2. **One account.** Only the linked savings destination — never checking, never cards.
3. **30 days.** The lookback window, stated as 30 (the floor), not "as little as possible."
4. **Match and discard.** Tithe looks for the one transfer that settles an obligation;
   it does not keep, analyze, or share transaction history. *(This promise binds Slice 3's
   implementation — it is written here so the server work inherits it as a requirement.)*

Draft copy ships in the plan as a **proposal**; the founder is the voice authority and
signs it off before it reaches a build.

**Avoid-list, per §2.2/§2.3:** no "bank-level security" boilerplate, no "we value your
privacy," no percentages, no language built around failure.

---

## 5. Scope refusals (inherited + slice-specific)

- **No transaction reading.** No `/transactions/sync`, no `/transactions/refresh`, no
  webhook changes. That is Slice 3, and the seam is deliberate: consent must be
  landable and revertable without any data flowing.
- **No settlement changes.** `SettlementService` and `ConsequenceRecord` untouched (Slice 4).
- **No new member-facing states beyond the consent moment** (Slice 5 owns surfaces).
- **Never initiate, transmit, hold, instruct** — unchanged, forever.
- **No autonomous deploy.** The backend change is staged and tested with the fake
  harness; `firebase deploy` is founder-run and stamped in `DEPLOYED.md`, per the
  money-path hard gate.

---

## 6. Open, deliberately, for founder input

1. **When are existing members asked?** The re-link consent prompt could surface
   (a) at next app open, dismissible; (b) at the next obligation that needs witnessing,
   blocking that obligation's fast path only; or (c) from Settings only, passive.
   Position (b) is the design's default proposal — consent is asked at the moment it
   has a purpose the member can see, which is when the copy is most honest — but this
   is a product judgment, not a technical one.
2. **Copy signoff.** §4's draft lines ship in the plan; none reach a build without the
   founder's yes.

---

## 7. Slice boundary — what "done" means

Slice 2 is done when:

- A **new** member linking an account grants (or their institution refuses)
  Transactions in the same Link session, and the grant lands as
  `witnessConsentGranted` on their `LinkedAccount`.
- An **existing** member has a working re-link path that requests the same consent on
  their connected Item, entered from the founder-chosen prompt (§6.1).
- The **privacy declarations** match reality: `PrivacyInfo.xcprivacy` declares
  financial info; the ASC nutrition-label checklist item has what it needs.
- **Zero transactions have been read.** The pipe stays cold until Slice 3.
