# PENDING, NOT DEPLOYED: S-1 (register §T addendum 62)

For the founder. Staged and tested on `staged/s1`; nothing here has run against any project.
Plan: `.planning/plans/2026-10-03-s1-pending-held-keeps-match.md`.

| Fix | Commit | What production gains |
|---|---|---|
| S-1 | `5de71576` | A witness match held on a still-pending transfer keeps that transfer until it posts or is removed; it never takes a newer obligation's same-amount credit |

Jest: `Tests: 178 passed, 178 total`. The export set is unchanged: 19 functions.

## 1. Before the deploy (yours, read only)
**Only after "land S-1".** The deploy runs from the lane; until S-1 is merged there, the lane does not contain it. Check: `git -C ~/Tithe-lane branch --contains 5de71576` lists `redesign-2026-09`.
0. The tree: in `~/Tithe-lane`, `git diff d0b7a141..HEAD -- backend/` shows only the S-1 commits (`index.js`, `witnessCheck.test.js`) and this note (`d0b7a141` is the 2026-10-03 ENG-3 stamp).
1. From `~/Tithe-lane/backend/functions`: `GOOGLE_CLOUD_PROJECT=tithe-app-192e5 node eng3-precheck.js`. Its Check B ("match records read") is the direct count of witness docs S-1 could affect; with 0 bank links it is 0 and no member is affected.

## 2. The deploy (yours)
From `~/Tithe-lane/backend`: `firebase deploy --only functions --project tithe-app-192e5`. Expect 19 functions updated, none deleted.

## 3. After: the agent stamps `DEPLOYED.md` and deletes this note in the same commit.
