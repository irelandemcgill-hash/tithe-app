# Counsel clearance — verified self-transfer (2026-08-07)

**Recorded the same day it was made.** Prior counsel state lived only in a draft email for
five days while the code and the marketing site drifted; this record exists so that cannot
repeat.

## What was decided

Founder held a call with counsel. **Full clearance to build and move forward** on the
verified self-transfer flow as described in the revised Q26
(`COUNSEL-ESCALATION-2026-08-07.md`).

**Standing instruction from counsel:** build against best practices with **personal
information protection at the forefront**.

**No immediate concerns raised** on any part of Q26 — money transmission / Nacha origination
(a), consumer protection incl. the session gate (b), or the verification asymmetry (d).

## What is NOT yet settled

- **Disclosure language — Q26(c) — is still open.** Counsel is finalising the **privacy policy
  and terms** and expects to deliver in **a few weeks**. Required wording for the consequence
  moment and bank-linking arrives with it.
- **"No immediate concerns" ≠ reviewed in depth.** Counsel explicitly said they will dig into
  the nuances. Treat clearance as permission to build, not as a final opinion.
- Counsel's rationale for building now: legal revisions are **cheaper to apply to built
  software than to build from scratch**. Reversibility is therefore a design requirement, not
  a nicety.

## Consequences for the plan

**1. Build is unblocked. Submission is not.** The privacy policy and hosted ToS remain
launch-gating regardless of this clearance — App Store metadata links to the ToS, and the data
declarations must be accurate before submission.

**2. The critical path has flipped.** Legal was the blocker; now it isn't. Counsel delivers in
~a few weeks; the self-transfer engine is a larger body of work than that. **Engineering is now
the long pole**, which means savings can be in launch scope without legal setting the date.

**3. Counsel's standing instruction is already the plan's §5.** "Personal information
protection at the forefront" is implemented by the data-minimisation rules already specified:
persist only claimed transaction IDs, matched amounts, and non-reversible recurrence hashes —
never descriptions, merchant names, categories, or counterparties. The §8 compliance test that
asserts this against a fixture with those fields populated is how we *prove* it rather than
intend it. No change needed; the instruction validates the design.

**4. Reversibility becomes an explicit design constraint.** Because disclosure language lands
after the build, anything counsel might revise must be cheap to change:
- Attestation copy already lives **server-side with a version id** (plan §5.3) rather than
  hardcoded — this is exactly the seam that makes a late legal revision a config change.
- Any new disclosure surface should follow the same pattern: server-supplied text, versioned,
  with the consent record capturing which version the member actually saw.

## Status changes

- `STATUS.md` gate #2 (Counsel review): savings-specific clearance obtained; privacy policy +
  ToS still open and still launch-gating.
- `PLAN-SELF-TRANSFER-ENGINE.md` §5: "Counsel Q26 is in flight" → cleared to build; §7 Phase E
  remains a submission gate, not a build gate.
- Q12 (does launch wait for savings?) is effectively resolved: **savings is in launch scope**,
  because legal will land before engineering does.
