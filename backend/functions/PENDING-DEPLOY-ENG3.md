# PENDING, NOT DEPLOYED: ENG-3 C-1 to C-4 (register §T addendum 52)

For the founder. Staged and tested on `staged/eng3`; nothing here has run against any project.
The plan is `.planning/plans/2026-10-01-eng3-backend-fixes.md`.

| Fix | Commit | What production gains |
|---|---|---|
| C-1 | `5ef53f37` | The witness watches the newest Item with `purpose: "destination"`, never the source. Otherwise `noDestination` |
| C-1 pin (P2-2) | `11ab63bc` | Test only: of two destination Items, the newer is watched |
| C-2 | `42751653` | A pending match that Plaid removes before it posts is withdrawn |
| C-2 fix (P1-1) | `16a47cd5` | ...unless an unlinked posted row in the same drain settles it: then `match` on the posted row. A row removed in the drain is never matched fresh |
| C-3 | `91a7e671` | "Remove linked accounts" calls `itemRemove` per Item, deletes the Items and clears the relink flags |
| C-4 | `2459a85f` | `users/{uid}/witness` is deleted with the account |

Jest: `Tests: 173 passed, 173 total` (floor was 153; 173 on the lane after landing, 2026-10-02). The export set is unchanged: 19 functions, none added or removed.

## 1. Before the deploy (yours, read only)

0. **The tree.** In `~/Tithe-lane`: HEAD contains the landed ENG-3 commits above, `git status` is clean, and `git diff 0ae5263d..HEAD -- backend/` (`0ae5263d` is the 2026-09-22 functions stamp) shows only these commits. Two expected extras: `DEPLOYED.md` stamp edits, and `7a6f2459`'s one emulator line in `firebase.json` (`"auth": { "port": 9099 }`, emulator only). Anything else: stop and tell the agent.
1. **Item purpose census (Admin SDK).** One full read of `plaidItems` (collection group), filtered in memory, because a query cannot select a missing field. Count:
   - members with at least one Item but no `destination` Item (after C-1 their witness reports `noDestination`);
   - Items whose `purpose` is neither `source` nor `destination`, missing included.
   If either count is not zero, tell the agent before deploying.
2. **Orphaned `witness` docs (Admin SDK).** Find the `witness` docs under a uid that has no `users/{uid}` doc, and count them. Before any deletion decision, confirm for each uid that the Firebase Auth user does not exist (`getUser` returns `auth/user-not-found`). A missing user doc alone does not prove the account is gone: `witnessCheck` tolerates it (`index.js:280`). Deleting is a separate step you decide on.

## 2. The deploy (yours)

From `~/Tithe-lane/backend`, once step 0 holds. Check `functions/.env` by variable name only, as last time.

```
firebase deploy --only functions --project tithe-app-192e5
```

Expected: "Deploy complete!", all 19 functions updated, and no deletions offered.

## 3. After the deploy: stamp `DEPLOYED.md`

Add a new section in the 2026-09-22 format, with:
- the UTC time;
- the commit deployed and its branch;
- the command and who ran it;
- the env checked by variable name;
- the result line.

Also record:
- **The checks' results:** step 0's diff result, the two census counts, and the count of orphaned `witness` docs with the Auth cross-check result and what you decided about them.
- **"Carries to production for the first time":** the rows above.
- **"Still owed":**
  - C-5: a removal drained by a check that leaves the verified-pending record out of its list is lost, so C-2 is complete only with it. C-5 needs the client to read `results` for every obligation it sent, not only the `others()` change;
  - the "Remove" dialog copy hold;
  - the hardware walk (after "Remove", the bank's connected-apps list no longer shows Tithe).

Then delete this file in the same commit.
