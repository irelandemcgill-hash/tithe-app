# Counsel packet — Investment destination + "Fund Your Future" + ToS update

**Prepared for:** Tithe LLC outside counsel
**From:** Ireland McGill, founder
**Date:** 2026-06-05
**Re:** Written sign-off to enable the investment-account tithe destination and its marketing copy at launch

---

## 1. What we're asking you to confirm (in writing)

1. **The investment destination itself.** You gave a verbal OK on 2026-06-05. Please confirm in writing that Tithe may offer an *investment/brokerage account* as a tithe destination under the framing below.
2. **The Terms of Service update.** Your OK was conditioned on Tithe having **clear Terms of Service** covering this destination. We found the current ToS describes only the *savings* redirect, so we drafted the gap-closing terms — please review/approve **`TOS-INVESTMENT-DRAFT-CLAUSES.md`** (current text vs. proposed, section by section).
3. **The "Fund Your Future" copy** at the prominence and conditions we propose (see §4).
4. **Two higher-risk marketing strings** we are removing/rewriting (see §4) — confirm the rewrites are acceptable.
5. **The broader sign-off checklist** in the compliance memo (registration analysis, state securities, App Store guideline 3.2.1(viii)) — see §5.

---

## 2. What the feature is (and explicitly is not)

Tithe is a focus app. If a user breaks a focus session early, a "tithe" fires. One destination option moves the user's **own money**, via **me-to-me ACH** (same beneficial owner; same Dwolla verified-customer + Plaid-linked rail as the existing savings destination), from their **own checking account** to a **cash/spending account they already own at their own brokerage** (an ACH-routable account — e.g. a brokerage cash-management account).

**Tithe does NOT** select, recommend, buy, sell, hold, or manage any security or fund; provide investment advice; or earn anything based on performance. The money lands as cash in the user's own account; what they do with it afterward is entirely their decision. (This mirrors the guardrail you stated: acceptable "so long as we're not advising on stock picks or directly investing into specific funds.")

---

## 3. Reference documents (attached / in repo `.planning/`)

| Doc | What it is |
|-----|-----------|
| `TOS-INVESTMENT-DRAFT-CLAUSES.md` | Proposed ToS edits (the §1.2 ask) — current vs. proposed per section + a counsel sign-off checklist |
| `INVESTMENT-COPY-COMPLIANCE-REVIEW.md` | Compliance memo: line-by-line flag table, safe-language palette, banned phrasings, sign-off list |
| `INVESTMENT-COPY-REWRITES.md` | Exact proposed replacement strings (paste-ready once you approve) |
| `COUNSEL-HANDOFF.md` (#9, #10) | Background on the destination + the Google Calendar Limited Use item |

---

## 4. Copy specifics

- **"Fund Your Future"** — our proposed treatment: safe in body/marketing copy paired with transfer framing; **not** placed adjacent to any specific dollar amount or projected value, and reviewed before headline/tagline prominence. Please confirm this usage + conditions.
- **Two HIGH-risk strings being removed/rewritten** (returns-implication):
  - `"Grow your future."` (investments destination subtitle) → a transfer-framed replacement.
  - `"That's $X invested in your future."` (paywall) → `"That's $X redirected to your own account."`
  - Full before/after list: `INVESTMENT-COPY-REWRITES.md`.

We will not ship any of these strings to production until you confirm in writing.

---

## 5. Items that need licensed-counsel sign-off (from the memo)

1. Written confirmation of the 2026-06-05 verbal OK.
2. Whether offering an investment *destination* under this framing triggers investment-adviser / broker-dealer / state money-transmitter registration analysis.
3. The paywall + subtitle rewrites in a conversion context.
4. "Fund Your Future" at tagline prominence + the no-dollar-adjacency condition.
5. Naming the destination category "Investments" (functional label, no advice language).
6. State securities-law exposure for the feature + its marketing.
7. App Store Guideline 3.2.1(viii) — naming an "investment account" in the listing.

---

*Nothing in this packet is legal advice; it is the team's work product for your review. No investment-destination copy or ToS change ships to production until you confirm in writing.*
