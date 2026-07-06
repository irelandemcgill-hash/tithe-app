# Addendum — items from the 2026-07-06 independent payments reviews
*Two adversarial engineering passes ran over the ACH rail before any deploy. Add these to the Jul 13 review; engineering remediations R1–R3 are already implemented (commits fec69f4, 876810c) — these are the LEGAL questions they surface.*

1. **Late-honored authorization (Nacha WEB):** settlement can initiate a debit days/weeks after the member accepted the POA text. Does the captured authorization satisfy WEB debit requirements per obligation, or is re-authorization needed at settle time?
2. **Authorization evidence (now enforced in code):** the server previously accepted an empty `authorizationText`; R3 rejects it. Confirm stored-text is sufficient authorization evidence.
3. **Kill-switch dark period:** savings rail disabled while members hold outstanding obligations (accepted authorization, refused execution) — any disclosure/UDAAP framing needed?
4. **CIP data quality:** an empty Apple-sign-in name can send "Tithe Member" to Dwolla KYC; verification should bounce it — confirm no CIP obligation attaches to submitting a known placeholder.
5. **ACH returns (R-codes):** webhook maps completed/failed/cancelled only; late returns reconcile via polling. Confirm audit-trail completeness before the server record is authoritative for returns.
6. **Public privacy claims (website):** landing FAQ overclaims cut to code-true 2026-07-06; final wording ships with counsel sign-off alongside the privacy policy.
