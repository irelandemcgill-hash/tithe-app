# Dwolla Escalation Email — ready-to-send draft

**Status: DRAFT — pending founder review. Not sent.**
Prepared 2026-07-06 per the escalation playbook in `DWOLLA-CONTINGENCY.md` §2.1: get a named
contact and a committed date (not a queue position), ask what specifically is missing, and state
business impact with real dates.

**How to use:**
1. Fill the `[BRACKETED]` fields — application/ticket ID and submission date should be in the
   Dwolla dashboard (dashboard.dwolla.com) or the original confirmation email.
2. Send from your own address. File it BOTH ways if possible: reply on the existing
   application thread/ticket AND a fresh ticket via the dashboard marked with the launch date.
3. If you have any warm channel (a Dwolla AE, an investor/advisor with a Dwolla contact), send
   the short forwardable version at the bottom through them the same day. Parallel, not instead.
4. Timing: a weekday morning. If sending Mon Jul 6, their compliance queue sees it first thing.

---

## Subject options (pick one)

- `Production application [APP/TICKET ID] — decision date needed before Jul 25 scope freeze`
- `Take Your Tithe LLC production access — three specific questions before our Jul 25 deadline`

## Body

Hi [NAME / Dwolla team],

I'm the founder of Tithe (Take Your Tithe LLC), and our production access application
[APPLICATION/TICKET ID] has been pending since [DATE SUBMITTED]. We're approaching hard product
deadlines, so I'm writing to ask for three specific things rather than a status update:

1. **Is anything missing or unclear in our application?** If a specific document, description,
   or policy is holding review, tell us which one and we'll turn it around same-day.
2. **A named reviewer or contact** we can correspond with directly for the remainder of the
   review.
3. **A committed decision date** — even a conservative one. We can plan around a date; we can't
   plan around a queue.

For quick context on what you're approving — deliberately narrow:

- **Me-to-me ACH only**: transfers between a single verified personal Customer's own two bank
  accounts (checking → their own savings). No customer-to-customer payments, no merchant flows,
  no funds held by us at any point.
- Funding sources attach via **Plaid processor tokens** (pre-verified accounts).
- Transfers are small (typically $5–$50) at low initial volume, with server-side controls
  already implemented: per-session idempotency keys and a rolling per-user velocity limit
  (max 10 transfers/hour).
- Our **sandbox integration is complete and end-to-end tested** (customer creation, KYC status
  handling for all adjudication states, funding sources, transfers, webhooks).

Why the dates matter: our App Store submission freeze is **July 28** and public launch is
**August 10**. On **July 25** we make a binary scope call — if production access isn't in hand,
we ship with the savings feature dark and enable it when approval lands. We'd much rather launch
with it live, and even a firm "approved by [date]" or "not before [date]" from you determines
which path we take. We're committed to Dwolla either way; we just need certainty.

Happy to jump on a call any day this week.

Thank you,
Ireland McGill
Founder, Tithe (Take Your Tithe LLC)
[PHONE] · support@takeyourtithe.com

---

## Warm-channel forwardable (3 sentences)

> Ireland McGill's company (Tithe — Take Your Tithe LLC) has a Dwolla production application
> pending since [DATE] for a deliberately narrow use case: me-to-me ACH between a verified
> customer's own two accounts, no funds held, sandbox fully integrated and tested. They have an
> App Store freeze July 28 and need a committed decision date by July 25 to launch with the
> feature live. Could you connect them with someone on the Dwolla side who can put a name and a
> date on the review?
