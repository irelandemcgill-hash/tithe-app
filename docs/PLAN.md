# Tithe — Plan

The one living plan. `docs/DECISIONS.md` says what is decided; this file says what is being
worked on. `.planning/STATUS.md` remains the dated launch log (DEC-017).

Rules: **Now holds exactly one item.** `/pivot` moves it. `/handoff` updates this file at the
end of every session. Done keeps the last 10 only; older items live in git history and in
STATUS.md.

Last updated: 2026-10-10 (seeded on `mods/setup` from lane head `ef5a3ae8`).

## Now

- **Mods toolkit setup** on branch `mods/setup`. Built and committed (the stale-sources table is in a second pass, uncommitted): `CLAUDE.md` (69
  lines), `docs/DECISIONS.md`, `docs/PLAN.md`, `docs/FRAME-MAP.md`, `docs/COMPONENTS.md`,
  four commands, three skills (`screen-fix`, `ui-sweep`, `consolidate`), the
  `regression-guard` agent, and three audits in `docs/audits/` (stale sources, stale code,
  tokens). No app, project or backend code changed. regression-guard PASS on the first set
  of files (all eight schemes built); not re-run after the later docs-only additions. Waits
  on the founder: the stale-sources table (after its second pass); the token file
  proposal; DEC-053; DEC-059. Governing: DEC-017, DEC-044.

## Next

1. **Launch fidelity program** (`.planning/plans/2026-10-09-launch-fidelity-program.md`,
   status PROPOSED). Waiting on the founder's approval and decisions D-1 to D-8 in that plan.
   Wave 1 (entitlement fix, the paywall trap from build 33) is money path and converts only on
   her words (DEC-042). Waves 2 and 3 need no decision. Governing: DEC-026, DEC-034, DEC-038,
   DEC-045.
2. **Build 34**: Waves 1 to 3 plus 4a of the fidelity program (plan decision D-8).
3. **Founder rulings still open**: the replacement vocabulary for the mechanic (DEC-053, OPEN;
   acknowledged, words not yet supplied); her reading of "Override" on the tokens (DEC-059,
   PENDING). Locked 2026-10-10: palette, type, spacing (DEC-049, DEC-054, DEC-055) and the
   red glass destructive pill (DEC-057).
4. **Reconcile shipped strings with the vocabulary decisions**, one plan, through the copy
   register: banned vocabulary (DEC-008) and the retired "step away" and "hour" framing
   (DEC-051). Blocked on DEC-053; no replacement copy is written until she supplies it.
5. **Token migration** (audit only so far: `docs/audits/tokens-2026-10-10.md`; nothing
   migrated). Proposed: one values file, `Tithe/Design/TitheTokens.swift`, built from the
   confirmed palette, type and spacing (DEC-049, DEC-054, DEC-055), then five waves: token
   file, live redesign screens, legacy-live screens, extensions / widget / watch, delete the
   frozen files. Needs a written plan (DEC-043), the founder's approval of the token file,
   and her confirmation of DEC-059 (the document overrides: no 75% ink step, the document's
   token names). 14 or more money-path files are founder-gated
   (DEC-042). Every wave ends in frame-vs-build side-by-sides for her approval.
6. **Consolidate stale sources** (`docs/audits/stale-sources-2026-10-10.md`: 153 to archive,
   3 to merge then archive, 27 unsure; nothing moved). Runs with `/consolidate` on the rows
   the founder approves.
7. **Snapshot testing** (approved 2026-10-10, DEC-058; not yet added). Plan:
   `.planning/plans/2026-10-10-snapshot-testing.md`. Lands on its own branch because it adds
   a dependency and edits `project.pbxproj`.
8. **Stale code** (`docs/audits/stale-code-2026-10-10.md`; list only, nothing edited): about
   50 files with no Release-live code, a Settings toggle that does nothing, 21 MB of unused
   imagesets. Needs a plan; money-path rows are founder-gated (DEC-042).
9. **Founder items for submission**: original photographs before App Review, App Store Connect
   items (subscription groups, privacy label, demo account, review notes), the site fixes
   (`/support`, policy and terms on email sign-in), a new submission date.
10. **Open rulings**: the seven open conflicts at the foot of `docs/DECISIONS.md`.

## Parked

- FD-93, merging the attention audit and the schedule intake: decide after launch.
- FD-130(a), sign-out purges local data: its own plan in the first update.
- U4, U5, U6 universal states: first update (DEC-039).
- M0b and the Community invite token service: deferred with the 14-day offer (DEC-037).
- `staged/remove-manifesto` (`d4b9fb55`): do not land (DEC-036).
- Dead-code cleanup (Thesis, Problem, Tagline, `.intent`, legacy container arms): after the
  fidelity program's Wave 6.
- `npm audit`'s 24 findings in `backend/functions`: reviewed, not acted on.

## Done (last 10)

1. 2026-10-09 — Build 33 archived, uploaded and walked on TestFlight; three faults found
   (live 37, live 39, the Gate 3 paywall trap).
2. 2026-10-09 — The opening 01 to 05 landed, 06 to 08 cut, 09 rebuilt (addendum 70, merge
   `96409e75`).
3. 2026-10-09 — P-182 to P-185 landed and build 32 uploaded (addendum 66).
4. 2026-10-07 — Sign in with Apple token revocation landed (addendum 64, merge `8044be9d`).
5. 2026-10-06 — S-1 landed and deployed by the founder (addendum 63).
6. 2026-10-03 — C-5 witness results landed (addendum 61, merge `a321f930`).
7. 2026-10-02 — ENG-3 C-1 to C-4 landed (addendum 59, merge `57cc2791`).
8. 2026-10-02 — U2/M4 handoff and Philanthropy coming soon landed (addendum 58).
9. 2026-10-01 — Step 3, the session loop, landed (addendum 50, merge `8f9b985d`).
10. 2026-09-29 — Step 2, Home and the shell, landed (addendum 38).
