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


## D2 revision 2 — the comp is the copy of record (2026-08-20)

The founder delivered a full redesign of the link-account screen as a Claude
Design comp (project 1a5a0c37, "Tithe Link Account.dc.html") and directed its
implementation. The comp REVISES the consent copy — comps are transcribed
exactly, so these are the new lines of record:

- Title: **"Link Your Financial Account"** (centered; was "Link your savings
  account.")
- The consent block becomes three icon rows. Row headlines:
  1. "Tithe looks. It never touches."  (unchanged)
  2. **"A 30 day look back"**          (new)
  3. **"The match is all we keep"**    (new)
  Body lines under each are UNCHANGED — all four required facts survive.
- CTA: **"Link financial account"** (sentence case, Medium — replaces
  "Link savings or brokerage account"; also ends the house-chrome uppercase
  treatment on this button, resolving the open question from the Aug 20
  simulator walk).
- "I'll do this later" unchanged.

Also specified by the comp, implemented with it: the account card with
linked ("Ending ####") / pending ("Transfer pending") / unreadable ("Cannot
be read", red) / none states — pending/unreadable are Slice 5 wiring, the
card ships with the states supported; two-segment step indicator; 56pt pill
CTA espresso #1E1515 on the --paper #FAF8F0 canvas (2026 token file).

**Open for the designer/founder, recorded not ruled:** the comp's canvas is
--paper #FAF8F0 and ink #1E1515 (the 2026 tokens); the app's current global
tokens are bone #F1F1EB and ink #271B1B. This screen follows the comp
exactly; whether paper/espresso become the global app surface is a separate
retheme decision.
