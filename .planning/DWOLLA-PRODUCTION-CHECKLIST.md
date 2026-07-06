# Dwolla Production Application — Readiness Checklist

**Why this is urgent:** production access is the #1 gate for real-money consequences at
arrival, and approval is an external review that can take days to weeks. Applying today is
what keeps July 1 (soft) in reach. Sandbox is already verified end-to-end (`e2e-money-path.js`,
7/0) — that integration proof is an asset to mention in the application.

> Note: Dwolla's exact intake changes over time and some tiers route through a sales/onboarding
> conversation. Verify current steps in the Dwolla dashboard (dashboard.dwolla.com →
> "Go live" / "Apply for production"). This is what they typically ask for.

## What to gather (have these ready before you start the form)

**Business / legal entity**
- [ ] Legal business name + EIN (tax ID)
- [ ] Business type (LLC, C-corp, etc.) and formation state
- [ ] Business address, phone, support email
- [ ] Company website / the single-page Tithe site URL (even if minimal)

**Controller / beneficial owner** (Dwolla verifies the responsible person)
- [ ] Full legal name, DOB, home address
- [ ] SSN
- [ ] Ownership % / title

**Use-case description** (the part they actually review — be specific and honest)
- [ ] What Tithe does: a focus app where users set commitments and choose a real
      consequence when they break one.
- [ ] **Money-movement model:** customer-to-customer is NOT it. It's:
  - *savings (.future):* **me-to-me ACH** between the user's own two bank accounts
    (checking → savings), via **verified personal Customers** + Plaid-processor funding sources.
  - *charity (.cause):* **not on Dwolla** — the member donates on Every.org's own checkout via a
    browser handoff (`DonationService.swift`); Tithe is never in the flow of funds. *(Corrected
    2026-07-06: this line previously described a superseded June architecture with charity on
    Dwolla rails.)*
  - *fitness (.wellbeing):* no money movement (HealthKit only).
- [ ] Funding sources are created via **Plaid processor tokens** (bank accounts, pre-verified).
- [ ] You already have a working sandbox integration (mention it — it signals readiness).
- [ ] Expected volume / average transfer size (small, e.g. $5–$50; low initial volume).

**Compliance / policy**
- [ ] Privacy policy URL
- [ ] Terms of service URL
- [ ] How you handle/transmit KYC data (you collect address/DOB/SSN-last-4 only for savings
      users and pass it to Dwolla to create verified Customers; you do not store SSN).

## After you apply
- [ ] Note the application date + any Dwolla contact/ticket so we can track approval.
- [ ] Tell me when production keys (DWOLLA_KEY / DWOLLA_SECRET, production) are issued — I'll
      run the production cutover (Plaid prod secret + Dwolla prod keys + env→production +
      redeploy + re-run `e2e-money-path.js` against production with $1) and then you do the
      real-money smoke test.

## Hard reminder
Until production approval lands, the app stays on sandbox and **no real money can move** —
so this application is the long pole. The sooner it's in, the more of July 1 stays on the table.
