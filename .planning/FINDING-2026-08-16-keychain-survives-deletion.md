# Finding — linked bank account survives Delete Account (Keychain role keys)

**Found 2026-08-16** during witness Slice 2, Task 5's mandated cross-check
("verify, don't assume" whether the new consent field rides the existing purge).
**Status: staged as evidence, not fixed** — outside the lane's locked file list,
and deletion of bank data is founder-convertible per the method (findings become
proposals; only the founder converts them to changes).

## The gap, verified in code

`AuthService.deleteAccount()` clears local bank data with the **legacy,
parameterless** variant:

- `Tithe/Services/AuthService.swift:271` → `KeychainService.clear()`
- `Tithe/Services/KeychainService.swift:137-139` → deletes **only `legacyKey`**

But linked accounts are stored under **role keys** — `.source` / `.destination`
(`LinkedAccountStore.save(_:role:)` → `KeychainService.save(_:key:)`), and the
store's own migration (`LinkedAccountStore.load()`, steps 2–4) actively MOVES
legacy entries **to `.source`** — after which the legacy key is empty and
`deleteAccount()`'s clear removes nothing.

**Consequence:** after Delete Account, the member's bank institution, account
name, mask, type — and, since `f3e535f`, the witness-consent flag — remain in
the device Keychain. This contradicts task #42's promise ("Delete Account now
leaves nothing behind"), and Keychain entries additionally survive app
deletion itself, so the residue outlives even a member who deletes the app.

## Blast radius

- **App Store 5.1.1(v):** the deletion-completeness claim is what the Aug 6
  backend batch shipped for; this is its local mirror, unshipped.
- **Task #62** (backend deleteAccount verification, open) is the server half —
  this finding is the client half of the same promise.
- NOT a witness blocker: Slices 3–5 do not depend on deletion.

## Proposed fix (one line of substance, founder to convert)

In `deleteAccount()`, replace the legacy-only clear with the store's full sweep
plus the destination role:

```swift
// Clear Keychain (linked bank accounts — all roles + legacy + App Group copy)
LinkedAccountStore().clear()                 // .source + legacy + App Group
LinkedAccountStore().clear(role: .destination)
```

Plus one pin: a test that saves accounts under both roles, runs the deletion
path's local cleanup, and asserts both roles read back nil. (Keychain-backed —
schedule around the fresh-simulator flake #47.)
