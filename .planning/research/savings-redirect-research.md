# Savings Redirect: Platform Research

> Researched 2026-05-07. Context: Tithe "Your Future" path — debit user's checking, credit user's savings on early focus exit.

## Platform Comparison

### Plaid Transfer (Credits + Debits)
- **ACH credit supported**: Yes, core feature alongside debits
- **Me-to-me (different banks)**: Yes, but two separate operations through YOUR Plaid Ledger
- **Flow**: User Checking → ACH Debit → Your Plaid Ledger → ACH Credit → User Savings
- **Pricing**: Not public. Estimated $0.20-$1.50/transfer. Contact sales.
- **Same-day ACH**: Available
- **Integration**: Already 80% built (Link + debit). Add second account linking + credit calls.
- **Regulatory**: You are the originator. Money sits in your ledger. Higher compliance burden.

### Dwolla
- **Explicit "Me-to-Me" feature**: YES — dedicated API guide for same-user transfers between own accounts
- **Flow**: Create verified Customer → attach multiple funding sources → create transfer between them
- **Pricing**: No longer public. Previously had Start Plan at 0.5%/txn (min $0.05, max $5). Now custom.
- **Same-day ACH**: Supported
- **Integration**: Separate from Plaid. Would replace Plaid Transfer for money movement, keep Plaid for linking.
- **Regulatory**: Dwolla handles compliance infrastructure
- **Note**: Facilitator fees NOT supported on me-to-me transfers from Dwolla Balance

### Moov
- **ACH credit**: Yes, debit and credit supported
- **Me-to-me**: Yes, via platform
- **Direct Plaid partnership**: Can use Plaid Link for auth + Moov for movement (explicitly supported)
- **Pricing**: $500/mo minimum. Per-transaction rates not public. No setup fees.
- **Same-day ACH**: Yes, processing windows at 10am, 2:15pm, 4:15pm ET
- **Integration**: Modern API, developer-friendly. 2-day hold on ACH debits before credit (configurable).
- **Regulatory**: Moov handles compliance infrastructure

### Stripe Connect (ELIMINATED)
- **Technically possible** but architecturally wrong for this use case
- **Pricing**: ACH debit 0.8% (max $5) + ACH credit $1 + Connect fee 0.25% = ~$1.04+ per $5 transfer
- **Designed for**: Marketplace payouts (platform pays seller), not me-to-me savings
- **Verdict**: Too expensive, wrong abstraction

## Regulatory Summary
- **Federal (FinCEN)**: Money transmission = accepting funds from one person, transmitting to "another person". Same-person transfers are lower risk but NOT automatically exempt.
- **State level**: Varies by state. No universal exemption for same-person transfers.
- **Key exemptions**: Payment processor exemption (if using regulated bank partner), agent of payee, FBO/bank partner model.
- **What micro-savings apps do**: Partner with licensed bank (BaaS) or use platform (Dwolla/Moov) that handles compliance.
- **Bottom line**: Attorney consult required before building any path. ~$500-1,500.

## Recommendation
Dwolla (me-to-me feature) or Plaid-only (simplest, already integrated) are the two viable paths. Moov is strong but $500/mo minimum is steep pre-revenue. Stripe Connect eliminated.
