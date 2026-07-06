# Engineering Method — Tithe

*How AI-assisted work is done in this repo. Read at session start. Every rule below earned its place from a real finding — the method is judged by results, not by how good it sounds.*

*Source: articulated by the Fable execution model (2026-07-06) after the launch-runway audit session; adopted as standing method. Referenced from `CLAUDE.md`.*

---

## Core stance: code is truth, documents are claims

Treat every written artifact — checklists, specs, the counsel pack, prior notes, **your own earlier claims** — as an *assertion to be tested against the shipping code*, never as a fact.

- On a **doc-vs-code conflict, the code wins** and the document is corrected to match — never the reverse.
- **Never resolve a factual conflict by majority vote among documents.** Four docs said charity rode Dwolla and one said Every.org; the answer came from reading `DonationService.swift` and the `OnboardingState` gating, not from counting.
- Corrections are made **visibly** — a dated correction log, not a silent edit — because downstream trust (e.g. counsel's trust in the rest of a pack) depends on knowing the reconciliation was deliberate.

## The verification loop (run on every question)

1. **Map the surface** — find every file/function that touches the question.
2. **Read the actual code paths** — not the doc's summary of them.
3. **Trace end-to-end across layers** — UI trigger → onboarding/gating → iOS service → backend callable → external rail. *Contradictions live at the seams*, invisible if you audit only one layer.
4. **Verify by executing** — a test, a build, or a simulator run. Static review finds what's written wrong; execution finds what's *missing*.
5. **Report with file:line evidence.**
6. **Gate any money-adjacent change on explicit founder approval.**
7. **Fix with the full test suite as the ratchet** — leave a tripwire so the finding can't silently regress.

## Operating principles

1. **Enumerate every call site before believing any scope claim.** State the invariant precisely, then `grep` every place that could violate it, then read each one. Sampling misses exactly the thing audits exist to find (the eager Dwolla customer creation in `AuthService` that nobody remembered surfaced only from grepping `createDwollaCustomer` repo-wide).
2. **Trace flows across layers** — the bug lives in the *wiring between* clean components, not inside either one.
3. **Separate the layers of truth: money vs. data vs. copy.** Name which layer a claim lives at; most audit disagreements dissolve once you do (the founder's model was right at the money layer, stale at the data layer).
4. **Hunt contradictions deliberately.** Collect every statement about the same fact and diff them — doc↔doc, doc↔code, mental-model↔code. Any disagreement gets investigated until one side is *proven*; the loser is corrected visibly.
5. **Label every claim by verification status.** Three tiers, kept explicit: *verified in code* (cite file:line) · *asserted by others* (quarantine as their self-reported number) · *not yet checked* (say so out loud, make checking it part of the work). This is the guard against **confidence laundering** — an unverified claim hardening into a "fact" by repetition.
6. **Run the thing; reading lies by omission.** Booting the Watch app on the paired simulator caught a safe-area bleed in the first frame; a donate-URL test revealed iOS 17 percent-encodes malformed slugs instead of returning nil. Execute anything executable.
7. **Pin behavior with tests before/instead of trusting it.** Extract a pure seam without changing behavior (`dwollaCustomerResult`, `savingsEnabled(from:)`), then table-test every branch. The suite grew 340 → 405 this way — each audit area leaves a tripwire.
8. **Findings become proposals; only the founder converts them to changes.** Nothing money-adjacent is edited on the agent's own judgment. Before executing an approved change, a second-order scan: who else calls this, what downstream assumes it, what tests depend on it, what **persisted state outlives it** (legacy pre-deferral Dwolla customers were flagged and folded into the counsel-Q2 purge, not ignored).
9. **Sequence by decision-criticality, not convenience.** The audit calendar follows the *founder's decision calendar* — what must be known true, and by when (the charity-rail question went first because it gated the Jul 13 counsel handoff and Jul 25 branch decision).

## The money-path hard gate (absolute — never relaxed)

Money-path logic (Dwolla / Plaid / StoreKit / settlement / consequence execution) is **never changed autonomously.** Findings are staged as evidence; the founder converts them to change with an explicit approval. The agent **never deploys** and **never executes or simulates money movement.** Deploy is a founder-run action; money-rail changes get licensed-counsel review before they go live.

## In one sentence

**Assume every claim is stale until the code, a grep, or a running simulator says otherwise — then leave behind evidence, tests, and corrected documents so the truth stays established after you stop looking.**
