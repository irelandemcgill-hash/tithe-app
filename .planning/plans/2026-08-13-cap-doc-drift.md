# Amount-Cap Doc Drift Correction (task #52)

> **For agentic workers:** this is a documentation correction, not a code change. No tests, no gate. The discipline that matters here is knowing which documents may be edited and which may not.

**Goal:** Stop the repository from asserting two false things: that the tithe amount cap is $100 (it is $200 as of ruling F2a), and that a server constant `MAX_TRANSFER_AMOUNT` enforces it (that constant was deleted with Dwolla in `7c93a00` on 2026-08-06 and no server ceiling exists today).

**Why it matters beyond tidiness:** this is the defect class the project keeps closing — a claim that exceeds what the code enforces. It has already caused real harm once: I read `MAX_TRANSFER_AMOUNT` out of these documents and told the founder a backend ceiling existed, which framed a founder ruling on a false premise. Documents that lie about enforcement produce decisions that assume enforcement.

---

## The rule that shapes this plan

**Not every stale sentence is drift to be corrected.** Two categories, handled differently:

- **Live documents** describe what the app does *now*. A wrong sentence here is a false claim and gets corrected in place.
- **Dated records** describe what was true, decided, or represented *at a point in time*. Editing one to match today's truth destroys the record. These get a dated correction note appended — never a rewrite of the original finding.

Counsel correspondence is the strictest case: those documents record what was represented to a lawyer. They are not ours to quietly amend.

---

## Class A — live documents, correct in place

| File | Line | Current (false) | Correction |
|---|---|---|---|
| `docs/APP_OVERVIEW.md` | 460 | ``$10–$100`` via `TitheAmountPolicy` | ``$10–$200`` |
| `.planning/TITHE-UI-SPEC-2026-08-11.md` | 366 | "Current allowed range: $10–$100" | $10–$200, with the ruling cited |
| `.planning/UI-2.1-STAGING.md` | 141 | floor-compliant examples "($10–$100…)" | $10–$200 |
| `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` | ~222 | the cap change "AND the backend's `MAX_TRANSFER_AMOUNT` must move with it" | superseded-in-place marker pointing at the falsification already recorded at :246 |
| `backend/functions/PAYMENTS-NOTES.md` | 52 | "**Per-call cap** — `MAX_TRANSFER_AMOUNT` (currently **$100**), hard reject above." | the whole Dwolla-era transfer section is describing a rail that no longer exists — mark the section historical rather than edit one bullet, and state plainly that no server ceiling exists today |
| `.planning/FOCUS-HOME-IMPL-SPEC.md` | 60 | "Rate range $10–$100, default $25, propagated everywhere a rate is quoted" | $10–$200 — **found by step 4's verification sweep, not by the initial inventory**; the sweep exists precisely because a grep for one symbol misses documents that state the range without naming it |

Every correction states the authority (ruling F2a, register) and, where it touches enforcement, says explicitly that the client cap binds the honest client only.

## Class B — dated records, append only, never rewrite

| File | Why it is a record |
|---|---|
| `TITHE_AUDIT_REPORT.md:58,64,182` | a security audit's findings as of its date; rewriting a finding falsifies the audit |
| `.planning/DECISIONS-2026-07-07.md:101,108` | a dated decision record |
| `.planning/risk/DWOLLA-CONTINGENCY.md:32` | contingency for a rail since removed; wholly historical |

Treatment: one dated correction block at the top of each (or at the cited finding for the audit report), naming what has since changed and pointing at the current authority. The original text stays.

## Class C — founder-gated, no edits in this pass

| File | Why it stops here |
|---|---|
| `.planning/COUNSEL-ESCALATION-2026-08-02.md:45` | states to counsel that members move `$10–$100` |
| `.planning/COUNSEL-ESCALATION-2026-08-07.md:74` | same, in the second escalation |
| `.planning/SELF-TRANSFER-DESIGNER-BRIEF.md:12` | a design argument whose reasoning depends on the range: "the answer space is 19 values ($10–$100 in $5 steps)". At $200 the space is larger, so the argument's own arithmetic changes — this is a design question, not a find-and-replace |
| `.planning/FUTURE-PATH-SELF-TRANSFER.md:85`, `.planning/RAIL-BAKE-OFF.md:215` | forward-looking rail documents quoting the range to vendors |
| `.planning/risk/COUNSEL-PACK/05-SELF-TRANSFER-TECHNICAL-SUMMARY.md:39,96` | part of the counsel pack; :96 explicitly calls the "$10–$100 range and no-fee posture" a thing counsel is being asked to write language against. Surfaced by step 4's sweep, not the initial inventory |

The counsel documents describe what was represented to a lawyer about member-facing mechanics. A cap that has since doubled may or may not need re-disclosure; that is the founder's call with counsel, not a doc sweep. **Surface, do not touch.**

---

## Steps

1. Apply the Class A corrections. Each states its authority; none asserts a server guarantee.
2. Append dated correction blocks to the Class B records. Originals untouched.
3. Leave Class C entirely alone; report the list to the founder with the disclosure question named.
4. Verify no *live* document still asserts a $100 cap or a present-tense `MAX_TRANSFER_AMOUNT`: re-run the two greps and confirm every surviving hit is a Class B record, a Class C file, or a deliberate historical citation in code comments.
5. Commit. No gate — no code changed.

## Self-review

**Coverage:** every hit from the two inventory greps is assigned to A, B, or C.
**Placeholder scan:** none — each correction names its file, line, and replacement.
**The trap this plan is built to avoid:** a mechanical find-replace across all 20 hits would have silently rewritten a security audit's findings and two counsel escalations. The classification *is* the work.
