# Counsel escalation — READY TO SEND (revised 2026-08-07)

**Status: DRAFT — founder review, then send.** Supersedes `COUNSEL-ESCALATION-2026-08-02.md`,
which was drafted but **never sent**. Paste into email; no attachments (they have the pack).

**What changed from the Aug 2 draft, and why:**

1. **Q26 is no longer framed as post-launch.** The Aug 2 draft closed Q26 with "this gates our
   post-launch savings activation, not the launch itself — it can ride behind the subset above."
   That sentence invited deprioritisation of the exact question that now gates a launch
   currency. Removed; Q26 is in the launch-gating subset.
2. **Q26 updated for Plaid Transactions + Refresh Transactions**, both approved 2026-08-06. The
   Aug 2 text described "read-only Plaid data," which was written when balance-delta was the
   verification method. The actual ask is transaction-level access with on-demand refresh — a
   materially broader privacy posture, and squarely what part (c) needs to opine on.
3. **Q26 updated for the v2 consequence flow** (founder-authored 2026-07-22, plus the
   2026-08-06 recall ruling). The Aug 2 text said apps unlock "on the member's attestation,"
   which was the v1 mechanic. The shipped design requires the member to physically leave the
   app, return past a threshold, type the amount, and complete a terminal slide. This is a
   stronger posture — more member agency, less automatic — and counsel should analyse what we
   are actually building.
4. **Launch timing corrected.** The Aug 2 draft claimed an Aug 10 launch and imminent App Store
   submission. That date has slipped and no new date is set.

---

**Subject: Tithe legal pack — now blocking; one correction + one revised question**

Hi [COUNSEL NAME],

Following up on the pre-launch pack we sent **July 14** (25 questions). We planned around
answers by ~July 21–23. It is now **August 7** — three weeks out — and these have moved from
schedulable to blocking. We have deliberately held our launch rather than ship around open
legal questions, so the date now follows your answers rather than the reverse.

A 30-minute call this week works if written answers aren't feasible — whatever is fastest on
your end.

**The launch-gating subset:**

1. **Q1 and Q2** — they set our launch posture and the data-retention hold.
2. **Q22** — the Plaid security-note copy; shipping it is gated on your answer.
3. **Q23** — whether you require authorization language at the exit moment; we've reserved the
   copy slot either way.
4. **Q26 (below)** — previously flagged to you as post-launch. **That has changed** — it now
   gates a launch feature. Please treat it as part of this subset.
5. **Privacy policy + ToS sign-off** — the corrected privacy policy and the hosted ToS can't
   publish without you, and App Store metadata links to the ToS. Note that Q26's answer likely
   changes the privacy policy, so these two are coupled.

Everything else in the pack can follow after launch without harm.

---

**One correction to the pack as sent.** Q15 was titled "3-strike subscription-termination
legality" and described the app as terminating membership after three permission revocations.
That description was wrong, and we've verified the correction against the shipped code: three
mid-session revocations **suspend app access until the member re-grants the Screen Time
permission** — fully recoverable, strikes reset each session, no subscription is cancelled,
nothing is refunded, billing is untouched. Please analyze that corrected behavior, not the
original framing — we suspect the California auto-renewal-law angle falls away entirely, since
no auto-renewing subscription is ever cancelled. The remaining question is narrower: app access
can be blocked while the subscription keeps billing — does that gap require disclosure beyond
the in-app sheet we already show?

---

**Q26 (revised) — our savings-rail replacement, and the data access it requires.**

We have abandoned Tithe-originated ACH entirely. There is no payment processor in this design
and no money ever moves through us.

**What the member does.** When a member breaks a focus session on the savings path, Tithe shows
them the amount they committed ($10–$100, set by them in advance) and their own two linked
accounts. Tithe unlocks nothing at this point. The member leaves Tithe, opens their own banking
app, and moves that amount between **two accounts they own** (typically checking → savings)
using their own banking credentials. They return to Tithe, type the amount from memory, and
complete a deliberate slide gesture to attest. Their blocked apps unlock at that point. Tithe
then verifies the transfer actually occurred, after the fact, and resolves the obligation.

**What Tithe does and does not do.** Tithe never initiates, transmits, custodies, holds,
routes, or instructs any financial institution. It has no processor relationship, no funding
sources, no ACH origination, and no ability to move a member's money. It observes, after the
fact, that a transfer the member made themselves has landed. Tithe's revenue is a subscription
only; it takes no cut of any amount redirected.

**The data access — this is new since our last note.** Verification uses **Plaid Transactions**
(approved for our account on August 6), not merely account balances. This means Tithe can read
transaction-level records on the accounts the member links — including amounts, dates, and
descriptive fields — for the purpose of matching one expected transfer. We have also enabled
**Plaid Refresh Transactions**, which lets us request an on-demand pull at the moment of
attestation rather than waiting for Plaid's scheduled sync; this shortens verification from
hours to roughly seconds-to-minutes, and is a timing mechanism only — it grants no access
beyond what Transactions already permits.

**Our data-minimisation posture, which we would like you to pressure-test.** Although
Transactions exposes descriptive data, we persist only: the transaction IDs we actually claim
as evidence, the matched amounts, and non-reversible hashes used to exclude a member's
pre-existing recurring transfers from being mistaken for a Tithe obligation. We do **not**
persist merchant names, descriptions, categories, counterparties, or any transaction we did not
claim. The matcher reads the feed and discards the remainder. Retention is tied to the life of
the corresponding ledger entry.

**Our questions:**

**(a)** Does this structure remove money-transmission and Nacha-origination concerns entirely,
given that Tithe never touches, holds, instructs, or initiates the movement of funds — the
member moves their own money between their own accounts using their own banking access?

**(b)** Does conditioning app-unlock on the member's own attested transfer raise any
consumer-protection issue beyond the HealthKit-verified fitness unlock you have already
reviewed? Note the mechanic is deliberate rather than automatic: the member must physically
leave the app, return, enter the amount, and complete an explicit confirming gesture. If the
transfer is later not verified, the obligation remains outstanding on their ledger and — under
the design we are shipping — blocks starting a new session until resolved. We would value your
read on whether that gating is a consumer-protection concern in itself.

**(c)** What disclosure do you require, and where? Specifically: (i) at the consequence moment,
when we ask the member to move their own money; (ii) at bank-linking, for transaction-level
access and its purpose; and (iii) in the privacy policy and our App Store data declarations,
which we will revise to reflect Transactions-level access before this ships. If you would like
to draft or approve that language directly, we will use yours verbatim.

**(d)** Is there any issue with the verification asymmetry — that we may be unable to confirm a
transfer that genuinely occurred (a slow or uncooperative institution), in which case we resolve
in the member's favour and never penalise them for our own uncertainty?

Thanks — happy to jump on a call any day this week.

[FOUNDER NAME]

---

*Provenance: Q15 correction verified in code (`FocusAuthorizationService.swift:121,130`,
recovery `:86/:156/:163`; no StoreKit call sites in the strike path). Q26 rewritten 2026-08-07
against `FUTURE-PATH-SELF-TRANSFER.md` (flow v2, founder-authored 2026-07-22),
`PLAN-SELF-TRANSFER-ENGINE.md` §4–§5 (matcher, data-minimisation, fairness invariants), and the
2026-08-06 premise-gate rulings (P2 session gate, P3 amount shown then typed). Plaid Transactions
+ Refresh Transactions approval founder-confirmed 2026-08-06. Prior draft:
`COUNSEL-ESCALATION-2026-08-02.md` (never sent).*
