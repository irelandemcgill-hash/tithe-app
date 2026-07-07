# DEPLOYED.md — production deploy ledger (tithe-app-192e5)

**Rule (ENGINEERING-METHOD §Multi-session governance):** every `firebase deploy` appends one
stamp line here, committed in the same sitting. Before touching `backend/`, read this file —
it is the only record of what production actually runs.

Format: `| UTC time | commit | scope | who | notes |`

| UTC time | commit | scope | deployed by | notes |
|---|---|---|---|---|
| 2026-07-06 ~23:37Z | ≈`95ec1ad` era | `--only functions` (rules NOT included) | founder-granted session | **ASSERTED-BY-REPORT, unverified** — reconstructed from the session report, not a stamp. Kill-switch went live here. |

## ⚠️ Current known drift (as of 2026-07-07, commit `052bd57`)

Production is **9 commits behind** the repo on `backend/`:
`fec69f4` (authorizationText gate) · `876810c` (correlationId + idempotency salt) ·
`880a23f` (R2/R3/R5/R7: newest-Plaid-item, transferLookup sessionId, poll terminal-guard,
NaN cap) · `66396bf` + `0487e9d` (deleteAccount purges) · `43e21a4` (community aggregate) —
plus `firestore.rules` (owner-only `users/{uid}` read; **the pre-fix rule exposing member
email + isInSession to any authenticated user is presumed still live**).

**Next deploy (founder-run):** `firebase deploy --only functions,firestore:rules --project tithe-app-192e5`
per `PRODUCTION-CUTOVER.md`, then verify both kill-switch states and stamp a line above.
