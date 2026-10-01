# PENDING, NOT DEPLOYED: ENG-3 C-1 to C-4 (register §T addendum 52)

For the founder. Staged and tested on `staged/eng3`; nothing here has run against any project.
The plan is `.planning/plans/2026-10-01-eng3-backend-fixes.md`.

| Fix | Commit | What production gains |
|---|---|---|
| C-1 | `5ef53f37` | The witness watches the newest Item with `purpose: "destination"`, never the source. Otherwise `noDestination` |
| C-2 | `42751653` | A pending match that Plaid removes before it posts is withdrawn |
| C-3 | `91a7e671` | "Remove linked accounts" calls `itemRemove` per Item, deletes the Items and clears the relink flags |
| C-4 | `2459a85f` | `users/{uid}/witness` is deleted with the account |

Jest: `Tests: 168 passed, 168 total` (floor was 153). The export set is unchanged: 19 functions, none added or removed.

## 1. Before the deploy: two read-only checks (yours, Admin SDK, read only)

1. **Legacy Items without `purpose`.** Count the `plaidItems` docs that have no `purpose` field. After C-1 these are not watched, and their members see "link the account you put it into". If the count is not zero, tell the agent before deploying.
2. **Orphaned `witness` docs.** Find the `witness` docs under a uid that has no `users/{uid}` doc. These are accounts deleted before C-4. Read and count first; deleting them is a separate step you decide on.

## 2. The deploy (yours)

From the `backend/` directory of the checkout that holds these commits once they have landed. The last functions stamp in `DEPLOYED.md` ran from `~/Tithe-lane/backend`. Check `functions/.env` by variable name only, as last time.

```
firebase deploy --only functions --project tithe-app-192e5
```

Expected: "Deploy complete!", all 19 functions updated, and no deletions offered.

## 3. After the deploy: stamp `DEPLOYED.md`

Add a new section in the 2026-09-22 format, with:
- the UTC time;
- the commit deployed and its branch;
- the command and who ran it;
- the env checked by name;
- the result line.

Also record:
- **The two checks' results:** the count of legacy Items without `purpose`, and the count of orphaned `witness` docs plus what you decided about them.
- **"Carries to production for the first time":** the four rows above.
- **"Still owed":**
  - C-5 (a removal drained by a check that leaves the verified-pending record out of its list is lost; C-2 is complete only with it);
  - the "Remove" dialog copy hold;
  - the hardware walk (after "Remove", the bank's connected-apps list no longer shows Tithe).

Then delete this file in the same commit.
