# Decisions — Witness Slice 2 consent lane (2026-08-16)

Recorded when granted, working session 2026-08-16. Founder answered the two
open calls in `specs/2026-08-16-witness-slice-2-consent-enablement.md` §6:

## D1 — Existing-member consent prompt: at their next obligation

The re-link consent prompt surfaces when an obligation needs witnessing — the
moment consent has a visible purpose. Members without pending obligations are
never interrupted. (The spec's default proposal, ratified.)

## D2 — Consent copy: RESOLVED — founder's lines delivered 2026-08-16

The founder supplied the copy verbatim (working session, same day), replacing
the declined draft. **Revised by the founder minutes later, before any code
carried it:** "the bank account you link" → "the financial account you link"
(squares the access line with the savings-or-brokerage CTA). The lines of
record, as revised:

> **Tithe looks. It never touches.**
>
> Tithe gets read-only access to the financial account you link.
>
> We look back 30 days to verify your transfer. We cannot move your money,
> and we do not keep your transaction history.
>
> Once the transfer is matched, we keep that match and discard the rest.
>
> CTA: **Link savings or brokerage account**

Fact check against spec §4 — all four present: read-only ("looks / never
touches", "read-only access") · one account ("the financial account you link") ·
30 days ("we look back 30 days") · match-and-discard ("keep that match and
discard the rest"). Task 4 is UNBLOCKED.

**Recorded observation (not a block):** the CTA names "savings or brokerage."
Brokerage/investment destinations are institutions where Plaid transaction
visibility can be limited or absent — those members land on the attestation
path, permanently marked, per Ruling C. Consistent with the existing
destination surface (LinkedAccountStore documents "savings/investment
account"); flagged so Slice 4's attestation work counts brokerage among its
expected populations, not an edge case.
