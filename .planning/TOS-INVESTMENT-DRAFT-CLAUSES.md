# Terms of Service — Investment-Destination Draft Clauses

**Prepared:** 2026-06-05
**Status:** DRAFT for licensed counsel review — NOT published. Mirrors the
`PRIVACY-POLICY-DRAFT-CLAUSES.md` workflow (draft → counsel approval → publish).
**Trigger:** Counsel verbally approved the "Fund Your Future" copy on 2026-06-05
**conditioned on Tithe having clear Terms of Service covering the investment
destination.** The current ToS (`backend/public/terms/index.html`, effective
2026-05-13) describes only the **savings** redirect; the investment/brokerage
destination is not covered in any operative section. These draft edits close that
gap so the condition can be satisfied.

**Source of truth for the feature:** the investment destination moves the user's
own money, via me-to-me ACH, from their linked checking account to an
**ACH-routable cash/spending account the user already owns at their own brokerage
or investment provider** (see the in-app guidance in `Screen9B_LinkAccounts.swift`:
"connect your brokerage's cash or spending account (the one with a routing and
account number)"). Tithe never selects, recommends, buys, sells, or manages any
security, fund, or investment. The money lands as cash in the user's own account;
what they do with it afterward is entirely their decision.

**Attorney guardrail being honored (verbatim, 2026-06-05):** acceptable "so long
as we're not advising on stock picks or directly investing into specific funds,
which we would not be doing."

---

## How to read this doc

Each section below shows the **CURRENT** ToS text and the **PROPOSED** replacement.
Changes generalize "savings" → "savings or investment" where the destination is
referenced, and add explicit investment-destination terms plus a no-advice /
no-securities-selection disclaimer. The strong existing "Financial disclaimer"
section is preserved and tightened, not weakened.

---

## 1. Section: "What Tithe is"

**CURRENT (line 154):**
> If you exit a session early, a redirect fires — a transfer to your savings, a donation to charity, or a fitness requirement.

**PROPOSED:**
> If you exit a session early, a redirect fires — a transfer to your own savings or investment account, a donation to charity, or a fitness requirement.

*(Line 155 "It is not a financial advisor, investment platform…" stays as-is — it
already disclaims the right things and now reads consistently with the investment
destination.)*

---

## 2. Section: "Eligibility"

**CURRENT (line 158):**
> You must have a valid U.S. bank account to use the savings redirect. By linking a bank account, you confirm you are the authorized account holder.

**PROPOSED:**
> You must have a valid U.S. bank account to use the savings or investment redirect. The receiving account must be an account you own that can accept ACH transfers (for an investment destination, this is typically your brokerage's cash or spending account, which has its own routing and account number). By linking any account, you confirm you are the authorized account holder.

---

## 3. Section: "Financial redirects" — generalize the savings language

**CURRENT (line 165):**
> **How transfers work.** When you break a focus session early and have the savings redirect enabled, Tithe initiates an ACH transfer from your linked checking account to your linked savings account for the amount you set. Transfers are processed through Dwolla's ACH infrastructure and typically settle within 1-3 business days.

**PROPOSED:**
> **How transfers work.** When you break a focus session early and have a savings or investment redirect enabled, Tithe initiates an ACH transfer from your linked checking account to the savings or investment account you linked, for the amount you set. Transfers are processed through Dwolla's ACH infrastructure and typically settle within 1-3 business days.

**CURRENT (line 175):**
> **Me-to-me only.** All savings redirects transfer money between your own accounts. Each user has their own Dwolla customer account with individually linked funding sources. No funds are pooled, held by Tithe, or transferred to third parties through the savings redirect. Tithe acts solely as a technology platform facilitating transfers you authorize between accounts you own.

**PROPOSED:**
> **Me-to-me only.** All savings and investment redirects transfer money between your own accounts. Each user has their own Dwolla customer account with individually linked funding sources. No funds are pooled, held by Tithe, or transferred to third parties through these redirects. Tithe acts solely as a technology platform facilitating transfers you authorize between accounts you own.

*(The "Authorization," "You control the amount," "Balance verification," and
"Reversals" paragraphs already speak generically about "the transfer" and need no
change.)*

---

## 4. NEW sub-section under "Financial redirects": "Investment redirects"

Insert immediately after the "Me-to-me only" paragraph (line 175), parallel to the
existing "Charity redirects" and "Fitness redirects" sections:

**PROPOSED (new):**
> **Investment redirects.** If you choose the investment redirect, Tithe initiates an ACH transfer from your linked checking account to a cash or spending account you have linked at your own brokerage or investment provider — an account you own that can accept ACH deposits. The money arrives as cash in your own account.
>
> Tithe moves only the money you authorize, between accounts you own. **Tithe does not choose, recommend, buy, sell, hold, or manage any security, fund, or investment, and does not provide investment advice.** What you do with the money after it lands in your account — including whether and how to invest it — is entirely your decision. Tithe has no role in, and no visibility into, any investment activity in your account.
>
> Some investment or brokerage accounts cannot receive ACH transfers directly. If the account you link cannot be set up to receive transfers, Tithe will tell you and will not complete the setup; you can link a different account (such as your brokerage's cash account) or choose the savings destination instead.

---

## 5. Section: "Financial disclaimer" — add one investment-specific line

**CURRENT (lines 245-246):**
> Tithe is not a bank, money transmitter, broker-dealer, or financial advisor. We do not hold customer funds, provide investment advice, or make financial recommendations. All ACH transfers are me-to-me transactions between your own accounts, facilitated through Dwolla's payment infrastructure. Tithe does not participate in the movement of funds beyond initiating authorized transfer requests on your behalf.
>
> The redirect amounts you set are your own decision. Tithe does not evaluate whether a particular amount is appropriate for your financial situation. If you have concerns about the financial impact of using Tithe, consult a qualified financial professional.

**PROPOSED (add a sentence to the first paragraph; second paragraph unchanged):**
> Tithe is not a bank, money transmitter, broker-dealer, or financial advisor. We do not hold customer funds, provide investment advice, or make financial recommendations. All ACH transfers are me-to-me transactions between your own accounts, facilitated through Dwolla's payment infrastructure. Tithe does not participate in the movement of funds beyond initiating authorized transfer requests on your behalf. **When you redirect to an investment or brokerage account, you are moving your own money into your own account; Tithe does not invest that money, select or recommend any investment, or earn anything based on its performance.**

---

## 6. Section: "Account deletion" — no change needed

The deletion clause already covers Plaid revocation and Dwolla deactivation, which
apply to the investment funding source identically.

---

## Counsel sign-off checklist (this doc)

- [ ] Confirm the "Investment redirects" sub-section adequately disclaims investment
      advice / securities selection to satisfy the 2026-06-05 guardrail.
- [ ] Confirm "Fund Your Future" may be used in-app and in marketing once these ToS
      terms are published (the stated condition).
- [ ] Confirm no investment-adviser / broker-dealer / state money-transmitter
      registration is triggered by offering an investment *destination* under this
      framing. (Carries over from `COUNSEL-HANDOFF.md` #10.)
- [ ] Confirm whether the effective-date bump + any user re-acceptance is required
      (no production users yet, so likely a clean pre-launch update).
- [ ] Approve final wording → then apply to `backend/public/terms/index.html`,
      bump the effective date, and `firebase deploy --only hosting` (founder action).

---

## Sequencing (so the condition is actually met before copy ships)

1. Counsel approves these ToS terms (or edits).
2. Apply approved wording to `backend/public/terms/index.html` + bump effective date.
3. `firebase deploy --only hosting` to publish to takeyourtithe.com/terms (founder).
4. **Only then** is counsel's condition satisfied → apply the "Fund Your Future"
   in-app copy + the compliant rewrites in `INVESTMENT-COPY-REWRITES.md`.
