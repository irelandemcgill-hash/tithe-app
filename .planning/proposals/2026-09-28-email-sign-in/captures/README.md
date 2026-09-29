# Email sign-in, the walk of 2026-09-28

Every capture: simulator iPhone 17 · Debug · REDESIGN_ENABLED on · text size 100% · local Firebase
emulator accounts (no real data, no real credential). Branch `staged/email-sign-in`.

| File | Screen |
|---|---|
| `01-g2.png` | G2, sign in again. Apple first, email beneath as the quiet pill |
| `02-sheet-signin-empty.png` | G2e, sign in. opened from G2; the keyboard tip is iOS's own |
| `03-sheet-signin-filled.png` | G2e, sign in, filled. Continue is live once both fields hold |
| `04-sheet-refused.png` | G2e, refused. P-90, a cream notice under the fields |
| `05-sheet-reset-sent.png` | G2e, reset sent. P-89 replaces "Reset your password." |
| `10-threshold.png` | 22, the threshold. unchanged |
| `11-threshold-panel-create.png` | 22, panel, create route. "Create with email" beneath Apple |
| `12-sheet-create-empty.png` | G2e, create. title held to one line |
| `13-sheet-create-short-password.png` | G2e, create, short password. P-93 PROPOSED; the yellow bar is the Simulator's stand-in for iOS's strong-password offer |
| `14-sheet-create-filled.png` | G2e, create, filled |
| `15-after-create.png` | after Continue. account made, sheet closed, the flow moved on; iOS offers to save the password |

Not captured: G2e create on a device (iOS's real strong-password offer replaces the Simulator's
yellow stand-in); the threshold's sign-in route panel ("Continue with email", P-83 PROPOSED).
Not verified: the Firestore profile write on create. Auth succeeded against the emulator, but the
simulator could not reach the Firestore emulator ("failed to connect to all addresses"); the write
is the unchanged call the Apple path makes (`AuthService.createUserProfile`).
