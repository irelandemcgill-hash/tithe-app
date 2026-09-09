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

## Multi-session governance (added 2026-07-07, from the seven-session retrospective)

Seven parallel sessions on one branch shipped a launch's worth of work in a day — and produced a false DO-NOT-DEPLOY alarm, a non-compiling window in history (`66396bf`→`e1b63a1`), muddled commit attribution, a handoff that claimed a clean tree while 28 files were dirty, and an unapproved schema migration. The code held because every session suite-gated; the *process* rules below make that survivable by design instead of by luck:

1. **One writer per branch.** A second concurrent session works in its own branch or git worktree — never two live writers on one branch. Before writing, check liveness: `git log -1 --format='%h %cd'` freshness + `git status` cleanliness, twice, seconds apart.
2. **No self-certification.** A commit message never says "founder-approved" unless it quotes an explicit grant; approvals live in dated `.planning/DECISIONS-*.md` notes, written when granted.
3. **Rule-gated change types hard-stop even under blanket grants:** schema migrations (need founder approval + a real pre-upgrade-data migration test), money-path logic, production deploys, App Store copy holds. A blanket "keep going" never overrides a named gate.
4. **Handoffs are generated, not asserted.** `uncommitted_files` comes from `git status` at write time; every handoff carries its as-of commit hash. A handoff that says "clean" while the tree is dirty is worse than no handoff.
5. **Deploys are stamped.** Every `firebase deploy` appends a line to `backend/functions/DEPLOYED.md` (commit hash, UTC time, scope). Before any backend work, read it — "committed" and "live" diverged for 10+ hours once, leaving production weaker than the repo.
6. **Archives are stamped** with their commit hash (in the archive name). A stale `.xcarchive` is indistinguishable from a fresh one without it — one nearly shipped pre-migration code.
7. **One founder overview per day.** Corrections are dated edits to that file, never a competing second file. Superseded alarms get a visible retraction at the top.

## In one sentence

**Assume every claim is stale until the code, a grep, or a running simulator says otherwise — then leave behind evidence, tests, and corrected documents so the truth stays established after you stop looking.**

## Simulator hygiene (added 2026-07-19, learned the hard way)

Any pass that changes simulator state for testing (AX text sizes via
`simctl ui <udid> content_size …`, locale, appearance) MUST reset it at the
end of the pass (`content_size medium`). Persistent sim settings survive
across sessions and read as app bugs to anyone who opens the sim later —
the 2026-07-19 "giant text" alarm was a leftover AX5 setting from the
build-14 accessibility screenshots.

## Green that proves nothing (added 2026-08-13, from a day of concurrent lanes)

Every failure below **passed**. That is the point: the dangerous defect in a
verification system is not a red that should be green — it is a green that
proves nothing. Each of these was found by someone checking the check.

**1. A test file outside the target's Sources build phase.** It compiles
nothing, runs nothing, and every command reports success. This project uses
explicit `PBXBuildFile`/`PBXFileReference` entries — there are no synchronized
folder groups — so every new file needs `project.pbxproj` surgery.
*Countermeasure:* at the RED step a **succeeding build is the failure signal**,
and the failure you want is a Swift compile error in the test file. `Build input
file cannot be found` aborts before your tests compile and proves nothing about
their membership. Always confirm your own new test names appear in your own run
log. Proposed gate check: task #59.

**2. `plutil -lint` passing on a project file with a dropped Sources entry.**
The file is well-formed, so the lint is happy; the entry is simply missing.
*Countermeasure:* after any `project.pbxproj` merge or edit, **count entries per
file** (expect 4 for a source added to one target: build file, file reference,
group child, Sources phase) rather than trusting the lint. Two lanes registering
new files now collide on this file every time.

**3. A test floor set too low.** A floor that is too low **never fails a gate**
— it silently stops catching removed tests. On a merge the floor is the **sum of
both sides' deltas over the merge-base**, never either side's literal. A lane
that branched before an earlier merge carries a stale baseline in its own
worktree: witness read 987 while integration read 1004, and the correct answer
was 1025. *Countermeasure:* compute each delta from the test diff against the
merge-base, then confirm the merged tree **executes exactly the new floor**.

**4. An inert mutant.** A prescribed mutation that cannot change behaviour makes
its test look verified when nothing has proven it can fail. One lane found that
`<` → `<=` could not break a watermark guarantee, because the guarantee came
from *advancing before appending* rather than from the comparison.
*Countermeasure:* a plan's mutants are a floor, not the pin set. If a mutant is
inert, say so and write the one that does kill it — never substitute an easier
mutant that happens to fail.

**5. `git status --porcelain` on an untracked file.** It reports `??`
regardless of contents, so a "clean revert" check passes no matter what the
revert actually did. *Countermeasure:* for a file not yet committed, diff the
content against a pre-mutation copy.

**6. Another writer in the worktree.** This is the one that makes all the others
worse. Mutation verification means deliberately breaking code, watching a named
test die, and reversing by hand. If anything other than the implementer can
revert an edit mid-test, **a mutation can disappear on its own and the test goes
green for the wrong reason — indistinguishable from a passing pin.**
*Countermeasure:* one writer per worktree, always. Before touching a lane, check
for a live build and recent file mtimes. Never `git checkout --`,
`git reset --hard`, or `git clean` in a worktree; every revert is an inverse
edit, verified.

## Gap Audit before every plan (added 2026-09-09, founder standing rule)

A plan is not written against a screen; it is written against the whole flow the screen sits in.
Before Global Constraints and tasks, every plan carries the Gap Audit
(`.planning/plans/_GAP-AUDIT-TEMPLATE.md`): the Principal UX and Systems Architect pass over the
end-to-end experience (happy-path gaps, error states, branch recovery), a sequence diagram and a
state machine for each async or multi-step gap, and a component and state specification for each
missing screen or state, in the design system's own tokens. The audit obeys the sourcing rule: an
"exists" or "missing" claim cites `file:line` or the prototype node, or it is labelled
not-yet-checked. Gaps the plan does not resolve are carried with an owner, never dropped. The
founder sees the audit with the plan, rendered, before saying go.
