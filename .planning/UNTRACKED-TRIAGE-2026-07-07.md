# Untracked-artifact triage — 2026-07-07

24 untracked items remain in the working tree (the 25th, `OPUS-CRITICAL-HANDOFF.md`, was
committed in `cc92627`). These are founder working papers — nothing was moved, deleted, or
committed without a named decision. Recommendations below; each is one `git add <path>` or
one `echo >> .gitignore` away.

| Item | What it is | Recommendation |
|---|---|---|
| `.claude/launch.json` | Preview-server config (python http.server for a landing dir) | **Gitignore** — machine-local tooling, not product |
| `.planning/COUNSEL-PACKET-investment-and-tos.pdf` (148K) | Rendered counsel packet PDF | **Commit** to `.planning/risk/COUNSEL-PACK/` alongside its sources before Jul 13, so the sent artifact is versioned |
| `.planning/FABLE-12H-PROMPT.md` | The 12-hour-run launch prompt | **Commit** — it's the provenance record for the batch session's mandate |
| `BRAND_STRATEGY.md` (repo root) | Brand brief for design/marketing partners | **Commit, but into `.planning/brand/`** — root level is for code and README-class files |
| `TITHE-INTEL-BRIEF-2026-06-17.md` (repo root) | Dated intelligence brief | **Move to `intelligence-briefs/` and commit with that set** (it's a stray sibling of the 16 below) |
| `briefs/` (2), `intelligence/` (5), `intelligence-briefs/` (16) | Three overlapping homes for dated intelligence briefs | **Consolidate to ONE directory** (suggest `.planning/intelligence/`), then commit — three parallel conventions is how the overview-doc sprawl started |
| `substack-drafts/` (2) | Essay drafts (CMO lane) | **Commit** under `.planning/brand/` or move to the Desktop strategy folder — founder's call on which home |
| `.planning/audit-intake/mockups/` (27 .jsx) | Design-mockup sources referenced by the suede plan | **Commit** — the unexecuted `zippy-petting-falcon` suede plan depends on them |
| `.planning/audit-intake/mockups-png/` (37 .png) | Rendered mockup images | **Commit** (or LFS if repo weight matters) — they pair with the .jsx sources |

Nothing here blocks build 12 or the deploy. The only time-sensitive row is the counsel PDF
(Jul 13).
