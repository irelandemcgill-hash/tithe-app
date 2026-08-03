# Counsel escalation — ready to send (2026-08-02)

**Status: DRAFT — founder review, then send.** Paste into email to counsel; attachments
none (they have the pack). The Q15 correction and Q26 below are self-contained.
Repo record: pack corrections applied same day (`04-COUNSEL-QUESTIONS.md` Q15 note,
`02-COMPLIANCE-MATRIX.md` ×2, `00-INDEX.md`).

---

**Subject: Tithe legal pack — answers needed this week; one correction + one new question**

Hi [COUNSEL NAME],

Following up on the pre-launch pack we sent July 14 (25 questions). We had planned around
answers by ~July 21–23; it's now August 2 and we're submitting to App Store review in the
next few days for an August 10 launch, so this is the week the answers stop being
schedulable and start being blocking.

**If the full set isn't ready, the launch-gating subset is:**

1. **Q1 and Q2** — they set our launch posture and the data-retention hold.
2. **Q22** — the Plaid security-note copy; shipping it is gated on your answer.
3. **Q23** — whether you require authorization language at the exit moment; we've reserved
   the copy slot either way.
4. **Privacy policy + ToS sign-off** — the corrected privacy policy and the hosted ToS can't
   publish without you, and App Store metadata links to the ToS.

Everything else in the pack can follow after launch without harm. A 30-minute call this
week works if written answers aren't feasible — whatever is fastest on your end.

**One correction to the pack as sent.** Q15 was titled "3-strike subscription-termination
legality" and described the app as terminating membership after three permission
revocations. That description was wrong, and we've verified the correction against the
shipped code: three mid-session revocations **suspend app access until the member
re-grants the Screen Time permission** — fully recoverable, strikes reset each session,
no subscription is cancelled, nothing is refunded, billing is untouched. Please analyze
that corrected behavior, not the original framing — we suspect the California
auto-renewal-law angle falls away entirely, since no auto-renewing subscription is ever
cancelled. The remaining question is narrower: app access can be blocked while the
subscription keeps billing — does that gap require disclosure beyond the in-app sheet we
already show?

**One new question (Q26), on our savings-rail replacement.** We are changing the savings
consequence from Tithe-originated ACH (via a processor) to member-executed transfers: at
the consequence moment, the member moves $10–$100 between their OWN checking and savings
accounts at their own institution(s), using their own banking access. Tithe never
initiates, transmits, custodies, or instructs any institution — it only verifies after the
fact that the transfer occurred, via read-only Plaid data the member consented to. App
functionality (ending the block session) unlocks on the member's attestation, with later
verification affecting account standing. (a) Does this remove money-transmission /
Nacha-origination concerns entirely? (b) Does conditioning app-unlock on the member's own
attested transfer raise any consumer-protection issue beyond the HealthKit-verified
fitness unlock you have already reviewed? (c) Any disclosure language you would require at
the consequence moment? This gates our post-launch savings activation, not the launch
itself — it can ride behind the subset above.

Thanks — happy to jump on a call any day this week.

[FOUNDER NAME]

---

*Provenance: Q15 correction verified in code (`FocusAuthorizationService.swift:121,130`,
recovery `:86/:156/:163`; no StoreKit call sites in the strike path). Q26 verbatim from
`FUTURE-PATH-SELF-TRANSFER.md:82-95` (ratified). Launch-gating subset per `STATUS.md`
gate #2.*
